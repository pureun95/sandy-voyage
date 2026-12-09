"""Phase 7 STEP 3: level report of the development sounds (stdlib only).

    python tools/audio_levels.py [--out=review/phase7/audio/levels.json]

Per WAV mapped in data/sounds.json "candidates": length, peak dBFS, RMS dBFS, and the level as the
game plays it (RMS + the event's limits.volume_db + the volume the call site passes; collect_grain
is called at -6 dB, music plays at music_volume_db). Numbers only: loudness as heard depends on the
device speaker and must be checked by ear (not done).
"""
import json
import math
import os
import struct
import sys
import wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CALL_DB = {"collect_grain": -6.0}   # scripts/ui/game_screen.gd Sfx.play("collect_grain", -6.0, ...)


def levels(path):
    with wave.open(path, "rb") as w:
        n, ch, sw, sr = w.getnframes(), w.getnchannels(), w.getsampwidth(), w.getframerate()
        raw = w.readframes(n)
    assert sw == 2, "16-bit expected"
    vals = struct.unpack("<%dh" % (len(raw) // 2), raw)
    peak = max(abs(v) for v in vals) / 32768.0
    rms = math.sqrt(sum(v * v for v in vals) / max(1, len(vals))) / 32768.0
    db = lambda x: round(20 * math.log10(x), 1) if x > 0 else -120.0
    return {"seconds": round(n / sr, 3), "rate": sr, "channels": ch, "peak_dbfs": db(peak), "rms_dbfs": db(rms),
            "bytes": os.path.getsize(path)}


def main():
    out = os.path.join(ROOT, "review", "phase7", "audio", "levels.json")
    for a in sys.argv[1:]:
        if a.startswith("--out="):
            out = a[6:]
    cfg = json.load(open(os.path.join(ROOT, "data", "sounds.json"), encoding="utf-8"))
    cand = cfg["candidates"]
    rows = []
    for ev, res in list(cand["events"].items()) + [("music", cand["music"])]:
        p = os.path.join(ROOT, res.replace("res://", ""))
        lv = levels(p)
        add = cfg.get("limits", {}).get(ev, {}).get("volume_db", 0.0) + CALL_DB.get(ev, 0.0)
        if ev == "music":
            add = cfg.get("music_volume_db", -14.0)
        lv.update({"event": ev, "file": res, "gain_db": add, "played_rms_dbfs": round(lv["rms_dbfs"] + add, 1),
                   "limits": cfg.get("limits", {}).get(ev, {})})
        rows.append(lv)
    eff = [r["played_rms_dbfs"] for r in rows if r["event"] != "music"]
    summary = {"events": len(rows) - 1, "played_rms_range_db": [min(eff), max(eff)], "spread_db": round(max(eff) - min(eff), 1),
               "total_bytes": sum(r["bytes"] for r in rows)}
    os.makedirs(os.path.dirname(out), exist_ok=True)
    json.dump({"summary": summary, "rows": rows}, open(out, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    for r in rows:
        print("%-14s %5.2fs peak %6.1f rms %6.1f gain %5.1f -> played rms %6.1f dBFS" % (
            r["event"], r["seconds"], r["peak_dbfs"], r["rms_dbfs"], r["gain_db"], r["played_rms_dbfs"]))
    print(summary)


if __name__ == "__main__":
    main()
