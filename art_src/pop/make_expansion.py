"""Phase 5: Pop Pixel puzzle art for the 16 expansion destinations (48 stages), drawn in code with
the make_pop_v2.py toolkit (4x canvas, majority vote to 64x64, small-region merge).

    python art_src/pop/make_expansion.py [--only=beijing,paris] [--sheet=PATH]

Writes art_src/pop/sources/expansion/<stage>.png (64x64) + .json (palette, Korean/English names,
subject, note, metrics). art_src/pop/expansion_build.py turns them into assets and levels.
"""
import json
import math
import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import puzzle_art_pipeline as P  # noqa: E402
from make_pop_v2 import C, bez, frond, kroof  # noqa: E402

OUT = os.path.join("art_src", "pop", "sources", "expansion")
D = {}  # stage id -> design function


def stage(sid):
    def deco(fn):
        D[sid] = fn
        return fn
    return deco


def hills(c, y, amp, col, phase=0.0, period=22.0):
    c.fn(lambda x, yy: yy >= y + amp * math.sin((x + phase) / period * math.tau) * 0.5, col)


def cloud(c, x, y, s, col):
    c.ell(x, y, 6 * s, 2.6 * s, col)
    c.disc(x - 2 * s, y - 1.6 * s, 2.6 * s, col)
    c.disc(x + 2.2 * s, y - 2 * s, 3.2 * s, col)


# ======================================================================= ASIA
# ---------------------------------------------------------------- Beijing
@stage("beijing_01")
def great_wall():
    pal = {"sky": "#8fd0ff", "far": "#a99ce0", "hill": "#5fbf6a", "wall": "#e2b57c", "dark": "#7a4a34"}
    c = C(pal, "sky")
    hills(c, 26, 10, "far", 3, 30)
    hills(c, 40, 12, "hill", -6, 34)
    path = bez((-4, 58), (24, 18), (68, 44), 60)
    c.line(path, 7.5, "wall")
    for i in range(4, 58, 7):  # crenellations on the upper edge
        x, y = path[i]
        c.rect(x - 1.6, y - 6.4, x + 1.6, y - 3.4, "wall")
    c.rect(26, 22, 38, 34, "wall")  # watchtower
    c.poly([(24, 23), (40, 23), (37, 18), (27, 18)], "dark")
    c.rect(30, 26, 34, 32, "dark")
    c.disc(52, 9, 5, "wall")
    return c, pal, {"sky": "하늘", "far": "먼 산", "hill": "언덕", "wall": "성벽", "dark": "지붕·문"}, \
        "great_wall", "만리장성", "Great Wall", "능선을 따라 굽이치는 굵은 성벽과 망루, 겹친 산"


@stage("beijing_02")
def panda():
    pal = {"bg": "#bfe8c8", "bamboo": "#3faa52", "white": "#ffffff", "black": "#2e2e40", "ground": "#e2b87a"}
    c = C(pal, "bg")
    for x in (6, 56):
        c.rect(x, 0, x + 4, 64, "bamboo")
        for y in (12, 30, 46):
            c.rect(x - 1, y, x + 5, y + 2, "bg")
    frond(c, (8, 18), (14, 12), (22, 10), 3.2, "bamboo")
    frond(c, (58, 26), (52, 20), (46, 18), 3.2, "bamboo")
    c.rect(0, 54, 64, 64, "ground")
    c.ell(32, 46, 17, 14, "white")          # body
    c.ell(32, 25, 14, 12, "white")          # head
    c.disc(20, 15, 5, "black")              # ears
    c.disc(44, 15, 5, "black")
    c.ell(26, 25, 3.6, 4.4, "black")        # eye patches
    c.ell(38, 25, 3.6, 4.4, "black")
    c.disc(26.5, 24.5, 1.4, "white")
    c.disc(37.5, 24.5, 1.4, "white")
    c.ell(32, 31, 2.4, 1.8, "black")        # nose
    c.ell(18, 44, 5, 9, "black")            # arms
    c.ell(46, 44, 5, 9, "black")
    c.ell(22, 57, 7, 5, "black")            # feet
    c.ell(42, 57, 7, 5, "black")
    c.rect(44, 30, 48, 56, "bamboo")        # bamboo held
    return c, pal, {"bg": "배경", "bamboo": "대나무", "white": "흰 털", "black": "검은 털", "ground": "땅"}, \
        "panda", "판다", "Panda", "대나무를 든 통통한 판다, 굵은 귀·눈·팔다리 무늬"


@stage("beijing_03")
def temple_of_heaven():
    pal = {"sky": "#9fd3ff", "roof": "#2f5fb3", "red": "#d9453d", "gold": "#ffc93c", "marble": "#f3eee4"}
    c = C(pal, "sky")
    c.rect(0, 52, 64, 64, "marble")
    for y, w in ((48, 26), (52, 30)):
        c.rect(32 - w, y, 32 + w, y + 4, "marble")
    tiers = [(44, 22, 7), (32, 17, 6), (21, 12, 5.5)]
    for yb, half, h in tiers:
        c.rect(32 - half + 4, yb - 1, 32 + half - 4, yb + 5, "red")
        c.rect(32 - half + 4, yb - 1, 32 + half - 4, yb + 1, "gold")
        c.poly([(32 - half - 2, yb), (32 + half + 2, yb), (32 + half * 0.5, yb - h), (32 - half * 0.5, yb - h)], "roof")
    c.disc(32, 13, 3, "gold")
    c.poly([(30, 13), (34, 13), (32, 6)], "gold")
    return c, pal, {"sky": "하늘", "roof": "청기와", "red": "기둥", "gold": "금장식", "marble": "대리석 기단"}, \
        "temple_of_heaven", "천단", "Temple of Heaven", "3층 둥근 청기와 지붕, 붉은 기둥, 금 보주, 흰 대리석 기단"


# ---------------------------------------------------------------- Bangkok
@stage("bangkok_01")
def tuktuk():
    pal = {"sky": "#8fd6ff", "body": "#ffc93c", "roof": "#e8453c", "dark": "#2b2b3a", "road": "#7a7f99"}
    c = C(pal, "sky")
    c.rect(0, 50, 64, 64, "road")
    for x in (4, 22, 40, 58):
        c.rect(x, 58, x + 7, 60, "body")
    c.rrect(6, 14, 58, 20, 3, "roof")                 # canopy
    c.rect(10, 18, 13, 34, "roof")
    c.rect(52, 18, 55, 34, "roof")
    c.rrect(8, 30, 58, 48, 6, "body")                 # body
    c.poly([(52, 30), (62, 36), (62, 46), (52, 46)], "body")
    c.rect(16, 22, 48, 30, "sky")                     # open cabin
    c.rect(28, 32, 36, 40, "roof")                    # seat
    c.rect(8, 40, 58, 42.5, "roof")                   # stripe
    for x in (18, 50):
        c.disc(x, 49, 6.2, "dark")
        c.disc(x, 49, 2.4, "body")
    c.disc(60, 39, 1.8, "sky")
    return c, pal, {"sky": "하늘", "body": "차체", "roof": "지붕·줄무늬", "dark": "바퀴", "road": "도로"}, \
        "tuktuk", "툭툭", "Tuk-tuk", "빨간 차양의 노란 툭툭, 큰 바퀴, 도로"


@stage("bangkok_02")
def elephant():
    pal = {"bg": "#ffcf8a", "gray": "#8d93b0", "red": "#e04a5f", "gold": "#ffd84a", "grass": "#6cbf5a"}
    c = C(pal, "bg")
    c.disc(50, 12, 6, "gold")
    c.rect(0, 54, 64, 64, "grass")
    c.ell(30, 38, 20, 14, "gray")                     # body
    c.disc(48, 30, 10, "gray")                        # head
    c.ell(42, 30, 6, 9, "gray")                       # ear
    c.line([(54, 34), (58, 44), (55, 52)], 4.5, "gray")  # trunk
    for x in (16, 26, 36, 44):
        c.rect(x - 3, 46, x + 3, 58, "gray")           # legs
    c.poly([(16, 26), (40, 26), (38, 40), (18, 40)], "red")  # blanket
    c.rect(16, 36, 40, 39, "gold")
    c.disc(28, 31, 2.6, "gold")
    c.disc(50, 28, 1.3, "bg")                         # eye
    return c, pal, {"bg": "노을", "gray": "코끼리", "red": "장식 천", "gold": "금장식·해", "grass": "풀"}, \
        "elephant", "코끼리", "Elephant", "장식 천을 두른 코끼리, 둥근 귀와 코, 노을과 해"


@stage("bangkok_03")
def golden_temple():
    pal = {"sky": "#9fd3ff", "gold": "#ffc93c", "white": "#f6f0e6", "tile": "#e8643c", "tree": "#3faa52"}
    c = C(pal, "sky")
    c.ell(6, 50, 12, 10, "tree")
    c.ell(58, 50, 12, 10, "tree")
    c.rect(0, 56, 64, 64, "white")
    c.rect(14, 38, 50, 56, "white")
    for x in (18, 26, 34, 42):
        c.rect(x, 42, x + 4, 56, "gold")
    for yb, half, h in ((40, 24, 7), (31, 18, 7), (23, 12, 6)):
        c.poly([(32 - half, yb), (32 + half, yb), (32 + half * 0.55, yb - h), (32 - half * 0.55, yb - h)], "tile")
        c.poly([(32 + half - 1, yb), (32 + half + 3, yb - 4), (32 + half + 2, yb)], "gold")  # chofa horns
        c.poly([(32 - half + 1, yb), (32 - half - 3, yb - 4), (32 - half - 2, yb)], "gold")
        c.rect(32 - half, yb - 1.5, 32 + half, yb + 0.5, "gold")
    c.poly([(29, 17), (35, 17), (32, 2)], "gold")      # spire
    return c, pal, {"sky": "하늘", "gold": "금빛", "white": "흰 벽", "tile": "주황 기와", "tree": "나무"}, \
        "golden_temple", "황금 사원", "Golden Temple", "주황 기와 3단 지붕과 금빛 처마 장식(초파), 뾰족한 금탑"


