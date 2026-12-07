"""Phase 2.4: external pixel art -> Pop Pixel puzzle asset -> staged test level -> checks.

Run from the project root with a Python that has Pillow (no numpy needed):

  python art_src/pop/puzzle_art_pipeline.py convert SRC.png --stage=hawaii_02 --name=palm_v2 [options]
  python art_src/pop/puzzle_art_pipeline.py verify hawaii_02__palm_v2 [--runs=24] [--layout=FIXTURE.json#ID]
  python art_src/pop/puzzle_art_pipeline.py search hawaii_02__palm_v2 [--n=16 --rows=4 --extra=1 --walls=0 --target=37]
  python art_src/pop/puzzle_art_pipeline.py install hawaii_02__palm_v2
  python art_src/pop/puzzle_art_pipeline.py analyze            # the current release art (constraints table)

Nothing here changes data/stages.json, data/game_config.json or an existing asset:
  convert  writes art_src/pop/work/<tag>/ (source copy, every intermediate, preview, report)
           and a test-only level in tests/art_staging/<tag>/ that reuses the stage's release layout.
  verify   runs Godot headless on the staged level (static rule, validator 128/64, random plays,
           sand mixing metrics) next to the current release variant and writes verify.json/.txt.
  search   generates and plays new layout candidates when the release layout does not fit.
  install  copies the verified art to assets/puzzles/<dest>/<stage>_pop_<name>_64/_128.png
           (refuses to overwrite) and prints the stages.json puzzle_variants entry to add by hand.
           The release switch (game_config puzzle_art.release) stays a manual decision.

Hand refinement: copy work/<tag>/03_clean_64.png to work/<tag>/edit_64.png, edit it in a pixel
editor with the palette colors only, and run convert again: edit_64.png then wins over the
automatic result (its colors are checked). See art_src/pop/PUZZLE_ART_GUIDE.md.
"""
import argparse
import itertools
import json
import os
import random
import re
import shutil
import subprocess
import sys

from PIL import Image, ImageDraw

N = 64
WORK = os.path.join("art_src", "pop", "work")
STAGING = os.path.join("tests", "art_staging")
GODOT = os.environ.get("GODOT", "C:/Users/Blue/Desktop/Reun/godot/Godot_v4.7.2-stable_win64_console.exe")
SLOT = "#e9e3f4"          # scripts/ui/glass/glass.gd SLOT (empty slot color)
PALE_DELTA_E = 30.0       # glass.gd: closer to SLOT than this -> "pale" block (dark rim)
MIN_DELTA_E = 30.0        # recommended minimum between any two sand colors
TAB, NL = chr(9), chr(10)
SMALL_GRAINS = 24         # tests/pop_puzzle_metrics.gd SMALL (cells at 128)
# Block shapes (scripts: SandBlock.shape_cells) used by the layout search.
SHAPES = {"dot": [(0, 0)], "O": [(0, 0), (1, 0), (0, 1), (1, 1)], "I2h": [(0, 0), (1, 0)], "I2v": [(0, 0), (0, 1)],
          "I3h": [(0, 0), (1, 0), (2, 0)], "I3v": [(0, 0), (0, 1), (0, 2)], "Lr": [(0, 0), (1, 0), (0, 1)],
          "Jr": [(0, 0), (1, 0), (1, 1)], "L": [(0, 0), (0, 1), (1, 1)], "J": [(1, 0), (0, 1), (1, 1)],
          "T": [(0, 0), (1, 0), (2, 0), (1, 1)]}


# ------------------------------------------------------------------ colors

def hexc(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def tohex(c):
    return "#%02x%02x%02x" % tuple(c[:3])


def lab(c):
    """sRGB 0..255 -> CIE Lab (D65), same formula as tests/pop_puzzle_metrics.gd _lab."""
    def lin(v):
        v /= 255.0
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
    r, g, b = (lin(v) for v in c[:3])
    x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047
    y = 0.2126 * r + 0.7152 * g + 0.0722 * b
    z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883
    f = lambda t: t ** (1 / 3) if t > 0.008856 else 7.787 * t + 16 / 116
    fx, fy, fz = f(x), f(y), f(z)
    return (116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz))


def delta_e(a, b):
    la, lb = lab(a), lab(b)
    return sum((p - q) ** 2 for p, q in zip(la, lb)) ** 0.5


# ------------------------------------------------------------------ project data

def load_json(p):
    with open(p, encoding="utf-8") as f:
        return json.load(f)


def stage_and_variant(sid, variant=None):
    stages = load_json(os.path.join("data", "stages.json"))["stages"]
    st = next((s for s in stages if s["id"] == sid), None)
    if st is None:
        sys.exit(f"unknown stage {sid}")
    rel = load_json(os.path.join("data", "game_config.json")).get("puzzle_art", {}).get("release", {})
    vid = variant or rel.get(sid, "")
    v = st.get("puzzle_variants", {}).get(vid)
    if v is None:
        sys.exit(f"{sid}: no puzzle variant '{vid}' (release = {rel.get(sid)})")
    return st, vid, v


RULE_KEYS = ("physics", "collect", "diagonal_needs_side_gap", "column_wake")


def played_layout(st, v):
    """Rules + board as the game plays the variant (StageLoader.with_variant: a variant key
    overrides the stage's own; missing ones are inherited, e.g. hawaii_01 pop_surf_mint)."""
    return {k: v.get(k, st.get(k)) for k in RULE_KEYS + ("board", "walls", "blocks") if k in v or k in st}


def palette_of(v):
    return {p["key"]: p["color"] for p in v["palette"]}


# ------------------------------------------------------------------ image steps

