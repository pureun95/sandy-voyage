"""Phase 6 STEP 1: redrawn candidates for C-grade expansion puzzles (art_audit.py grades), drawn in
code with the make_pop_v2 toolkit. Same 5 palette keys as the stage's current puzzle, so the
stage's verified layout is tried first (verify), and a layout search runs only if it fails.

    python art_src/pop/make_phase6_candidates.py draw [--only=beijing_01,...] [--sheet=PATH]
    python art_src/pop/make_phase6_candidates.py assets           # 64/128 PNG under assets/expansion (new names)
    (godot --headless --path . --import)
    python art_src/pop/make_phase6_candidates.py verify [--only=...] [--runs=24]
    python art_src/pop/make_phase6_candidates.py variants         # adds verified ones as puzzle_variants
                                                                  # of data/expansion/stages.json (debug content)

Never overwrites: sources go to art_src/pop/sources/expansion_p6/, assets are named
<stage>_p6_64/128.png, the stage's current puzzle stays its default ("landscape"). A candidate is
played in a debug build with --expansion --puzzle-art=p6 (or the settings puzzle switch).
"""
import json
import math
import os
import re
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import puzzle_art_pipeline as P  # noqa: E402
from make_pop_v2 import C, bez, frond  # noqa: E402

SRC = os.path.join("art_src", "pop", "sources", "expansion_p6")
OLD_SRC = os.path.join("art_src", "pop", "sources", "expansion")
ASSETS = os.path.join("assets", "expansion", "puzzles")
STAGING = os.path.join("tests", "art_staging", "phase6")
OUT = os.path.join("review", "phase6", "art", "candidates")
VID = "p6"
D = {}


def stage(sid):
    def deco(fn):
        D[sid] = fn
        return fn
    return deco


def load_json(p):
    with open(p, encoding="utf-8") as f:
        return json.load(f)


def old(sid):
    return load_json(os.path.join(OLD_SRC, sid + ".json"))


# ---------------------------------------------------------------- Beijing 1: Great Wall
@stage("beijing_01")
def great_wall():
    pal = old("beijing_01")["palette"]
    c = C(pal, "sky")
    c.poly([(0, 34), (9, 21), (17, 28), (27, 15), (38, 29), (48, 17), (58, 25), (64, 21), (64, 44), (0, 44)], "far")
    c.fn(lambda x, y: y >= 37 + 5 * math.sin(x / 64 * math.pi * 1.4 + 0.6), "hill")
    path = bez((-6, 62), (10, 36), (28, 44), 24)[:-1] + bez((28, 44), (44, 52), (70, 30), 24)
    c.line([(x, y + 4) for x, y in path], 4, "dark")         # shadow under the wall
    c.line(path, 7, "wall")
    for i in range(2, len(path) - 2, 5):                      # merlons on the upper edge
        x, y = path[i]
        c.rect(x - 1.6, y - 6.2, x + 1.6, y - 2.5, "wall")
    # big watchtower on the wall
    c.rect(32, 28, 48, 48, "wall")
    for x in (31, 37.5, 44):
        c.rect(x, 23, x + 5, 29, "wall")
    c.rrect(37, 36, 43, 48, 3, "dark")
    c.rect(34, 31, 37, 34, "dark")
    c.rect(43, 31, 46, 34, "dark")
    # small tower at the left
    c.rect(6, 42, 18, 56, "wall")
    for x in (5, 10, 15):
        c.rect(x, 38, x + 4, 43, "wall")
    c.rect(10, 46, 14, 52, "dark")
    return c, pal, "만리장성", "산 능선을 따라 굽이치는 성벽(그림자 띠 + 여장), 큰 망루와 작은 망루, 겹친 먼 산"