# ---------------------------------------------------------------- Agra
@stage("agra_01")
def taj_mahal():
    pal = {"sky": "#ffb38a", "marble": "#f7f4ff", "shade": "#a898e0", "garden": "#4caf6a", "pool": "#3d8fe0"}
    c = C(pal, "sky")
    c.rect(0, 44, 64, 64, "garden")
    c.poly([(26, 64), (38, 64), (34, 44), (30, 44)], "pool")
    c.rect(14, 30, 50, 46, "marble")                  # base hall
    c.rrect(27, 34, 37, 46, 4, "shade")               # main arch
    for x in (17, 42):
        c.rrect(x, 36, x + 5, 44, 2, "shade")
    c.ell(32, 24, 11, 10, "marble")                   # dome
    c.rect(21, 24, 43, 31, "marble")
    c.poly([(30, 15), (34, 15), (32, 8)], "marble")
    for x in (8, 54):                                   # minarets
        c.rect(x, 18, x + 3, 46, "marble")
        c.disc(x + 1.5, 17, 2.5, "marble")
    c.rect(21, 30, 43, 31.6, "shade")
    return c, pal, {"sky": "노을", "marble": "대리석", "shade": "아치 그늘", "garden": "정원", "pool": "수로"}, \
        "taj_mahal", "타지마할", "Taj Mahal", "큰 양파 돔과 아치, 양옆 미나레트, 정원과 수로"


@stage("agra_02")
def peacock():
    pal = {"bg": "#f6e3b0", "tail": "#2fae7a", "body": "#2f6fd6", "eye": "#ffc93c", "dark": "#2b2f5a"}
    c = C(pal, "bg")
    for i in range(9):                                 # fanned tail feathers
        a = math.radians(200 + i * 17.5)
        tip = (32 + math.cos(a) * 30, 46 + math.sin(a) * 30)
        frond(c, (32, 46), ((32 + tip[0]) / 2, (46 + tip[1]) / 2), tip, 6.5, "tail")
    for i in range(9):
        a = math.radians(200 + i * 17.5)
        x, y = 32 + math.cos(a) * 24, 46 + math.sin(a) * 24
        c.disc(x, y, 3.6, "eye")
        c.disc(x, y, 1.8, "dark")
    c.ell(32, 46, 6, 10, "body")                      # body
    c.disc(32, 33, 4, "body")                          # head
    c.poly([(36, 33), (40, 34), (36, 35)], "eye")      # beak
    for x in (29, 32, 35):
        c.line([(32, 30), (x, 25)], 1.4, "body")       # crest
    c.rect(29, 55, 31, 62, "dark")
    c.rect(33, 55, 35, 62, "dark")
    c.rect(0, 61, 64, 64, "dark")
    return c, pal, {"bg": "배경", "tail": "꽁지깃", "body": "몸", "eye": "눈 무늬", "dark": "깃 중심·다리"}, \
        "peacock", "공작새", "Peacock", "부채처럼 펼친 꽁지깃과 눈 무늬, 파란 몸과 볏"


@stage("agra_03")
def lotus():
    pal = {"water": "#3fb8b0", "pad": "#3f9f4a", "petal": "#ff8fb8", "deep": "#d9467a", "center": "#ffd24a"}
    c = C(pal, "water")
    for x, y, r in ((12, 50, 10), (54, 46, 9), (8, 18, 7), (56, 14, 6)):
        c.disc(x, y, r, "pad")
        c.poly([(x, y), (x + r, y - 2), (x + r, y + 2)], "water")
    cx, cy = 32, 38
    for a in (-150, -120, -60, -30):                  # back petals (deep)
        r = math.radians(a)
        frond(c, (cx, cy), (cx + math.cos(r) * 10, cy + math.sin(r) * 10), (cx + math.cos(r) * 20, cy + math.sin(r) * 20), 7, "deep")
    for a in (-165, -135, -90, -45, -15):             # front petals
        r = math.radians(a)
        frond(c, (cx, cy + 2), (cx + math.cos(r) * 9, cy + math.sin(r) * 9), (cx + math.cos(r) * 18, cy + math.sin(r) * 18), 6.5, "petal")
    c.ell(cx, cy + 3, 15, 5, "pad")
    c.disc(cx, cy - 6, 4, "center")
    return c, pal, {"water": "물", "pad": "연잎", "petal": "꽃잎", "deep": "안쪽 꽃잎", "center": "꽃술"}, \
        "lotus", "연꽃", "Lotus", "두 겹 분홍 꽃잎과 노란 꽃술, 둥근 연잎, 연못"


# ---------------------------------------------------------------- Ha Long Bay
@stage("ha_long_bay_01")
def junk_boat():
    pal = {"sky": "#9fd3ff", "sea": "#2f86c9", "sail": "#e8643c", "hull": "#7a4a30", "karst": "#5f9f7a"}
    c = C(pal, "sky")
    for x, w, h in ((6, 9, 24), (56, 8, 30), (46, 6, 18)):
        c.rrect(x - w, 40 - h, x + w, 46, 5, "karst")
    c.rect(0, 44, 64, 64, "sea")
    c.poly([(8, 46), (58, 46), (52, 56), (14, 56)], "hull")  # hull
    c.rect(28, 12, 30, 46, "hull")                      # masts
    c.rect(44, 18, 46, 46, "hull")
    for x0, x1, top in ((12, 28, 10), (31, 44, 16), (47, 57, 22)):
        for i, y in enumerate(range(top, 44, 6)):       # batten sails
            c.poly([(x0 + i * 0.4, y), (x1, y), (x1, y + 4.6), (x0 + i * 0.4 - 1, y + 4.6)], "sail")
    return c, pal, {"sky": "하늘", "sea": "바다", "sail": "돛", "hull": "선체·돛대", "karst": "석회암 섬"}, \
        "junk_boat", "전통 돛단배", "Junk Boat", "주황 대나무 돛 3장의 정크선, 뒤로 석회암 섬"


@stage("ha_long_bay_02")
def karst_islands():
    pal = {"sky": "#ffc09a", "sun": "#ffe26a", "rock": "#9a8fc8", "green": "#2f7d5a", "sea": "#2f9fa8"}
    c = C(pal, "sky")
    c.disc(40, 20, 8, "sun")
    for x, w, top, col in ((10, 10, 14, "rock"), (30, 8, 22, "green"), (52, 11, 10, "green"), (44, 6, 26, "rock")):
        c.rrect(x - w, top, x + w, 50, 6, col)
        c.ell(x, top + 2, w, 4, "green")
    c.rect(0, 46, 64, 64, "sea")
    c.rect(4, 52, 20, 54, "rock")                      # reflections
    c.rect(44, 55, 60, 57, "green")
    return c, pal, {"sky": "노을", "sun": "해", "rock": "바위", "green": "숲", "sea": "바다"}, \
        "karst_islands", "석회암 섬", "Limestone Islands", "노을 속 높이 솟은 석회암 섬들, 숲 덮인 꼭대기, 잔잔한 바다"


@stage("ha_long_bay_03")
def non_la():
    pal = {"sky": "#9fd3ff", "paddy": "#7ccf5a", "hat": "#f2cf74", "rim": "#c9973f", "ribbon": "#e04a5f"}
    c = C(pal, "sky")
    hills(c, 38, 6, "paddy", 0, 26)
    c.rect(0, 48, 64, 64, "paddy")
    for y in (50, 56, 62):
        c.rect(0, y, 64, y + 1.6, "sky")               # paddy water lines
    c.poly([(32, 8), (60, 42), (4, 42)], "hat")          # cone
    for y in (20, 31):
        k = (y - 8) / 34
        c.poly([(32 - 28 * k, y), (32 + 28 * k, y), (32 + 28 * (k + 0.07), y + 2.4), (32 - 28 * (k + 0.07), y + 2.4)], "rim")
    c.ell(32, 42, 29, 4, "rim")
    c.line([(12, 43), (24, 56)], 3, "ribbon")
    c.line([(52, 43), (40, 56)], 3, "ribbon")
    return c, pal, {"sky": "하늘", "paddy": "논", "hat": "논라", "rim": "엮은 테", "ribbon": "끈"}, \
        "non_la", "논라", "Non La Hat", "큰 원뿔 논라와 엮은 테 2줄, 빨간 끈, 논"


# ======================================================================= EUROPE
# ---------------------------------------------------------------- Paris
@stage("paris_01")
def eiffel():
    pal = {"sky": "#9fd3ff", "tower": "#8a5a3c", "gold": "#e8b04a", "grass": "#6cbf5a", "cloud": "#ffffff"}
    c = C(pal, "sky")
    cloud(c, 12, 14, 1.4, "cloud")
    cloud(c, 52, 22, 1.1, "cloud")
    c.rect(0, 54, 64, 64, "grass")
    c.fn(lambda x, y: 6 <= y <= 56 and abs(x - 32) <= 2 + 0.0055 * (y - 6) ** 2.05, "tower")
    c.ell(32, 58, 9, 8, "grass")                        # arch under the legs
    c.ell(32, 60, 7, 6, "sky")
    c.rect(18, 38, 46, 41, "gold")                     # platforms
    c.rect(24, 24, 40, 26.5, "gold")
    c.poly([(30, 6), (34, 6), (32, 0)], "tower")
    return c, pal, {"sky": "하늘", "tower": "탑", "gold": "전망대", "grass": "샹드마르스", "cloud": "구름"}, \
        "eiffel", "에펠탑", "Eiffel Tower", "곡선으로 넓어지는 탑과 아치형 다리, 금빛 전망대 2층, 구름"


@stage("paris_02")
def croissant():
    pal = {"bg": "#ffc9d6", "dough": "#eaa64a", "crust": "#b5652a", "plate": "#f8f5ff", "table": "#5f8fe0"}
    c = C(pal, "bg")
    c.rect(0, 46, 64, 64, "table")
    c.ell(32, 46, 28, 9, "plate")
    pts = bez((6, 40), (32, 6), (58, 40), 40)
    for i, (x, y) in enumerate(pts):
        t = i / (len(pts) - 1)
        c.disc(x, y, 3.5 + 9 * math.sin(math.pi * t), "dough")
    for t in (0.3, 0.5, 0.7):                           # crust ridges
        x, y = pts[int(t * (len(pts) - 1))]
        c.line([(x - 6, y - 7), (x + 3, y + 8)], 2.6, "crust")
    for t in (0.06, 0.94):
        x, y = pts[int(t * (len(pts) - 1))]
        c.disc(x, y, 3, "crust")
    return c, pal, {"bg": "배경", "dough": "크루아상", "crust": "결", "plate": "접시", "table": "식탁"}, \
        "croissant", "크루아상", "Croissant", "초승달 모양 크루아상과 굵은 결 3줄, 흰 접시"


