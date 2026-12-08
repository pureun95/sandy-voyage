"""Phase 6 STEP 1: art audit of every played puzzle (60 stages + the 12 Phase 2.5 candidates).

    python art_src/pop/art_audit.py [--out=review/phase6/art]

Reads the puzzle each stage is played with (release: game_config puzzle_art.release, expansion:
data/expansion/stages.json landscape.puzzle) at 64 px (one art pixel = one cell) and measures the
PUZZLE_ART_GUIDE.md rules plus a few composition numbers. Writes:
  audit.json            per image metrics + rule flags
  sheet_<n>.png         contact sheets (5 destinations x 3 stages, 2x nearest)
  candidates.png        12 release puzzles next to their Phase 2.5 candidates
Nothing in data/ or assets/ is changed. Numbers flag problems; the A/B/C grade is a person's call
made with the sheets (see the Phase 6 report).
"""
import argparse
import json
import math
import os
from collections import deque

from PIL import Image, ImageDraw, ImageFont

FONT = "C:/Windows/Fonts/malgun.ttf"
SLOT = (0xE9, 0xE3, 0xF4)


def load_json(p):
    with open(p, encoding="utf-8") as f:
        return json.load(f)


def res_path(p):
    return p.replace("res://", "")


def lab(c):
    def f(u):
        u /= 255.0
        return ((u + 0.055) / 1.055) ** 2.4 if u > 0.04045 else u / 12.92
    r, g, b = (f(x) for x in c[:3])
    x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047
    y = 0.2126 * r + 0.7152 * g + 0.0722 * b
    z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883
    g3 = lambda t: t ** (1 / 3) if t > 0.008856 else 7.787 * t + 16 / 116
    fx, fy, fz = g3(x), g3(y), g3(z)
    return (116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz))


def de(a, b):
    return math.dist(lab(a), lab(b))