# ---------------------------------------------------------------- Ha Long Bay 2: limestone karsts
@stage("ha_long_bay_02")
def karsts():
    pal = old("ha_long_bay_02")["palette"]
    c = C(pal, "sky")
    c.disc(30, 15, 8, "sun")
    c.rect(0, 40, 64, 64, "sea")
    c.ell(22, 41, 40, 4, "green")                                 # far shore forest

    def karst(cx, base, w, h, lean, cap, col="rock"):
        top = base - h
        c.poly([(cx - w * 0.5, base), (cx - w * 0.62 + lean * 0.3, base - h * 0.45), (cx - w * 0.5 + lean, top + 4),
                (cx + w * 0.5 + lean, top + 4), (cx + w * 0.55 + lean * 0.3, base - h * 0.5), (cx + w * 0.45, base)], col)
        c.ell(cx + lean, top + 4, w * 0.5, 4.5, col)
        c.ell(cx + lean, top + 3, w * 0.55 + 1, cap, "green")      # forest cap
        c.poly([(cx + lean - w * 0.5, top + 4), (cx - w * 0.62 + lean * 0.3, base - h * 0.45),
                (cx - w * 0.5 + lean * 0.5 + 3, base - h * 0.45), (cx + lean - w * 0.2, top + 6)], "green")  # moss down the side

    karst(9, 46, 14, 28, -2, 5)
    karst(52, 47, 22, 40, 3, 6)
    karst(30, 47, 11, 20, 1, 4.5)
    c.ell(12, 60, 16, 5.5, "green")                               # front islet
    for x0, x1, y in ((44, 60, 50), (4, 16, 50), (26, 34, 50)):  # reflections
        c.rect(x0, y, x1, y + 3, "rock")
    return c, pal, "석회암 섬", "녹색 숲을 인 둥근 석회암 탑 섬 3개(앞이 가장 큼), 노을 해, 수면 반영과 앞쪽 섬"


# ---------------------------------------------------------------- Paris 2: croissant
@stage("paris_02")
def croissant():
    pal = old("paris_02")["palette"]
    c = C(pal, "bg")
    c.rect(0, 48, 64, 64, "table")
    c.ell(32, 49, 31, 10, "plate")
    # lobes along a crescent, middle lobe biggest
    lobes = [(8, 41, 6.5, 6.5), (17, 34, 9, 10.5), (32, 29, 12.5, 14), (47, 34, 9, 10.5), (56, 41, 6.5, 6.5)]
    for x, y, rx, ry in lobes:
        c.ell(x, y, rx, ry, "dough")
    for (x0, y0), (x1, y1) in (((23, 22), (20, 46)), ((41, 22), (44, 46)), ((11, 34), (12, 47)), ((53, 34), (52, 47))):
        c.line([(x0, y0), (x1, y1)], 2.6, "crust")          # folds between the lobes
    c.ell(4, 45, 3.4, 3, "crust")                          # tips
    c.ell(60, 45, 3.4, 3, "crust")
    c.ell(29, 21, 4.5, 2.4, "plate")                         # glaze highlight (plate white)
    c.disc(8, 10, 5, "plate")                              # steam / sugar sparkles as round dots
    c.disc(56, 12, 4, "plate")
    return c, pal, "크루아상", "다섯 결의 초승달 크루아상(가운데가 가장 큼, 결 사이 갈색 주름), 흰 접시, 파란 테이블"


# ---------------------------------------------------------------- Chichen Itza 1: El Castillo
@stage("chichen_itza_01")
def el_castillo():
    pal = old("chichen_itza_01")["palette"]
    c = C(pal, "sky")
    c.fn(lambda x, y: y >= 40 + 3 * math.sin(x / 9.0), "jungle")
    for x, y, r in ((4, 38, 10), (60, 38, 10), (14, 46, 8), (50, 46, 8)):
        c.disc(x, y, r, "jungle")
    for i in range(6):                                     # six sloped terraces
        hw = 30 - 4 * i
        yb = 58 - 6 * i
        yt = yb - 6
        c.poly([(32 - hw, yb), (32 + hw, yb), (32 + hw - 2, yt), (32 - hw + 2, yt)], "stone")
        c.poly([(32 + hw * 0.42, yb), (32 + hw, yb), (32 + hw - 2, yt), (32 + hw * 0.42, yt)], "shade")  # shaded side
        c.rect(32 - hw + 1, yb - 2, 32 + hw * 0.42, yb, "shade")                                       # step edge
    c.poly([(27.5, 58), (36.5, 58), (35, 22), (29, 22)], "temple")   # central stair
    c.rect(24, 11, 40, 22, "temple")                       # top temple
    c.rect(23, 9, 41, 12, "shade")
    c.rect(29.5, 15, 34.5, 22, "stone")                    # doorway
    c.rect(0, 58, 64, 64, "jungle")
    return c, pal, "마야 피라미드", "경사진 6단 피라미드(오른쪽 그늘 면), 가운데 진한 계단, 꼭대기 신전과 문, 밀림"


