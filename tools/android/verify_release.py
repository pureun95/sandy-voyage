"""Google Play release checks for Sandy Voyage (stdlib only, Python 3.10+).

    python tools/android/verify_release.py preflight
        export_presets.cfg + project.godot before an export: package name, version, export
        path, exclude filter, play_manifest plugin, signing configured (values never printed).
    python tools/android/verify_release.py aab <file.aab> [--previous <older.aab>]
        the built AAB itself: decoded AndroidManifest (package, versionCode/Name, min/target SDK,
        permissions, required features, debuggable), upload-key signature (keytool), ABIs,
        16 KB ELF alignment of every native library, files that must not ship, and (optional)
        versionCode higher than a previous AAB's.

Expected values: tools/android/release_expectations.json. Exit code 1 on any failure.
Why it exists: earlier uploads were blocked or nearly broken by (1) a Godot editor overwriting
export_presets.cfg with defaults (com.example.$genname), (2) Play treating
android.hardware.screen.portrait as a required feature, (3) reusing a versionCode. The checks
run on the real artifact, so a one-off fix can not silently disappear.
"""
import configparser, json, os, re, struct, subprocess, sys, zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EXP = json.load(open(os.path.join(ROOT, "tools", "android", "release_expectations.json"), encoding="utf-8"))
ANDROID_NS = "http://schemas.android.com/apk/res/android"

failures = []


def check(cond, msg):
    print(("  PASS " if cond else "  FAIL ") + msg)
    if not cond:
        failures.append(msg)


# ---------------------------------------------------------------- preflight

def read_godot_cfg(path):
    """Godot .cfg/.godot files are INI-like; values keep their Godot literal form."""
    cp = configparser.RawConfigParser(strict=False, interpolation=None)
    cp.optionxform = str
    cp.read(path, encoding="utf-8")
    return cp


def unquote(v):
    return v.strip().strip('"') if v is not None else None


def preflight():
    print("[preflight] export_presets.cfg / project.godot")
    cp = read_godot_cfg(os.path.join(ROOT, "export_presets.cfg"))
    sec = None
    for s in cp.sections():
        if re.fullmatch(r"preset\.\d+", s) and unquote(cp.get(s, "name", fallback="")) == EXP["preset_name"]:
            sec = s
    check(sec is not None, "preset '%s' exists" % EXP["preset_name"])
    if sec is None:
        return
    opt = sec + ".options"
    pkg = unquote(cp.get(opt, "package/unique_name", fallback=""))
    check(pkg == EXP["package"], "package/unique_name = %s (expected %s)" % (pkg, EXP["package"]))
    check(cp.get(opt, "gradle_build/use_gradle_build", fallback="") == "true", "Gradle build on")
    check(cp.get(opt, "gradle_build/export_format", fallback="") == "1", "export format = AAB")
    check(unquote(cp.get(opt, "gradle_build/target_sdk", fallback="")) == str(EXP["target_sdk"]),
          "target_sdk %s" % EXP["target_sdk"])
    abis_on = sorted(k.split("/")[1] for k, v in cp.items(opt) if k.startswith("architectures/") and v == "true")
    check(abis_on == sorted(EXP["abis"]), "architectures %s" % abis_on)
    code = cp.get(opt, "version/code", fallback="")
    name = unquote(cp.get(opt, "version/name", fallback=""))
    path = unquote(cp.get(sec, "export_path", fallback=""))
    check(code.isdigit() and int(code) > 0, "version/code = %s" % code)
    check(bool(re.fullmatch(r"\d+\.\d+\.\d+", name or "")), "version/name = %s" % name)
    check(path == "build/android/sandy_voyage_%s_%s.aab" % (name, code),
          "export_path matches version: %s" % path)
    perms = cp.get(opt, "permissions/custom_permissions", fallback="")
    on_perms = sorted(k.split("/", 1)[1] for k, v in cp.items(opt) if k.startswith("permissions/") and v == "true")
    # Phase 7: only the permissions in release_expectations.json (VIBRATE for haptics), nothing custom.
    want = sorted(p.split(".")[-1].lower() for p in EXP["allowed_permissions"])
    check(perms == "PackedStringArray()" and on_perms == want, "permissions requested %s (allowed %s)" % (on_perms, want))
    excl = unquote(cp.get(sec, "exclude_filter", fallback=""))
    for e in EXP["export_exclude_must_contain"]:
        check(e in [x.strip() for x in excl.split(",")], "exclude_filter has %s" % e)
    check(cp.get(opt, "package/signed", fallback="true") == "true", "package/signed")
    proj = open(os.path.join(ROOT, "project.godot"), encoding="utf-8").read()
    for p in EXP["editor_plugins_must_enable"]:
        check(p in proj, "editor plugin enabled: %s" % p)
    cred = os.path.join(ROOT, ".godot", "export_credentials.cfg")
    has_keystore = False
    if os.path.exists(cred):
        cc = read_godot_cfg(cred)
        for s in cc.sections():
            if s == opt:
                ks = unquote(cc.get(s, "keystore/release", fallback=""))
                user = unquote(cc.get(s, "keystore/release_user", fallback=""))
                pw = unquote(cc.get(s, "keystore/release_password", fallback=""))
                has_keystore = bool(ks) and os.path.exists(ks) and bool(user) and bool(pw)
    check(has_keystore, "release keystore + alias + password configured for the preset (values not shown)")


