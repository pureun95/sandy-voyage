"""Phase 2.5 (STEP 1): release-candidate Pop Pixel puzzle art for all 12 stages, drawn in code.

Shapes are drawn on a 4x canvas (256x256, smooth polygons / curves) and reduced to the 64x64 grid
by majority vote per cell (art_src/pop/puzzle_art_pipeline.py: no blended colors), then small
regions are merged (pipeline cleanup). Exactly 5 flat colors, full canvas.

    python art_src/pop/make_pop_v2.py [--only=hawaii_01,...] [--sheet=PATH]

Writes art_src/pop/sources/<stage>/<stage>_<subject>_v2.png (64x64 source for the pipeline) and
art_src/pop/sources/<stage>/<stage>_<subject>_v2.json (palette, Korean color names, notes).
The pipeline (convert / verify / install) turns them into staged levels and assets; nothing here
touches assets/, data/ or the release selection.
"""
import json
import math
import os
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import puzzle_art_pipeline as P  # noqa: E402

N = 64
K = 4  # supersampling
SRC = os.path.join("art_src", "pop", "sources")


class C:
    def __init__(self, keys, bg):
        self.keys = list(keys)
        self.k = {k: i for i, k in enumerate(self.keys)}
        self.im = Image.new("L", (N * K, N * K), self.k[bg])
        self.d = ImageDraw.Draw(self.im)

    def _p(self, pts):
        return [(x * K, y * K) for x, y in pts]

    def poly(self, pts, c):
        self.d.polygon(self._p(pts), fill=self.k[c])

    def rect(self, x0, y0, x1, y1, c):
        self.d.rectangle([x0 * K, y0 * K, x1 * K - 1, y1 * K - 1], fill=self.k[c])

    def ell(self, cx, cy, rx, ry, c):
        self.d.ellipse([(cx - rx) * K, (cy - ry) * K, (cx + rx) * K - 1, (cy + ry) * K - 1], fill=self.k[c])

    def disc(self, cx, cy, r, c):
        self.ell(cx, cy, r, r, c)

    def rrect(self, x0, y0, x1, y1, r, c):
        self.d.rounded_rectangle([x0 * K, y0 * K, x1 * K - 1, y1 * K - 1], radius=r * K, fill=self.k[c])

    def line(self, pts, w, c):
        """Thick polyline (w in grid px), round joints."""
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            L = math.hypot(x1 - x0, y1 - y0) or 1
            nx, ny = -(y1 - y0) / L * w / 2, (x1 - x0) / L * w / 2
            self.poly([(x0 + nx, y0 + ny), (x1 + nx, y1 + ny), (x1 - nx, y1 - ny), (x0 - nx, y0 - ny)], c)
        for x, y in pts:
            self.disc(x, y, w / 2, c)

    def fn(self, f, c):
        px = self.im.load()
        for y in range(N * K):
            for x in range(N * K):
                if f((x + 0.5) / K, (y + 0.5) / K):
                    px[x, y] = self.k[c]

    def grid(self):
        """Majority vote per 4x4 cell."""
        px = self.im.load()
        g = []
        for cy in range(N):
            for cx in range(N):
                v = [0] * len(self.keys)
                for y in range(cy * K, cy * K + K):
                    for x in range(cx * K, cx * K + K):
                        v[px[x, y]] += 1
                g.append(v.index(max(v)))
        return g


def bez(p0, p1, p2, n=24):
    return [((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0],
             (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1]) for t in (i / n for i in range(n + 1))]


def frond(c, p0, p1, p2, width, col, teeth=0, depth=0.45):
    """Curved leaf along a quadratic curve; optional leaflet notches on both sides."""
    pts = bez(p0, p1, p2, 40)
    left, right = [], []
    for i, (x, y) in enumerate(pts):
        t = i / (len(pts) - 1)
        j = min(i + 1, len(pts) - 1)
        k = max(i - 1, 0)
        dx, dy = pts[j][0] - pts[k][0], pts[j][1] - pts[k][1]
        L = math.hypot(dx, dy) or 1
        nx, ny = -dy / L, dx / L
        w = width * math.sin(math.pi * min(1.0, t * 1.15)) ** 0.7 if t < 0.87 else width * max(0.0, (1 - t) / 0.13) * 0.55
        if teeth:
            saw = (t * teeth) % 1.0
            w *= 1 - depth * saw
        left.append((x + nx * w, y + ny * w))
        right.append((x - nx * w, y - ny * w))
    c.poly(left + right[::-1], col)