@stage("paris_03")
def arc_triomphe():
    pal = {"sky": "#ffcf9a", "stone": "#ead6aa", "shade": "#7a6a9a", "road": "#8d93b0", "tree": "#5fbf6a"}
    c = C(pal, "sky")
    for x in (4, 60):
        c.ell(x, 44, 9, 12, "tree")
    c.rect(0, 52, 64, 64, "road")
    c.rect(12, 14, 52, 54, "stone")
    c.rect(10, 12, 54, 17, "stone")
    c.rect(12, 18, 52, 20.5, "shade")                  # cornice line
    c.rrect(24, 28, 40, 54, 8, "shade")                # main arch
    for x in (14, 44):
        c.rect(x, 30, x + 6, 36, "shade")              # relief panels
    return c, pal, {"sky": "노을", "stone": "석조", "shade": "아치 그늘", "road": "광장", "tree": "가로수"}, \
        "arc_triomphe", "개선문", "Arc de Triomphe", "굵은 사각 석조와 큰 아치, 처마 띠, 부조 자리"


# ---------------------------------------------------------------- Rome
@stage("rome_01")
def colosseum():
    pal = {"sky": "#9fd3ff", "stone": "#e8b97a", "arch": "#8a5a3c", "grass": "#6cbf5a", "light": "#fff1c2"}
    c = C(pal, "sky")
    c.rect(0, 52, 64, 64, "grass")
    c.ell(32, 40, 30, 14, "stone")
    c.rect(2, 22, 62, 40, "stone")
    c.poly([(2, 22), (40, 14), (62, 14), (62, 22)], "stone")   # broken top
    for row, y in enumerate((24, 33, 42)):
        for x in range(6, 60, 7):
            c.rrect(x, y, x + 4, y + 6, 2, "arch")
    c.rect(2, 30, 62, 31.6, "light")
    c.rect(2, 39, 62, 40.6, "light")
    return c, pal, {"sky": "하늘", "stone": "석회암", "arch": "아치", "grass": "잔디", "light": "층 띠"}, \
        "colosseum", "콜로세움", "Colosseum", "3층 아치가 반복되는 타원 경기장, 한쪽이 무너진 윗단"


@stage("rome_02")
def gelato():
    pal = {"bg": "#b8ecd8", "cone": "#e8a54a", "pink": "#ff8fb8", "cream": "#fff1c2", "choc": "#8a5a3c"}
    c = C(pal, "bg")
    c.poly([(18, 34), (46, 34), (32, 62)], "cone")
    for i in range(3):                                  # waffle lines
        c.line([(22 + i * 6, 34), (32 + i * 4 - 4, 54)], 1.8, "choc")
    c.disc(24, 32, 10, "choc")
    c.disc(40, 32, 10, "pink")
    c.disc(32, 20, 11, "cream")
    c.disc(36, 9, 3, "pink")                            # cherry-like topping
    return c, pal, {"bg": "배경", "cone": "콘", "pink": "딸기", "cream": "바닐라", "choc": "초콜릿"}, \
        "gelato", "젤라토", "Gelato", "와플 콘 위 세 가지 맛 젤라토"


@stage("rome_03")
def vespa():
    pal = {"sky": "#ffd98a", "body": "#4fc6b0", "dark": "#2b2b3a", "seat": "#8a5a3c", "road": "#8d93b0"}
    c = C(pal, "sky")
    c.rect(0, 50, 64, 64, "road")
    c.ell(42, 38, 16, 11, "body")                       # rear body
    c.rect(14, 38, 44, 46, "body")                      # floor
    c.poly([(12, 46), (20, 18), (24, 18), (20, 46)], "body")  # front shield
    c.rect(14, 14, 26, 17, "dark")                      # handlebar
    c.disc(20, 20, 2.6, "sky")                          # headlight hole
    c.ell(42, 27, 10, 3.5, "seat")
    for x in (16, 48):
        c.disc(x, 49, 6.5, "dark")
        c.disc(x, 49, 2.4, "body")
    return c, pal, {"sky": "배경", "body": "스쿠터", "dark": "바퀴·핸들", "seat": "안장", "road": "도로"}, \
        "vespa", "스쿠터", "Scooter", "둥근 민트 차체의 클래식 스쿠터, 갈색 안장"


# ---------------------------------------------------------------- Santorini
@stage("santorini_01")
def blue_dome():
    pal = {"sky": "#ffc3c8", "dome": "#2f5fd6", "wall": "#ffffff", "sea": "#2fb8c8", "flower": "#d9467a"}
    c = C(pal, "sky")
    c.rect(0, 40, 64, 64, "sea")
    c.rect(8, 30, 56, 64, "wall")
    c.ell(32, 30, 14, 13, "dome")
    c.rect(18, 30, 46, 33, "wall")
    c.rect(30, 12, 34, 18, "wall")                       # cross
    c.rect(28, 13.5, 36, 15.5, "wall")
    c.rrect(26, 42, 38, 64, 5, "dome")                   # door
    for x in (12, 44):
        c.rrect(x, 40, x + 6, 48, 3, "dome")
    c.ell(4, 54, 9, 12, "flower")                        # bougainvillea
    c.ell(60, 58, 8, 10, "flower")
    return c, pal, {"sky": "노을", "dome": "파란 돔", "wall": "흰 벽", "sea": "에게해", "flower": "부겐빌레아"}, \
        "blue_dome", "파란 지붕 교회", "Blue Dome Church", "흰 벽과 파란 돔·문, 십자가, 분홍 꽃, 바다"


@stage("santorini_02")
def windmill_gr():
    pal = {"sky": "#9fd3ff", "white": "#f8f5ff", "thatch": "#b86a2a", "sail": "#e8c27a", "cliff": "#c88a6a"}
    c = C(pal, "sky")
    c.ell(32, 70, 44, 18, "cliff")
    c.rrect(20, 28, 44, 60, 4, "white")                   # round tower
    c.poly([(18, 30), (46, 30), (32, 16)], "thatch")      # conical roof
    c.rrect(28, 46, 36, 60, 3, "thatch")                  # door
    hub = (32, 22)
    for i in range(6):                                    # canvas sails
        a = math.radians(i * 60 + 15)
        tip = (hub[0] + math.cos(a) * 22, hub[1] + math.sin(a) * 22)
        side = (hub[0] + math.cos(a + 0.35) * 20, hub[1] + math.sin(a + 0.35) * 20)
        c.poly([hub, tip, side], "sail")
    c.disc(32, 22, 2.5, "thatch")
    return c, pal, {"sky": "하늘", "white": "흰 탑", "thatch": "지붕·문", "sail": "돛천", "cliff": "절벽"}, \
        "windmill_gr", "풍차", "Windmill", "흰 원통 풍차와 원뿔 지붕, 삼각 돛천 6장, 절벽"


@stage("santorini_03")
def olive():
    pal = {"bg": "#fff1c2", "leaf": "#7f9f4a", "olive": "#5a3d6a", "pot": "#d9744a", "table": "#5f8fe0"}
    c = C(pal, "bg")
    c.rect(0, 50, 64, 64, "table")
    c.poly([(18, 40), (46, 40), (42, 60), (22, 60)], "pot")
    c.rect(16, 38, 48, 42, "pot")
    branch = bez((10, 36), (30, 16), (56, 12), 30)
    c.line(branch, 2.4, "olive")
    for t, side in ((0.15, 1), (0.3, -1), (0.45, 1), (0.6, -1), (0.75, 1), (0.9, -1)):
        x, y = branch[int(t * 30)]
        frond(c, (x, y), (x + 4 * side, y - 6), (x + 8 * side, y - 12 if side > 0 else y + 4), 3.4, "leaf")
    for x, y in ((24, 28), (38, 22), (46, 20), (30, 34)):
        c.ell(x, y, 3, 3.8, "olive")
    return c, pal, {"bg": "배경", "leaf": "올리브 잎", "olive": "올리브", "pot": "토기", "table": "식탁"}, \
        "olive", "올리브", "Olive", "토기 위로 뻗은 올리브 가지, 길쭉한 잎과 보라 열매"


# ---------------------------------------------------------------- Amsterdam
@stage("amsterdam_01")
def windmill_nl():
    pal = {"sky": "#9fd3ff", "mill": "#6a4a3a", "sail": "#f6e2b0", "tulip": "#e8453c", "grass": "#5faf4a"}
    c = C(pal, "sky")
    c.rect(0, 46, 64, 64, "grass")
    for i, y in enumerate((50, 56, 62)):               # tulip rows
        for x in range(2 + i * 3, 64, 8):
            c.ell(x, y, 2.6, 2, "tulip")
    c.poly([(22, 48), (42, 48), (38, 22), (26, 22)], "mill")   # tower
    c.poly([(24, 23), (40, 23), (32, 14)], "mill")
    c.rect(29, 38, 35, 48, "sail")                       # door
    hub = (32, 20)
    for i in range(4):
        a = math.radians(i * 90 + 40)
        d = (math.cos(a), math.sin(a))
        n = (-d[1], d[0])
        base = (hub[0] + d[0] * 3, hub[1] + d[1] * 3)
        tip = (hub[0] + d[0] * 24, hub[1] + d[1] * 24)
        c.poly([base, tip, (tip[0] + n[0] * 6, tip[1] + n[1] * 6), (base[0] + n[0] * 6, base[1] + n[1] * 6)], "sail")
        c.line([hub, tip], 1.8, "mill")
    c.disc(32, 20, 2.6, "mill")
    return c, pal, {"sky": "하늘", "mill": "풍차", "sail": "날개", "tulip": "튤립", "grass": "들판"}, \
        "windmill_nl", "풍차", "Windmill", "팔각 갈색 풍차와 넓은 날개 4장, 튤립 밭"


@stage("amsterdam_02")
def tulips():
    pal = {"sky": "#9fd3ff", "red": "#e8453c", "yellow": "#ffc93c", "stem": "#3f9f4a", "soil": "#9a6a4a"}
    c = C(pal, "sky")
    c.rect(0, 54, 64, 64, "soil")
    for x, h, col in ((10, 24, "yellow"), (22, 14, "red"), (34, 20, "yellow"), (46, 12, "red"), (56, 26, "yellow")):
        c.rect(x - 1.4, h + 8, x + 1.4, 56, "stem")
        frond(c, (x, 56), (x - 6, 46), (x - 9, 36), 3, "stem")
        c.rrect(x - 6, h, x + 6, h + 10, 4, col)
        c.poly([(x - 6, h + 2), (x - 3, h - 4), (x, h + 2), (x + 3, h - 4), (x + 6, h + 2)], col)
    return c, pal, {"sky": "하늘", "red": "빨간 튤립", "yellow": "노란 튤립", "stem": "줄기·잎", "soil": "흙"}, \
        "tulips", "튤립", "Tulips", "빨강·노랑 튤립 다섯 송이, 굵은 줄기와 잎"


