"""Pop Pixel puzzle art for all 12 stages (Phase 2.3).

Each picture is drawn on a 64x64 grid with 5 flat colors (no outlines, gradients or dithering)
and fills the whole canvas (the gravity sand engine needs no empty cells). Output per stage:
assets/puzzles/<destination>/<stage>_pop_<subject>_64.png and a nearest x2 _128.png
(one art pixel = 2x2 sand grains).

    python art_src/pop/make_pop_puzzles.py [--only=hawaii_02,...] [--preview=PATH]

Palettes here must match data/stages.json puzzle_variants (checked by
tests/test_puzzle_variants.gd through the sand counts). Phase 2.2 art (hawaii_01 palm / surf
with the white stripe) stays as made by make_hawaii_pop.py.
"""
import math
import os
import sys

from PIL import Image, ImageDraw

N = 64
OUT = os.path.join("assets", "puzzles")


def hexc(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


class Canvas:
    def __init__(self, bg):
        self.img = Image.new("RGB", (N, N), hexc(bg))
        self.d = ImageDraw.Draw(self.img)

    def rect(self, x0, y0, x1, y1, c):
        self.d.rectangle([x0, y0, x1, y1], fill=hexc(c))

    def ellipse(self, x0, y0, x1, y1, c):
        self.d.ellipse([x0, y0, x1, y1], fill=hexc(c))

    def disc(self, cx, cy, r, c):
        self.d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=hexc(c))

    def poly(self, pts, c):
        self.d.polygon([(float(x), float(y)) for x, y in pts], fill=hexc(c))

    def rrect(self, x0, y0, x1, y1, r, c):
        self.d.rounded_rectangle([x0, y0, x1, y1], radius=r, fill=hexc(c))

    def stroke(self, pts, r0, r1, c):
        n = len(pts) - 1
        for i, (x, y) in enumerate(pts):
            self.disc(x, y, r0 + (r1 - r0) * i / max(n, 1), c)

    def px(self, x, y, c):
        if 0 <= x < N and 0 <= y < N:
            self.img.putpixel((x, y), hexc(c))

    def fill_fn(self, fn, c):
        for y in range(N):
            for x in range(N):
                if fn(x + 0.5, y + 0.5):
                    self.img.putpixel((x, y), hexc(c))


def bez(p0, p1, p2, steps=50):
    return [((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0],
             (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1])
            for t in (i / steps for i in range(steps + 1))]


def leaf(cv, base, tip, width, c, bend=0.0):
    """Broad leaf: a filled lens from base to tip (width = max half width), optional bend."""
    bx, by = base
    tx, ty = tip
    L = math.hypot(tx - bx, ty - by)
    ux, uy = (tx - bx) / L, (ty - by) / L
    nx, ny = -uy, ux
    pts_l, pts_r = [], []
    for i in range(21):
        t = i / 20
        w = width * math.sin(math.pi * t) ** 0.8
        off = bend * math.sin(math.pi * t) * L
        cx, cy = bx + ux * L * t + nx * off, by + uy * L * t + ny * off
        pts_l.append((cx + nx * w, cy + ny * w))
        pts_r.append((cx - nx * w, cy - ny * w))
    cv.poly(pts_l + pts_r[::-1], c)


# ---------------------------------------------------------------- Hawaii

HAWAII = {"sky": "#6ec4fa", "sea": "#1f6bd6", "sand": "#ffd34e", "leaf": "#2fc05a", "trunk": "#a85a2c",
          "board": "#ff4f6a", "petal": "#ff4f8b"}