# ---------------------------------------------------------------- Rio 1: Christ the Redeemer
@stage("rio_de_janeiro_01")
def christ():
    pal = old("rio_de_janeiro_01")["palette"]
    c = C(pal, "sky")
    c.disc(32, 20, 13, "sun")                               # sunset sun behind the statue
    c.ell(8, 46, 14, 10, "hill")
    c.poly([(-2, 64), (-2, 50), (14, 44), (24, 41), (40, 41), (46, 46), (50, 54), (50, 64)], "hill")  # Corcovado
    c.ell(58, 46, 8, 14, "hill")                            # Sugarloaf
    c.rect(0, 56, 64, 64, "sea")
    c.poly([(-2, 64), (-2, 56), (20, 56), (30, 64)], "hill")
    # statue: robe widening down, sleeves thicker at the shoulders, head
    c.poly([(28.5, 17), (35.5, 17), (38, 41), (26, 41)], "statue")
    c.poly([(6, 17.5), (58, 17.5), (58, 21.5), (37, 24.5), (27, 24.5), (6, 21.5)], "statue")
    c.disc(32, 12, 3.6, "statue")
    c.rect(26, 39, 38, 42, "statue")                        # pedestal
    return c, pal, "예수상", "노을 해를 등진 그리스도상(아래로 넓어지는 옷, 소매가 굵은 팔), 코르코바도와 빵산, 바다"


# ---------------------------------------------------------------- Sydney 3: kangaroo
@stage("sydney_03")
def kangaroo():
    pal = old("sydney_03")["palette"]
    c = C(pal, "sky")
    c.disc(16, 17, 11, "sun")
    c.ell(44, 46, 32, 14, "rock")                           # Uluru
    c.rect(0, 48, 64, 64, "ground")
    # kangaroo facing left: tail, big hind leg + foot, upright body, head, ears, small arms
    c.line(bez((44, 55), (52, 54), (60, 47), 12), 4.2, "roo")
    c.ell(37, 45, 9, 8, "roo")                              # thigh
    c.poly([(22, 53), (38, 53), (38, 56.5), (22, 56.5)], "roo")  # long foot
    c.poly([(30, 46), (40, 46), (37, 30), (31, 24), (26, 28), (27, 38)], "roo")  # body
    c.ell(27, 21, 6, 4.6, "roo")                            # head
    c.poly([(21, 20), (16, 23), (22, 25)], "roo")           # snout
    c.poly([(27, 18), (29, 8), (32, 18)], "roo")            # ears
    c.poly([(30, 18), (34, 9), (35, 19)], "roo")
    c.line([(28, 31), (23, 35)], 2.8, "roo")                # arm
    c.disc(25.5, 20, 1.1, "ground")                         # eye
    return c, pal, "캥거루", "옆모습 캥거루(긴 꼬리·큰 뒷다리·긴 발·세운 귀), 흰 해와 울루루, 붉은 땅"


# ======================================================================= tooling

def render(sid):
    c, pal, subj_ko, note = D[sid]()
    keys = list(pal)
    g = P.cleanup(c.grid(), 6, [])
    pal_rgb = [P.hexc(pal[k]) for k in keys]
    return g, keys, pal, pal_rgb, subj_ko, note