# ------------------------------------------------------------------ designs
# Each returns (canvas, palette {key: hex}, names {key: Korean}, subject, subject_ko, note).

def surf():
    pal = {"sky": "#74ccfb", "sea": "#2a72dc", "sand": "#ffd45a", "board": "#ff5a72", "stripe": "#4fe3b5"}
    c = C(pal, "sky")
    c.disc(51, 11, 7, "sand")
    c.rect(0, 34, 64, 64, "sea")
    for x in range(-6, 72, 13):
        c.ell(x + 6, 34.5, 7.5, 3.2, "sea")
    for x, y in ((8, 41), (50, 44), (18, 48)):  # foam curls
        c.ell(x, y, 5, 1.6, "stripe")
    cx, cy, half, W = 31.0, 31.5, 28.5, 10.8
    a = math.radians(11)
    ux, uy = math.sin(a), -math.cos(a)
    vx, vy = math.cos(a), math.sin(a)

    def board(x, y, part):
        px_, py_ = x - cx, y - cy
        t = (px_ * ux + py_ * uy) / half
        b = px_ * vx + py_ * vy
        if abs(t) > 1:
            return False
        prof = math.sqrt(max(0.0, 1 - t * t)) ** 0.9 if t > 0 else (1 - abs(t) ** 3.2) ** 0.5
        w = W * prof
        if abs(b) > w:
            return False
        if part == "board":
            return True
        stringer = abs(b) <= 1.7 and -0.92 < t < 0.9
        band = 0.40 < t < 0.53 or -0.47 < t < -0.38
        return stringer or band
    c.fn(lambda x, y: board(x, y, "board"), "board")
    c.fn(lambda x, y: board(x, y, "stripe"), "stripe")
    c.ell(33, 74, 27, 22, "sand")
    c.ell(14, 66, 12, 8, "sand")
    return c, pal, {"sky": "하늘", "sea": "바다", "sand": "모래·해", "board": "서핑보드", "stripe": "줄무늬·물보라"}, \
        "surf", "서핑보드", "곡선 보드(뾰족한 노즈, 둥근 테일), 중앙 스트링거 + 두 줄 밴드, 물결 바다와 물보라"


def palm():
    pal = {"sky": "#74ccfb", "sea": "#2a72dc", "sand": "#ffd45a", "leaf": "#33c25e", "trunk": "#a55a30"}
    c = C(pal, "sky")
    c.disc(53, 9, 5.5, "sand")
    c.rect(0, 42, 64, 64, "sea")
    for x in range(-6, 72, 13):
        c.ell(x + 6, 42.5, 7.5, 2.6, "sea")
    c.ell(30, 72, 40, 19, "sand")
    trunk = bez((37, 60), (41, 38), (28, 20), 30)
    for i, (x, y) in enumerate(trunk):
        c.disc(x, y, 4.4 - 1.6 * i / len(trunk), "trunk")
    for x, y in ((37.5, 55), (39, 47), (38.5, 39), (36, 32)):  # trunk rings bulge
        c.ell(x, y, 4.9, 1.7, "trunk")
    crown = (28, 18)
    for p1, p2, w in (((16, 8), (2, 26), 6.4), ((18, 0), (3, 6), 5.6), ((36, -1), (49, 5), 5.6),
                      ((42, 8), (59, 24), 6.4), ((36, 18), (47, 37), 5.6), ((19, 18), (12, 37), 5.6)):
        frond(c, crown, p1, p2, w, "leaf", teeth=3, depth=0.45)
    for x, y in ((25, 21.5), (30.5, 22.5), (27.5, 25.5)):
        c.disc(x, y, 3.2, "trunk")
    return c, pal, {"sky": "하늘", "sea": "바다", "sand": "모래·해", "leaf": "야자잎", "trunk": "줄기·코코넛"}, \
        "palm", "야자수", "휘어진 줄기와 마디, 넓게 늘어진 잎 7장(굵은 갈래), 코코넛 3개, 작은 섬"