def fit_square(img, crop, bg_rgb):
    img = img.convert("RGBA")
    if crop:
        img = img.crop(tuple(int(x) for x in crop.split(",")))
    w, h = img.size
    if w != h:
        s = min(w, h)
        img = img.crop(((w - s) // 2, (h - s) // 2, (w - s) // 2 + s, (h - s) // 2 + s))
        print(f"  note: not square ({w}x{h}), center-cropped to {s}x{s} (use --crop=x0,y0,x1,y1 to choose)")
    alpha = img.getchannel("A")
    if alpha.getextrema()[0] < 128:
        if bg_rgb is None:
            sys.exit("source has transparent pixels: the sand engine needs a full canvas. "
                     "Pass --bg=<palette key> to fill them with that color, or fill the background in the source.")
        base = Image.new("RGBA", img.size, bg_rgb + (255,))
        base.alpha_composite(img)
        img = base
    return img.convert("RGB")


def pixels(img):
    return img.get_flattened_data() if hasattr(img, "get_flattened_data") else img.getdata()


def to_indices(img, pal_rgb):
    """Nearest palette color (CIE76) for every source pixel, cached per distinct color."""
    pal_lab = [lab(c) for c in pal_rgb]
    cache = {}
    out = []
    far = 0
    for c in pixels(img):
        kd = cache.get(c)
        if kd is None:
            lc = lab(c)
            ds = [sum((p - q) ** 2 for p, q in zip(lc, pl)) ** 0.5 for pl in pal_lab]
            k = min(range(len(ds)), key=ds.__getitem__)
            kd = cache[c] = (k, ds[k] > 25)
        out.append(kd[0])
        far += kd[1]
    return out, far / len(out), len(cache)


def majority_grid(idx, w, ncol):
    """Each of the 64x64 cells takes the palette color most source pixels in it map to.
    Removes anti-aliasing and dithering without inventing blended colors."""
    votes = [[0] * ncol for _ in range(N * N)]
    for y in range(w):
        cy = y * N // w
        row = idx[y * w:(y + 1) * w]
        for x, k in enumerate(row):
            votes[cy * N + x * N // w][k] += 1
    grid = []
    for v in votes:
        m = max(v)
        grid.append(v.index(m))
    return grid


def components(grid):
    seen = [False] * (N * N)
    comps = []
    for i in range(N * N):
        if seen[i]:
            continue
        c = grid[i]
        stack = [i]
        seen[i] = True
        cells = []
        while stack:
            j = stack.pop()
            cells.append(j)
            x, y = j % N, j // N
            for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if 0 <= nx < N and 0 <= ny < N:
                    k = ny * N + nx
                    if not seen[k] and grid[k] == c:
                        seen[k] = True
                        stack.append(k)
        comps.append((c, cells))
    return comps


def cleanup(grid, min_region, protect):
    """Regions smaller than min_region px (4-connected) join the neighbour color they touch most.
    Colors in `protect` are never removed; a color is never removed completely."""
    g = list(grid)
    for _ in range(6):
        changed = False
        totals = [g.count(k) for k in range(max(g) + 1)]
        for c, cells in sorted(components(g), key=lambda t: len(t[1])):
            if len(cells) >= min_region or c in protect or totals[c] - len(cells) <= 0:
                continue
            border = {}
            cs = set(cells)
            for j in cells:
                x, y = j % N, j // N
                for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if 0 <= nx < N and 0 <= ny < N:
                        k = ny * N + nx
                        if k not in cs:
                            border[g[k]] = border.get(g[k], 0) + 1
            if not border:
                continue
            to = max(border, key=border.get)
            for j in cells:
                g[j] = to
            totals[c] -= len(cells)
            totals[to] += len(cells)
            changed = True
        if not changed:
            break
    return g


def thin_mask(grid):
    """Pixels not inside any 2x2 square of their own color (1-px lines, corners, dots).
    At 128 these are 2-grain-wide strips: the first to scatter when sand falls."""
    ok = [False] * (N * N)
    for y in range(N - 1):
        for x in range(N - 1):
            i = y * N + x
            c = grid[i]
            if grid[i + 1] == c and grid[i + N] == c and grid[i + N + 1] == c:
                ok[i] = ok[i + 1] = ok[i + N] = ok[i + N + 1] = True
    return [not v for v in ok]


def grid_image(grid, pal_rgb):
    img = Image.new("RGB", (N, N))
    img.putdata([pal_rgb[k] for k in grid])
    return img


def image_grid(img, pal_rgb):
    """Exact-color check of a hand-edited 64x64 image -> indices (exits on a foreign color)."""
    img = img.convert("RGBA")
    if img.size != (N, N):
        sys.exit(f"edit image must be {N}x{N}, got {img.size}")
    look = {c: k for k, c in enumerate(pal_rgb)}
    out = []
    bad = {}
    for c in pixels(img):
        if c[3] < 255:
            bad["transparent"] = bad.get("transparent", 0) + 1
            out.append(0)
            continue
        k = look.get(c[:3])
        if k is None:
            bad[tohex(c)] = bad.get(tohex(c), 0) + 1
            out.append(0)
        else:
            out.append(k)
    if bad:
        sys.exit(f"edit_64.png has colors outside the palette: {dict(list(bad.items())[:8])}")
    return out


# ------------------------------------------------------------------ metrics

def capacities(blocks, counts_128):
    """StageLoader._assign_capacities with capacity "auto": per color, floor(pool * cells / sum),
    the rest to the first block of that color."""
    out = {}
    by = {}
    for b in blocks:
        by.setdefault(b["color"], []).append(b)
    for color, bs in by.items():
        pool = counts_128.get(color, 0)
        w = [len(SHAPES[b["shape"]]) for b in bs]
        caps = [pool * x // sum(w) for x in w]
        caps[0] += pool - sum(caps)
        for b, c in zip(bs, caps):
            out[b["id"]] = c
    return out


def art_metrics(grid, keys, pal_rgb, blocks=None):
    n = len(keys)
    px = [grid.count(k) for k in range(n)]
    comps = components(grid)
    thin = thin_mask(grid)
    per = {}
    for k, key in enumerate(keys):
        cs = [len(c) for col, c in comps if col == k]
        per[key] = {
            "color": tohex(pal_rgb[k]), "px64": px[k], "grains128": px[k] * 4,
            "share": round(px[k] / (N * N), 3), "regions": len(cs),
            "largest_region_share": round(max(cs) / px[k], 3) if px[k] else 0,
            "small_region_px": sum(x for x in cs if x * 4 < SMALL_GRAINS),
            "thin_px": sum(1 for i in range(N * N) if grid[i] == k and thin[i]),
            "pale": delta_e(pal_rgb[k], hexc(SLOT)) < PALE_DELTA_E,
        }
    pairs = [(round(delta_e(pal_rgb[i], pal_rgb[j]), 1), f"{keys[i]}/{keys[j]}")
             for i, j in itertools.combinations(range(n), 2)]
    pairs.sort()
    bottom = grid[(N - 1) * N:]
    runs = 1 + sum(1 for x in range(1, N) if bottom[x] != bottom[x - 1])
    out = {"colors": n, "missing_colors": [keys[k] for k in range(n) if px[k] == 0],
           "regions_total": len(comps), "thin_share": round(sum(thin) / (N * N), 3),
           "small_region_share": round(sum(v["small_region_px"] for v in per.values()) / (N * N), 3),
           "min_delta_e": pairs[0][0], "min_pair": pairs[0][1], "largest_color_share": max(v["share"] for v in per.values()),
           "bottom_row_colors": sorted({keys[k] for k in bottom}), "bottom_row_runs": runs, "per_color": per}
    if blocks is not None:
        caps = capacities(blocks, {key: per[key]["grains128"] for key in keys})
        out["block_capacity_128"] = caps
        out["block_capacity_64"] = capacities(blocks, {key: per[key]["px64"] for key in keys})
        out["min_block_capacity_128"] = min(caps.values()) if caps else 0
    warn = []
    if out["missing_colors"]:
        warn.append(f"colors missing from the art (every palette color needs sand): {out['missing_colors']}")
    if out["min_delta_e"] < MIN_DELTA_E:
        warn.append(f"closest colors {out['min_pair']} delta E {out['min_delta_e']} < {MIN_DELTA_E}: hard to tell apart in mixed sand")
    if out["largest_color_share"] > 0.45:
        warn.append(f"one color covers {out['largest_color_share']:.0%} of the canvas (recommended <= 45%, ideally <= 35%)")
    if out["thin_share"] > 0.12:
        warn.append(f"thin pixels {out['thin_share']:.0%} (> 12%): many 1-px lines/details will scatter when the sand falls")
    if out["small_region_share"] > 0.02:
        warn.append(f"small regions {out['small_region_share']:.1%} of the canvas (> 2%)")
    for key, v in per.items():
        if 0 < v["share"] < 0.04:
            warn.append(f"{key} is only {v['share']:.1%} of the canvas (current art >= 4.4%): its blocks fill almost at once")
    if blocks is not None and out["min_block_capacity_128"] < 400:
        warn.append(f"smallest block capacity {out['min_block_capacity_128']} grains at 128 (current art >= 429): "
                    "fewer blocks for that color or more of it in the picture")
    out["warnings"] = warn
    return out


# ------------------------------------------------------------------ previews

def preview(path, tiles, labels):
    S = 256
    sheet = Image.new("RGB", (len(tiles) * (S + 8) + 8, S + 30), (250, 250, 252))
    d = ImageDraw.Draw(sheet)
    for i, (t, lb) in enumerate(zip(tiles, labels)):
        x = 8 + i * (S + 8)
        sheet.paste(t.resize((S, S), Image.NEAREST if t.width <= 128 else Image.LANCZOS), (x, 22))
        d.text((x, 5), lb, fill=(40, 40, 60))
    sheet.save(path)


def overlay(grid, pal_rgb, changed):
    thin = thin_mask(grid)
    small = set()
    for c, cells in components(grid):
        if len(cells) * 4 < SMALL_GRAINS:
            small.update(cells)
    img = Image.new("RGB", (N, N))
    data = []
    for i, k in enumerate(grid):
        r, g, b = pal_rgb[k]
        base = (int(r * 0.35 + 160), int(g * 0.35 + 160), int(b * 0.35 + 160))
        if i in small:
            base = (255, 196, 0)
        elif thin[i]:
            base = (230, 40, 60)
        if changed and changed[i]:
            base = (0, 170, 220)
        data.append(base)
    img.putdata(data)
    return img


# ------------------------------------------------------------------ palette

def auto_palette(img, keys, ref_pal):
    """5 dominant colors of the art, assigned to the stage's palette keys by least total delta E
    to the current colors (so the release layout's block colors still mean the same parts).
    Quantizes to 16 colors first and keeps the most used ones that are clearly different
    (delta E >= 12), so anti-aliasing / blur blends between two areas are not picked."""
    small = img.resize((256, 256), Image.NEAREST)
    q = small.quantize(colors=16, method=Image.Quantize.MEDIANCUT, kmeans=4)
    pal = q.getpalette()
    counts = sorted(q.getcolors(), reverse=True)
    picked = []
    for cnt, i in counts:
        c = tuple(pal[3 * i:3 * i + 3])
        if all(delta_e(c, p) >= 12 for p in picked):
            picked.append(c)
        if len(picked) == len(keys):
            break
    if len(picked) < len(keys):
        sys.exit(f"auto palette found only {len(picked)} distinct colors; pass --palette=stage or key=#hex,...")
    best = None
    for perm in itertools.permutations(range(len(picked))):
        cost = sum(delta_e(picked[perm[i]], hexc(ref_pal[k])) for i, k in enumerate(keys))
        if best is None or cost < best[0]:
            best = (cost, perm)
    return {k: tohex(picked[best[1][i]]) for i, k in enumerate(keys)}


def parse_palette(arg, keys, ref_pal, img):
    if arg == "stage":
        return dict(ref_pal)
    if arg == "auto":
        return auto_palette(img, keys, ref_pal)
    out = {}
    for part in arg.split(","):
        k, c = part.split("=")
        out[k.strip()] = c.strip() if c.startswith("#") else "#" + c.strip()
    if sorted(out) != sorted(keys):
        sys.exit(f"--palette needs exactly the stage keys {keys} to reuse its layout (got {sorted(out)}); "
                 "other keys need a new layout (search)")
    return {k: out[k] for k in keys}


# ------------------------------------------------------------------ commands

def cmd_convert(a):
    st, vid, v = stage_and_variant(a.stage, a.variant)
    ref = palette_of(v)
    keys = list(ref)
    names = {p["key"]: p.get("name_ko", p["key"]) for p in v["palette"]}
    remap_layout = None
    side_path = os.path.splitext(a.src)[0] + ".json"
    if os.path.exists(side_path):
        # Sidecar written by the art source (e.g. make_pop_v2.py): its palette, names and subject.
        side = load_json(side_path)
        if a.palette == "auto" and side.get("palette"):
            a.palette = ",".join(f"{k}={c}" for k, c in side["palette"].items())
            if sorted(side["palette"]) != sorted(keys):
                if not a.remap:
                    sys.exit(f"{side_path}: palette keys {list(side['palette'])} differ from {vid} {keys}: "
                             "pass --remap=old:new,... (reuse the layout with renamed block colors) or --layout")
                ren = dict(x.split(":") for x in a.remap.split(","))
                remap_layout = {"blocks": [dict(b, color=ren.get(b["color"], b["color"])) for b in v["blocks"]]}
                keys = list(side["palette"])
                ref = dict(side["palette"])
        names.update(side.get("names_ko", {}))
        a.subject = a.subject or side.get("subject_ko")
    tag = f"{a.stage}__{a.name}"
    work = os.path.join(WORK, tag)
    os.makedirs(work, exist_ok=True)
    src_copy = os.path.join(work, "00_source" + os.path.splitext(a.src)[1].lower())
    if os.path.abspath(a.src) != os.path.abspath(src_copy):
        shutil.copyfile(a.src, src_copy)
    raw = Image.open(a.src)
    pre_pal = ref if a.palette == "stage" or "=" in a.palette else None
    bg = hexc((pre_pal or ref)[a.bg]) if a.bg else None
    img = fit_square(raw, a.crop, bg)
    pal = parse_palette(a.palette, keys, ref, img)
    if a.bg:
        img = fit_square(raw, a.crop, hexc(pal[a.bg]))
    pal_rgb = [hexc(pal[k]) for k in keys]
    img.save(os.path.join(work, "01_fit.png"))
    w = img.width
    notes = []
    if w < N:
        sys.exit(f"source is {w}px: needs at least {N}px")
    if w % N:
        notes.append(f"source {w}px is not a multiple of {N}: cells straddle source pixels (majority vote still used)")
    idx, worst, distinct = to_indices(img, pal_rgb)
    if worst > 0.05:
        notes.append(f"{worst:.0%} of source pixels are far (delta E > 25) from every palette color: "
                     "the art uses more than the 5 palette colors or a different palette; check 02_quantized_64.png")
    src_share = {k: round(idx.count(i) / len(idx), 3) for i, k in enumerate(keys)}
    q = majority_grid(idx, w, len(keys))
    grid_image(q, pal_rgb).save(os.path.join(work, "02_quantized_64.png"))
    protect = [keys.index(k) for k in (a.protect.split(",") if a.protect else [])]
    clean = cleanup(q, a.min_region, protect)
    grid_image(clean, pal_rgb).save(os.path.join(work, "03_clean_64.png"))
    changed = [x != y for x, y in zip(q, clean)]
    edit = os.path.join(work, "edit_64.png")
    final, origin = clean, "auto (03_clean_64.png)"
    if os.path.exists(edit):
        final, origin = image_grid(Image.open(edit), pal_rgb), "hand edit (edit_64.png)"
    fin = grid_image(final, pal_rgb)
    fin.save(os.path.join(work, "04_final_64.png"))
    fin.resize((N * 2, N * 2), Image.NEAREST).save(os.path.join(work, "04_final_128.png"))
    blocks = (load_layout(a.layout)["blocks"] if a.layout else (remap_layout or v)["blocks"])
    m = art_metrics(final, keys, pal_rgb, blocks)
    drift = {k: round(m["per_color"][k]["share"] - src_share[k], 3) for k in keys}
    for k, d in drift.items():
        if abs(d) > 0.02:
            m["warnings"].append(f"{k} share changed {d:+.1%} from the source: thin parts of it were lost or grew")
    if sum(changed) > 0.03 * N * N:
        m["warnings"].append(f"cleanup changed {sum(changed)} px (> 3%): check 05_problems.png; "
                             "lower --min-region or refine by hand")
    ov = overlay(final, pal_rgb, changed if origin.startswith("auto") else None)
    ov.save(os.path.join(work, "05_problems.png"))
    preview(os.path.join(work, "preview.png"), [img, grid_image(q, pal_rgb), fin, ov],
            ["source (fit)", "02 quantized 64", f"04 final ({origin.split()[0]})", "05 red=thin yellow=small blue=cleaned"])
    # Staged test-only level: same stage layout, new art + palette colors.
    stg = os.path.join(STAGING, tag)
    os.makedirs(stg, exist_ok=True)
    fin.save(os.path.join(stg, f"{tag}_64.png"))
    fin.resize((N * 2, N * 2), Image.NEAREST).save(os.path.join(stg, f"{tag}_128.png"))
    layout = played_layout(st, v)
    if remap_layout:
        layout.update(remap_layout)
    if a.layout:
        layout.update(load_layout(a.layout))
    missing = sorted({b["color"] for b in layout["blocks"]} ^ set(keys))
    if missing:
        sys.exit(f"layout block colors and palette keys differ: {missing}")
    write_fixture(tag, st, keys, pal, names, layout)
    state = {"tag": tag, "stage": a.stage, "base_variant": vid, "name": a.name, "subject_ko": a.subject or v.get("subject_ko", ""),
             "destination": st["destination"], "palette": pal, "palette_ref": ref, "names_ko": names,
             "layout_from": a.layout or (f"{vid} (release layout, colors renamed {a.remap})" if remap_layout else f"{vid} (release layout)"),
             "layout": layout,
             "final": origin, "source": src_copy, "source_size": list(raw.size), "source_distinct_colors": distinct,
             "min_region": a.min_region, "cleanup_changed_px": sum(changed), "source_share": src_share,
             "share_drift": drift, "notes": notes, "metrics": m}
    with open(os.path.join(work, "state.json"), "w", encoding="utf-8") as f:
        json.dump(state, f, ensure_ascii=False, indent=1)
    print(f"{tag}: {origin}; palette {pal}")
    print(f"  per color grains@128: { {k: m['per_color'][k]['grains128'] for k in keys} }")
    print(f"  block capacity@128: {m['block_capacity_128']}")
    print(f"  regions {m['regions_total']}, thin {m['thin_share']:.1%}, small {m['small_region_share']:.1%}, "
          f"min dE {m['min_delta_e']} ({m['min_pair']}), cleanup changed {sum(changed)} px")
    for n_ in notes + m["warnings"]:
        print("  WARN", n_)
    print(f"  -> {work}/preview.png ; next: verify {tag}")


def load_layout(ref):
    path, cid = ref.split("#")
    st = next(s for s in load_json(path)["stages"] if s["id"] == cid)
    return {k: st[k] for k in ("board", "walls", "blocks")}


def write_fixture(tag, st, keys, pal, names, layout):
    stage = {"id": tag, "destination": st["destination"], "name_ko": st.get("name_ko", tag),
             "landscape": {"puzzle": {"64": f"res://tests/art_staging/{tag}/{tag}_64.png",
                                      "128": f"res://tests/art_staging/{tag}/{tag}_128.png"},
                           "palette": [{"key": k, "name_ko": names[k], "color": pal[k]} for k in keys]}}
    stage.update(layout)
    with open(os.path.join(STAGING, tag, f"{tag}.json"), "w", encoding="utf-8") as f:
        json.dump({"_comment": "test-only staged puzzle art (art_src/pop/puzzle_art_pipeline.py); never shipped",
                   "stages": [stage]}, f, ensure_ascii=False, indent=1)


def godot(args, log):
    cmd = [GODOT, "--headless", "--path", "."] + args
    r = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace")
    with open(log, "w", encoding="utf-8") as f:
        f.write(" ".join(cmd) + "\n" + r.stdout + "\n--- stderr\n" + r.stderr)
    return r.returncode, r.stdout + r.stderr


def tagged(out, prefix):
    res = {}
    for line in out.splitlines():
        if line.startswith(prefix + " "):
            _, sid, js = line.split(" ", 2)
            res[sid] = json.loads(js)
    return res


def cmd_verify(a):
    work = os.path.join(WORK, a.tag)
    state = load_json(os.path.join(work, "state.json"))
    fx = f"res://tests/art_staging/{a.tag}/{a.tag}.json"
    if a.layout:  # re-stage with another layout (e.g. a search candidate)
        st, _, v = stage_and_variant(state["stage"], state["base_variant"])
        lay = {k: x for k, x in played_layout(st, v).items() if k in RULE_KEYS}
        lay.update(load_layout(a.layout))
        write_fixture(a.tag, st, list(state["palette"]), state["palette"], state["names_ko"], lay)
        state["layout"] = lay
        state["layout_from"] = a.layout
    rel = f"{state['stage']}:{state['base_variant']}"
    logs = os.path.join(work, "verify")
    os.makedirs(logs, exist_ok=True)
    if not a.skip_import:
        print("importing staged images ...")
        godot(["--import"], os.path.join(logs, "import.log"))
    res = {"tag": a.tag, "release": rel, "layout_from": state["layout_from"]}
    _, out = godot(["-s", "res://tests/check_layout_static.gd", "--", f"--extra={fx}"], os.path.join(logs, "static.log"))
    m = re.search(rf"STATIC {re.escape(a.tag)} (\S+)", out)
    res["static_rule"] = m.group(1) if m else "not run"
    code, out = godot(["-s", "res://tests/validate_levels.gd", "--", f"--extra={fx}", f"--stage={a.tag}"],
                      os.path.join(logs, "validate.log"))
    res["validator_ok"] = code == 0 and a.tag in out
    print("random plays ...")
    _, out = godot(["-s", "res://tests/compare_layouts.gd", "--", f"--extra={fx}", f"--stages={a.tag},{rel}",
                    f"--runs={a.runs}", "--cap=400"], os.path.join(logs, "layouts.log"))
    lay = tagged(out, "LAYOUT")
    print("sand mixing metrics ...")
    _, out = godot(["-s", "res://tests/pop_puzzle_metrics.gd", "--", f"--extra={fx}", f"--stages={a.tag},{rel}",
                    f"--runs={a.metric_runs}", f"--out={logs}/metrics"], os.path.join(logs, "metrics.log"))
    met = tagged(out, "METRICS")
    for key, sid in (("new", a.tag), ("current", rel)):
        L, M = lay.get(sid, {}), met.get(sid, {})
        at = M.get("summary", {}).get("at", {})
        res[key] = {"random_cleared": f"{L.get('random_cleared', '?')}/{L.get('random_runs', '?')}",
                    "not_cleared": L.get("not_cleared"), "policy": (L.get("policy") or {}).get("status"),
                    "drags_min_med_max": L.get("random_drags_min_med_max"),
                    "seconds_med": L.get("random_seconds_med"),
                    "components_start": at.get("0", {}).get("components"),
                    "speckle_30_50_80": [at.get(k, {}).get("speckle") for k in ("30", "50", "80")],
                    "small_share_30_50_80": [at.get(k, {}).get("small_share") for k in ("30", "50", "80")],
                    "metrics_cleared": f"{M.get('summary', {}).get('cleared', '?')}/{M.get('summary', {}).get('runs', '?')}",
                    "min_delta_e": M.get("static", {}).get("min_delta_e"),
                    "capacity_equals_sand": M.get("static", {}).get("capacity_equals_sand")}
    n = res["new"]
    stuck = n["not_cleared"] or {}
    res["layout_reusable"] = (res["static_rule"] == "ok" and res["validator_ok"] and not stuck
                              and n["random_cleared"] == f"{a.runs}/{a.runs}" and n["policy"] == "cleared"
                              and bool(n["capacity_equals_sand"]))
    if stuck.get("stuck:none"):
        res["verdict"] = "real dead end(s) in random plays: run `search` for a new layout"
    elif stuck:
        res["verdict"] = "not cleared within limits (solver limit / drag cap): rerun with more runs, then search"
    elif res["layout_reusable"]:
        res["verdict"] = "release layout fits this art (still needs a person to play it)"
    else:
        res["verdict"] = "check verify/*.log (static rule / validator / capacity)"
    with open(os.path.join(work, "verify.json"), "w", encoding="utf-8") as f:
        json.dump(res, f, ensure_ascii=False, indent=1)
    state["verify"] = res
    with open(os.path.join(work, "state.json"), "w", encoding="utf-8") as f:
        json.dump(state, f, ensure_ascii=False, indent=1)
    print(json.dumps(res, ensure_ascii=False, indent=1))


def cmd_search(a):
    """Phase 2.3 layout search (review/phase2_3/layout_search/lay5/gen.py) as a reusable step:
    random blocks (one per color + `extra` second blocks for the biggest colors) and walls, the
    static validator rule built in, then random plays of every candidate."""
    work = os.path.join(WORK, a.tag)
    state = load_json(os.path.join(work, "state.json"))
    st, _, v = stage_and_variant(state["stage"], state["base_variant"])
    keys = list(state["palette"])
    counts = {k: state["metrics"]["per_color"][k]["grains128"] for k in keys}
    big = sorted(keys, key=lambda k: -counts[k])
    rng = random.Random(a.seed)
    rows = a.rows or v["board"]["rows"]

    def static_ok(cells, start, walls):
        def fits(x, y):
            return all(0 <= x + dx < 8 and 0 <= y + dy < rows and (x + dx, y + dy) not in walls for dx, dy in cells)
        seen, todo = {start}, [start]
        while todo:
            x, y = todo.pop()
            for p in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if p not in seen and fits(*p):
                    seen.add(p)
                    todo.append(p)
        return {x + dx for x, y in seen for dx, dy in cells if y + dy == 0} == set(range(8))

    cands = []
    tries = 0
    while len(cands) < a.n and tries < 20000:
        tries += 1
        walls = set()
        while len(walls) < a.walls:
            walls.add((rng.randrange(8), rng.randrange(2, rows)))
        occ = set(walls)
        blocks = []
        for i, c in enumerate(keys + big[:a.extra]):
            shape = rng.choice(list(SHAPES) if i >= 2 else ["O", "I3h", "T", "Lr", "Jr", "L", "J", "I3v", "I2h", "I2v"])
            spots = [(x, y) for x in range(8) for y in range(rows)
                     if all(0 <= x + dx < 8 and 0 <= y + dy < rows and (x + dx, y + dy) not in occ for dx, dy in SHAPES[shape])]
            if not spots:
                break
            x, y = rng.choice(spots)
            occ |= {(x + dx, y + dy) for dx, dy in SHAPES[shape]}
            blocks.append({"id": f"{c[:2]}{i}", "color": c, "shape": shape, "pos": [x, y], "capacity": "auto"})
        if len(blocks) < len(keys) + a.extra:
            continue
        if not all(static_ok(SHAPES[b["shape"]], tuple(b["pos"]), walls) for b in blocks):
            continue
        if sum(1 for x in range(8) if (x, 0) not in occ) < 3:
            continue
        cid = f"{a.tag}_c{len(cands):02d}"
        cands.append({"id": cid, "destination": st["destination"], "name_ko": cid,
                      "physics": "gravity", "collect": "suction", "diagonal_needs_side_gap": False, "column_wake": True,
                      "landscape": {"puzzle": {"64": f"res://tests/art_staging/{a.tag}/{a.tag}_64.png",
                                               "128": f"res://tests/art_staging/{a.tag}/{a.tag}_128.png"},
                                    "palette": [{"key": k, "name_ko": k, "color": state["palette"][k]} for k in keys]},
                      "board": {"cols": 8, "rows": rows}, "walls": [list(w) for w in sorted(walls)], "blocks": blocks})
    path = os.path.join(STAGING, a.tag, f"{a.tag}_search_s{a.seed}.json")
    with open(path, "w", encoding="utf-8") as f:
        json.dump({"stages": cands}, f, ensure_ascii=False, indent=1)
    print(f"{len(cands)} candidates -> {path}; playing {a.runs} random runs each ...")
    if not a.skip_import:
        godot(["--import"], os.path.join(work, "search_import.log"))
    _, out = godot(["-s", "res://tests/compare_layouts.gd", "--", f"--extra=res://{path.replace(os.sep, '/')}",
                    f"--stages={','.join(c['id'] for c in cands)}", f"--runs={a.runs}", "--cap=400"],
                   os.path.join(work, f"search_s{a.seed}.log"))
    lay = tagged(out, "LAYOUT")
    rank = []
    for cid, L in lay.items():
        d = L.get("random_drags_min_med_max") or [0, 999, 0]
        clean = not L.get("not_cleared") and L.get("random_cleared") == L.get("random_runs")
        rank.append((not clean, abs(d[1] - a.target) if a.target else 0, cid, L.get("random_cleared"), L.get("not_cleared"), d))
    rank.sort()
    for r in rank[:10]:
        print(f"  {r[2]}: cleared {r[3]}/{a.runs} not_cleared {r[4]} drags {r[5]}")
    print(f"next: verify {a.tag} --layout={path}#<id> --runs=24 (only 24/24 with no dead end counts)")


def cmd_install(a):
    state = load_json(os.path.join(WORK, a.tag, "state.json"))
    ver = state.get("verify", {})
    if not ver.get("layout_reusable") and not a.force:
        sys.exit("not verified (run verify; it must report layout_reusable true) - or pass --force for a debug-only variant")
    dest, sid, name = state["destination"], state["stage"], state["name"]
    out = os.path.join("assets", "puzzles", dest)
    files = {r: os.path.join(out, f"{sid}_pop_{name}_{r}.png") for r in ("64", "128")}
    for p in files.values():
        if os.path.exists(p):
            sys.exit(f"{p} exists: choose another --name (existing puzzle assets are never overwritten)")
    shutil.copyfile(os.path.join(WORK, a.tag, "04_final_64.png"), files["64"])
    shutil.copyfile(os.path.join(WORK, a.tag, "04_final_128.png"), files["128"])
    fx = load_json(os.path.join(STAGING, a.tag, f"{a.tag}.json"))["stages"][0]
    _, _, v = stage_and_variant(sid, state["base_variant"])
    names = state["names_ko"]
    entry = {"subject_ko": state["subject_ko"], "_layout": f"{state['layout_from']} (Phase 2.4 pipeline, {a.tag})"}
    entry.update({k: fx[k] for k in ("physics", "collect", "diagonal_needs_side_gap", "column_wake") if k in fx})
    entry["puzzle"] = {r: "res://" + p.replace(os.sep, "/") for r, p in files.items()}
    entry["palette"] = [{"key": k, "name_ko": names[k], "color": state["palette"][k]} for k in state["palette"]]
    entry.update({k: fx[k] for k in ("board", "walls", "blocks")})
    print(f"copied {list(files.values())}")
    print(f"add to data/stages.json -> {sid}.puzzle_variants (keep the existing variants):")
    snippet = json.dumps({f"pop_{name}": entry}, ensure_ascii=False, indent="\t")
    with open(os.path.join(WORK, a.tag, "variant_snippet.json"), "w", encoding="utf-8") as f:
        f.write(snippet + "\n")
    print(snippet)
    print(f"(also saved as UTF-8: {WORK}/{a.tag}/variant_snippet.json)")
    if a.add_variant:
        add_variant(sid, f"pop_{name}", entry)
    print(f"to ship it: data/game_config.json puzzle_art.release.{sid} = \"pop_{name}\" "
          "(after a person has played it), then tests/test_puzzle_variants.gd and the autoplay runs.")


def _variant_text(vid, e, ind=TAB * 4):
    """One puzzle_variants entry in the compact style of data/stages.json."""
    j = lambda v: json.dumps(v, ensure_ascii=False)
    t = TAB
    out = [f'{ind}{j(vid)}: {{', f'{ind}{t}"subject_ko": {j(e["subject_ko"])},', f'{ind}{t}"_layout": {j(e["_layout"])},']
    out.append(f'{ind}{t}' + ", ".join(f'{j(k)}: {j(e[k])}' for k in ("physics", "collect", "diagonal_needs_side_gap", "column_wake") if k in e) + ",")
    out.append(f'{ind}{t}"puzzle": {{ "64": {j(e["puzzle"]["64"])}, "128": {j(e["puzzle"]["128"])} }},')
    out.append(f'{ind}{t}"palette": [')
    out.append(("," + NL).join(f'{ind}{t}{t}{{ "key": {j(p["key"])}, "name_ko": {j(p["name_ko"])}, "color": {j(p["color"])} }}' for p in e["palette"]))
    out.append(f'{ind}{t}],')
    out.append(f'{ind}{t}"board": {{ "cols": {e["board"]["cols"]}, "rows": {e["board"]["rows"]} }},')
    out.append(f'{ind}{t}"walls": [' + ", ".join(f"[{w[0]}, {w[1]}]" for w in e["walls"]) + "],")
    out.append(f'{ind}{t}"blocks": [')
    out.append(("," + NL).join(f'{ind}{t}{t}{{ "id": {j(b["id"])}, "color": {j(b["color"])}, "shape": {j(b["shape"])}, '
                              f'"pos": [{b["pos"][0]}, {b["pos"][1]}], "capacity": {j(b.get("capacity", "auto"))} }}' for b in e["blocks"]))
    out.append(f'{ind}{t}]')
    out.append(f'{ind}}}')
    return NL.join(out)


def add_variant(sid, vid, entry):
    """Appends `vid` to data/stages.json <sid>.puzzle_variants (text insert: the rest of the file
    keeps its formatting). Never touches release / game_config, never replaces a variant."""
    p = os.path.join("data", "stages.json")
    with open(p, encoding="utf-8") as f:
        s = f.read()
    i = s.index(f'"id": "{sid}",')
    k = s.index('"puzzle_variants": {', i)
    depth, j = 0, s.index("{", k)
    while True:
        if s[j] == "{":
            depth += 1
        elif s[j] == "}":
            depth -= 1
            if depth == 0:
                break
        j += 1
    if f'"{vid}":' in s[k:j]:
        sys.exit(f"{sid}: variant {vid} already in stages.json")
    m = s.rfind("}", k, j)  # end of the last entry
    s = s[:m + 1] + "," + NL + _variant_text(vid, entry) + s[m + 1:]
    json.loads(s)
    with open(p, "w", encoding="utf-8") as f:
        f.write(s)
    print(f"added {sid}.puzzle_variants.{vid} to data/stages.json (release selection unchanged)")


def cmd_analyze(a):
    """Constraint table of the current release art (for PUZZLE_ART_GUIDE.md)."""
    rel = load_json(os.path.join("data", "game_config.json"))["puzzle_art"]["release"]
    rows = []
    for sid, vid in rel.items():
        st, _, v = stage_and_variant(sid, vid)
        pal = palette_of(v)
        keys = list(pal)
        pal_rgb = [hexc(pal[k]) for k in keys]
        img = Image.open(v["puzzle"]["64"].replace("res://", ""))
        m = art_metrics(image_grid(img, pal_rgb), keys, pal_rgb, v["blocks"])
        rows.append({"stage": sid, "variant": vid, "subject": v.get("subject_ko"), "board": f"8x{v['board']['rows']}",
                     "walls": len(v.get("walls", [])), "blocks": len(v["blocks"]), "metrics": m})
        print(f"{sid:12s} {vid:16s} blocks {len(v['blocks']):2d} walls {len(v.get('walls', []))} "
              f"regions {m['regions_total']:3d} thin {m['thin_share']:.0%} small {m['small_region_share']:.1%} "
              f"maxshare {m['largest_color_share']:.0%} minDE {m['min_delta_e']} mincap {m['min_block_capacity_128']}")
        for k in keys:
            p = m["per_color"][k]
            bl = [b["id"] for b in v["blocks"] if b["color"] == k]
            print(f"    {k:8s} {p['color']} {p['share']:5.1%} grains {p['grains128']:5d} regions {p['regions']:2d} "
                  f"thin {p['thin_px']:3d}px blocks {bl} {'pale' if p['pale'] else ''}")
    if a.out:
        with open(a.out, "w", encoding="utf-8") as f:
            json.dump(rows, f, ensure_ascii=False, indent=1)


def main():
    if not os.path.exists(os.path.join("data", "stages.json")):
        sys.exit("run from the project root")
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    c = sub.add_parser("convert")
    c.add_argument("src")
    c.add_argument("--stage", required=True)
    c.add_argument("--name", required=True, help="new subject name, e.g. palm_v2 (asset: <stage>_pop_<name>_64.png)")
    c.add_argument("--variant", help="layout/palette base (default: the release variant)")
    c.add_argument("--palette", default="auto", help="auto | stage | key=#hex,... (same keys as the stage)")
    c.add_argument("--crop", help="x0,y0,x1,y1 in source pixels")
    c.add_argument("--bg", help="palette key for transparent source pixels")
    c.add_argument("--min-region", type=int, default=3, help="regions smaller than this (px at 64) are merged")
    c.add_argument("--protect", help="keys never merged away (e.g. small eyes/details that must stay)")
    c.add_argument("--layout", help="FIXTURE.json#ID: use another layout instead of the release one")
    c.add_argument("--subject", help="subject_ko for the new variant")
    c.add_argument("--remap", help="old:new,... palette key renames to reuse the release layout with a new subject")
    v = sub.add_parser("verify")
    v.add_argument("tag")
    v.add_argument("--runs", type=int, default=24)
    v.add_argument("--metric-runs", type=int, default=5)
    v.add_argument("--layout")
    v.add_argument("--skip-import", action="store_true", help="images already imported (parallel verifies)")
    s = sub.add_parser("search")
    s.add_argument("tag")
    s.add_argument("--n", type=int, default=16)
    s.add_argument("--rows", type=int, default=0)
    s.add_argument("--extra", type=int, default=1, help="second blocks for the biggest colors")
    s.add_argument("--walls", type=int, default=0)
    s.add_argument("--seed", type=int, default=1)
    s.add_argument("--runs", type=int, default=8)
    s.add_argument("--target", type=int, default=0, help="median drags wanted (difficulty)")
    s.add_argument("--skip-import", action="store_true")
    i = sub.add_parser("install")
    i.add_argument("tag")
    i.add_argument("--force", action="store_true")
    i.add_argument("--add-variant", action="store_true", help="also append the variant to data/stages.json")
    an = sub.add_parser("analyze")
    an.add_argument("--out")
    a = p.parse_args()
    {"convert": cmd_convert, "verify": cmd_verify, "search": cmd_search, "install": cmd_install, "analyze": cmd_analyze}[a.cmd](a)


if __name__ == "__main__":
    main()