# ---------------------------------------------------------------- protobuf (aapt2 XmlNode)

def _varint(b, i):
    r = s = 0
    while True:
        c = b[i]
        i += 1
        r |= (c & 0x7F) << s
        s += 7
        if c < 0x80:
            return r, i


def _fields(b):
    i, out = 0, []
    while i < len(b):
        key, i = _varint(b, i)
        f, wt = key >> 3, key & 7
        if wt == 0:
            v, i = _varint(b, i)
        elif wt == 2:
            n, i = _varint(b, i)
            v, i = b[i:i + n], i + n
        elif wt == 5:
            v, i = b[i:i + 4], i + 4
        elif wt == 1:
            v, i = b[i:i + 8], i + 8
        else:
            raise ValueError("wire type %d" % wt)
        out.append((f, v))
    return out


def _prim(b):
    for f, v in _fields(b):
        if f == 6:      # int_decimal_value
            return str(v - (1 << 32) if v >= 1 << 31 else v)
        if f == 7:      # int_hexadecimal_value
            return hex(v)
        if f == 8:      # boolean_value
            return "true" if v else "false"
    return None


def _attr(b):
    a = {"ns": "", "name": "", "value": ""}
    for f, v in _fields(b):
        if f == 1:
            a["ns"] = v.decode()
        elif f == 2:
            a["name"] = v.decode()
        elif f == 3:
            a["value"] = v.decode()
        elif f == 6 and not a["value"]:
            for g, w in _fields(v):
                if g == 7:
                    a["value"] = _prim(w) or ""
    return a


def _element(b):
    e = {"name": "", "attrs": [], "children": []}
    for f, v in _fields(b):
        if f == 3:
            e["name"] = v.decode()
        elif f == 4:
            e["attrs"].append(_attr(v))
        elif f == 5:
            for g, w in _fields(v):
                if g == 1:
                    e["children"].append(_element(w))
    return e


def manifest(z, path="base/manifest/AndroidManifest.xml"):
    for f, v in _fields(z.read(path)):
        if f == 1:
            return _element(v)
    raise ValueError("no root element")


def walk(e):
    yield e
    for c in e["children"]:
        yield from walk(c)


def aget(e, name, android=True):
    for a in e["attrs"]:
        if a["name"] == name and (a["ns"] == ANDROID_NS) == android:
            return a["value"]
    return None


# ---------------------------------------------------------------- ELF

def load_aligns(data):
    if data[:4] != b"\x7fELF" or data[4] != 2:
        return None
    phoff = struct.unpack_from("<Q", data, 0x20)[0]
    phentsize, phnum = struct.unpack_from("<HH", data, 0x36)
    out = []
    for k in range(phnum):
        p = phoff + k * phentsize
        if struct.unpack_from("<I", data, p)[0] == 1:  # PT_LOAD
            out.append(struct.unpack_from("<Q", data, p + 48)[0])
    return out


# ---------------------------------------------------------------- keytool

def keytool():
    jh = os.environ.get("JAVA_HOME", "")
    cands = [os.path.join(jh, "bin", "keytool.exe"), os.path.join(jh, "bin", "keytool")] if jh else []
    settings = os.path.join(os.environ.get("APPDATA", ""), "Godot")
    if os.path.isdir(settings):
        for fn in os.listdir(settings):
            if fn.startswith("editor_settings"):
                m = re.search(r'java_sdk_path = "([^"]+)"', open(os.path.join(settings, fn), encoding="utf-8").read())
                if m:
                    cands.append(os.path.join(m.group(1).replace("\\\\", "\\"), "bin", "keytool.exe"))
    cands.append("keytool")
    for c in cands:
        if c == "keytool" or os.path.exists(c):
            return c
    return "keytool"