def surf_v2(stripe):
    """Phase 2.2 surfboard geometry with another stripe color (comparison of stripe options)."""
    P = HAWAII
    cv = Canvas(P["sky"])
    cv.disc(53, 9, 5.6, P["sand"])
    cv.rect(0, 36, N - 1, N - 1, P["sea"])
    cv.ellipse(3, 46, 61, 80, P["sand"])
    cx, cy, half_l, half_w = 29.0, 30.0, 26.0, 10.5
    ang = math.radians(14)
    ux, uy = math.sin(ang), -math.cos(ang)
    vx, vy = math.cos(ang), math.sin(ang)
    for y in range(N):
        for x in range(N):
            px_, py_ = x + 0.5 - cx, y + 0.5 - cy
            a = px_ * ux + py_ * uy
            b = px_ * vx + py_ * vy
            if abs(a) > half_l:
                continue
            t = a / half_l
            prof = math.sqrt(max(0.0, 1 - t * t)) if t > 0 else math.sqrt(max(0.0, 1 - (t * t) ** 2))
            if abs(b) <= half_w * prof:
                s = abs(b) <= 3.1 and -0.84 < t < 0.78
                cv.img.putpixel((x, y), hexc(stripe if s else P["board"]))
    cv.ellipse(3, 50, 61, 84, P["sand"])
    return cv


def palm_thick():
    """Palm tree with four broad leaves (Phase 2.2 feedback: thick, simple fronds)."""
    P = HAWAII
    cv = Canvas(P["sky"])
    cv.rect(0, 40, N - 1, N - 1, P["sea"])
    cv.poly([(0, 50), (20, 46), (44, 47), (64, 52), (64, 64), (0, 64)], P["sand"])
    cv.stroke(bez((40, 62), (42, 40), (30, 22)), 4.2, 3.0, P["trunk"])
    top = (30, 20)
    leaf(cv, top, (4, 26), 6.5, P["leaf"], bend=-0.12)
    leaf(cv, top, (10, 6), 6.0, P["leaf"], bend=0.10)
    leaf(cv, top, (48, 5), 6.0, P["leaf"], bend=-0.10)
    leaf(cv, top, (58, 25), 6.5, P["leaf"], bend=0.12)
    cv.disc(top[0], top[1] - 1, 5.5, P["leaf"])
    for cx, cy in ((26.5, 24.5), (33.5, 24.5)):
        cv.disc(cx, cy, 3.2, P["trunk"])
    return cv


def hibiscus():
    P = {"sky": "#6ec4fa", "sea": "#1f6bd6", "petal": "#ff4f8b", "leaf": "#2fc05a", "center": "#ffd34e"}
    cv = Canvas(P["sky"])
    cv.rect(0, 34, N - 1, N - 1, P["sea"])
    leaf(cv, (30, 40), (4, 60), 9, P["leaf"], bend=0.08)
    leaf(cv, (34, 40), (62, 58), 9, P["leaf"], bend=-0.08)
    cx, cy = 31, 31
    for k in range(5):
        a = math.radians(-90 + k * 72 + 10)
        cv.disc(cx + math.cos(a) * 12, cy + math.sin(a) * 12, 11.5, P["petal"])
    cv.disc(cx, cy, 12, P["petal"])
    # Stamen: one thick column out to the upper right, ending in a round tip.
    cv.stroke(bez((cx, cy), (cx + 6, cy - 6), (cx + 13, cy - 13)), 2.2, 2.2, P["center"])
    cv.disc(cx + 14, cy - 14, 3.6, P["center"])
    cv.disc(cx, cy, 4.2, P["center"])
    return cv, P


# ---------------------------------------------------------------- Fuji

def blossom_tree():
    P = {"sky": "#74c0fc", "blossom": "#ff9cc6", "trunk": "#8a5a3c", "grass": "#5cc95a", "path": "#f6d98b"}
    cv = Canvas(P["sky"])
    cv.rect(0, 46, N - 1, N - 1, P["grass"])
    cv.poly([(26, 46), (38, 46), (56, 64), (8, 64)], P["path"])
    cv.stroke(bez((30, 52), (29, 40), (31, 28)), 5.0, 3.6, P["trunk"])
    cv.stroke(bez((31, 36), (22, 32), (15, 26)), 2.8, 2.2, P["trunk"])
    cv.stroke(bez((31, 34), (40, 30), (47, 24)), 2.8, 2.2, P["trunk"])
    for x, y, r in ((18, 20, 11), (32, 14, 12), (46, 19, 11), (24, 27, 9), (40, 27, 9), (32, 24, 8)):
        cv.disc(x, y, r, P["blossom"])
    return cv, P


