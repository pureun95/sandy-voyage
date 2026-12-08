"""Phase 6 STEP 5: development sound candidates, synthesized in-house (sine partials + filtered
noise, no samples, no outside material, so no license question). Clear glass and soft sand.

    python tools/make_dev_sounds.py [--out=assets/audio/dev]

Writes 16-bit mono WAV (22.05 kHz). data/sounds.json "candidates" maps the game events to these
files; debug builds play them (settings "효과음 후보"), release builds only read "events" (empty
until real, approved audio exists). Standard library only.
"""
import math
import os
import random
import struct
import sys
import wave

SR = 22050
rng = random.Random(7)


def silence(sec):
    return [0.0] * int(SR * sec)


def mix(dst, src, at=0.0, gain=1.0):
    o = int(at * SR)
    if len(dst) < o + len(src):
        dst.extend([0.0] * (o + len(src) - len(dst)))
    for i, v in enumerate(src):
        dst[o + i] += v * gain
    return dst


def env(n, attack, decay_tau):
    a = max(1, int(attack * SR))
    return [(i / a if i < a else 1.0) * math.exp(-max(0, i - a) / (decay_tau * SR)) for i in range(n)]


def glass(freq, sec, tau, partials=((1.0, 1.0), (2.76, 0.42), (5.40, 0.18), (8.93, 0.06)), attack=0.002, bend=0.0):
    """Struck glass: inharmonic partials, the high ones dying faster."""
    n = int(sec * SR)
    out = [0.0] * n
    for ratio, amp in partials:
        f = freq * ratio
        t_ = tau / (1.0 + 0.6 * (ratio - 1.0))
        e = env(n, attack, t_)
        ph = rng.random() * math.tau
        for i in range(n):
            ff = f * (1.0 + bend * math.exp(-i / (0.03 * SR)))
            out[i] += amp * e[i] * math.sin(ph + math.tau * ff * i / SR)
    return out


def noise(sec, cutoff, hp=0.0):
    """White noise through a one-pole low-pass (and optional one-pole high-pass)."""
    n = int(sec * SR)
    a = math.exp(-math.tau * cutoff / SR)
    b = math.exp(-math.tau * hp / SR) if hp > 0 else 0.0
    y = 0.0
    lp_prev = 0.0
    hp_y = 0.0
    out = []
    for _ in range(n):
        x = rng.uniform(-1, 1)
        y = (1 - a) * x + a * y
        if hp > 0:
            hp_y = b * (hp_y + y - lp_prev)
            lp_prev = y
            out.append(hp_y)
        else:
            out.append(y)
    return out


def shape(sig, e):
    return [s * v for s, v in zip(sig, e)]


def norm(sig, peak):
    m = max(1e-9, max(abs(v) for v in sig))
    return [v / m * peak for v in sig]


def fade(sig, sec_in=0.003, sec_out=0.02):
    n = len(sig)
    a, b = int(sec_in * SR), int(sec_out * SR)
    for i in range(min(a, n)):
        sig[i] *= i / a
    for i in range(min(b, n)):
        sig[n - 1 - i] *= i / b
    return sig


def write(path, sig):
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, v)) * 32767)) for v in sig))


NOTE = {n: 440.0 * 2 ** ((i - 9) / 12) for i, n in enumerate(["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"])}


def hz(name):
    return NOTE[name[:-1]] * 2 ** (int(name[-1]) - 4)