def cert_sha256(aab):
    out = subprocess.run([keytool(), "-printcert", "-jarfile", aab], capture_output=True)
    text = out.stdout.decode("utf-8", "replace") + out.stderr.decode("utf-8", "replace")
    return re.findall(r"SHA256:\s*([0-9A-F:]{95})", text)


# ---------------------------------------------------------------- AAB

def version_code(aab):
    m = manifest(zipfile.ZipFile(aab))
    return int(aget(m, "versionCode") or 0)


def verify_aab(aab, previous=None):
    print("[aab] %s (%.1f MB)" % (aab, os.path.getsize(aab) / 1048576))
    z = zipfile.ZipFile(aab)
    check(z.testzip() is None, "zip integrity (all CRCs ok)")
    names = z.namelist()
    m = manifest(z)
    pkg = aget(m, "package", android=False)
    code = aget(m, "versionCode")
    vname = aget(m, "versionName")
    print("    package=%s versionCode=%s versionName=%s" % (pkg, code, vname))
    check(pkg == EXP["package"], "manifest package %s" % pkg)
    sdk = next((e for e in walk(m) if e["name"] == "uses-sdk"), None)
    mn, tg = (aget(sdk, "minSdkVersion"), aget(sdk, "targetSdkVersion")) if sdk else (None, None)
    check(mn == str(EXP["min_sdk"]) and tg == str(EXP["target_sdk"]), "minSdk %s / targetSdk %s" % (mn, tg))
    perms = [aget(e, "name") for e in walk(m) if e["name"] in ("uses-permission", "uses-permission-sdk-23")]
    check(sorted(perms) == sorted(EXP["allowed_permissions"]), "permissions %s" % perms)
    feats = {aget(e, "name"): aget(e, "required") for e in walk(m) if e["name"] == "uses-feature"}
    print("    uses-feature %s" % feats)
    for f in EXP["required_features_false"]:
        check(feats.get(f) == "false", "uses-feature %s required=false (Play portrait issue fix kept)" % f)
    req = [f for f, r in feats.items() if f and r != "false" and not f.startswith("android.hardware.vulkan")
           and f != "android.hardware.touchscreen"]
    gl = [aget(e, "glEsVersion") for e in walk(m) if e["name"] == "uses-feature" and aget(e, "glEsVersion")]
    print("    other required features: %s, glEsVersion %s" % (req, gl))
    app = next((e for e in walk(m) if e["name"] == "application"), None)
    check(app is not None and aget(app, "debuggable") in (None, "false"), "application not debuggable")
    acts = [e for e in walk(m) if e["name"] == "activity" and aget(e, "screenOrientation")]
    print("    activity screenOrientation %s" % [aget(a, "screenOrientation") for a in acts])
    shas = cert_sha256(aab)
    check(EXP["upload_cert_sha256"] in shas, "signed with the upload key (cert SHA-256 ...%s)" % EXP["upload_cert_sha256"][-8:])
    check(any(n.startswith("META-INF/") and n.endswith((".RSA", ".EC", ".DSA")) for n in names), "signature block present")
    abis = sorted({n.split("/")[2] for n in names if n.startswith("base/lib/")})
    check(abis == sorted(EXP["abis"]), "ABIs %s" % abis)
    for n in names:
        if n.endswith(".so"):
            al = load_aligns(z.read(n))
            ok = al is not None and al and min(al) >= EXP["max_native_page_align_required"]
            check(ok, "16 KB page alignment %s LOAD p_align=%s" % (n.split("/")[-1], sorted(set(al or []))))
    shipped = [n for n in names if n.startswith("assetPackInstallTime/assets/") or n.startswith("base/assets/")]
    pck = b"".join(z.read(n) for n in names if n.endswith(".pck") or n.endswith(".sparsepck"))
    for bad in EXP["bundle_must_not_contain"]:
        hit = [n for n in shipped if ("/assets/" + bad) in n]
        in_pck = ("res://" + bad).encode() in pck
        check(not hit and not in_pck, "does not ship %s" % bad)
    if previous:
        pc = version_code(previous)
        check(int(code or 0) > pc, "versionCode %s > previous %s (%s)" % (code, pc, os.path.basename(previous)))


def main():
    if len(sys.argv) < 2 or sys.argv[1] not in ("preflight", "aab"):
        print(__doc__)
        sys.exit(2)
    if sys.argv[1] == "preflight":
        preflight()
    else:
        args = sys.argv[2:]
        prev = None
        if "--previous" in args:
            k = args.index("--previous")
            prev = args[k + 1]
            del args[k:k + 2]
        verify_aab(args[0], prev)
    print("FAILURES: %d" % len(failures))
    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
