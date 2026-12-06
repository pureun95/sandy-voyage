"""Pop Pixel puzzle art for the Hawaii 1 prototype (Phase 2.2).

Draws two candidates on a 64x64 pixel grid with exactly five flat colors (no outlines,
gradients or dithering) and writes the 64 px original plus a nearest-neighbour 128 px copy
(one art pixel = 2x2 sand grains). Both candidates share the background (sky, sun, sea,
island) so a comparison isolates the central object.

    python art_src/pop/make_hawaii_pop.py [out_dir]

Default out_dir: assets/puzzles/hawaii. Needs Pillow.
"""
import math
import os
import sys

from PIL import Image, ImageDraw

N = 64

# Pop palette (sand colors). Keys must match data/stages.json puzzle_variants palettes.
SKY = (0x6E, 0xC4, 0xFA)
SEA = (0x1F, 0x6B, 0xD6)
SAND = (0xFF, 0xD3, 0x4E)
LEAF = (0x2F, 0xC0, 0x5A)
TRUNK = (0xA8, 0x5A, 0x2C)
BOARD = (0xFF, 0x4F, 0x6A)
STRIPE = (0xFF, 0xFF, 0xFF)


def disc(d, cx, cy, r, col):
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=col)


def stroke(d, pts, r0, r1, col):
    """Thick tapered stroke through `pts` (dense circles, no anti-aliasing)."""
    total = len(pts) - 1
    for i, (x, y) in enumerate(pts):
        r = r0 + (r1 - r0) * (i / max(total, 1))
        disc(d, x, y, r, col)


def bezier(p0, p1, p2, steps=60):
    out = []
    for i in range(steps + 1):
        t = i / steps
        x = (1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0]
        y = (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1]
        out.append((x, y))
    return out


def background(sun=True):
    img = Image.new("RGB", (N, N), SKY)
    d = ImageDraw.Draw(img)
    if sun:
        disc(d, 53, 9, 5.6, SAND)
    # Sea from the horizon down; island mound in the middle of the bottom.
    d.rectangle([0, 36, N - 1, N - 1], fill=SEA)
    d.ellipse([3, 46, 61, 80], fill=SAND)
    return img, d


def palm():
    img, d = background()
    # Trunk: one thick curve leaning right, rooted in the island.
    stroke(d, bezier((26, 60), (23, 38), (33, 22)), 3.8, 2.6, TRUNK)
    top = (33, 20)
    # Six broad fronds drooping from the crown.
    fronds = [
        ((top[0] - 10, top[1] - 10), (top[0] - 24, top[1] + 2), 4.4),
        ((top[0] - 7, top[1] - 9), (top[0] - 17, top[1] - 14), 4.0),
        ((top[0] + 1, top[1] - 12), (top[0] + 6, top[1] - 17), 3.6),
        ((top[0] + 9, top[1] - 10), (top[0] + 20, top[1] - 8), 4.0),
        ((top[0] + 12, top[1] - 5), (top[0] + 24, top[1] + 5), 4.4),
        ((top[0] - 4, top[1] - 2), (top[0] - 13, top[1] + 12), 3.6),
        ((top[0] + 5, top[1] - 1), (top[0] + 13, top[1] + 12), 3.4),
    ]
    for ctrl, end, w in fronds:
        stroke(d, bezier(top, ctrl, end, 40), w, 1.4, LEAF)
    disc(d, top[0], top[1] - 2, 5.0, LEAF)
    # Coconuts (trunk color: one connected brown region with the trunk).
    for cx, cy in ((29.5, 23.5), (35.5, 23.5), (32.5, 26.5)):
        disc(d, cx, cy, 2.6, TRUNK)
    return img


def surfboard():
    img, d = background()
    # A big board stuck nose-up in the island, tilted ~14 degrees, white center stripe.
    cx, cy, half_l, half_w = 29.0, 30.0, 26.0, 10.5
    ang = math.radians(14)
    ux, uy = math.sin(ang), -math.cos(ang)   # long axis (towards the nose)
    vx, vy = math.cos(ang), math.sin(ang)    # short axis
    for y in range(N):
        for x in range(N):
            px, py = x + 0.5 - cx, y + 0.5 - cy
            a = px * ux + py * uy           # along the board
            b = px * vx + py * vy           # across
            if abs(a) > half_l:
                continue
            # Pointed nose, rounder tail: width profile along the board.
            t = a / half_l
            prof = math.sqrt(max(0.0, 1 - t * t)) if t > 0 else math.sqrt(max(0.0, 1 - (t * t) ** 2))
            w = half_w * prof
            if abs(b) <= w:
                stripe = abs(b) <= 3.1 and -0.84 < t < 0.78
                img.putpixel((x, y), STRIPE if stripe else BOARD)
    # Island in front of the tail so the board looks planted.
    d.ellipse([3, 50, 61, 84], fill=SAND)
    return img


def save(img, out_dir, name, colors):
    os.makedirs(out_dir, exist_ok=True)
    used = {c for c in img.getdata()}
    assert used <= set(colors), (name, used - set(colors))
    img.save(os.path.join(out_dir, f"hawaii_01_pop_{name}_64.png"))
    img.resize((N * 2, N * 2), Image.NEAREST).save(os.path.join(out_dir, f"hawaii_01_pop_{name}_128.png"))
    print(name, {"#%02x%02x%02x" % c: sum(1 for p in img.getdata() if p == c) * 4 for c in colors})


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join("assets", "puzzles", "hawaii")
    save(palm(), out, "palm", [SKY, SEA, SAND, LEAF, TRUNK])
    save(surfboard(), out, "surf", [SKY, SEA, SAND, BOARD, STRIPE])