@stage("amsterdam_03")
def canal_houses():
    pal = {"sky": "#9fd3ff", "brick": "#c85a3c", "teal": "#3faab0", "cream": "#f6e2b0", "water": "#3f6fd0"}
    c = C(pal, "sky")
    houses = [(0, 14, "brick", "cream"), (14, 28, "cream", "brick"), (28, 42, "teal", "cream"), (42, 56, "brick", "cream"), (56, 64, "teal", "cream")]
    for i, (x0, x1, col, win) in enumerate(houses):
        top = 14 + (i % 3) * 4
        c.rect(x0, top, x1, 46, col)
        c.poly([(x0, top), (x1, top), ((x0 + x1) / 2, top - 7)], col)   # gable
        for y in range(top + 4, 42, 8):
            c.rect(x0 + 2.5, y, x0 + 5.5, y + 5, win)
            if x1 - x0 > 10:
                c.rect(x1 - 5.5, y, x1 - 2.5, y + 5, win)
    c.rect(0, 46, 64, 64, "water")
    for y in (50, 56):
        for x0, x1, col, _ in houses:
            c.rect(x0 + 1, y, x1 - 1, y + 2, col)                      # reflections
    return c, pal, {"sky": "하늘", "brick": "벽돌집", "teal": "청록 집", "cream": "크림 집·창", "water": "운하"}, \
        "canal_houses", "운하 주택", "Canal Houses", "박공지붕 운하 주택 다섯 채와 창, 운하에 비친 색 띠"


# ---------------------------------------------------------------- Swiss Alps (Zermatt)
@stage("zermatt_01")
def matterhorn():
    pal = {"sky": "#9fd3ff", "rock": "#6f78b8", "snow": "#ffffff", "meadow": "#6cbf5a", "pine": "#2f7d5a"}
    c = C(pal, "sky")
    c.poly([(4, 52), (26, 18), (34, 6), (40, 14), (62, 52)], "rock")
    c.poly([(26, 18), (34, 6), (40, 14), (36, 24), (31, 20)], "snow")
    c.poly([(40, 14), (50, 30), (44, 30), (38, 22)], "snow")
    c.poly([(18, 30), (26, 18), (28, 26), (22, 32)], "snow")
    hills(c, 48, 6, "meadow", 0, 30)
    for x in (8, 16, 50, 58):
        c.poly([(x, 46), (x + 5, 58), (x - 5, 58)], "pine")
    return c, pal, {"sky": "하늘", "rock": "바위", "snow": "눈", "meadow": "초원", "pine": "전나무"}, \
        "matterhorn", "마터호른", "Matterhorn", "뾰족한 피라미드 봉우리와 눈 덮인 능선, 초원과 전나무"


@stage("zermatt_02")
def mountain_train():
    pal = {"sky": "#9fd3ff", "red": "#e04a3c", "window": "#fff1c2", "dark": "#3a3a5a", "meadow": "#6cbf5a"}
    c = C(pal, "sky")
    c.poly([(0, 30), (20, 10), (40, 28), (64, 14), (64, 40), (0, 40)], "window")   # snowy ridge (cream)
    c.rect(0, 36, 64, 64, "meadow")
    c.line([(0, 52), (64, 40)], 3, "dark")                # track
    for i, x0 in enumerate((6, 32)):                       # two red cars on the slope
        y0 = 52 - (x0 + 13) * 0.19
        c.poly([(x0, y0 - 2), (x0 + 24, y0 - 6.5), (x0 + 24, y0 - 20), (x0, y0 - 16)], "red")
        for k in range(3):
            wx = x0 + 3 + k * 7
            wy = y0 - 13 - (wx - x0) * 0.19
            c.rect(wx, wy, wx + 4.5, wy + 5, "window")
        c.disc(x0 + 5, y0 - 1, 2.4, "dark")
        c.disc(x0 + 19, y0 - 3.6, 2.4, "dark")
    return c, pal, {"sky": "하늘", "red": "열차", "window": "창·설산", "dark": "선로·바퀴", "meadow": "초원"}, \
        "mountain_train", "산악열차", "Mountain Train", "비탈 선로를 오르는 빨간 산악열차 두 칸, 설산 능선"


@stage("zermatt_03")
def chalet():
    pal = {"sky": "#9fd3ff", "roof": "#6a4a3a", "wood": "#d98a4a", "flower": "#e8453c", "grass": "#6cbf5a"}
    c = C(pal, "sky")
    c.rect(0, 50, 64, 64, "grass")
    c.rect(12, 28, 52, 52, "wood")
    c.poly([(4, 30), (60, 30), (32, 10)], "roof")
    c.rect(10, 38, 54, 41, "roof")                        # balcony rail
    for x in range(12, 52, 6):
        c.ell(x + 2, 37, 2.6, 1.8, "flower")             # flower boxes
    for x in (18, 40):
        c.rect(x, 44, x + 6, 50, "roof")                  # windows
    c.rect(28, 24, 36, 28, "roof")
    return c, pal, {"sky": "하늘", "roof": "지붕·창", "wood": "나무 벽", "flower": "꽃", "grass": "잔디"}, \
        "chalet", "샬레", "Chalet", "넓은 삼각 지붕의 나무 샬레, 발코니 꽃 상자"


# ======================================================================= NORTH AMERICA
# ---------------------------------------------------------------- New York
@stage("new_york_01")
def liberty():
    pal = {"sky": "#ffc09a", "statue": "#6fc2a8", "flame": "#ffc93c", "stone": "#c9a87a", "water": "#3f6fd0"}
    c = C(pal, "sky")
    c.rect(0, 52, 64, 64, "water")
    c.poly([(20, 64), (44, 64), (40, 44), (24, 44)], "stone")      # pedestal
    c.poly([(26, 44), (38, 44), (36, 22), (28, 22)], "statue")     # robe
    c.disc(32, 18, 4.5, "statue")                                   # head
    for i in range(5):                                              # crown rays
        a = math.radians(-160 + i * 35)
        c.line([(32, 16), (32 + math.cos(a) * 9, 16 + math.sin(a) * 9)], 1.8, "statue")
    c.line([(36, 26), (44, 12)], 3.4, "statue")                    # raised arm
    c.rect(42, 8, 47, 12, "statue")
    c.ell(44.5, 5, 3, 4, "flame")
    c.rect(24, 30, 28, 36, "flame")                                 # tablet (gold)
    return c, pal, {"sky": "노을", "statue": "여신상", "flame": "횃불·서판", "stone": "받침대", "water": "바다"}, \
        "liberty", "자유의 여신상", "Statue of Liberty", "청록 여신상, 왕관 빛살, 치켜든 횃불, 받침대"


@stage("new_york_02")
def taxi():
    pal = {"bg": "#c9bff0", "taxi": "#ffd23a", "dark": "#2b2b3a", "glass": "#8fd0ff", "road": "#7a7f99"}
    c = C(pal, "bg")
    for x0, x1, top in ((0, 12, 10), (12, 26, 4), (40, 52, 8), (52, 64, 14)):
        c.rect(x0, top, x1, 50, "road")
    c.rect(0, 50, 64, 64, "road")
    c.rrect(4, 32, 60, 50, 5, "taxi")
    c.poly([(14, 33), (20, 20), (44, 20), (50, 33)], "taxi")
    c.poly([(18, 32), (22, 23), (31, 23), (31, 32)], "glass")
    c.poly([(34, 32), (34, 23), (42, 23), (46, 32)], "glass")
    for i, x in enumerate(range(6, 58, 4)):                  # checker band
        c.rect(x, 39 + (i % 2) * 2.5, x + 3, 41.5 + (i % 2) * 2.5, "dark")
    c.rect(28, 15, 36, 20, "dark")                           # roof sign
    for x in (16, 48):
        c.disc(x, 50, 6, "dark")
        c.disc(x, 50, 2.2, "glass")
    return c, pal, {"bg": "하늘", "taxi": "택시", "dark": "체커·바퀴", "glass": "유리창", "road": "도로·빌딩"}, \
        "taxi", "노란 택시", "Yellow Taxi", "체커 무늬 띠와 지붕 표시등의 노란 택시, 빌딩 숲"


@stage("new_york_03")
def skyscrapers():
    pal = {"night": "#2f3270", "b1": "#5f6aa8", "b2": "#9a8fe0", "win": "#ffd24a", "water": "#2a9d8f"}
    c = C(pal, "night")
    c.disc(52, 10, 5, "win")
    c.rect(26, 14, 38, 52, "b2")                             # Empire State style
    c.rect(28, 8, 36, 14, "b2")
    c.rect(30, 3, 34, 8, "b2")
    c.rect(31.2, 0, 32.8, 3, "b2")
    for x0, x1, top, col in ((2, 14, 24, "b1"), (12, 24, 30, "b2"), (40, 50, 20, "b1"), (50, 62, 28, "b2")):
        c.rect(x0, top, x1, 52, col)
    for x0, x1, top in ((2, 14, 24), (40, 50, 20), (26, 38, 14)):
        for y in range(top + 3, 50, 6):
            for x in range(int(x0) + 2, int(x1) - 2, 4):
                c.rect(x, y, x + 2, y + 3, "win")
    c.rect(0, 52, 64, 64, "water")
    c.rect(4, 56, 20, 58, "win")
    c.rect(36, 59, 52, 61, "win")
    return c, pal, {"night": "밤하늘", "b1": "빌딩", "b2": "연보라 빌딩", "win": "불빛·달", "water": "강"}, \
        "skyscrapers", "고층빌딩", "Skyscrapers", "가운데 첨탑 빌딩과 불 켜진 창, 강에 비친 불빛"