def cmd_draw(only, sheet):
    os.makedirs(SRC, exist_ok=True)
    tiles = []
    for sid in D:
        if only and sid not in only:
            continue
        g, keys, pal, pal_rgb, subj_ko, note = render(sid)
        m = P.art_metrics(g, keys, pal_rgb)
        img = P.grid_image(g, pal_rgb)
        img.save(os.path.join(SRC, sid + ".png"))
        o = old(sid)
        with open(os.path.join(SRC, sid + ".json"), "w", encoding="utf-8") as f:
            json.dump({"stage": sid, "destination": o["destination"], "subject": o["subject"], "subject_ko": subj_ko,
                       "subject_en": o["subject_en"], "palette": pal, "names_ko": o["names_ko"], "note": note,
                       "metrics": m, "replaces_art_of": "art_src/pop/sources/expansion/%s.png (kept)" % sid}, f,
                      ensure_ascii=False, indent=1)
        old_m = o["metrics"]["per_color"]
        shares = " ".join(f"{k} {old_m[k]['share']:.0%}->{m['per_color'][k]['share']:.0%}" for k in keys)
        print(f"{sid:18s} thin {m['thin_share']:.1%} minDE {m['min_delta_e']} | {shares}")
        for w_ in m["warnings"]:
            print("    WARN", w_)
        before = Image.open(os.path.join(OLD_SRC, sid + ".png")).convert("RGB").resize((256, 256), Image.NEAREST)
        tiles.append((before, img.resize((256, 256), Image.NEAREST)))
    if sheet and tiles:
        sh = Image.new("RGB", (2 * 256 + 3 * 12, len(tiles) * 268 + 12), (236, 230, 222))
        for i, (a, b) in enumerate(tiles):
            sh.paste(a, (12, 12 + i * 268))
            sh.paste(b, (24 + 256, 12 + i * 268))
        sh.save(sheet)


def asset_paths(sid):
    dest = sid.rsplit("_", 1)[0]
    d = os.path.join(ASSETS, dest)
    return {"64": os.path.join(d, f"{sid}_{VID}_64.png"), "128": os.path.join(d, f"{sid}_{VID}_128.png")}


def cmd_assets(only):
    for sid in D:
        if only and sid not in only:
            continue
        im = Image.open(os.path.join(SRC, sid + ".png")).convert("RGB")
        pp = asset_paths(sid)
        for k, p in pp.items():
            if os.path.exists(p):
                print("exists (kept):", p)
                continue
            (im if k == "64" else im.resize((128, 128), Image.NEAREST)).save(p)
            print("wrote", p)


def res(p):
    return "res://" + p.replace(os.sep, "/")


def expansion_stage(sid):
    for s in load_json(os.path.join("data", "expansion", "stages.json"))["stages"]:
        if s["id"] == sid:
            return s
    raise SystemExit("no expansion stage " + sid)


def variant_entry(sid):
    s = load_json(os.path.join(SRC, sid + ".json"))
    pp = asset_paths(sid)
    return {"subject_ko": s["subject_ko"], "puzzle": {"64": res(pp["64"]), "128": res(pp["128"])},
            "palette": [{"key": k, "name_ko": s["names_ko"][k], "color": c} for k, c in s["palette"].items()]}


def fixture_stage(sid, tag):
    st = json.loads(json.dumps(expansion_stage(sid)))
    v = variant_entry(sid)
    st["id"] = tag
    st["landscape"] = {"puzzle": v["puzzle"], "palette": v["palette"], "album": st["landscape"]["album"]}
    st["puzzle_subject_ko"] = v["subject_ko"]
    st.pop("puzzle_variants", None)
    return st