def pagoda():
    P = {"sky": "#74c0fc", "roof": "#3b4378", "body": "#e8453c", "gold": "#ffc93c", "blossom": "#ff9cc6"}
    cv = Canvas(P["sky"])
    cx = 32
    cv.rect(cx - 2.5, 2, cx + 2.5, 14, P["gold"])
    for y in (6, 10):
        cv.rect(cx - 5, y, cx + 5, y + 1.5, P["gold"])
    cv.disc(cx, 2.5, 3.5, P["gold"])
    tiers = [(15, 8, 13), (27, 11, 17), (39, 14, 21)]  # roof y, body half width, roof half width
    for i, (ry, bw, rw) in enumerate(tiers):
        cv.rect(cx - bw, ry + 2, cx + bw, ry + 10, P["body"])
        cv.poly([(cx - rw - 3, ry + 3), (cx - rw + 2, ry - 1), (cx + rw - 2, ry - 1), (cx + rw + 3, ry + 3),
                 (cx + rw - 1, ry + 4), (cx - rw + 1, ry + 4)], P["roof"])
        cv.poly([(cx - bw + 2, ry - 1), (cx, ry - 4), (cx + bw - 2, ry - 1)], P["roof"])
    cv.rect(cx - 16, 51, cx + 16, 56, P["body"])
    for i, (ry, bw, rw) in enumerate(tiers):
        cv.rect(cx - 3, ry + 4, cx + 3, ry + 10, P["gold"])
    for x, y, r in ((6, 56, 10), (18, 61, 8), (58, 55, 10), (46, 61, 8), (32, 63, 6), (-2, 44, 8), (66, 44, 8)):
        cv.disc(x, y, r, P["blossom"])
    return cv, P


def fuji():
    P = {"sky": "#ffc58a", "sun": "#ff5a4a", "mountain": "#3d6fd1", "snow": "#ffffff", "lake": "#22b5a8"}
    cv = Canvas(P["sky"])
    cv.disc(50, 13, 9, P["sun"])
    cv.poly([(-8, 50), (25, 12), (39, 12), (72, 50)], P["mountain"])
    cv.poly([(25, 12), (39, 12), (50, 25), (44, 24), (39, 30), (33, 25), (27, 31), (21, 25), (14, 26)], P["snow"])
    cv.rect(0, 48, N - 1, N - 1, P["lake"])
    return cv, P


# ---------------------------------------------------------------- London

def phone_booth():
    P = {"sky": "#9b8cf5", "booth": "#e53935", "window": "#ffe082", "street": "#5f6785", "hedge": "#3fae6a"}
    cv = Canvas(P["sky"])
    cv.disc(52, 12, 6, P["window"])
    cv.rect(0, 38, N - 1, 52, P["hedge"])
    for x in range(-4, 70, 12):
        cv.disc(x, 38, 6, P["hedge"])
    cv.rect(0, 52, N - 1, N - 1, P["street"])
    cv.rrect(19, 10, 45, 58, 3, P["booth"])
    cv.ellipse(19, 5, 45, 17, P["booth"])
    cv.rect(17, 56, 47, 60, P["booth"])
    for row in range(3):
        y = 22 + row * 10
        cv.rect(22, y, 30, y + 7, P["window"])
        cv.rect(34, y, 42, y + 7, P["window"])
    cv.rect(23, 14, 41, 17, P["window"])
    return cv, P


def bus():
    P = {"sky": "#8ccaff", "bus": "#e53935", "window": "#fff1b0", "dark": "#262a3f", "road": "#6f7590"}
    cv = Canvas(P["sky"])
    cv.rect(0, 50, N - 1, N - 1, P["road"])
    cv.rrect(4, 12, 60, 52, 5, P["bus"])
    cv.rect(8, 17, 56, 26, P["window"])
    cv.rect(8, 32, 40, 41, P["window"])
    cv.rect(46, 32, 56, 47, P["window"])
    cv.rect(4, 28, 60, 29, P["bus"])
    for x in (16, 47):
        cv.disc(x, 52, 6, P["dark"])
    return cv, P


