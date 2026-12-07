"""Phase 5: builds the 16 expansion destinations (48 stages) one destination at a time.

    python art_src/pop/expansion_build.py assets                 # puzzle PNGs + placeholder postcards
    (godot --headless --path . --import)
    python art_src/pop/expansion_build.py build --dest=paris      # search + verify the 3 stages
    python art_src/pop/expansion_build.py assemble                # data/expansion/*.json from verified stages

Sources: art_src/pop/sources/expansion/<stage>.png/.json (make_expansion.py).
Assets (excluded from release export): assets/expansion/puzzles/<dest>/<stage>_64/128.png and
assets/expansion/placeholder/<stage>_postcard.png, <dest>_cover.png (development placeholders,
never the release postcard: data points reward.album at the final file, which wins once it exists).
Per stage: layout search toward a target difficulty that rises within the destination, then full
verification (static rule, validator 128/64, 24 random plays, sand mixing). Results:
review/phase5/build/<dest>.json; only verified stages go into data/expansion/stages.json.
"""
import argparse
import json
import os
import random
import re
import sys

from PIL import Image, ImageDraw, ImageFont, ImageFilter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import puzzle_art_pipeline as P  # noqa: E402

SRC = os.path.join("art_src", "pop", "sources", "expansion")
ASSETS = os.path.join("assets", "expansion")
STAGING = os.path.join("tests", "art_staging", "expansion")
BUILD = os.path.join("review", "phase5", "build")
FINAL_DIR = "Sandy_Voyage_Assets_v2"   # data/destinations.json asset_dir: final postcards go here
ORDER = ["beijing", "bangkok", "agra", "ha_long_bay", "paris", "rome", "santorini", "amsterdam", "zermatt",
         "new_york", "chichen_itza", "rio_de_janeiro", "machu_picchu", "giza", "maasai_mara", "sydney"]
# Difficulty rises inside a destination: board rows, extra (split) blocks, walls, target median drags.
PLAN = {1: (4, 1, 0, 30), 2: (5, 2, 1, 45), 3: (5, 3, 2, 60)}
THEMES = {
    "beijing": (["#F6E3DA", "#F2D9DE", "#E9E1F5", "#FAF4EE"], "#E0786A"),
    "bangkok": (["#FFF0D6", "#F9E1D2", "#EAE6F6", "#FBF6EC"], "#F2A33C"),
    "agra": (["#FCE3DA", "#F3E2F2", "#E6EAF8", "#FBF5F2"], "#C989D8"),
    "ha_long_bay": (["#D9EEF0", "#DDEFE6", "#F1EBDC", "#F8F6EE"], "#4FB3A8"),
    "paris": (["#E3ECF9", "#F2E2EC", "#F7E9DE", "#FAF5F2"], "#E98CA6"),
    "rome": (["#FBEBD6", "#F5DFD2", "#E9E3F2", "#FBF6EE"], "#E59A5A"),
    "santorini": (["#DCEBFA", "#E6EEFA", "#F7E2EA", "#FAF8F6"], "#5A86E0"),
    "amsterdam": (["#E1EEF8", "#F5E0DC", "#F6EDD8", "#FAF6F0"], "#E2725E"),
    "zermatt": (["#DDEBF7", "#E6F1EE", "#EEF3E2", "#FAF8F2"], "#6F9FD8"),
    "new_york": (["#E4E3F7", "#F4E2E0", "#F7EED8", "#F8F6F4"], "#F0B83C"),
    "chichen_itza": (["#FBEAD3", "#E5F1DF", "#F4E6D2", "#FBF6EC"], "#5FB38A"),
    "rio_de_janeiro": (["#DDF0EA", "#F7E3E6", "#FFF0D8", "#F9F7F0"], "#3FAF7A"),
    "machu_picchu": (["#E2EFE3", "#EDEAF4", "#F4EAD9", "#F9F7F1"], "#7FAF5A"),
    "giza": (["#FCEBD0", "#F7E2CF", "#F0E4DA", "#FBF6EC"], "#E0A04A"),
    "maasai_mara": (["#FDE6CF", "#F6E3C8", "#ECE2F0", "#FBF5EA"], "#D98A3C"),
    "sydney": (["#DCEDF8", "#E1F1EE", "#FAE9DC", "#FAF7F2"], "#4FA3D8"),
}
FONT = "C:/Windows/Fonts/malgunbd.ttf"


