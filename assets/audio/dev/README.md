# Development sounds (not release audio)

These 10 files are **development candidates**. They are not the approved release audio, and no one has listened to them on a device yet.

## Where they come from

| | |
|---|---|
| Generator | `tools/make_dev_sounds.py` (Python standard library only) |
| Method | Pure synthesis: sine partials (struck-glass model) plus filtered white noise. Envelopes, fades and normalisation are done in code. |
| Outside material | **None.** No samples, recordings, presets, sample packs or AI audio services. |
| Randomness | Fixed seed (`random.Random(7)`), so the output is reproducible. |
| Reproduction check | On 2026-12-09, regenerating with `python tools/make_dev_sounds.py --out=<dir>` gave files byte-identical to these 10 (same SHA-256). |
| Format | 16-bit mono WAV, 22,050 Hz. 9 effects plus a 16-second music loop. About 1.0 MB in total. |

## License status

The sounds were generated from scratch by project code, so there is no third-party right to clear. Two things are still the owner's decision and are **not decided here**:

- whether they may ship at all;
- which license or notice the project uses for its own assets.

They do **not** need an attribution file, because nothing from outside is included.

## How the game uses them

`data/sounds.json` has two parts:

- **`events` / `music`** is the **release mapping**. It is still empty, so release builds are silent.
- **`candidates`** maps the 9 events and the music to the files here.

`scripts/autoload/sfx.gd` loads `candidates` only when both of these hold:

- the build is a debug build;
- the debug setting "효과음 후보" is on (the default).

Release builds never read `candidates`.

## Release export

The release preset **"Android"** (Play AAB) excludes `assets/audio/dev/*`, so these files are not in the bundle:

- `export_presets.cfg` sets the `exclude_filter`.
- `tools/android/release_expectations.json` checks it.
- `tools/android/verify_release.py` checks both the preflight and the built AAB.

The device-test preset **"Android APK (device test)"** keeps the files, so debug APKs still play them. A missing file is skipped without an error: the event stays silent and its path is listed in `Sfx.load_skipped`.

## Checking them

- **Debug builds:** Settings, then "Sound test (debug)". It plays each event and the music loop through `Sfx`, with the same volume offsets and voice limits the game uses.
- **Levels:** `python tools/audio_levels.py` writes `review/phase7/audio/levels.json` with peak, RMS and level as played.

## Still to do

- Listen on real phones and set the final balance.
- Choose, record or license the release audio.
- Fill in the release mapping in `data/sounds.json`.
