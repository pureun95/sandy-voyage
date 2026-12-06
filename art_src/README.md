# art_src — landscape source material (not game content)

`art_src/.gdignore` makes Godot skip this folder: nothing here is imported, loaded by the
game, or packed into the Android build. Game-side candidates live in `assets/destinations/`.

Committed (sources):
- reference images, e.g. `gyeongju/bulguksa_reference.png` (v1), `bulguksa_reference_v2.png`
- fixed sand palettes, e.g. `gyeongju/gyeongju_palette8.json` (key, name_ko, color)
- puzzle touch-up specs, e.g. `gyeongju/gyeongju_s1_v2_touchup.json`

Not committed (regenerated review outputs, see `.gitignore`): `*_comparison.png`,
`*_auto.png`, `*_report.json`, `album_display_check.png`.

Regenerate the Bulguksa v2 candidates (album 256 + puzzle 128):

    python tools/landscape_pipeline.py art_src/gyeongju/bulguksa_reference_v2.png \
        assets/destinations/gyeongju gyeongju_s1_v2 \
        --blank 535,423,717,482,545,452 --puzzle-tiny 5 \
        --palette art_src/gyeongju/gyeongju_palette8.json \
        --touchup art_src/gyeongju/gyeongju_s1_v2_touchup.json \
        --auto-copy art_src/gyeongju/gyeongju_s1_v2_puzzle128_auto.png \
        --roi stairs_all:330,570,930,1200 --roi upper_flight:470,600,790,770 \
        --roi arch:490,790,750,965 --roi lower_flight:350,965,910,1190 \
        --roi rail_left:255,830,445,1190 --roi rail_right:805,830,1000,1190 \
        --report art_src/gyeongju/gyeongju_s1_v2_report.json

Check against the game's loader: `godot --headless --path . -s res://tests/check_landscape_candidate.gd -- <puzzle.png> <album.png>`

Regenerate Gyeongju 2 (Cheomseongdae) and 3 (Donggung Palace & Wolji Pond). Each stage has its own
8-key palette. The first run writes the album 256 and the automatic puzzle 128; the second run applies
the touch-up, and only its puzzle is kept, as `gyeongju_sN_refined_puzzle128.png` (its album output
is identical to the first run's):

    python tools/landscape_pipeline.py art_src/gyeongju/cheomseongdae_reference.png \
        assets/destinations/gyeongju gyeongju_s2 --puzzle-tiny 5 \
        --palette art_src/gyeongju/gyeongju_s2_palette8.json \
        --roi tower:435,170,925,920 --roi sky:0,0,1254,560 \
        --report art_src/gyeongju/gyeongju_s2_report.json
    python tools/landscape_pipeline.py art_src/gyeongju/cheomseongdae_reference.png <tmp> \
        gyeongju_s2_refined --puzzle-tiny 5 \
        --palette art_src/gyeongju/gyeongju_s2_palette8.json \
        --touchup art_src/gyeongju/gyeongju_s2_refined_touchup.json \
        --roi tower:435,170,925,920 --roi sky:0,0,1254,560 \
        --report art_src/gyeongju/gyeongju_s2_refined_report.json
    # same for s3: donggung_wolji_reference.png, gyeongju_s3_palette8.json,
    # gyeongju_s3_refined_touchup.json, --roi pavilion:440,300,1160,640 --roi roof:440,300,1160,520
    # --roi reflection:440,740,1160,1100

## pop/ — Pop Pixel puzzle art (Phase 2.2 prototype)

Puzzle-only art (the reward postcard stays the landscape album image). `pop/make_hawaii_pop.py`
draws the Hawaii 1 candidates (palm tree, surfboard) on a 64x64 grid with 5 flat colors and
writes `assets/puzzles/hawaii/hawaii_01_pop_<name>_64.png` + a nearest x2 `_128.png`:

    python art_src/pop/make_hawaii_pop.py

Palettes must match `data/stages.json` hawaii_01 `puzzle_variants`.