def cmd_verify(only, runs):
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import expansion_build as EB
    os.makedirs(STAGING, exist_ok=True)
    os.makedirs(OUT, exist_ok=True)
    results = {}
    rp = os.path.join(OUT, "verify.json")
    if os.path.exists(rp):
        results = load_json(rp)
    for sid in D:
        if only and sid not in only:
            continue
        dest = sid.rsplit("_", 1)[0]
        tag = f"{sid}_{VID}"
        fx = os.path.join(STAGING, f"{tag}.json")
        d = EB.dest_entry(dest)
        d["album"] = d["placeholder_album"]
        with open(fx, "w", encoding="utf-8") as f:
            json.dump({"_comment": "test-only (make_phase6_candidates.py)", "destinations": [d],
                       "stages": [fixture_stage(sid, tag)]}, f, ensure_ascii=False, indent=1)
        rfx = res(fx)
        logs = os.path.join(OUT, "logs")
        os.makedirs(logs, exist_ok=True)
        out = {"layout": expansion_stage(sid).get("_layout", "")}
        _, o = P.godot(["-s", "res://tests/check_layout_static.gd", "--", f"--extra={rfx}"], os.path.join(logs, f"{tag}_static.log"))
        m = re.search(rf"STATIC {tag} (\S+)", o)
        out["static_rule"] = m.group(1) if m else "not run"
        code, o = P.godot(["-s", "res://tests/validate_levels.gd", "--", f"--extra={rfx}", f"--stage={tag}"], os.path.join(logs, f"{tag}_validate.log"))
        out["validator_ok"] = code == 0 and f"[{tag} @128] OK" in o and f"[{tag} @64] OK" in o and "STAGES FAILED: 0" in o
        _, o = P.godot(["-s", "res://tests/compare_layouts.gd", "--", f"--extra={rfx}", f"--stages={tag},{sid}", f"--runs={runs}", "--cap=400", "--expansion"],
                       os.path.join(logs, f"{tag}_layouts.log"))
        L = P.tagged(o, "LAYOUT")
        new, cur = L.get(tag, {}), L.get(sid, {})
        for name, X in (("new", new), ("current", cur)):
            out[name] = {"random": f"{X.get('random_cleared', 0)}/{X.get('random_runs', runs)}", "not_cleared": X.get("not_cleared"),
                         "policy": (X.get("policy") or {}).get("status"), "drags_min_med_max": X.get("random_drags_min_med_max"),
                         "seconds_med": X.get("random_seconds_med"), "blocked_ratio": X.get("blocked_decision_ratio")}
        _, o = P.godot(["-s", "res://tests/pop_puzzle_metrics.gd", "--", f"--extra={rfx}", f"--stages={tag},{sid}", "--runs=3", "--expansion"],
                       os.path.join(logs, f"{tag}_metrics.log"))
        M = P.tagged(o, "METRICS")
        for name, key in (("new", tag), ("current", sid)):
            at = M.get(key, {}).get("summary", {}).get("at", {})
            out[name]["speckle_30_50_80"] = [at.get(k, {}).get("speckle") for k in ("30", "50", "80")]
            out[name]["capacity_equals_sand"] = M.get(key, {}).get("static", {}).get("capacity_equals_sand")
            out[name]["min_delta_e"] = M.get(key, {}).get("static", {}).get("min_delta_e")
        _, o = P.godot(["-s", "res://tests/probe_dead_end.gd", "--", f"--extra={rfx}", f"--stages={tag}", "--runs=8"],
                       os.path.join(logs, f"{tag}_deadend.log"))
        de_ = P.tagged(o, "DEADEND").get(tag, {})
        out["dead_end"] = {"plays": de_.get("plays"), "real_dead_ends": de_.get("full_none"), "ends": de_.get("ends")}
        out["dead_end_runs"] = int(de_.get("full_none", 0) or 0) if de_ else -1
        n = out["new"]
        out["ok"] = (out["static_rule"] == "ok" and out["validator_ok"] and not n["not_cleared"] and n["random"] == f"{runs}/{runs}"
                     and n["policy"] == "cleared" and bool(n["capacity_equals_sand"]) and out["dead_end_runs"] == 0)
        results[sid] = out
        print(sid, "OK" if out["ok"] else "FAIL", n["random"], n["drags_min_med_max"], "current", out["current"]["drags_min_med_max"], flush=True)
        with open(rp, "w", encoding="utf-8") as f:
            json.dump(results, f, ensure_ascii=False, indent=1)


def cmd_variants():
    """Adds every verified candidate as puzzle_variants.p6 of its expansion stage (default unchanged)."""
    rp = os.path.join(OUT, "verify.json")
    results = load_json(rp)
    p = os.path.join("data", "expansion", "stages.json")
    data = load_json(p)
    added = []
    for s in data["stages"]:
        r = results.get(s["id"])
        if not r or not r.get("ok"):
            continue
        vs = s.setdefault("puzzle_variants", {"_comment": "Phase 6 redrawn candidates (debug content). The default puzzle stays "
                                                       "landscape; play a candidate with --puzzle-art=p6."})
        if VID in vs:
            continue
        vs[VID] = variant_entry(s["id"])
        added.append(s["id"])
    with open(p, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent="\t")
    print("added", added)


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "draw"
    only, sheet, runs = None, None, 24
    for a in sys.argv[2:]:
        if a.startswith("--only="):
            only = set(a[7:].split(","))
        elif a.startswith("--sheet="):
            sheet = a[8:]
        elif a.startswith("--runs="):
            runs = int(a[7:])
    {"draw": lambda: cmd_draw(only, sheet), "assets": lambda: cmd_assets(only),
     "verify": lambda: cmd_verify(only, runs), "variants": cmd_variants}[cmd]()
