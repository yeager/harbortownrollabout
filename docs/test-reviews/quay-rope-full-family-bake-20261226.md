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

## Cold-cache frame-152 check and rejected held-out series

A later scratch A/B/B/A used the same exact-main archives, pinned AMD OpenGL engine, 240-frame Bakery route, fresh per-run XDG and Mesa shader caches, Separate render thread, fixed traffic paint and `--render-times --engine-times`. The 30-second CCD preflight passed with a maximum 0.21 unrelated cores against the 0.25-core limit. All four runs exited 0 with 240/240 focus, identical non-timing CSV rows including draw calls and primitives, and byte-identical full endpoint PNGs. The same `Parameter "monitors" is null` diagnostic appeared in each log.

| Run order | Control A1 | Candidate B1 | Candidate B2 | Control A2 |
| --- | ---: | ---: | ---: | ---: |
| Frame 152 wall time (ms) | 215.888 | 113.238 | 114.037 | 214.951 |
| Frame 152 process-frame wait (ms) | 212.073 | 109.397 | 110.316 | 211.165 |
| Median frame time (ms) | 12.021 | 11.242 | 11.277 | 11.080 |
| City-ready setup wall time (s) | 10.636 | 9.988 | 9.486 | 9.430 |

The roughly 101–103 ms alternating frame-152 difference is consistent with removing the previously attributed rope shader specialization. The high process-frame wait localizes that difference to render-side completion rather than the game-update loop; this product-binary run did not capture a per-shader bind identity. The frame medians drift by run order and the adjacent pairs disagree on a steady FPS benefit. City-ready startup times also fall through the sequence, so no startup-cost conclusion follows. The preflight did not measure unrelated CCD load during each run; A1's before-scene CPU pressure average was elevated.

A held-out run added one-second CCD and PSI logging during every process. Its separate 30-second preflight passed (maximum 0.20 unrelated cores), but control A1 had eight of 27 seconds over the 0.25-core limit, reaching 1.59 unrelated cores. That run is invalid for timing, and B1/B2/A2 were not launched. The earlier diagnostic engine's bind logger was no longer present in the available scratch binary, so no new shader-identity trace was collected. Stop further timing until other local jobs finish and a genuinely quiet window passes both preflight and per-run gates. The active source remains unchanged; no steady FPS or Windows result is established.

Temporary private evidence: `/home/yeager/.cache/ht-rope-full-family-plan-20261226/cold-abba/`, `cold-abba-preflight.log`, `cold-abba-held/A1/`, and `cold-abba-held-preflight.log`.

## Render-path material-update probe, 27 December 2026

An isolated diagnostic copy of pinned Godot NG instrumented the actual GLES3 `MaterialData::update_parameters` path and `glBufferData` UBO branch. A textured 25-material fixture used the baked-rope candidate's albedo/roughness maps and the same 21 scale+offset plus four scale-only setter pattern, with the game's Linux `thread_model=1`. Across 240 steady update batches, each batch performed 25 coalesced material updates and 25 GL UBO uploads totaling 3,200 bytes. Render-side CPU update-call median/p95/max were 3.144/5.352/23.475 µs; the first initialization batch took 26.960 µs. A separate textured run without the upload counter had a similar 3.123 µs median. The isolated engine and game worktrees were untouched; full fixture and logs are in `/home/yeager/.cache/ht-rope-render-material-26443/RESULT.md`.

This establishes a small **steady CPU submission cost** for the material-update pattern on AMD Linux, while `glBufferData` may defer GPU work. It is not a whole-frame FPS or Windows result. The earlier frame-152 cold A/B/B/A used Separate render mode; the fixture above used the game's configured safe mode. A guarded current-main cold-start and moving-route A/B/B/A with per-run host-load, startup and image checks is still required before integrating the bake or claiming a stutter/FPS gain.

## Current-main safe-render cold-bind identity, 27 December 2026

A fresh, clean archive of authoritative `main` `5222f6f2` and an isolated copy with the full-family rope delta were imported under pinned Godot NG `26443087b`. A separate diagnostic engine copy logged opaque shader binds longer than 20 ms, classifying the rope, buoy shell and zinc shaders by unique source tokens. Both 240-frame Bakery drives used the game's Linux safe render mode (`thread_model=1`), fresh profiles, fixed traffic paint and the same night/performance settings. All 240 non-timing CSV rows matched, including world position, draw calls, primitives, settings and focus. Both drives covered 29.000 m with path checksum `1005984094`; their full endpoint PNGs were byte-identical (SHA-256 `777a2cad7a32120282169843c2dca9929825762b0a1f031f3852ef93129f915f`). Neither had a script error.

Between route markers 151 and 152, the control logged both `quay_rope` and the dynamic `buoy_shell` at the east quay, each with opaque variant 0 and specialization `26477175`. The rope-bake candidate logged only `buoy_shell` there. Neither logged zinc. This identifies the remaining shell bind on the game-equivalent render mode and confirms removal of the targeted rope bind in this scratch route. The logger and its material-update counter perturb execution, and no quiet-host CPU/PSI gate ran, so these runs support shader identity and route/image parity **only**. Their duration and frame-time columns cannot establish an FPS improvement. The active game and pinned engine were unchanged. Private reproduction details and raw route files are in `/home/yeager/.cache/ht-safe-rope-bind-current-20261227/RESULT.md`.