def big_ben():
    P = {"night": "#5b4bb3", "tower": "#e9b86a", "clock": "#fff1c2", "roof": "#252a55", "river": "#2a9d8f"}
    cv = Canvas(P["night"])
    cv.disc(12, 12, 5, P["clock"])
    cv.rect(0, 52, N - 1, N - 1, P["river"])
    cx = 34
    cv.rect(cx - 10, 26, cx + 10, 54, P["tower"])
    cv.rect(cx - 12, 14, cx + 12, 27, P["tower"])
    cv.disc(cx, 20.5, 8.5, P["clock"])
    cv.rect(cx - 1, 14, cx + 1, 21, P["roof"])
    cv.rect(cx - 1, 19, cx + 5, 21, P["roof"])
    cv.poly([(cx - 12, 14), (cx, 1), (cx + 12, 14)], P["roof"])
    for y in (32, 40):
        cv.rect(cx - 6, y, cx - 3, y + 5, P["roof"])
        cv.rect(cx + 3, y, cx + 6, y + 5, P["roof"])
    return cv, P


# ---------------------------------------------------------------- Gyeongju

def temple_gate():
    P = {"sky": "#b9a4f5", "roof": "#3e4373", "band": "#2fae86", "pillar": "#d94a3a", "stone": "#efdcb8"}
    cv = Canvas(P["sky"])
    cv.rect(0, 46, N - 1, N - 1, P["stone"])
    for k in range(4):
        cv.rect(14 - k * 3, 46 + k * 4, 50 + k * 3, 49 + k * 4, P["stone"])
    cv.rect(13, 26, 51, 46, P["pillar"])
    cv.rect(20, 32, 28, 46, P["sky"])
    cv.rect(36, 32, 44, 46, P["sky"])
    cv.rect(10, 22, 54, 28, P["band"])
    curve = [(2, 18), (8, 22), (32, 21), (56, 22), (62, 18), (60, 24), (32, 24), (4, 24)]
    cv.poly([(-2, 14), (8, 19), (32, 18), (56, 19), (66, 14), (62, 24), (32, 25), (2, 24)], P["roof"])
    cv.poly([(12, 18), (20, 8), (44, 8), (52, 18)], P["roof"])
    return cv, P


def cheomseongdae():
    P = {"sky": "#7cc8ff", "stone": "#e8b062", "dark": "#5a3d46", "grass": "#7ccf5a", "blossom": "#ff9cc6"}
    cv = Canvas(P["sky"])
    cv.rect(0, 50, N - 1, N - 1, P["grass"])
    for x, y, r in ((6, 44, 9), (58, 44, 9), (-2, 36, 7), (66, 36, 7)):
        cv.disc(x, y, r, P["blossom"])
    cx = 32

    def bottle(x, y):
        if y < 12 or y > 56:
            return False
        t = (y - 12) / 44.0
        hw = 7.5 + 9.5 * t ** 1.6
        return abs(x - cx) <= hw

    cv.fill_fn(bottle, P["stone"])
    cv.rect(cx - 10, 7, cx + 10, 12, P["dark"])
    cv.rect(cx - 7, 10, cx + 7, 12, P["stone"])
    cv.rect(cx - 4, 30, cx + 4, 37, P["dark"])
    cv.rect(cx - 20, 55, cx + 20, 58, P["dark"])
    return cv, P