def load_json(p):
    with open(p, encoding="utf-8") as f:
        return json.load(f)


def src(sid):
    return load_json(os.path.join(SRC, sid + ".json"))


def catalog():
    c = load_json(os.path.join("data", "travel_catalog.json"))
    return {d["id"]: d for d in c["destinations"]}


def content_en():
    return load_json(os.path.join("data", "i18n", "content.en.json"))


def res(path):
    return "res://" + path.replace(os.sep, "/")


def puzzle_paths(dest, sid):
    d = os.path.join(ASSETS, "puzzles", dest)
    return {"64": os.path.join(d, f"{sid}_64.png"), "128": os.path.join(d, f"{sid}_128.png")}


def placeholder_paths(dest, sid=None):
    d = os.path.join(ASSETS, "placeholder")
    return os.path.join(d, f"{sid}_postcard.png") if sid else os.path.join(d, f"{dest}_cover.png")


# ------------------------------------------------------------------ assets + placeholders

def _font(size):
    try:
        return ImageFont.truetype(FONT, size)
    except OSError:
        return ImageFont.load_default()


def _placeholder(path, dest, lines, art):
    """Development placeholder: pastel theme gradient, the puzzle object faded in, names, a clear
    "개발용 임시 엽서 / DEV PLACEHOLDER" band. Deliberately looks unfinished."""
    W = 512
    bg, accent = THEMES[dest]
    top, bot = P.hexc(bg[0]), P.hexc(bg[2])
    img = Image.new("RGB", (W, W))
    px = img.load()
    for y in range(W):
        t = y / (W - 1)
        col = tuple(int(top[i] * (1 - t) + bot[i] * t) for i in range(3))
        for x in range(W):
            px[x, y] = col
    if art is not None:
        a = art.resize((288, 288), Image.NEAREST).convert("RGB")
        a = Image.blend(a, Image.new("RGB", a.size, (255, 255, 255)), 0.45)
        img.paste(a, ((W - 288) // 2, 96))
    d = ImageDraw.Draw(img)
    d.rectangle([10, 10, W - 11, W - 11], outline=P.hexc(accent), width=6)
    d.rectangle([0, 20, W, 64], fill=P.hexc(accent))
    d.text((W // 2, 42), "개발용 임시 엽서 · DEV PLACEHOLDER", font=_font(22), fill=(255, 255, 255), anchor="mm")
    y = 404
    for i, ln in enumerate(lines):
        d.text((W // 2, y), ln, font=_font(34 if i == 0 else 22), fill=(70, 63, 99), anchor="mm")
        y += 44 if i == 0 else 30
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)


def cmd_assets(a):
    cat = catalog()
    en = content_en()
    for dest in ORDER:
        for n in (1, 2, 3):
            sid = f"{dest}_0{n}"
            im = Image.open(os.path.join(SRC, sid + ".png")).convert("RGB")
            pp = puzzle_paths(dest, sid)
            os.makedirs(os.path.dirname(pp["64"]), exist_ok=True)
            im.save(pp["64"])
            im.resize((128, 128), Image.NEAREST).save(pp["128"])
            s = src(sid)
            _placeholder(placeholder_paths(dest, sid), dest,
                         [f"{cat[dest]['name_ko']} {n} · {s['subject_ko']}", f"{en['destinations'][dest][0]} {n} · {s['subject_en']}",
                          f"reward: {sid}_album_1024.png"], im)
        first = Image.open(os.path.join(SRC, f"{dest}_01.png")).convert("RGB")
        _placeholder(placeholder_paths(dest), dest, [cat[dest]["name_ko"], en["destinations"][dest][0], f"cover: {dest}_album_1024.png"], first)
        print("assets", dest)


# ------------------------------------------------------------------ data entries

def dest_entry(dest):
    cat = catalog()
    en = content_en()
    s1 = src(f"{dest}_01")
    pp = puzzle_paths(dest, f"{dest}_01")
    return {"id": dest, "name_ko": cat[dest]["name_ko"], "name_en": en["destinations"][dest][0],
            # Cover = stage 1's postcard (as Hawaii: one file serves both); a separate cover can replace it later.
            "album": f"{dest}_01_album_1024.png", "placeholder_album": res(placeholder_paths(dest)),
            "puzzle": {"64": res(pp["64"]), "128": res(pp["128"])}, "expected_colors": 5,
            "palette": [{"key": k, "name_ko": s1["names_ko"][k], "color": c} for k, c in s1["palette"].items()]}


def stage_entry(sid, layout, cid, status):
    dest, n = sid.rsplit("_", 1)
    s = src(sid)
    pp = puzzle_paths(dest, sid)
    cat = catalog()
    return {"id": sid, "destination": dest, "name_ko": f"{cat[dest]['name_ko']} {int(n)} · {s['subject_ko']}",
            "puzzle_subject_ko": s["subject_ko"],
            "physics": "gravity", "collect": "suction", "diagonal_needs_side_gap": False, "column_wake": True,
            "landscape": {"puzzle": {"64": res(pp["64"]), "128": res(pp["128"])},
                          "palette": [{"key": k, "name_ko": s["names_ko"][k], "color": c} for k, c in s["palette"].items()],
                          "album": res(placeholder_paths(dest, sid))},
            "reward": {"postcard": sid, "album": f"{sid}_album_1024.png"},
            "board": layout["board"], "walls": layout["walls"], "blocks": layout["blocks"],
            "_layout": cid, "_status": status}


# ------------------------------------------------------------------ search + verify

def candidates(sid, rows, extra, walls, n_cand, seed):
    s = src(sid)
    keys = list(s["palette"])
    counts = {k: s["metrics"]["per_color"][k]["grains128"] for k in keys}
    big = sorted(keys, key=lambda k: -counts[k])
    rng = random.Random(seed)

    def static_ok(cells, start, wl):
        def fits(x, y):
            return all(0 <= x + dx < 8 and 0 <= y + dy < rows and (x + dx, y + dy) not in wl for dx, dy in cells)
        seen, todo = {start}, [start]
        while todo:
            x, y = todo.pop()
            for p in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if p not in seen and fits(*p):
                    seen.add(p)
                    todo.append(p)
        return {x + dx for x, y in seen for dx, dy in cells if y + dy == 0} == set(range(8))

    out, tries = [], 0
    while len(out) < n_cand and tries < 20000:
        tries += 1
        wl = set()
        while len(wl) < walls:
            wl.add((rng.randrange(8), rng.randrange(2, rows)))
        occ = set(wl)
        blocks = []
        for i, c in enumerate(keys + big[:extra]):
            shape = rng.choice(list(P.SHAPES) if i >= 2 else ["O", "I3h", "T", "Lr", "Jr", "L", "J", "I3v", "I2h", "I2v"])
            spots = [(x, y) for x in range(8) for y in range(rows)
                     if all(0 <= x + dx < 8 and 0 <= y + dy < rows and (x + dx, y + dy) not in occ for dx, dy in P.SHAPES[shape])]
            if not spots:
                break
            x, y = rng.choice(spots)
            occ |= {(x + dx, y + dy) for dx, dy in P.SHAPES[shape]}
            blocks.append({"id": f"{c[:2]}{i}", "color": c, "shape": shape, "pos": [x, y], "capacity": "auto"})
        if len(blocks) < len(keys) + extra:
            continue
        if not all(static_ok(P.SHAPES[b["shape"]], tuple(b["pos"]), wl) for b in blocks):
            continue
        if sum(1 for x in range(8) if (x, 0) not in occ) < 3:
            continue
        out.append({"board": {"cols": 8, "rows": rows}, "walls": [list(w) for w in sorted(wl)], "blocks": blocks})
    return out


def write_fixture(path, dest, stages):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    d = dest_entry(dest)
    d["album"] = d["placeholder_album"]  # fixture loader takes the album path as is
    with open(path, "w", encoding="utf-8") as f:
        json.dump({"_comment": "test-only (expansion_build.py)", "destinations": [d], "stages": stages}, f, ensure_ascii=False, indent=1)


def verify_stage(dest, sid, layout, cid, runs, log_dir):
    fx = os.path.join(STAGING, f"{sid}_verify.json")
    write_fixture(fx, dest, [stage_entry(sid, layout, cid, "verifying")])
    rfx = res(fx)
    out = {"candidate": cid}
    _, o = P.godot(["-s", "res://tests/check_layout_static.gd", "--", f"--extra={rfx}"], os.path.join(log_dir, f"{sid}_static.log"))
    m = re.search(rf"STATIC {sid} (\S+)", o)
    out["static_rule"] = m.group(1) if m else "not run"
    code, o = P.godot(["-s", "res://tests/validate_levels.gd", "--", f"--extra={rfx}", f"--stage={sid}"], os.path.join(log_dir, f"{sid}_validate.log"))
    out["validator_ok"] = (code == 0 and f"[{sid} @128] OK" in o and f"[{sid} @64] OK" in o
                           and "STAGES FAILED: 0" in o)
    _, o = P.godot(["-s", "res://tests/compare_layouts.gd", "--", f"--extra={rfx}", f"--stages={sid}", f"--runs={runs}", "--cap=400"],
                   os.path.join(log_dir, f"{sid}_layouts.log"))
    L = P.tagged(o, "LAYOUT").get(sid, {})
    out.update({"random": f"{L.get('random_cleared', 0)}/{L.get('random_runs', runs)}", "not_cleared": L.get("not_cleared"),
                "policy": (L.get("policy") or {}).get("status"), "drags_min_med_max": L.get("random_drags_min_med_max"),
                "seconds_med": L.get("random_seconds_med"), "blocked_ratio": L.get("blocked_decision_ratio")})
    _, o = P.godot(["-s", "res://tests/pop_puzzle_metrics.gd", "--", f"--extra={rfx}", f"--stages={sid}", "--runs=3"],
                   os.path.join(log_dir, f"{sid}_metrics.log"))
    M = P.tagged(o, "METRICS").get(sid, {})
    at = M.get("summary", {}).get("at", {})
    out["speckle_30_50_80"] = [at.get(k, {}).get("speckle") for k in ("30", "50", "80")]
    out["components_start"] = at.get("0", {}).get("components")
    out["capacity_equals_sand"] = M.get("static", {}).get("capacity_equals_sand")
    out["min_delta_e"] = M.get("static", {}).get("min_delta_e")
    out["ok"] = (out["static_rule"] == "ok" and out["validator_ok"] and not out["not_cleared"]
                 and out["random"] == f"{runs}/{runs}" and out["policy"] == "cleared" and bool(out["capacity_equals_sand"]))
    return out


def cmd_build(a):
    dest = a.dest
    log_dir = os.path.join(BUILD, dest)
    os.makedirs(log_dir, exist_ok=True)
    result = {"destination": dest, "stages": {}}
    for n in (1, 2, 3):
        sid = f"{dest}_0{n}"
        rows, extra, walls, target = PLAN[n]
        seed = (ORDER.index(dest) + 1) * 100 + n
        cands = candidates(sid, rows, extra, walls, a.n, seed)
        stages = []
        for i, lay in enumerate(cands):
            st = stage_entry(sid, lay, f"{sid}_c{i:02d}", "search")
            st["id"] = f"{sid}_c{i:02d}"
            stages.append(st)
        fx = os.path.join(STAGING, f"{sid}_search.json")
        write_fixture(fx, dest, stages)
        _, o = P.godot(["-s", "res://tests/compare_layouts.gd", "--", f"--extra={res(fx)}", f"--stages={','.join(s['id'] for s in stages)}",
                        f"--runs={a.search_runs}", "--cap=400"], os.path.join(log_dir, f"{sid}_search.log"))
        lay = P.tagged(o, "LAYOUT")
        rank = []
        for i, st in enumerate(stages):
            L = lay.get(st["id"], {})
            d = L.get("random_drags_min_med_max") or [0, 999, 0]
            clean = not L.get("not_cleared") and L.get("random_cleared") == L.get("random_runs") and (L.get("policy") or {}).get("status") == "cleared"
            rank.append((not clean, abs(d[1] - target), i, d, L.get("not_cleared")))
        rank.sort()
        entry = {"plan": {"rows": rows, "extra_blocks": extra, "walls": walls, "target_median_drags": target},
                 "search": [{"id": stages[r[2]]["id"], "clean": not r[0], "drags": r[3], "not_cleared": r[4]} for r in rank[:6]],
                 "tries": []}
        for r in rank[:a.tries]:
            if r[0]:
                break
            v = verify_stage(dest, sid, cands[r[2]], stages[r[2]]["id"], a.runs, log_dir)
            entry["tries"].append(v)
            print(sid, stages[r[2]]["id"], "ok" if v["ok"] else "FAIL", v["random"], v["not_cleared"], v["drags_min_med_max"], flush=True)
            if v["ok"]:
                entry["status"] = "verified"
                entry["layout"] = cands[r[2]]
                entry["layout_id"] = stages[r[2]]["id"]
                entry["verify"] = v
                break
        entry.setdefault("status", "failed")
        result["stages"][sid] = entry
        with open(os.path.join(BUILD, f"{dest}.json"), "w", encoding="utf-8") as f:
            json.dump(result, f, ensure_ascii=False, indent=1)
    print("DONE", dest, {k: v["status"] for k, v in result["stages"].items()}, flush=True)


def cmd_assemble(a):
    dests, stages, status = [], [], {}
    for dest in ORDER:
        p = os.path.join(BUILD, f"{dest}.json")
        if not os.path.exists(p):
            status[dest] = "not built"
            continue
        r = load_json(p)
        ok_any = False
        for n in (1, 2, 3):
            sid = f"{dest}_0{n}"
            e = r["stages"].get(sid)
            if e and e.get("status") == "verified":
                stages.append(stage_entry(sid, e["layout"], e["layout_id"], "verified (dev candidate, not released)"))
                ok_any = True
            status[sid] = e.get("status") if e else "not built"
        if ok_any:
            dests.append(dest_entry(dest))
    os.makedirs(os.path.join("data", "expansion"), exist_ok=True)
    with open(os.path.join("data", "expansion", "destinations.json"), "w", encoding="utf-8") as f:
        json.dump({"_comment": "Phase 5 expansion destinations (development content; StageLoader merges this only in "
                               "debug builds with the expansion switch; excluded from the release export). album = final "
                               "cover file in asset_dir (missing -> placeholder_album).",
                   "asset_dir": "res://assets/destinations/" + FINAL_DIR, "destinations": dests}, f, ensure_ascii=False, indent="\t")
    with open(os.path.join("data", "expansion", "stages.json"), "w", encoding="utf-8") as f:
        json.dump({"_comment": "Phase 5 expansion stages: only stages that passed expansion_build.py verification. "
                               "reward.album = final postcard (missing -> landscape.album placeholder, postcard_pending).",
                   "stages": stages}, f, ensure_ascii=False, indent="\t")
    print(json.dumps(status, ensure_ascii=False))
    print(f"assembled {len(dests)} destinations, {len(stages)} stages")


def main():
    p = argparse.ArgumentParser()
    sub = p.add_subparsers(dest="cmd", required=True)
    sub.add_parser("assets")
    b = sub.add_parser("build")
    b.add_argument("--dest", required=True)
    b.add_argument("--n", type=int, default=12)
    b.add_argument("--search-runs", type=int, default=6)
    b.add_argument("--runs", type=int, default=24)
    b.add_argument("--tries", type=int, default=3)
    sub.add_parser("assemble")
    a = p.parse_args()
    {"assets": cmd_assets, "build": cmd_build, "assemble": cmd_assemble}[a.cmd](a)


if __name__ == "__main__":
    main()