def hibiscus():
    pal = {"sky": "#74ccfb", "sea": "#2a72dc", "petal": "#ff4f86", "leaf": "#33c25e", "center": "#ffd45a"}
    c = C(pal, "sky")
    c.rect(0, 47, 64, 64, "sea")
    for x in range(-6, 72, 13):
        c.ell(x + 6, 47.5, 7.5, 2.4, "sea")
    frond(c, (28, 40), (6, 40), (-2, 62), 11, "leaf", teeth=3, depth=0.2)
    frond(c, (36, 40), (58, 38), (66, 60), 11, "leaf", teeth=3, depth=0.2)
    frond(c, (26, 26), (10, 8), (0, 6), 8, "leaf", teeth=2, depth=0.2)
    cx, cy = 31.0, 29.0
    for i in range(5):
        a = math.radians(-90 + 72 * i + 10)
        c.disc(cx + math.cos(a) * 11.5, cy + math.sin(a) * 11.5, 12.4, "petal")
        for d in (-0.42, 0, 0.42):
            c.disc(cx + math.cos(a + d) * 21.2, cy + math.sin(a + d) * 21.2, 3.6, "petal")
    c.disc(cx, cy, 11, "petal")
    c.disc(cx, cy, 6.4, "center")
    for i in range(5):  # throat streaks between petals
        a = math.radians(-90 + 72 * i + 46)
        c.line([(cx, cy), (cx + math.cos(a) * 10.5, cy + math.sin(a) * 10.5)], 2.4, "center")
    c.line([(cx, cy), (cx + 9, cy - 8), (cx + 14, cy - 13)], 3.2, "center")
    for x, y in ((cx + 15, cy - 16), (cx + 18.5, cy - 12.5), (cx + 12, cy - 17.5)):
        c.disc(x, y, 2.6, "center")
    return c, pal, {"sky": "하늘", "sea": "바다", "petal": "꽃잎", "leaf": "잎", "center": "꽃술"}, \
        "hibiscus", "히비스커스", "주름진 넓은 꽃잎 5장과 꽃잎 사이 노란 줄무늬, 굵은 암술대와 꽃밥, 큰 잎 3장"


def blossom():
    pal = {"sky": "#7cc6fc", "blossom": "#ff9cc8", "trunk": "#8a573a", "grass": "#5fc85c", "path": "#f8dc8e"}
    c = C(pal, "sky")
    c.ell(12, 62, 30, 16, "grass")
    c.ell(54, 60, 30, 15, "grass")
    c.rect(0, 52, 64, 64, "grass")
    c.poly([(18, 64), (46, 64), (36, 49), (28, 49)], "path")
    c.poly([(29, 50), (35, 50), (33.5, 45), (30.5, 45)], "path")
    c.line([(32, 48), (31.5, 40), (32.5, 33)], 6.6, "trunk")
    c.line([(32, 40), (23, 30), (17, 26)], 3.4, "trunk")
    c.line([(32.5, 38), (42, 29), (48, 26)], 3.4, "trunk")
    for x, y, r in ((17, 23, 10), (27, 13, 11), (39, 12, 11), (49, 21, 10.5), (32, 21, 12), (21, 30, 8),
                    (44, 29, 8), (10, 30, 6.5), (55, 30, 6), (32, 6, 7), (6, 20, 5), (58, 15, 5.5)):
        c.disc(x, y, r, "blossom")
    c.line([(28, 33), (24, 30)], 3, "trunk")
    c.line([(37, 32), (41, 29)], 3, "trunk")
    for x, y in ((12, 46), (52, 46), (8, 56), (57, 57)):  # petal drifts on the grass
        c.ell(x, y, 4.2, 1.9, "blossom")
    return c, pal, {"sky": "하늘", "blossom": "벚꽃", "trunk": "줄기", "grass": "잔디", "path": "꽃길"}, \
        "blossom", "벚꽃나무", "구름처럼 풍성한 꽃송이 수관, Y자 가지, 언덕과 원근 꽃길, 떨어진 꽃잎 더미"


