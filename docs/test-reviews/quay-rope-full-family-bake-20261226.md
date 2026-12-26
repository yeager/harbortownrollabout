# Full-family quay-rope bake, isolated AMD candidate — 2026-12-26

## Scope and source

An untouched control and a candidate were archived from game `main` `5cb532423ba84ce99fa4d3c02a3fd3cb1f26380f` under `/home/yeager/.cache/ht-rope-full-family-plan-20261226/{control,candidate}`. The candidate changes only scratch copies of `scripts/main.gd`, `scripts/equipment_warmup.gd`, a texture generator and ten 512² albedo/roughness maps. The maps reproduce the existing game's braid formula; the [12-strand polyester reference](https://shop.marlowropes.com/content/files/datasheets/leisure%20marine/12%20strand%20polyester%20datasheet%20ma%20da%20010%20issue%202.pdf) informed the earlier rope pilot. No external image pixels were used. The pinned Godot NG binary was `4.8.stable_harbortown2.harbortown.26443087b`.

The scratch candidate replaces the rope shader on 43 nodes: four south-basin lines and four bollard eyes, plus seven marina bow lines, fourteen side lines, seven spliced eyes and seven throats. Both game-side shader constructors and the equipment-warmup preload are absent. A scene probe found zero remaining `quay_rope.gdshader` materials. The old shader file was left in scratch for review. The previous diagnostic trace attributed about 105 ms of Bakery frame-152 first-use work to this shader; removing its use does not establish a frame-rate gain, and a separate buoy-shell bind remains.

## Checks

- The candidate imported and `tests/south_quay.gd` and `tests/boat_wakes.gd` passed under fresh absolute XDG profiles. A first attempt to replace the bollard TorusMesh broke an existing assertion; the final scratch candidate retains its mesh and uses a matching eye texture.
- A scratch 90-wave-pose probe verified 25 unique moving-line materials and physical 34 mm braid pitch. All six rope families retained their surface, triangle and AABB counts. The four south lines each added eight UV-seam vertices, with no new triangles.
- Eight paired AMD OpenGL close views covered day, wet, night and rolled-wave states across the six rope families. Side, bow, south line/eye, splice and throat shapes and braid flow were inspected. The largest full-image channel difference was 52/255, outside the central south-line rope region; that region had none over 32/255. The wet eye and rolled night splice views had none over 32/255.
- A fresh-profile OpenGL Compatibility, Separate, 240-frame Bakery control/candidate pair had 240/240 focused frames, identical non-timing CSV rows on every frame, and byte-identical full endpoint PNGs (SHA-256 `2c4067a599903c36b384e21d55404870d13d4ec5c2165b9902c6e75872aa7b9b`). Both logs have the same `Parameter "monitors" is null` engine diagnostic and no script error.
- An isolated pinned headless 6,000-frame compute/update/update/compute check took 8.146/8.145 ms for compute controls and 24.120/24.350 ms with material UV setters. The roughly 2.7 µs incremental synthetic-frame cost excludes actual GLES3 render-thread synchronization. The 25 lines can trigger up to 46 property setters per wave frame.

The graphical route was **not** pressure-gated, so its frame-time columns are not a performance comparison. No source was integrated into the active game or engine; no FPS or Windows claim follows.

## Reproduction and next gate

Temporary private scratch evidence, including the candidate source, capture scripts and raw logs, is under `/home/yeager/.cache/ht-rope-full-family-plan-20261226/`. It is not part of this repository. From either temporary archived project directory, with distinct fresh absolute `XDG_DATA_HOME`, `XDG_CONFIG_HOME` and `XDG_CACHE_HOME` values, run:

```sh
godot-4.8 --headless --path . --script res://tests/south_quay.gd
godot-4.8 --headless --path . --script res://tests/boat_wakes.gd
godot-4.8 --headless --path . --script res://tools/rope_geometry_inventory.gd
```

The scratch-only `run_views.py` captures matched close views. The scratch-only `run_route_focus.py control full-family` followed by `run_route_focus.py candidate full-family` captures the fixed-paint route. On the temporary candidate, `res://tools/rope_family_probe.gd` checks 90 wave poses and `res://tools/rope_uv_update_cost.gd` measures isolated material setters. Those scripts are absent from the committed game. The two route commands require an active X11 display; their runner supplies fresh per-run XDG and Mesa cache directories and keeps that process's window focused.

Before integration, pass a quiet 30-second `python3 tools/benchmark_ccd_guard.py --seconds 30 --cores 0-7,16-23 --threshold 0.25` preflight, then a cold-cache current-main A/B/B/A with matched route/image/draw checks, startup cost and rendered material-update attribution. Measure native Windows performance separately. If the host gate rejects load, stop rather than treating the diagnostic frame times as FPS evidence.