def make_all():
    s = {}
    # UI tap: a tiny, high, soft glass tick.
    s["ui_tap"] = fade(norm(glass(2350, 0.09, 0.025, ((1.0, 1.0), (2.76, 0.25))), 0.30))
    # Pick up: a soft rising "tuk" (glass lifted off the tray).
    t = glass(820, 0.12, 0.04, ((1.0, 1.0), (2.76, 0.2)), bend=-0.06)
    s["drag_start"] = fade(norm(mix(t, shape(noise(0.05, 3000, 600), env(int(0.05 * SR), 0.002, 0.012)), 0, 0.25), 0.34))
    # Land: glass clink + a low, soft contact thump.
    clink = glass(1320, 0.30, 0.09)
    thump = shape([math.sin(math.tau * 150 * i / SR) for i in range(int(0.06 * SR))], env(int(0.06 * SR), 0.002, 0.015))
    s["block_land"] = fade(norm(mix(clink, thump, 0, 0.9), 0.42))
    # Refused move: two muted low taps (no buzzer).
    tap = shape([math.sin(math.tau * 210 * i / SR) for i in range(int(0.07 * SR))], env(int(0.07 * SR), 0.002, 0.014))
    tap = mix(tap, shape(noise(0.04, 900), env(int(0.04 * SR), 0.001, 0.008)), 0, 0.5)
    blk = mix(list(tap), [v * 0.8 for v in tap], 0.085)
    s["blocked"] = fade(norm(blk, 0.40))
    # Sand: a short, soft grain hiss (pitch varied by the game as the vessel fills).
    g = shape(noise(0.07, 5200, 1400), env(int(0.07 * SR), 0.006, 0.018))
    g = mix(g, glass(3900, 0.05, 0.01, ((1.0, 1.0),)), 0.004, 0.12)
    s["collect_grain"] = fade(norm(g, 0.22))
    # Vessel full: bright glass chime (major third + fifth).
    ch = []
    for i, n in enumerate(["C6", "E6", "G6"]):
        mix(ch, glass(hz(n), 1.1, 0.35), i * 0.035, 1.0 - i * 0.2)
    s["block_full"] = fade(norm(ch, 0.48), 0.002, 0.15)
    # Last vessel: rising arpeggio.
    ar = []
    for i, n in enumerate(["G5", "C6", "E6", "G6"]):
        mix(ar, glass(hz(n), 1.2, 0.4), i * 0.09, 0.9)
    s["last_block"] = fade(norm(ar, 0.5), 0.002, 0.2)
    # Stage clear: arpeggio over a soft pad, with a sand shimmer.
    cl = []
    for i, n in enumerate(["C5", "E5", "G5", "C6", "D6", "E6"]):
        mix(cl, glass(hz(n), 1.6, 0.55), i * 0.11, 0.8)
    pad = [0.0] * int(1.9 * SR)
    for n in ("C4", "G4", "E5"):
        f = hz(n)
        for i in range(len(pad)):
            tt = i / SR
            pad[i] += 0.18 * math.sin(math.tau * f * tt) * min(1.0, tt / 0.4) * math.exp(-tt / 1.1)
    mix(cl, pad)
    mix(cl, shape(noise(1.2, 7000, 3000), env(int(1.2 * SR), 0.3, 0.35)), 0.2, 0.08)
    s["stage_clear"] = fade(norm(cl, 0.55), 0.002, 0.3)
    # New postcard: paper whoosh + two bells.
    pc = shape(noise(0.45, 2400, 300), [math.sin(math.pi * i / (0.45 * SR)) ** 2 for i in range(int(0.45 * SR))])
    pc = [v * 0.5 for v in pc]
    mix(pc, glass(hz("E6"), 1.0, 0.3), 0.30, 0.9)
    mix(pc, glass(hz("B6"), 1.0, 0.3), 0.42, 0.7)
    s["postcard_new"] = fade(norm(pc, 0.5), 0.01, 0.2)
    return s


def make_music(sec=16.0):
    """Calm loop: four pastel chords (4 s each), slow pads + sparse pentatonic glass notes.
    The tail is folded onto the start, so the loop has no click and no gap."""
    n = int(sec * SR)
    out = [0.0] * (n + int(3 * SR))
    chords = [["C3", "G3", "E4", "B4"], ["A2", "E3", "C4", "G4"], ["F2", "C3", "A3", "E4"], ["G2", "D3", "B3", "E4"]]
    for ci, ch in enumerate(chords):
        start = ci * 4.0
        for nn in ch:
            f = hz(nn)
            ln = int(6.0 * SR)
            o = int(start * SR)
            for i in range(ln):
                tt = i / SR
                e = min(1.0, tt / 1.2) * (1.0 if tt < 4.0 else math.exp(-(tt - 4.0) / 0.7))
                out[o + i] += 0.07 * e * (math.sin(math.tau * f * tt) + 0.25 * math.sin(math.tau * 2 * f * tt + 0.3))
    penta = ["C5", "D5", "E5", "G5", "A5", "C6"]
    t = 0.5
    while t < sec - 0.2:
        mix(out, glass(hz(rng.choice(penta)), 1.4, 0.45), t, 0.10)
        t += rng.choice([1.0, 1.0, 1.5, 2.0])
    tail = out[n:]
    out = out[:n]
    for i, v in enumerate(tail):
        if i < n:
            out[i] += v
    return norm(out, 0.5)


def main():
    out_dir = os.path.join("assets", "audio", "dev")
    for a in sys.argv[1:]:
        if a.startswith("--out="):
            out_dir = a[6:]
    os.makedirs(out_dir, exist_ok=True)
    for name, sig in make_all().items():
        write(os.path.join(out_dir, f"{name}.wav"), sig)
        print(f"{name:14s} {len(sig) / SR:.2f}s")
    write(os.path.join(out_dir, "music_calm_loop.wav"), make_music())
    print("music_calm_loop 16.00s")


if __name__ == "__main__":
    main()