def pagoda():
    pal = {"sky": "#7cc6fc", "roof": "#3a4178", "body": "#e8463c", "gold": "#ffc93c", "blossom": "#ff9cc8"}
    c = C(pal, "sky")
    for x, y, r in ((3, 48, 12), (13, 58, 10), (61, 48, 12), (51, 59, 10), (-2, 33, 9), (66, 33, 9), (-1, 18, 7), (65, 18, 7)):
        c.disc(x, y, r, "blossom")
    c.rect(0, 58, 64, 64, "blossom")
    c.ell(32, 60, 24, 5, "blossom")  # blossom bank the pagoda stands on
    cx = 32
    tiers = [(50, 26, 8.0), (42, 23.5, 7.2), (34.5, 21, 6.5), (27.5, 18.5, 5.8), (21, 16, 5.2)]
    for i, (yb, half, bw) in enumerate(tiers):
        c.rect(cx - bw, yb - 5, cx + bw, yb + 5, "body")
        if i == 0:
            c.rect(cx - 2.2, yb - 1, cx + 2.2, yb + 5, "gold")  # door
        c.rect(cx - bw - 1.5, yb + 3, cx + bw + 1.5, yb + 5.2, "gold")
        yt = yb - 6.5
        c.poly([(cx - half * 0.55, yt - 1.5), (cx + half * 0.55, yt - 1.5), (cx + half - 1, yt + 1.6),
                (cx + half + 1.4, yt - 0.6), (cx + half + 0.6, yt + 3.2), (cx - half - 0.6, yt + 3.2),
                (cx - half - 1.4, yt - 0.6), (cx - half + 1, yt + 1.6)], "roof")
    c.rect(cx - 1.4, 2.5, cx + 1.4, 13.5, "gold")
    for y in (5.5, 9):
        c.rect(cx - 3.6, y, cx + 3.6, y + 2.2, "gold")
    c.disc(cx, 2.6, 2.6, "gold")
    return c, pal, {"sky": "하늘", "roof": "지붕", "body": "탑 몸체", "gold": "금장식", "blossom": "벚꽃"}, \
        "pagoda", "오층탑", "위로 갈수록 줄어드는 5층 지붕과 들린 처마, 층마다 금색 난간, 금색 문, 상륜(기둥·고리·보주), 벚꽃 액자"


def fuji():
    pal = {"sky": "#ffc58a", "sun": "#ff5a4a", "mountain": "#3d6fd1", "snow": "#ffffff", "lake": "#22b5a8"}
    c = C(pal, "sky")
    c.disc(49, 15, 8.5, "sun")

    def half_w(y):
        t = (y - 13) / 33.0
        return 6 + 30 * max(0.0, t) ** 1.45
    c.fn(lambda x, y: 13 <= y <= 47 and abs(x - 32) <= half_w(y), "mountain")

    def snow(x, y):
        if not (12.5 <= y <= 30) or abs(x - 32) > half_w(y):
            return False
        edge = 23 + 4.2 * math.cos((x - 32) * 0.62) + (2.2 if abs(x - 32) < 4 else 0)
        return y <= edge
    c.fn(snow, "snow")
    c.rect(0, 46, 64, 64, "lake")
    # reflection: shorter upside-down mountain, broken by two ripple bands
    c.fn(lambda x, y: 46 <= y <= 60 and abs(x - 32) <= half_w(13 + (60 - y) * 2.2) - 1 and int(y) not in (52, 53, 57),
         "mountain")
    for x, y in ((12, 34), (50, 37)):  # small clouds
        c.ell(x, y, 6.5, 2.4, "snow")
        c.ell(x + 2.5, y - 1.8, 3.5, 2.2, "snow")
    return c, pal, {"sky": "하늘", "sun": "해", "mountain": "산", "snow": "눈·구름", "lake": "호수"}, \
        "fuji", "후지산", "오목한 능선, 물결 같은 설선, 해, 작은 구름 2개, 호수 반영(잔물결)"