def crown():
    P = {"night": "#2f3270", "gold": "#ffcf3a", "jade": "#2fd197", "cushion": "#d6455a", "pond": "#9f8cf0"}
    cv = Canvas(P["night"])
    cv.rect(0, 50, N - 1, N - 1, P["pond"])
    cv.rrect(6, 44, 58, 56, 5, P["cushion"])
    cv.rect(12, 34, 52, 44, P["gold"])
    # Three "出"-shaped uprights and two antler-like side posts, all thick.
    for cx in (20, 32, 44):
        cv.rect(cx - 2, 10, cx + 2, 34, P["gold"])
        for y in (14, 22):
            cv.rect(cx - 6, y, cx + 6, y + 3, P["gold"])
            cv.rect(cx - 6, y - 4, cx - 4, y + 3, P["gold"])
            cv.rect(cx + 4, y - 4, cx + 6, y + 3, P["gold"])
        cv.disc(cx, 8, 3, P["gold"])
    for cx, d in ((10, -1), (54, 1)):
        cv.stroke(bez((cx, 34), (cx + d * 2, 24), (cx + d * 6, 16)), 2.2, 2.0, P["gold"])
    # Jade beads (gogok) on the band and uprights.
    for x, y in ((16, 39), (26, 39), (38, 39), (48, 39), (20, 27), (44, 27), (32, 27)):
        cv.disc(x, y, 3.6, P["jade"])
    return cv, P


# ---------------------------------------------------------------- outputs

STAGES = [
    ("hawaii", "hawaii_02", "palm", palm_thick, {k: HAWAII[k] for k in ("sky", "sea", "sand", "leaf", "trunk")}),
    ("hawaii", "hawaii_03", "hibiscus", None, None),
    ("fuji", "fuji_01", "blossom", None, None),
    ("fuji", "fuji_02", "pagoda", None, None),
    ("fuji", "fuji_03", "fuji", None, None),
    ("london", "london_01", "booth", None, None),
    ("london", "london_02", "bus", None, None),
    ("london", "london_03", "bigben", None, None),
    ("gyeongju", "gyeongju_01", "gate", None, None),
    ("gyeongju", "gyeongju_02", "cheomseongdae", None, None),
    ("gyeongju", "gyeongju_03", "crown", None, None),
]
FUNCS = {"hibiscus": hibiscus, "blossom": blossom_tree, "pagoda": pagoda, "fuji": fuji, "booth": phone_booth,
         "bus": bus, "bigben": big_ben, "gate": temple_gate, "cheomseongdae": cheomseongdae, "crown": crown}
STRIPES = {"cream": "#fff0b3", "mint": "#4fe3b5", "purple": "#8b5cf6"}


def build(dest, sid, name, fn, pal):
    if fn is None:
        cv, pal = FUNCS[name]()
    else:
        cv = fn()
    return cv.img, pal


def save(img, dest, stem, pal):
    out = os.path.join(OUT, dest)
    os.makedirs(out, exist_ok=True)
    used = set(img.getdata())
    allowed = {hexc(c) for c in pal.values()}
    assert used <= allowed, (stem, used - allowed)
    missing = allowed - used
    assert not missing, (stem, "unused colors", missing)
    img.save(os.path.join(out, f"{stem}_64.png"))
    img.resize((N * 2, N * 2), Image.NEAREST).save(os.path.join(out, f"{stem}_128.png"))
    data = list(img.getdata())
    print(stem, {k: data.count(hexc(c)) * 4 for k, c in pal.items()})


if __name__ == "__main__":
    only = None
    preview = None
    for a in sys.argv[1:]:
        if a.startswith("--only="):
            only = set(a[7:].split(","))
        elif a.startswith("--preview="):
            preview = a[10:]
    shots = []
    for dest, sid, name, fn, pal in STAGES:
        if only and sid not in only:
            continue
        img, pal = build(dest, sid, name, fn, pal)
        save(img, dest, f"{sid}_pop_{name}", pal)
        shots.append(img)
    if not only or "hawaii_01" in only:
        for key, col in STRIPES.items():
            pal = {"sky": HAWAII["sky"], "sea": HAWAII["sea"], "sand": HAWAII["sand"], "board": HAWAII["board"], "stripe": col}
            img = surf_v2(col).img
            save(img, "hawaii", f"hawaii_01_pop_surf_{key}", pal)
            shots.append(img)
    if preview:
        cols = 6
        rows = (len(shots) + cols - 1) // cols
        sheet = Image.new("RGB", (cols * 200, rows * 200), (255, 255, 255))
        for i, im in enumerate(shots):
            sheet.paste(im.resize((192, 192), Image.NEAREST), ((i % cols) * 200, (i // cols) * 200))
        sheet.save(preview)