def hexc(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def played_list():
    cfg = load_json("data/game_config.json")["puzzle_art"]
    base = load_json("data/stages.json")["stages"]
    exp = load_json("data/expansion/stages.json")["stages"]
    out = []
    for s in base:
        for kind, vid in (("release", cfg["release"][s["id"]]), ("candidate", cfg["candidate"][s["id"]])):
            v = s["puzzle_variants"][vid]
            out.append({"stage": s["id"], "dest": s["destination"], "kind": kind, "variant": vid,
                        "subject": v.get("subject_ko", ""), "path64": res_path(v["puzzle"]["64"]),
                        "palette": v["palette"], "blocks": v.get("blocks", s["blocks"]),
                        "walls": v.get("walls", s.get("walls", [])), "board": v.get("board", s["board"])})
    for s in exp:
        ls = s["landscape"]
        out.append({"stage": s["id"], "dest": s["destination"], "kind": "expansion", "variant": "landscape",
                    "subject": s.get("puzzle_subject_ko", ""), "path64": res_path(ls["puzzle"]["64"]),
                    "palette": ls["palette"], "blocks": s["blocks"], "walls": s.get("walls", []), "board": s["board"]})
    return out


def components(px, w, h):
    seen = [False] * (w * h)
    comps = []
    for i in range(w * h):
        if seen[i]:
            continue
        c = px[i]
        q = deque([i])
        seen[i] = True
        n = 0
        while q:
            j = q.popleft()
            n += 1
            x, y = j % w, j // w
            for k in ((j - 1) if x > 0 else -1, (j + 1) if x < w - 1 else -1, j - w, j + w):
                if 0 <= k < w * h and not seen[k] and px[k] == c:
                    seen[k] = True
                    q.append(k)
        comps.append((c, n))
    return comps


def measure(item):
    im = Image.open(item["path64"]).convert("RGB")
    w, h = im.size
    px = list(im.getdata())
    total = w * h
    pal = [hexc(p["color"]) for p in item["palette"]]
    keys = [p["key"] for p in item["palette"]]
    counts = {k: 0 for k in keys}
    idx = []
    for p in px:
        best = min(range(len(pal)), key=lambda i: sum((p[j] - pal[i][j]) ** 2 for j in range(3)))
        idx.append(best)
        counts[keys[best]] += 1
    share = {k: counts[k] / total for k in keys}
    # thin: run length <= 1 px (64 scale) horizontally or vertically = a 1-px line (guide: min 2 px)
    thin = 0
    for y in range(h):
        for x in range(w):
            c = idx[y * w + x]
            l = x
            while l > 0 and idx[y * w + l - 1] == c:
                l -= 1
            r = x
            while r < w - 1 and idx[y * w + r + 1] == c:
                r += 1
            t = y
            while t > 0 and idx[(t - 1) * w + x] == c:
                t -= 1
            b = y
            while b < h - 1 and idx[(b + 1) * w + x] == c:
                b += 1
            if r - l + 1 <= 1 or b - t + 1 <= 1:
                thin += 1
    comps = components(idx, w, h)
    small = [n for _, n in comps if n < 6]
    frags = {k: 0 for k in keys}
    for c, n in comps:
        frags[keys[c]] += 1
    edges = sum(1 for y in range(h) for x in range(w - 1) if idx[y * w + x] != idx[y * w + x + 1])
    edges += sum(1 for y in range(h - 1) for x in range(w) if idx[y * w + x] != idx[(y + 1) * w + x])
    bottom = [idx[(h - 1) * w + x] for x in range(w)]
    bottom_runs = 1 + sum(1 for x in range(1, w) if bottom[x] != bottom[x - 1])
    # top band: share of the top quarter taken by its most common color (big empty sky)
    top = idx[: w * (h // 4)]
    top_dom = max(top.count(c) for c in set(top)) / len(top)
    min_de = min(de(pal[i], pal[j]) for i in range(len(pal)) for j in range(i + 1, len(pal)))
    pale = [keys[i] for i in range(len(pal)) if de(pal[i], SLOT) < 30.0]
    chroma = [math.hypot(*lab(c)[1:]) for c in pal]
    largest_key = max(share, key=share.get)
    # composition fingerprint: 8x8 grid of luminance rank of the majority color (palette-agnostic)
    lum_rank = sorted(range(len(pal)), key=lambda i: lab(pal[i])[0])
    rank_of = {c: r for r, c in enumerate(lum_rank)}
    fp = []
    for gy in range(8):
        for gx in range(8):
            cell = [idx[(gy * 8 + yy) * w + gx * 8 + xx] for yy in range(8) for xx in range(8)]
            maj = max(set(cell), key=cell.count)
            fp.append(rank_of[maj])
    blocks_per_color = {}
    for b in item["blocks"]:
        blocks_per_color[b["color"]] = blocks_per_color.get(b["color"], 0) + 1
    split_min = min((counts[k] * 4 / blocks_per_color.get(k, 1)) for k in keys)  # grains per block at 128
    flags = []
    if share[largest_key] > 0.45:
        flags.append("largest>45%% (%s %.0f%%)" % (largest_key, share[largest_key] * 100))
    elif share[largest_key] > 0.40:
        flags.append("largest>40%% (%s %.0f%%)" % (largest_key, share[largest_key] * 100))
    smallest_key = min(share, key=share.get)
    if share[smallest_key] < 0.04:
        flags.append("smallest<4%% (%s %.1f%%)" % (smallest_key, share[smallest_key] * 100))
    elif share[smallest_key] < 0.06:
        flags.append("smallest<6%% (%s %.1f%%)" % (smallest_key, share[smallest_key] * 100))
    if min_de < 30:
        flags.append("min dE %.1f < 30" % min_de)
    if thin / total > 0.12:
        flags.append("thin %.0f%% > 12%%" % (thin / total * 100))
    if small:
        flags.append("%d islands < 6px" % len(small))
    if len(pale) > 1:
        flags.append("%d pale colors" % len(pale))
    if top_dom > 0.85:
        flags.append("top quarter %.0f%% one color" % (top_dom * 100))
    if split_min < 400:
        flags.append("block capacity %d < 400" % split_min)
    return {
        "share": {k: round(v, 3) for k, v in share.items()},
        "largest": [largest_key, round(share[largest_key], 3)],
        "smallest": [smallest_key, round(share[smallest_key], 3)],
        "min_delta_e": round(min_de, 1), "pale": pale,
        "thin_share": round(thin / total, 3), "islands_lt6": len(small),
        "fragments": frags, "components": len(comps),
        "edge_density": round(edges / (2 * total), 3), "bottom_runs": bottom_runs,
        "top_quarter_dominant": round(top_dom, 3),
        "mean_chroma": round(sum(chroma) / len(chroma), 1),
        "min_block_grains": int(split_min), "blocks_per_color": blocks_per_color,
        "fingerprint": fp, "flags": flags,
    }


def similar_pairs(items):
    out = []
    for i in range(len(items)):
        for j in range(i + 1, len(items)):
            a, b = items[i], items[j]
            if a["kind"] == "candidate" or b["kind"] == "candidate":
                continue
            same = sum(1 for x, y in zip(a["m"]["fingerprint"], b["m"]["fingerprint"]) if x == y) / 64.0
            if same >= 0.70:
                out.append([a["stage"], b["stage"], round(same, 2)])
    out.sort(key=lambda r: -r[2])
    return out


def tile(path, label, sub, scale=2):
    im = Image.open(path).convert("RGB")
    im = im.resize((im.width * scale * 2, im.height * scale * 2), Image.NEAREST) if im.width == 64 else \
        im.resize((im.width * scale, im.height * scale), Image.NEAREST)
    pad = 44
    t = Image.new("RGB", (im.width, im.height + pad), (250, 247, 242))
    t.paste(im, (0, 0))
    d = ImageDraw.Draw(t)
    try:
        f = ImageFont.truetype(FONT, 15)
        fs = ImageFont.truetype(FONT, 12)
    except OSError:
        f = fs = ImageFont.load_default()
    d.text((4, im.height + 3), label, fill=(60, 45, 40), font=f)
    d.text((4, im.height + 23), sub, fill=(140, 110, 100), font=fs)
    return t


def sheets(items, out):
    played = [i for i in items if i["kind"] != "candidate"]
    dests = []
    for i in played:
        if i["dest"] not in dests:
            dests.append(i["dest"])
    names = []
    for n in range(0, len(dests), 5):
        group = dests[n:n + 5]
        tiles = []
        for dname in group:
            row = [i for i in played if i["dest"] == dname]
            tiles.append([tile(i["path64"], f'{i["stage"]} {i["subject"]}', f'{i["grade"]} · ' + (", ".join(i["m"]["flags"][:2]) or "no flags")) for i in row])
        tw, th = tiles[0][0].size
        sheet = Image.new("RGB", (3 * tw + 4 * 12, len(tiles) * th + (len(tiles) + 1) * 12), (236, 230, 222))
        for r, row in enumerate(tiles):
            for c, t in enumerate(row):
                sheet.paste(t, (12 + c * (tw + 12), 12 + r * (th + 12)))
        name = "sheet_%d.png" % (n // 5 + 1)
        sheet.save(os.path.join(out, name))
        names.append(name)
    # release vs candidate
    rel = {i["stage"]: i for i in items if i["kind"] == "release"}
    cand = {i["stage"]: i for i in items if i["kind"] == "candidate"}
    pairs = []
    for sid in rel:
        pairs.append((tile(rel[sid]["path64"], f"{sid} 출시 {rel[sid]['subject']}", ", ".join(rel[sid]["m"]["flags"][:2]) or "no flags"),
                      tile(cand[sid]["path64"], f"{sid} 후보 {cand[sid]['subject']}", ", ".join(cand[sid]["m"]["flags"][:2]) or "no flags")))
    tw, th = pairs[0][0].size
    cols = 2
    sheet = Image.new("RGB", (cols * (2 * tw + 36) + 12, (len(pairs) // cols) * (th + 12) + 12), (236, 230, 222))
    for k, (a, b) in enumerate(pairs):
        x = 12 + (k % cols) * (2 * tw + 36)
        y = 12 + (k // cols) * (th + 12)
        sheet.paste(a, (x, y))
        sheet.paste(b, (x + tw + 8, y))
    sheet.save(os.path.join(out, "candidates.png"))
    names.append("candidates.png")
    return names


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=os.path.join("review", "phase6", "art"))
    ap.add_argument("--grades", default=os.path.join("art_src", "pop", "art_grades_phase6.json"))
    a = ap.parse_args()
    os.makedirs(a.out, exist_ok=True)
    items = played_list()
    grades = load_json(a.grades) if os.path.exists(a.grades) else {}
    for i in items:
        i["m"] = measure(i)
        key = i["stage"] if i["kind"] != "candidate" else i["stage"] + ":candidate"
        g = grades.get(key, {})
        i["grade"] = g.get("grade", "?")
        i["note"] = g.get("note", "")
    pairs = similar_pairs(items)
    names = sheets(items, a.out)
    rows = [{k: v for k, v in i.items() if k not in ("blocks", "palette")} for i in items]
    for r in rows:
        r["m"] = {k: v for k, v in r["m"].items() if k != "fingerprint"}
    with open(os.path.join(a.out, "audit.json"), "w", encoding="utf-8") as f:
        json.dump({"items": rows, "similar_compositions": pairs, "sheets": names}, f, ensure_ascii=False, indent=1)
    for i in items:
        print("%-16s %-9s %-14s %s" % (i["stage"], i["kind"], i["subject"], "; ".join(i["m"]["flags"]) or "-"))
    print("similar compositions (>=70%% of 8x8 cells):", len(pairs))
    for p in pairs[:30]:
        print("  ", p)


if __name__ == "__main__":
    main()