def eye():
    pal = {"sky": "#ffb38f", "wheel": "#f6f0ff", "pod": "#4a3d9c", "river": "#4fb6e8", "bridge": "#3fae7f"}
    c = C(pal, "sky")
    for x0, x1, y in ((0, 9, 37), (8, 14, 32), (13, 22, 39), (44, 50, 35), (49, 58, 40), (57, 64, 34)):
        c.rect(x0, y, x1, 50, "pod")
    for x in (11, 47, 60.5):
        c.poly([(x - 2.6, 33), (x + 2.6, 33), (x, 26)], "pod")
    cx, cy, R = 33.0, 24.5, 20.5
    c.line([(cx, cy), (21, 49)], 3.2, "wheel")
    c.line([(cx, cy), (28.5, 49)], 3.2, "wheel")
    for i in range(8):
        a = math.radians(i * 45 + 22.5)
        c.line([(cx, cy), (cx + math.cos(a) * R, cy + math.sin(a) * R)], 2.6, "wheel")
    c.fn(lambda x, y: R - 1.9 <= math.hypot(x - cx, y - cy) <= R + 1.9, "wheel")
    c.disc(cx, cy, 4.2, "wheel")
    c.disc(cx, cy, 1.9, "pod")
    for i in range(12):
        a = math.radians(i * 30)
        c.ell(cx + math.cos(a) * (R + 2.4), cy + math.sin(a) * (R + 2.4), 2.7, 2.2, "pod")
    c.rect(0, 48, 64, 64, "river")
    c.rect(0, 47, 64, 59, "bridge")  # deck + spandrels
    for x in range(-6, 70, 16):
        c.ell(x + 8, 61, 6.4, 7.2, "river")  # arches
    for x in (3, 19, 35, 51):  # lamp posts
        c.rect(x, 42.5, x + 2, 47, "bridge")
        c.disc(x + 1, 42, 1.7, "wheel")
    return c, pal, {"sky": "노을 하늘", "wheel": "관람차", "pod": "캡슐·도시", "river": "템스강", "bridge": "다리"}, \
        "eye", "런던아이", "굵은 림 + 바퀴살 8개 + A자 다리, 캡슐 12개, 웨스트민스터 스카이라인, 초록 다리 아치와 가로등"


def bus():
    pal = {"sky": "#8ccaff", "bus": "#e53935", "window": "#fff1b0", "dark": "#262a3f", "road": "#6f7590"}
    c = C(pal, "sky")
    for x0, x1, y in ((0, 12, 14), (11, 22, 8), (40, 52, 11), (51, 64, 16)):  # buildings
        c.rect(x0, y, x1, 56, "road")
    c.rect(0, 54, 64, 64, "road")
    for x in (4, 22, 40, 58):
        c.rect(x, 60, x + 7, 62, "window")
    # body
    c.rrect(3, 12, 61, 55, 4, "bus")
    c.ell(54, 16, 7.5, 6, "bus")
    c.rrect(48, 12, 61, 30, 6, "bus")
    c.rect(3, 30.5, 61, 33, "window")  # between-deck band
    for x in range(6, 52, 9):  # upper deck windows
        c.rrect(x, 16, x + 7, 27, 1.5, "window")
    c.rrect(52, 16, 59, 27, 2.5, "window")
    for x in range(14, 52, 9):  # lower deck windows
        c.rrect(x, 36, x + 7, 44, 1.5, "window")
    c.rrect(52, 36, 59, 44, 1.5, "window")
    c.rect(4, 35, 11, 52, "dark")  # rear open platform
    c.rect(7, 35, 8.8, 52, "window")  # pole
    c.rect(3, 47, 61, 49, "dark")  # bumper line
    c.rrect(52.5, 13, 58.5, 15.6, 1, "dark")  # destination blind
    c.disc(58.5, 50.5, 1.8, "window")  # headlight
    for x in (18, 47):
        c.disc(x, 55, 6.2, "dark")
        c.disc(x, 55, 2.6, "window")
    return c, pal, {"sky": "하늘", "bus": "버스", "window": "창·불빛", "dark": "바퀴", "road": "도로·건물"}, \
        "bus", "이층버스", "루트마스터: 둥근 앞부분, 2층 창 6개·1층 창 5개, 데크 사이 크림 띠, 뒤 승강장과 봉, 행선지판, 휠캡"