# ---------------------------------------------------------------- Chichen Itza
@stage("chichen_itza_01")
def maya_pyramid():
    pal = {"sky": "#9fd3ff", "stone": "#d9b27c", "shade": "#a0703f", "jungle": "#3f9f5a", "temple": "#5a3d46"}
    c = C(pal, "sky")
    hills(c, 44, 6, "jungle", 0, 18)
    c.rect(0, 50, 64, 64, "jungle")
    for i in range(5):                                         # terraces
        w = 28 - i * 5
        y = 52 - i * 7
        c.rect(32 - w, y - 6, 32 + w, y, "stone")
        c.rect(32 - w, y - 1.5, 32 + w, y, "shade")
    c.poly([(28, 52), (36, 52), (35, 18), (29, 18)], "shade")  # central stair
    for y in range(20, 52, 4):
        c.rect(29, y, 35, y + 1.6, "stone")
    c.rect(26, 10, 38, 18, "temple")                           # top temple
    c.rect(30, 13, 34, 18, "stone")
    return c, pal, {"sky": "하늘", "stone": "석조", "shade": "그늘·계단", "jungle": "밀림", "temple": "신전"}, \
        "maya_pyramid", "마야 피라미드", "Maya Pyramid", "계단식 5단 피라미드와 중앙 계단, 꼭대기 신전, 밀림"


@stage("chichen_itza_02")
def cactus():
    pal = {"sky": "#ffb36b", "cactus": "#3fae6a", "flower": "#ff6fa0", "sand": "#f2d38a", "mesa": "#c85a3c"}
    c = C(pal, "sky")
    c.poly([(0, 40), (10, 28), (24, 28), (30, 40)], "mesa")
    c.poly([(40, 40), (46, 24), (60, 24), (64, 34), (64, 40)], "mesa")
    c.rect(0, 40, 64, 64, "sand")
    c.rrect(26, 14, 38, 58, 6, "cactus")                         # trunk
    c.rrect(12, 24, 20, 42, 4, "cactus")                         # arms
    c.rect(14, 36, 28, 42, "cactus")
    c.rrect(44, 18, 52, 38, 4, "cactus")
    c.rect(36, 32, 48, 38, "cactus")
    for x, y in ((32, 12), (16, 22), (48, 16)):
        c.disc(x, y, 3.4, "flower")
    for y in (22, 34, 46):
        c.rect(31, y, 33, y + 6, "sand")                         # rib highlights
    return c, pal, {"sky": "노을", "cactus": "선인장", "flower": "꽃", "sand": "사막", "mesa": "메사"}, \
        "cactus", "선인장", "Cactus", "팔 벌린 사와로 선인장과 분홍 꽃, 붉은 메사"


@stage("chichen_itza_03")
def sombrero():
    pal = {"bg": "#3fc6c0", "straw": "#f2cf74", "band": "#e04a5f", "zig": "#3fae6a", "brim": "#c9973f"}
    c = C(pal, "bg")
    c.ell(32, 44, 30, 12, "brim")
    c.ell(32, 41, 28, 10, "straw")
    c.rrect(20, 14, 44, 42, 10, "straw")
    c.rect(20, 32, 44, 39, "band")
    for i, x in enumerate(range(20, 44, 4)):
        c.poly([(x, 39), (x + 2, 35), (x + 4, 39)], "zig")
    for x in (8, 56):
        c.disc(x, 56, 3.4, "band")
        c.disc(x, 49, 2.6, "zig")
    c.ell(32, 47, 30, 3, "brim")
    return c, pal, {"bg": "배경", "straw": "밀짚", "band": "띠", "zig": "지그재그 무늬", "brim": "챙"}, \
        "sombrero", "솜브레로", "Sombrero", "넓은 챙의 밀짚 솜브레로와 빨간 띠, 초록 지그재그"


# ======================================================================= SOUTH AMERICA
# ---------------------------------------------------------------- Rio de Janeiro
@stage("rio_de_janeiro_01")
def christ():
    pal = {"sky": "#ffc3c8", "statue": "#eae4f6", "hill": "#3f9f6a", "sea": "#2f6fd6", "sun": "#ffb34a"}
    c = C(pal, "sky")
    c.disc(52, 14, 7, "sun")
    c.ell(14, 58, 24, 22, "hill")                              # Corcovado
    c.ell(56, 52, 12, 16, "hill")                              # Sugarloaf
    c.rect(0, 56, 64, 64, "sea")
    c.ell(14, 58, 24, 14, "hill")
    c.rect(11, 22, 17, 40, "statue")                           # body
    c.rect(-2, 23, 30, 27, "statue")                           # arms
    c.disc(14, 19, 3.2, "statue")
    c.poly([(10, 40), (18, 40), (19, 44), (9, 44)], "statue")
    return c, pal, {"sky": "노을", "statue": "그리스도상", "hill": "산", "sea": "바다", "sun": "해"}, \
        "christ", "예수상", "Christ the Redeemer", "두 팔 벌린 그리스도상과 코르코바도·빵산, 노을 바다"


@stage("rio_de_janeiro_02")
def parrot():
    pal = {"bg": "#bfe8a0", "red": "#e8453c", "blue": "#2f6fd6", "yellow": "#ffd23a", "branch": "#8a5a3c"}
    c = C(pal, "bg")
    c.line([(0, 48), (64, 40)], 4, "branch")
    c.ell(30, 28, 10, 14, "red")                               # body
    c.disc(30, 14, 7, "red")                                   # head
    c.disc(32, 13, 2.6, "bg")                                  # eye patch
    c.disc(32, 13, 1.2, "branch")
    c.poly([(36, 12), (42, 16), (36, 19)], "yellow")           # beak
    frond(c, (24, 22), (20, 34), (18, 46), 6, "blue")          # wing
    c.rect(20, 28, 28, 31, "yellow")
    frond(c, (30, 40), (28, 50), (26, 62), 4, "red")           # tail
    frond(c, (32, 40), (34, 50), (36, 62), 3.4, "blue")
    return c, pal, {"bg": "숲", "red": "빨간 깃", "blue": "파란 날개", "yellow": "노란 띠·부리", "branch": "가지"}, \
        "parrot", "앵무새", "Macaw", "가지에 앉은 빨간 마코앵무, 파란 날개와 노란 띠, 긴 꼬리"


@stage("rio_de_janeiro_03")
def cable_car():
    pal = {"sky": "#9fd3ff", "car": "#ffb34a", "dark": "#3a3a5a", "hill": "#3f9f6a", "sea": "#2f6fd6"}
    c = C(pal, "sky")
    c.ell(52, 60, 18, 30, "hill")                              # Sugarloaf
    c.ell(6, 64, 14, 18, "hill")
    c.rect(0, 54, 64, 64, "sea")
    c.ell(52, 62, 18, 10, "hill")
    c.line([(0, 12), (64, 30)], 1.8, "dark")                   # cable
    c.rect(29, 19, 31, 26, "dark")                             # hanger
    c.rrect(18, 26, 42, 44, 5, "car")
    c.rect(20, 29, 40, 36, "sky")                              # windows
    for x in (26, 33):
        c.rect(x, 29, x + 1.6, 36, "car")
    return c, pal, {"sky": "하늘", "car": "케이블카", "dark": "케이블", "hill": "빵산", "sea": "바다"}, \
        "cable_car", "케이블카", "Cable Car", "빵산을 오가는 주황 케이블카와 넓은 창"


# ---------------------------------------------------------------- Machu Picchu
@stage("machu_picchu_01")
def llama():
    pal = {"sky": "#9fd3ff", "wool": "#f6ecdc", "blanket": "#e04a7a", "mountain": "#4f9f6a", "grass": "#a8d86a"}
    c = C(pal, "sky")
    c.poly([(0, 40), (18, 12), (30, 30), (44, 8), (64, 36), (64, 50), (0, 50)], "mountain")
    c.rect(0, 50, 64, 64, "grass")
    c.ell(28, 40, 16, 9, "wool")                               # body
    c.rect(36, 16, 44, 40, "wool")                             # neck
    c.ell(42, 15, 7, 5, "wool")                                # head
    c.poly([(37, 11), (39, 4), (41, 11)], "wool")              # ears
    for x in (16, 22, 34, 40):
        c.rect(x - 2, 44, x + 2, 58, "wool")
    c.rect(18, 32, 36, 40, "blanket")
    c.rect(18, 35, 36, 37, "wool")
    c.disc(46, 14, 1.2, "mountain")                            # eye
    return c, pal, {"sky": "하늘", "wool": "털", "blanket": "담요", "mountain": "산", "grass": "풀밭"}, \
        "llama", "라마", "Llama", "긴 목과 뾰족한 귀의 라마, 분홍 담요, 안데스 산"


@stage("machu_picchu_02")
def ruins():
    pal = {"sky": "#9fd3ff", "peak": "#3f8f5a", "stone": "#b8b0c8", "terrace": "#7ccf5a", "cloud": "#ffffff"}
    c = C(pal, "sky")
    c.poly([(30, 46), (44, 8), (50, 10), (62, 46)], "peak")    # Huayna Picchu
    cloud(c, 18, 16, 1.6, "cloud")
    for i, y in enumerate((44, 50, 56)):                       # terraces
        c.rect(0, y, 64, y + 6, "terrace")
        c.rect(0, y + 4.5, 64, y + 6, "stone")
    for x0, w, h in ((4, 10, 10), (18, 8, 8), (30, 12, 12)):  # roofless houses
        c.rect(x0, 44 - h, x0 + w, 44, "stone")
        c.poly([(x0, 44 - h), (x0 + w / 2, 44 - h - 5), (x0 + w, 44 - h)], "stone")
        c.rect(x0 + w / 2 - 1.5, 44 - h + 3, x0 + w / 2 + 1.5, 44 - h + 7, "peak")
    c.rect(0, 62, 64, 64, "terrace")
    return c, pal, {"sky": "하늘", "peak": "와이나픽추", "stone": "돌담", "terrace": "계단식 밭", "cloud": "구름"}, \
        "ruins", "산악 유적", "Mountain Ruins", "뾰족한 와이나픽추와 박공 돌집, 계단식 밭, 구름"


@stage("machu_picchu_03")
def textile():
    pal = {"red": "#d9343a", "orange": "#ff9a3c", "yellow": "#ffd23a", "magenta": "#c8327a", "teal": "#2fae9a"}
    c = C(pal, "red")
    for y, col in ((0, "teal"), (14, "orange"), (50, "orange"), (58, "teal")):
        c.rect(0, y, 64, y + 6, col)
    for x in range(-8, 72, 16):                                 # diamonds
        c.poly([(x, 32), (x + 8, 22), (x + 16, 32), (x + 8, 42)], "yellow")
        c.poly([(x + 4, 32), (x + 8, 27), (x + 12, 32), (x + 8, 37)], "magenta")
    for x in range(0, 64, 8):                                   # zigzag rows
        c.poly([(x, 6), (x + 4, 12), (x + 8, 6)], "yellow")
        c.poly([(x, 56), (x + 4, 50), (x + 8, 56)], "magenta")
    return c, pal, {"red": "빨강", "orange": "주황", "yellow": "노랑", "magenta": "자홍", "teal": "청록"}, \
        "textile", "전통 직물", "Andean Textile", "안데스 직물의 다이아몬드와 지그재그 띠, 굵은 5색 면"