The next candidate needs a new dynamic-shell design; the previously rejected shorter shell shader incurred a similar cold bind. The rope bake still requires quiet-host, per-run guarded current-main A/B/B/A timing, startup and native-platform checks before integration or FPS claims.

## Rejected built-in shell material trial, 27 December 2026

A clean `e0612f9a` main archive supplied an isolated control and a new shell candidate. The candidate replaced the shell's custom shader with `StandardMaterial3D`: local baked albedo/roughness maps retained the static plastic, tape, scuff and collar detail; a world-triplanar UV2 detail tint followed the moving wet/submerged colour waterline; the small collar-rib displacement moved into mesh generation. This differs from the earlier shorter-custom-shader bake because it removes the custom shell shader entirely. The active source and engine were not edited.

Both scratch copies imported with pinned Godot NG and passed paired 960×600 close captures for daylight macro, wet rolled daylight and rolled night. The candidate retained the overall form and moving colour waterline, but differed from control at 8,337 / 12,028 / 964 pixels above 8/255 respectively; maxima were 70 / 46 / 34 per channel. Daylight plastic, night tape and wet highlights were visibly different. Godot's built-in detail layer cannot apply the original **world-height wet roughness** while simultaneously using the local tape/scuff roughness map in one pass. A second overlay would add draws and another shader variant. The new generated detail/triplanar variant also has unproven cold-bind behavior. Reject before route timing. No CPU/PSI gate, FPS result or Windows claim follows. [Scratch evidence](/home/yeager/.cache/ht-shell-standard-detail-20261227/RESULT.md).

## One-key precompile budget limit, 27 December 2026

The pinned GLES3 source could fingerprint a renderer-captured shell key using its existing shader-template/GL-device SHA-256, generated-source SHA-1, variant and specialization mask. A single-key admission cap would reject stale source and limit the number of requested compiles. It would **not** cap loading time: missing specializations run through synchronous `glCompileShader`, `glLinkProgram`, immediate status queries and possible binary-cache writes. The disabled queue/default branch is a TODO, not an available async path. AMD Mesa advertises parallel shader compile, but this pinned engine has no corresponding loader or nonblocking completion path, and one Linux extension does not establish a native-platform contract. No hard loading budget or product precompile implementation is justified by this source review; no compile or performance run followed. [Scratch source review](/home/yeager/.cache/ht-shell-standard-detail-20261227/EXACT_KEY_BUDGET_REVIEW.md).

## Exact-current-main safe-render parity, 27 December 2026

The full-family delta applied without rejected hunks to separate clean archives of authoritative `main` `96d3c5c9`. Both control and candidate imported with pinned Godot NG `26443087b`. A non-timed Bakery pair used the game's OpenGL Compatibility safe render mode, fresh profiles, fixed traffic paint and the 240-frame dry-night route. Both exited 0 with 240/240 focus and no script error; both had the same `Parameter "monitors" is null` engine exit diagnostic. All 240 rows matched in all 15 non-timing CSV columns, including draw calls and primitives. Their traffic checksums matched, and the full endpoint PNGs were byte-identical (SHA-256 `207215f2f1a1275515b19709b8df23e2d83a5b5917a3dca40bdadd1a1f7bd69a`). Median structure was 7,084 draws and 1,028,807 primitives in each run.

The required 30-second quiet-host CCD preflight rejected at its **first second**: 0.9999 unrelated cores on `0-7,16-23` against the 0.25-core limit, with zero memory-full pressure. No cold A/B/B/A was launched. The parity pair does not establish a loading-cost, stutter, steady FPS or Windows result. Do not retry timing merely to obtain a lucky window; wait for a new full quiet preflight and require per-run CCD/PSI gates. [Private scratch evidence](/home/yeager/.cache/ht-rope-current-96d3c5c9/RESULT.md).

## Reproduction and next gate

Temporary private scratch evidence, including the candidate source, capture scripts and raw logs, is under `/home/yeager/.cache/ht-rope-full-family-plan-20261226/`. It is not part of this repository. From either temporary archived project directory, with distinct fresh absolute `XDG_DATA_HOME`, `XDG_CONFIG_HOME` and `XDG_CACHE_HOME` values, run:

```sh
godot-4.8 --headless --path . --script res://tests/south_quay.gd
godot-4.8 --headless --path . --script res://tests/boat_wakes.gd
godot-4.8 --headless --path . --script res://tools/rope_geometry_inventory.gd
```

The scratch-only `run_views.py` captures matched close views. The scratch-only `run_route_focus.py control full-family` followed by `run_route_focus.py candidate full-family` captures the fixed-paint route. On the temporary candidate, `res://tools/rope_family_probe.gd` checks 90 wave poses and `res://tools/rope_uv_update_cost.gd` measures isolated material setters. Those scripts are absent from the committed game. The two route commands require an active X11 display; their runner supplies fresh per-run XDG and Mesa cache directories and keeps that process's window focused.

Before integration, pass a quiet 30-second `python3 tools/benchmark_ccd_guard.py --seconds 30 --cores 0-7,16-23 --threshold 0.25` preflight, then a cold-cache current-main A/B/B/A with **per-run** unrelated-load logging, matched route/image/draw checks, startup cost and rendered material-update attribution. Measure native Windows performance separately. If the host gate rejects load, stop rather than treating the diagnostic frame times as FPS evidence.