def bigben():
    pal = {"night": "#5b4bb3", "tower": "#e8a64e", "clock": "#fff6dc", "roof": "#252a55", "river": "#2a9d8f"}
    c = C(pal, "night")
    c.disc(10, 10, 5.5, "clock")
    c.disc(12.8, 8.3, 4.4, "night")  # crescent
    for x0, x1, y in ((0, 19, 36), (45, 64, 36)):
        c.rect(x0, y, x1, 54, "roof")
    for x in (2, 8, 14, 47, 53, 59):
        c.rect(x, 31, x + 3, 36, "roof")
        c.poly([(x - 0.6, 31), (x + 3.6, 31), (x + 1.5, 26.5)], "roof")
    for x in (2, 6.5, 11, 15, 47, 51, 55.5, 60):
        c.rect(x, 40, x + 2, 47, "clock")
    c.rect(23, 30, 41, 54, "tower")
    for x in (26, 30.8, 35.6):
        c.rect(x, 34, x + 2.2, 51, "roof")
    c.rect(21, 15, 43, 31, "tower")
    c.disc(32, 23, 7.6, "clock")
    c.line([(32, 23), (32, 17.8)], 1.9, "roof")
    c.line([(32, 23), (35.8, 25.2)], 1.9, "roof")
    c.rect(22.5, 10, 41.5, 15, "tower")
    for x in (25, 30.2, 35.4):
        c.rrect(x, 11, x + 3, 15, 1, "roof")
    c.poly([(21, 10.5), (43, 10.5), (32, -1)], "roof")
    for x in (21, 41):
        c.poly([(x, 11), (x + 2.2, 11), (x + 1.1, 4.5)], "roof")
    c.rect(31, 0, 33, 2.5, "tower")
    c.rect(0, 53, 64, 64, "river")
    for x, y in ((6, 57), (13, 60), (27, 57), (33, 60), (50, 57), (56, 60)):
        c.rect(x, y, x + 5, y + 2, "tower")
    return c, pal, {"night": "밤하늘", "tower": "시계탑", "clock": "시계판·달", "roof": "첨탑·의사당", "river": "템스강"}, \
        "bigben", "빅벤", "시계 단이 넓은 탑, 세로 창 홈, 종루 아치, 뾰족 첨탑과 모서리 첨탑, 양옆 국회의사당, 강에 비친 불빛"


def kroof(c, cx, half, y_ridge, y_eave, lift, col):
    """Korean hip-and-gable roof: concave eave line rising to upturned corners."""
    def f(x, y):
        u = (x - cx) / half
        if abs(u) > 1:
            return False
        yb = y_eave - lift * abs(u) ** 5
        yt = y_ridge + (y_eave - y_ridge - 2.5) * max(0.0, (abs(u) - 0.35) / 0.65) ** 1.3
        return yt <= y <= yb
    c.fn(f, col)
    c.rect(cx - half * 0.36, y_ridge - 2, cx + half * 0.36, y_ridge + 0.5, col)