# ======================================================================= AFRICA
# ---------------------------------------------------------------- Giza (Egypt)
@stage("giza_01")
def pyramids():
    pal = {"sky": "#8fd0ff", "light": "#e8b04a", "shadow": "#b0703a", "desert": "#f6dca0", "sun": "#ff8a3c"}
    c = C(pal, "sky")
    c.disc(12, 12, 6, "sun")
    c.rect(0, 46, 64, 64, "desert")
    for cx, h, w in ((44, 34, 22), (20, 26, 17), (58, 16, 10)):
        c.poly([(cx, 46 - h), (cx + w, 50), (cx - w, 50)], "light")
        c.poly([(cx, 46 - h), (cx + w, 50), (cx + w * 0.25, 50)], "shadow")
    c.rect(0, 50, 64, 64, "desert")
    return c, pal, {"sky": "하늘", "light": "피라미드", "shadow": "그늘면", "desert": "사막", "sun": "해"}, \
        "pyramids", "피라미드", "Pyramids", "빛과 그늘 두 면으로 나뉜 피라미드 세 개, 사막과 해"


@stage("giza_02")
def sphinx():
    pal = {"sky": "#9fd3ff", "stone": "#d9a35a", "shade": "#8a5a3c", "desert": "#f6dca0", "pyramid": "#e8c27a"}
    c = C(pal, "sky")
    c.poly([(40, 10), (64, 36), (16, 36)], "pyramid")
    c.rect(0, 46, 64, 64, "desert")
    c.rect(6, 34, 58, 50, "stone")                              # body
    c.rect(4, 48, 22, 54, "stone")                              # paws
    c.rect(10, 14, 26, 36, "stone")                             # head + headdress
    c.poly([(8, 18), (28, 18), (30, 36), (6, 36)], "stone")
    for y in (22, 27, 32):
        c.rect(6, y, 10, y + 2, "shade")                        # headdress stripes
        c.rect(26, y, 30, y + 2, "shade")
    c.rect(13, 22, 23, 32, "pyramid")                           # face
    c.rect(15, 24, 17, 26, "shade")
    c.rect(19, 24, 21, 26, "shade")
    c.rect(30, 42, 58, 44, "shade")
    return c, pal, {"sky": "하늘", "stone": "석상", "shade": "줄무늬·그늘", "desert": "사막", "pyramid": "피라미드·얼굴"}, \
        "sphinx", "스핑크스", "Sphinx", "줄무늬 두건의 스핑크스 옆모습, 앞발, 뒤의 피라미드"


@stage("giza_03")
def camel():
    pal = {"sky": "#ffc3c8", "camel": "#c9874a", "saddle": "#2f6fd6", "desert": "#f2d38a", "sun": "#ff8a3c"}
    c = C(pal, "sky")
    c.disc(50, 18, 9, "sun")
    hills(c, 46, 5, "desert", 0, 32)
    c.ell(28, 34, 16, 8, "camel")                               # body
    c.disc(22, 26, 6, "camel")                                  # humps
    c.disc(34, 26, 6, "camel")
    c.line([(42, 32), (48, 20), (54, 18)], 4.5, "camel")        # neck + head
    c.ell(55, 19, 4.5, 3, "camel")
    for x in (16, 22, 34, 40):
        c.rect(x - 1.6, 38, x + 1.6, 54, "camel")
    c.rect(24, 22, 32, 30, "saddle")
    c.rect(20, 30, 36, 33, "saddle")
    return c, pal, {"sky": "노을", "camel": "낙타", "saddle": "안장", "desert": "사막", "sun": "해"}, \
        "camel", "낙타", "Camel", "쌍봉 낙타와 파란 안장, 노을 속 큰 해와 모래 언덕"


# ---------------------------------------------------------------- Kenya (Maasai Mara)
@stage("maasai_mara_01")
def giraffe():
    pal = {"sky": "#9fd3ff", "coat": "#f2b84a", "spot": "#a8582a", "tree": "#3f8f4a", "grass": "#c9d86a"}
    c = C(pal, "sky")
    c.ell(54, 22, 12, 5, "tree")
    c.rect(53, 22, 56, 50, "spot")
    c.rect(0, 50, 64, 64, "grass")
    c.ell(22, 40, 12, 7, "coat")                                 # body
    c.poly([(26, 38), (36, 6), (42, 8), (32, 40)], "coat")       # neck
    c.ell(41, 8, 6, 4, "coat")                                   # head
    c.rect(37, 1, 39, 5, "spot")                                 # ossicones
    for x in (13, 19, 26, 31):
        c.rect(x - 1.6, 44, x + 1.6, 60, "coat")
    for x, y in ((16, 38), (24, 36), (28, 42), (19, 43), (31, 28), (33, 20), (36, 13), (29, 34)):
        c.rrect(x - 2, y - 2, x + 2, y + 2, 1, "spot")
    return c, pal, {"sky": "하늘", "coat": "기린", "spot": "무늬·나무줄기", "tree": "아카시아", "grass": "초원"}, \
        "giraffe", "기린", "Giraffe", "긴 목에 사각 무늬 기린, 아카시아, 노란 초원"


@stage("maasai_mara_02")
def lion():
    pal = {"sky": "#9fd3ff", "body": "#e8a54a", "mane": "#b5582a", "grass": "#6cbf5a", "rock": "#9a93b8"}
    c = C(pal, "sky")
    c.ell(46, 50, 22, 12, "rock")
    c.rect(0, 54, 64, 64, "grass")
    c.ell(40, 42, 16, 9, "body")                                  # body on the rock
    c.disc(22, 30, 14, "mane")                                    # mane
    c.disc(22, 31, 8.5, "body")                                   # face
    c.disc(19, 29, 1.4, "mane")
    c.disc(25, 29, 1.4, "mane")
    c.ell(22, 34, 2.4, 1.6, "mane")
    c.line([(54, 40), (60, 32)], 2.4, "body")                     # tail
    c.disc(60, 31, 2.6, "mane")
    for x in (30, 48):
        c.rect(x - 2, 46, x + 2, 54, "body")
    return c, pal, {"sky": "하늘", "body": "사자", "mane": "갈기", "grass": "초원", "rock": "바위"}, \
        "lion", "사자", "Lion", "바위 위의 사자, 둥근 갈기와 얼굴, 꼬리털"


@stage("maasai_mara_03")
def acacia():
    pal = {"sky": "#ff9a5a", "sun": "#ffd24a", "tree": "#3a2f4a", "savanna": "#c9a24a", "hill": "#9a6ab8"}
    c = C(pal, "sky")
    c.disc(40, 34, 12, "sun")
    hills(c, 40, 5, "hill", 10, 30)
    c.rect(0, 48, 64, 64, "savanna")
    c.line([(28, 50), (30, 34), (26, 24)], 3.4, "tree")            # trunk + branches
    c.line([(30, 36), (38, 26)], 2.6, "tree")
    c.ell(24, 20, 18, 5, "tree")                                  # flat crown
    c.ell(38, 24, 12, 4, "tree")
    c.rect(0, 50, 64, 51.6, "tree")
    return c, pal, {"sky": "노을", "sun": "해", "tree": "아카시아", "savanna": "사바나", "hill": "먼 언덕"}, \
        "acacia", "아카시아 나무", "Acacia Tree", "평평한 수관의 아카시아 실루엣, 큰 노을 해, 사바나"


# ======================================================================= OCEANIA
# ---------------------------------------------------------------- Sydney
@stage("sydney_01")
def opera_house():
    pal = {"sky": "#9fd3ff", "shell": "#f8f5ff", "shade": "#b5a6e8", "sea": "#2f6fd6", "base": "#e8b97a"}
    c = C(pal, "sky")
    c.rect(0, 46, 64, 64, "sea")
    c.rect(4, 40, 60, 48, "base")
    for x0, x1, h in ((6, 22, 18), (16, 34, 26), (30, 46, 22), (42, 58, 16)):
        c.poly([(x0, 40), (x1, 40), (x1 - 2, 40 - h)], "shell")
        c.poly([(x1 - 2, 40 - h), (x1, 40), (x1 - 4, 40)], "shade")
    c.rect(4, 48, 60, 50, "shade")
    for x in (10, 28, 46):
        c.rect(x, 54, x + 8, 55.6, "shell")                       # reflections
    return c, pal, {"sky": "하늘", "shell": "조개 지붕", "shade": "지붕 그늘", "sea": "항구", "base": "기단"}, \
        "opera_house", "오페라하우스", "Opera House", "겹친 흰 조개 지붕과 그늘 면, 기단, 항구"


@stage("sydney_02")
def koala():
    pal = {"bg": "#bfe8c8", "fur": "#9a9fb8", "light": "#f2f2fa", "nose": "#3a3a4a", "leaf": "#4caf50"}
    c = C(pal, "bg")
    c.line([(44, 64), (40, 0)], 7, "nose")                       # tree trunk (dark)
    for y in (8, 22):
        frond(c, (42, y), (52, y - 4), (62, y - 2), 4, "leaf")
    c.ell(30, 44, 14, 16, "fur")                                  # body
    c.disc(28, 22, 13, "fur")                                     # head
    c.disc(15, 15, 7, "fur")                                      # ears
    c.disc(41, 15, 7, "fur")
    c.disc(15, 15, 4, "light")
    c.disc(41, 15, 4, "light")
    c.ell(28, 26, 4, 5.5, "nose")                                 # big nose
    c.disc(22, 20, 1.6, "nose")
    c.disc(34, 20, 1.6, "nose")
    c.ell(30, 48, 8, 10, "light")                                 # belly
    c.ell(40, 40, 5, 4, "fur")                                    # arm hugging the tree
    return c, pal, {"bg": "배경", "fur": "털", "light": "귀·배", "nose": "코·나무", "leaf": "유칼립투스"}, \
        "koala", "코알라", "Koala", "나무를 안은 코알라, 큰 둥근 귀와 검은 코, 유칼립투스 잎"