def bulguksa():
    pal = {"sky": "#b9a4f5", "roof": "#3e4373", "band": "#2fae86", "pillar": "#d94a3a", "stone": "#efdcb8"}
    c = C(pal, "sky")
    c.rect(0, 34, 64, 64, "stone")
    for x in (7, 55):
        c.rect(x, 38, x + 2.4, 50, "roof")  # terrace posts
    c.rect(0, 49.5, 20, 51.5, "roof")
    c.rect(44, 49.5, 64, 51.5, "roof")
    # front-view bridge stairs (Cheongungyo) with arch
    c.poly([(20, 64), (44, 64), (39, 35), (25, 35)], "stone")
    c.line([(20, 59), (24.5, 35)], 3, "roof")  # balustrades
    c.line([(44, 59), (39.5, 35)], 3, "roof")
    c.rect(24, 46, 40, 48, "roof")  # landing between the two flights
    c.ell(32, 61, 6.4, 6, "roof")
    c.rect(20, 60, 44, 64, "stone")
    c.rect(14, 22, 50, 34, "pillar")
    for x in (18.5, 26, 33.5, 41):
        c.rect(x, 25, x + 4.5, 34, "band")
    c.rect(13, 21, 51, 24, "band")
    kroof(c, 32, 30, 8, 22, 5.5, "roof")
    for x0, x1 in ((0, 12), (52, 64)):
        c.poly([(x0 - 1, 28), (x1 + 1, 28), (x1 - 1, 24), (x0 + 1, 24)], "roof")
        c.rect(x0, 28, x1, 34, "pillar")
        c.rect(x0 + 2.5, 29.5, x1 - 2.5, 34, "band")
    return c, pal, {"sky": "하늘", "roof": "지붕·석축 그늘", "band": "단청·문살", "pillar": "기둥", "stone": "석축·계단"}, \
        "bulguksa", "불국사", "석축과 돌기둥, 청운교 계단(층계선)과 아치, 처마가 휘어 오른 팔작지붕 자하문, 단청과 문살, 양옆 회랑"


def cheomseongdae():
    pal = {"sky": "#7cc8ff", "stone": "#e8b062", "dark": "#5a3d46", "grass": "#7ccf5a", "blossom": "#ff9cc6"}
    c = C(pal, "sky")
    for x, y, r in ((4, 28, 9), (10, 20, 8), (2, 40, 8), (60, 26, 9), (54, 19, 7.5), (63, 39, 8)):
        c.disc(x, y, r, "blossom")
    c.line([(6, 48), (8, 34)], 3, "dark")
    c.line([(58, 48), (56, 33)], 3, "dark")
    c.ell(32, 66, 44, 16, "grass")
    c.rect(0, 52, 64, 64, "grass")

    def body(x, y):
        if not 15 <= y <= 50:
            return False
        t = (y - 15) / 35.0
        return abs(x - 32) <= 6.6 + 7.2 * t ** 1.9
    c.fn(body, "stone")
    for y in (24, 41):  # two stone course seams
        c.fn(lambda x, yy, y=y: y <= yy < y + 2 and body(x, yy), "dark")
    c.rect(29, 29, 35, 35, "dark")  # window
    c.rect(22, 50, 42, 54, "stone")  # plinth
    c.rect(19, 54, 45, 57, "stone")
    c.rect(19, 57, 45, 59, "dark")
    # jeong (井) top: two stacked frames
    c.rect(23, 11, 41, 15, "stone")
    c.rect(25, 7, 39, 11, "stone")
    c.rect(29, 8.5, 35, 13.5, "dark")
    return c, pal, {"sky": "하늘", "stone": "돌", "dark": "창·이음", "grass": "잔디", "blossom": "벚꽃"}, \
        "cheomseongdae", "첨성대", "아래로 부푼 병 모양 몸체, 가운데 창, 2단 기단, 정자석 2단 머리, 벚나무 액자"