@stage("sydney_03")
def kangaroo():
    pal = {"sky": "#ffb36b", "roo": "#b5683a", "ground": "#e8c27a", "rock": "#c84a3a", "sun": "#ffe26a"}
    c = C(pal, "sky")
    c.disc(14, 16, 8, "sun")
    c.ell(48, 50, 22, 12, "rock")                                  # Uluru
    c.rect(0, 52, 64, 64, "ground")
    c.ell(28, 40, 9, 12, "roo")                                    # body
    c.disc(32, 22, 6, "roo")                                       # head
    c.poly([(30, 18), (32, 8), (34, 18)], "roo")                   # ears
    c.poly([(26, 18), (27, 9), (30, 18)], "roo")
    c.line([(22, 48), (8, 58)], 4, "roo")                          # tail
    c.ell(30, 54, 9, 3, "roo")                                     # feet
    c.line([(34, 34), (38, 40)], 2.4, "roo")                       # arms
    c.disc(34, 21, 1.2, "ground")
    return c, pal, {"sky": "노을", "roo": "캥거루", "ground": "땅", "rock": "울루루", "sun": "해"}, \
        "kangaroo", "캥거루", "Kangaroo", "꼬리로 균형 잡은 캥거루, 큰 귀, 울루루와 노을 해"


# ======================================================================= revisions
# Second pass after the first metrics run: bigger subjects, less empty background, colors that
# meet the guide (min delta E 30, every color >= 4 %, largest <= 45 %). Overrides by stage id.
def under(c, key, draw):
    """Draws `draw(c)` only where the canvas still shows `key` (adds scenery behind the subject)."""
    snap = c.im.copy()
    draw(c)
    idx = c.k[key]
    mask = snap.point(lambda v: 0 if v == idx else 255)
    c.im.paste(snap, (0, 0), mask)


def revise(sid, pal=None, extra=None, behind=None):
    orig = D[sid]

    def wrapped():
        c, p, names, *rest = orig()
        if behind:
            for key, fn in behind:
                under(c, key, fn)
        if extra:
            extra(c)
        if pal:
            p = dict(p)
            p.update(pal)
        return (c, p, names, *rest)
    D[sid] = wrapped


revise("agra_01", pal={"shade": "#7a5fb8", "pool": "#2fb8d8"},
       extra=lambda c: c.poly([(18, 64), (46, 64), (36, 46), (28, 46)], "pool"))
revise("agra_02", behind=[("bg", lambda c: (c.disc(32, 46, 33, "tail"), c.rect(0, 58, 64, 64, "dark")))])
revise("agra_03", pal={"deep": "#b8306a"},
       behind=[("water", lambda c: [c.disc(x, y, r, "pad") for x, y, r in ((12, 54, 13), (54, 52, 12), (8, 14, 11), (58, 12, 10), (34, 60, 9))])],
       extra=lambda c: (c.ell(32, 30, 12, 6, "deep"), c.disc(32, 31, 6.5, "center"), c.ell(32, 41, 18, 5, "petal")))
revise("amsterdam_01", behind=[("sky", lambda c: (c.ell(10, 40, 18, 7, "grass"), c.ell(56, 42, 16, 6, "grass"), cloud(c, 12, 12, 1.4, "sail")))])
revise("amsterdam_02", behind=[("sky", lambda c: (c.rect(0, 44, 64, 54, "stem"), cloud(c, 48, 10, 1.6, "yellow")))],
       extra=lambda c: [c.ell(x, 58, 3.6, 2.6, "red") for x in range(4, 64, 9)])
revise("bangkok_01", behind=[("sky", lambda c: (c.rect(0, 38, 64, 50, "road"), c.disc(52, 8, 6, "body")))],
       extra=lambda c: [c.disc(x, 49, 7, "dark") for x in ()])
revise("bangkok_02", pal={"bg": "#ffc28a", "gold": "#ffe85a"}, behind=[("bg", lambda c: (c.ell(10, 54, 16, 8, "grass"), c.rect(0, 0, 64, 10, "red")))],
       extra=lambda c: (c.rect(14, 24, 42, 28, "gold"), c.disc(28, 31, 3.4, "gold")))
revise("bangkok_03", behind=[("sky", lambda c: (c.ell(4, 34, 14, 22, "tree"), c.ell(60, 36, 14, 20, "tree")))])
revise("beijing_01", extra=lambda c: (c.rect(24, 22, 40, 34, "wall"), c.poly([(22, 24), (42, 24), (38, 16), (26, 16)], "dark"), c.rect(29, 26, 35, 33, "dark"), c.disc(52, 9, 6, "dark")))
revise("beijing_02", pal={"bg": "#9fd8b0"})
revise("beijing_03", pal={"gold": "#ffc93c"}, behind=[("sky", lambda c: (c.ell(6, 50, 12, 12, "roof"), c.ell(58, 50, 12, 12, "roof"), c.rect(0, 0, 64, 4, "red")))],
       extra=lambda c: [c.rect(32 - w + 4, y, 32 + w - 4, y + 2, "gold") for y, w in ((47, 22), (35, 17), (24, 12))])
revise("chichen_itza_01", pal={"shade": "#8a5a2c"}, behind=[("sky", lambda c: (c.ell(6, 38, 12, 14, "jungle"), c.ell(58, 38, 12, 14, "jungle")))],
       extra=lambda c: (c.rect(24, 6, 40, 18, "temple"), c.rect(30, 11, 34, 18, "stone")))
revise("chichen_itza_02", pal={"sand": "#f6e6a8", "sky": "#ff9a5a"},
       extra=lambda c: [c.disc(x, y, 5, "flower") for x, y in ((32, 12), (16, 22), (48, 16))])
revise("chichen_itza_03", pal={"brim": "#a8783a"}, behind=[("bg", lambda c: (c.rect(0, 52, 64, 64, "band"), c.rect(0, 0, 64, 6, "zig")))],
       extra=lambda c: [c.poly([(x, 39), (x + 2.5, 33), (x + 5, 39)], "zig") for x in range(19, 44, 5)])
revise("giza_01", pal={"sun": "#ff6a3c"}, extra=lambda c: c.disc(12, 12, 8, "sun"))
revise("giza_02", pal={"pyramid": "#e8c27a", "desert": "#fff1c8", "shade": "#7a4a2c"},
       extra=lambda c: (c.rect(6, 44, 58, 47, "shade"), c.rect(0, 58, 64, 60, "shade")))
revise("giza_03", pal={"sun": "#ff6a3c", "saddle": "#2f5fd6"}, behind=[("sky", lambda c: c.ell(10, 44, 16, 8, "desert"))],
       extra=lambda c: (c.disc(50, 18, 10, "sun"), c.rect(20, 20, 36, 33, "saddle")))
revise("ha_long_bay_02", pal={"sea": "#3fb8d8"}, extra=lambda c: c.disc(40, 20, 9.5, "sun"))
revise("ha_long_bay_03", pal={"rim": "#a8783a"}, behind=[("sky", lambda c: (hills(c, 26, 6, "rim", 4, 22)))],
       extra=lambda c: (c.line([(12, 43), (24, 58)], 4, "ribbon"), c.line([(52, 43), (40, 58)], 4, "ribbon")))
revise("maasai_mara_01", behind=[("sky", lambda c: (c.ell(54, 22, 16, 7, "tree"), c.ell(8, 40, 14, 10, "tree"), hills(c, 44, 4, "grass", 0, 30)))])
revise("maasai_mara_02", pal={"rock": "#8a7ab8"}, behind=[("sky", lambda c: (hills(c, 42, 6, "grass", 0, 26), c.disc(52, 10, 6, "body")))])
revise("maasai_mara_03", pal={"sun": "#ffe85a", "savanna": "#b8862a"}, behind=[("sky", lambda c: hills(c, 34, 4, "hill", 30, 24))])
revise("machu_picchu_01", extra=lambda c: (c.rect(17, 31, 37, 41, "blanket"), c.rect(17, 34.5, 37, 36.5, "wool")))
revise("machu_picchu_02", pal={"stone": "#8f86a8"}, extra=lambda c: cloud(c, 18, 16, 2.0, "cloud"))
revise("new_york_01", pal={"stone": "#a8784a", "sky": "#ffc09a"}, behind=[("sky", lambda c: (c.rect(0, 40, 64, 52, "water"), c.rect(0, 34, 18, 40, "stone"), c.rect(48, 30, 64, 40, "stone")))],
       extra=lambda c: (c.ell(44.5, 5, 4, 5, "flame"), c.rect(23, 29, 29, 37, "flame")))
revise("new_york_02", pal={"glass": "#5fd8f0", "bg": "#e0d6ff"}, extra=lambda c: c.rect(0, 50, 64, 64, "road"))
revise("new_york_03", pal={"b2": "#b8aef0", "b1": "#4a5590"})
revise("paris_01", behind=[("sky", lambda c: (c.ell(6, 52, 12, 10, "grass"), c.ell(58, 52, 12, 10, "grass"), cloud(c, 30, 8, 1.2, "cloud")))],
       extra=lambda c: (c.rect(16, 37, 48, 41, "gold"), c.rect(23, 23, 41, 26.5, "gold"), c.disc(32, 2, 2, "gold")))
revise("paris_02", pal={"bg": "#ff9fb8"})
revise("paris_03", pal={"sky": "#ffb08a", "stone": "#f2e2c0"})
revise("rio_de_janeiro_01", pal={"statue": "#ffffff", "sky": "#ff9fb0"}, behind=[("sky", lambda c: c.rect(0, 50, 64, 56, "sea"))],
       extra=lambda c: (c.rect(10, 20, 18, 42, "statue"), c.rect(-2, 22, 30, 27, "statue"), c.disc(14, 18, 3.6, "statue"), c.disc(52, 14, 8, "sun")))
revise("rio_de_janeiro_02", behind=[("bg", lambda c: (c.ell(6, 10, 14, 10, "branch"), c.ell(58, 58, 14, 12, "blue"), c.ell(56, 8, 12, 10, "red"), c.ell(8, 60, 12, 8, "yellow")))],
       extra=lambda c: (c.rect(19, 27, 29, 32, "yellow"), c.poly([(35, 11), (43, 16), (35, 20)], "yellow")))
revise("rio_de_janeiro_03", behind=[("sky", lambda c: (cloud(c, 12, 30, 2.0, "car"), c.ell(30, 56, 20, 8, "hill")))],
       extra=lambda c: (c.line([(0, 12), (64, 30)], 2.6, "dark"), c.rect(28, 18, 32, 26, "dark")))
revise("rome_01", pal={"light": "#fff8e0", "stone": "#e0a868"}, extra=lambda c: (c.rect(2, 30, 62, 32, "light"), c.rect(2, 39, 62, 41, "light"), c.rect(2, 48, 62, 50, "light")))
revise("rome_02", pal={"bg": "#8fd8c0"}, behind=[("bg", lambda c: (c.rect(0, 54, 64, 64, "choc"), c.disc(10, 10, 7, "pink"), c.disc(56, 14, 6, "cream")))],
       extra=lambda c: c.poly([(16, 34), (48, 34), (32, 62)], "cone"))
revise("rome_03", behind=[("sky", lambda c: (c.rect(0, 40, 64, 50, "seat"), c.disc(10, 10, 6, "body")))],
       extra=lambda c: c.ell(42, 26, 11, 4.2, "seat"))
revise("santorini_01", pal={"wall": "#ffffff", "sky": "#ff9fb8"}, extra=lambda c: c.rect(0, 52, 8, 64, "sea"))
revise("santorini_02", pal={"cliff": "#e8885a", "thatch": "#8a4a2a"}, behind=[("sky", lambda c: (c.rect(0, 46, 64, 64, "cliff"), cloud(c, 54, 46, 1.6, "white")))])
revise("santorini_03", behind=[("bg", lambda c: (c.ell(54, 12, 14, 12, "leaf"), c.ell(8, 14, 10, 9, "pot"), c.rect(0, 46, 64, 50, "table")))],
       extra=lambda c: [c.ell(x, y, 3.6, 4.4, "olive") for x, y in ((24, 28), (38, 22), (46, 20), (30, 34), (52, 26))])
revise("sydney_01", pal={"shade": "#8a76d0"}, behind=[("sky", lambda c: (c.rect(0, 36, 64, 46, "base"), cloud(c, 52, 10, 1.6, "shell")))])
revise("sydney_02", pal={"light": "#ffffff", "bg": "#a8dcb4"}, behind=[("bg", lambda c: [frond(c, (42, y), (52, y - 4), (64, y - 2), 5, "leaf") for y in (8, 22, 36, 50)])])
revise("sydney_03", pal={"ground": "#f6d890", "sky": "#ff9a5a"}, behind=[("sky", lambda c: (c.rect(0, 46, 64, 52, "ground"), c.disc(14, 16, 9, "sun")))])
revise("zermatt_01", pal={"snow": "#ffffff", "sky": "#7cc0f0"}, behind=[("sky", lambda c: (c.poly([(0, 40), (10, 26), (22, 40)], "snow"), c.poly([(44, 40), (56, 24), (64, 34), (64, 40)], "snow")))])
revise("zermatt_03", behind=[("sky", lambda c: (c.poly([(0, 30), (16, 12), (30, 30)], "roof"), c.poly([(36, 30), (52, 8), (64, 26), (64, 30)], "roof")))],
       extra=lambda c: [c.ell(x + 2, 37, 3.2, 2.4, "flower") for x in range(12, 52, 6)])


# ---- round 2
@stage("giza_02")
def sphinx_v2():
    pal = {"sky": "#9fd3ff", "stone": "#d9a35a", "shade": "#6a3f2a", "desert": "#fff1c8", "palm": "#4fa85a"}
    c = C(pal, "sky")
    c.poly([(44, 8), (66, 34), (22, 34)], "desert")             # far pyramid (pale limestone)
    for x in (56, 62):
        c.rect(x, 22, x + 2, 40, "shade")
        frond(c, (x + 1, 22), (x - 6, 18), (x - 10, 24), 3, "palm")
        frond(c, (x + 1, 22), (x + 6, 16), (x + 10, 22), 3, "palm")
    c.rect(0, 40, 64, 64, "desert")
    c.rect(0, 52, 64, 64, "palm")                                # oasis grass
    c.rect(6, 32, 58, 50, "stone")                               # body
    c.rect(4, 46, 24, 54, "stone")                               # paws
    c.poly([(6, 16), (30, 16), (32, 36), (4, 36)], "stone")      # headdress
    for y in (20, 26, 32):
        c.rect(4, y, 9, y + 2.4, "shade")
        c.rect(27, y, 32, y + 2.4, "shade")
    c.rect(12, 21, 24, 33, "desert")                             # face
    c.rect(14, 24, 16.5, 26.5, "shade")
    c.rect(19.5, 24, 22, 26.5, "shade")
    c.rect(16, 29, 20, 31, "shade")
    c.rect(28, 42, 58, 44.5, "shade")
    return c, pal, {"sky": "하늘", "stone": "석상", "shade": "줄무늬·그늘", "desert": "사막·얼굴", "palm": "오아시스"}, \
        "sphinx", "스핑크스", "Sphinx", "줄무늬 두건의 스핑크스 옆모습과 앞발, 먼 피라미드, 오아시스 야자"


revise("agra_03", extra=lambda c: c.disc(32, 30, 8.5, "center"))
revise("chichen_itza_02", pal={"mesa": "#8a5ab8"})
revise("maasai_mara_03", pal={"sky": "#ff7a6a", "savanna": "#b8862a"})
revise("machu_picchu_01", extra=lambda c: (c.rect(14, 28, 40, 43, "blanket"), c.rect(14, 33, 40, 35.5, "wool"), c.rect(14, 39, 40, 41, "wool")))
revise("new_york_01", pal={"stone": "#8a5a3a"}, extra=lambda c: (c.ell(44.5, 4.5, 5, 6, "flame"), c.rect(22, 28, 30, 38, "flame")))
revise("new_york_02", extra=lambda c: (c.rect(0, 0, 64, 16, "bg"), c.rect(14, 16, 24, 20, "road")))
revise("new_york_03", pal={"b1": "#7a86c8", "b2": "#ffb8d0"})
revise("paris_01", behind=[("sky", lambda c: (c.rect(0, 48, 64, 56, "grass"), cloud(c, 50, 36, 1.4, "cloud"), cloud(c, 10, 30, 1.2, "cloud")))])
revise("paris_02", pal={"crust": "#8a4a1a"})
revise("paris_03", pal={"sky": "#ff9a6a", "shade": "#4a3a6a"})
revise("rio_de_janeiro_01", behind=[("sky", lambda c: c.ell(18, 50, 30, 20, "hill"))])
revise("rio_de_janeiro_02", behind=[("bg", lambda c: (c.ell(62, 32, 8, 10, "yellow"), c.ell(2, 34, 6, 10, "blue")))])
revise("rio_de_janeiro_03", behind=[("sky", lambda c: c.ell(22, 52, 24, 10, "hill"))])
revise("rome_02", behind=[("bg", lambda c: (c.rect(0, 0, 64, 7, "pink"), c.disc(54, 48, 10, "cream"), c.disc(10, 46, 8, "pink")))])
revise("santorini_02", pal={"sky": "#7cc0f0"}, behind=[("sky", lambda c: (cloud(c, 12, 10, 1.7, "white"), cloud(c, 54, 8, 1.3, "white")))])
revise("sydney_01", pal={"sky": "#7cc0f0", "sea": "#2f8f9a"})
revise("sydney_02", behind=[("bg", lambda c: c.rect(0, 56, 64, 64, "leaf"))])
revise("sydney_03", pal={"sky": "#ff9a5a", "roo": "#8a4a2a", "ground": "#f6e6a8", "rock": "#c84a5a", "sun": "#ffffff"},
       behind=[("sky", lambda c: c.ell(48, 46, 26, 14, "rock"))])
revise("zermatt_03", extra=lambda c: c.rect(10, 34, 54, 37.5, "flower"))


# ---- round 3
revise("agra_03", extra=lambda c: (c.ell(32, 30, 14, 7, "deep"), c.disc(32, 30, 8.5, "center")))
revise("paris_01", behind=[("sky", lambda c: (c.ell(4, 46, 10, 6, "cloud"), c.ell(60, 44, 10, 6, "cloud")))])
revise("sydney_03", behind=[("sky", lambda c: c.disc(14, 16, 11, "sun"))])


revise("paris_01", behind=[("sky", lambda c: cloud(c, 48, 6, 1.3, "cloud"))])


# ======================================================================= build
ORDER = ["beijing", "bangkok", "agra", "ha_long_bay", "paris", "rome", "santorini", "amsterdam", "zermatt",
         "new_york", "chichen_itza", "rio_de_janeiro", "machu_picchu", "giza", "maasai_mara", "sydney"]


def render(sid):
    c, pal, names, subj, subj_ko, subj_en, note = D[sid]()
    keys = list(pal)
    g = P.cleanup(c.grid(), 6, [])
    pal_rgb = [P.hexc(pal[k]) for k in keys]
    return g, keys, pal, pal_rgb, names, subj, subj_ko, subj_en, note


if __name__ == "__main__":
    only, sheet = None, None
    for a in sys.argv[1:]:
        if a.startswith("--only="):
            only = set(a[7:].split(","))
        elif a.startswith("--sheet="):
            sheet = a[8:]
    os.makedirs(OUT, exist_ok=True)
    tiles = []
    bad = 0
    for dest in ORDER:
        if only and dest not in only:
            continue
        for n in (1, 2, 3):
            sid = f"{dest}_0{n}"
            g, keys, pal, pal_rgb, names, subj, subj_ko, subj_en, note = render(sid)
            m = P.art_metrics(g, keys, pal_rgb)
            img = P.grid_image(g, pal_rgb)
            img.save(os.path.join(OUT, sid + ".png"))
            with open(os.path.join(OUT, sid + ".json"), "w", encoding="utf-8") as f:
                json.dump({"stage": sid, "destination": dest, "subject": subj, "subject_ko": subj_ko, "subject_en": subj_en,
                           "palette": pal, "names_ko": names, "note": note, "metrics": m}, f, ensure_ascii=False, indent=1)
            shares = " ".join(f"{k}{m['per_color'][k]['share']:.0%}" for k in keys)
            print(f"{sid:20s} {subj:16s} reg {m['regions_total']:3d} thin {m['thin_share']:.1%} minDE {m['min_delta_e']:5} | {shares}")
            for w_ in m["warnings"]:
                print("    WARN", w_)
                bad += 1
            tiles.append(img)
    print("warnings:", bad)
    if sheet:
        cols = 9
        rows = (len(tiles) + cols - 1) // cols
        sh = Image.new("RGB", (cols * 136, rows * 136), (255, 255, 255))
        for i, im in enumerate(tiles):
            sh.paste(im.resize((128, 128), Image.NEAREST), ((i % cols) * 136, (i // cols) * 136))
        sh.save(sheet)