def pavilion():
    pal = {"sky": "#f7b9c4", "roof": "#323a72", "wood": "#d3443f", "light": "#ffe08a", "pond": "#2fa79c"}
    c = C(pal, "sky")
    c.ell(-4, 33, 16, 8, "pond")  # far hills
    c.ell(68, 31, 16, 9, "pond")
    c.rect(8, 34, 56, 41, "light")  # stone terrace
    c.rect(12, 22, 52, 34, "wood")
    for x in (15.5, 24.5, 33.5, 42.5):
        c.rect(x, 24.5, x + 6, 31.5, "light")
    c.rect(10, 31.5, 54, 34, "wood")  # railing
    kroof(c, 32, 31, 8, 23, 6, "roof")
    c.rect(0, 41, 64, 64, "pond")
    # reflection: roof and lit rooms only, broken by ripples
    def refl(x, y):
        u = (x - 32) / 31
        if abs(u) > 1 or not 50 <= y <= 61:
            return False
        yb = 50 + 6 * abs(u) ** 5
        yt = 61 - 6 * max(0.0, (abs(u) - 0.35) / 0.65) ** 1.3
        return yb <= y <= yt
    c.fn(refl, "roof")
    for x in (15.5, 24.5, 33.5, 42.5):
        c.rect(x, 43, x + 6, 48.5, "light")
    c.rect(12, 48.5, 52, 50.5, "wood")
    for y in (54.5,):
        c.rect(0, y, 64, y + 2, "pond")
    return c, pal, {"sky": "노을 하늘", "roof": "기와지붕", "wood": "기둥·난간", "light": "불빛·석축", "pond": "월지"}, \
        "pavilion", "동궁과 월지 누각", "처마가 휘어 오른 팔작지붕 누각, 불 켜진 방과 붉은 기둥·난간, 석축, 연못 반영(잔물결)"


STAGES = [("hawaii", "hawaii_01", surf), ("hawaii", "hawaii_02", palm), ("hawaii", "hawaii_03", hibiscus),
          ("fuji", "fuji_01", blossom), ("fuji", "fuji_02", pagoda), ("fuji", "fuji_03", fuji),
          ("london", "london_01", eye), ("london", "london_02", bus), ("london", "london_03", bigben),
          ("gyeongju", "gyeongju_01", bulguksa), ("gyeongju", "gyeongju_02", cheomseongdae),
          ("gyeongju", "gyeongju_03", pavilion)]


def render(fn):
    c, pal, names, subj, subj_ko, note = fn()
    keys = list(pal)
    g = P.cleanup(c.grid(), 6, [])
    pal_rgb = [P.hexc(pal[k]) for k in keys]
    return g, keys, pal, pal_rgb, names, subj, subj_ko, note


if __name__ == "__main__":
    only, sheet = None, None
    for a in sys.argv[1:]:
        if a.startswith("--only="):
            only = set(a[7:].split(","))
        elif a.startswith("--sheet="):
            sheet = a[8:]
    tiles = []
    for dest, sid, fn in STAGES:
        if only and sid not in only:
            continue
        g, keys, pal, pal_rgb, names, subj, subj_ko, note = render(fn)
        m = P.art_metrics(g, keys, pal_rgb)
        img = P.grid_image(g, pal_rgb)
        out = os.path.join(SRC, sid)
        os.makedirs(out, exist_ok=True)
        stem = f"{sid}_{subj}_v2"
        img.save(os.path.join(out, stem + ".png"))
        with open(os.path.join(out, stem + ".json"), "w", encoding="utf-8") as f:
            json.dump({"stage": sid, "subject": subj, "subject_ko": subj_ko, "palette": pal, "names_ko": names,
                       "note": note, "metrics": m}, f, ensure_ascii=False, indent=1)
        shares = " ".join(f"{k}{m['per_color'][k]['share']:.0%}" for k in keys)
        print(f"{sid:12s} {subj:14s} regions {m['regions_total']:3d} thin {m['thin_share']:.1%} "
              f"small {m['small_region_share']:.1%} minDE {m['min_delta_e']} ({m['min_pair']}) | {shares}")
        for w in m["warnings"]:
            print("    WARN", w)
        tiles.append(img)
    if sheet:
        cols = 6
        rows = (len(tiles) + cols - 1) // cols
        sh = Image.new("RGB", (cols * 200, rows * 200), (255, 255, 255))
        for i, im in enumerate(tiles):
            sh.paste(im.resize((192, 192), Image.NEAREST), ((i % cols) * 200, (i // cols) * 200))
        sh.save(sheet)
