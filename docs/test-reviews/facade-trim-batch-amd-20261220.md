# Isolated facade trim grouping gate, AMD, 2026-12-20

Control is exact `git archive c1b7f8d2` in `/tmp/facade-clean`. Candidate `/tmp/facade-candidate` differs only by an explicit copy of the active uncommitted `scripts/facade_batch.gd` and a 13-line `--drive-facade-trim` hook in the committed `tools/station_frame_times.gd`. No active files were edited. Installed pinned Godot NG a1e61e917 imported both. Fresh absolute XDG profiles, X11/OpenGL Compatibility, 960x600, safe thread, fixed 60Hz, 130m view, 75% 3D scale, 24m sun shadows, no adaptive graphics/radio, X3D cores 0-7,16-23. 60-frame Station dry-night route exited 0 with 60/60 focus, matching traffic trajectory checksum 1468417323 and player path checksum 180059060.

The helper selected 171 fixed facade source meshes and grouped them into six material surfaces. Median draws fell 9,258 to 9,224; median primitives rose 813,477 to 813,593. One fresh dry-night endpoint pair differed in 22/576,000 pixels (max channel delta 71), mainly 15 pixels near (362,101) plus six 1/255 pixels at (218,549-554). One fresh daylight pair differed in 21 pixels (max 43). These are endpoint-only checks, not close facade views. Logs `/tmp/facade-{clean-,}run.log`, `/tmp/facade-{clean,candidate}-image.log`, `/tmp/facade-{clean,candidate}-day.log`; PNGs `/tmp/facade-{clean,candidate}{,-day}.png`.

The isolated candidate passes the structural draw gate. The single cold run median (17.86 control, 16.89 candidate) is not reliable timing evidence; cache warmness and order differ. Later controlled checks are described below. No Windows conclusion follows.

## Close-view follow-up

A cache-only graphical script captured all five imported building roots from a 10m oblique camera in day and night, both control and candidate, 1874x972. Cross-process image differences ranged from 25,837 to 361,805 pixels in the first pair and 32,041 to 467,353 in a second pair with the game tree paused after startup. A repeat of the control itself differed by 23,037 to 293,259 pixels across these views; moving/background state and viewport setup remain uncontrolled. The facade-specific geometry change cannot be isolated from this noise. Images and logs: `/tmp/facade-close-{clean,candidate}/`, `/tmp/facade-close2-{clean,candidate}/`, matching `.log` files. This cross-process comparison is inconclusive, not evidence of a facade defect. A same-process toggle was tried next.

## Same-process gate

A cache-only `tools/facade_compare.gd` in `/tmp/facade-candidate` captured original, grouped and restored states for each building by day and night in one process. It paused the scene tree after setup and waited eight completed render frames before each capture. The merge selected 19/0/58/34/60 meshes at police/bakery/clinic/fire/library respectively, summing to 171. Every restored image differed from its original. Crucially, the bakery selected **zero** meshes yet still changed 66,406 pixels original→grouped and 79,084 original→restored by day; its night counts were 59,033 and 67,997. This proves unrelated render or scene drift in the harness. All other views also changed tens to hundreds of thousands of pixels, so no geometry-specific parity claim is possible. Log `/tmp/facade-same.log`, images `/tmp/facade-same/`. The same-process gate fails; no warm ABBA or product change. Next work must first make a no-op bakery original/restored capture pixel-stable, likely by freezing remaining render-time animation and window/camera state, before judging merged geometry.

Visual inspection of the no-op bakery pair identifies the dominant drift as tree foliage wind animation: at 1874x972, original→grouped day changed 27,796 pixels in a left-tree crop and 37,276 in a right-tree crop, while a central bakery-wall crop changed only 87 and the top sky crop changed zero. Pausing SceneTree does not freeze these render-time foliage shaders. A foliage-free model-only scene or frozen wind shader clock was required for a valid geometry parity test; the model-only test follows below.

## Fixed model-only parity and warm Station ABBA

A cache-only `tools/facade_model_review.gd` in `/tmp/facade-candidate` rendered each imported building alone under fixed day/night light, then captured original, grouped and restored states after completed draws. All ten restored PNGs were byte-identical to their original. Bakery selected no meshes and stayed pixel-identical. Grouped-vs-original changed pixels: library 2 day/1 night (max channel 1), fire station 8/5 (max 11/3), police station 33/25 (max 71/34), clinic 21/14 (max 7/2). Model-only police station selected 100 eligible source meshes rather than 19 in the live scene because game setup hides/replaces some imported geometry; the live-route structural count remains 171→6 surfaces. No large shape difference appeared in these fixed views. Images `/tmp/facade-model/`, log `/tmp/facade-model.log`.

Four fresh absolute XDG profiles seeded with the same existing Mesa shader-cache files ran 120-frame focused Station dry-night A/B/B/A under the prior exact route options. Player positions matched frame for frame, traffic trajectory checksum 1298381367 matched, all four end PNGs were byte-identical. Median draws were 9,155 A vs 9,115 B; primitives 798,252 vs 798,368. Logs and CSVs: `/tmp/facade-abba-{a1,b1,b2,a2}.{log,csv,png}`.

| Order | Median frame | P95 |
| --- | ---: | ---: |
| A1 original | 18.20 ms | 23.82 ms |
| B1 grouped | 16.53 ms | 23.13 ms |
| B2 grouped | 16.27 ms | 19.04 ms |
| A2 original | 15.78 ms | 19.31 ms |

Paired per-frame median savings (A minus B) were +1.635 ms for A1/B1 (candidate faster 100/120) but -0.377 ms for A2/B2 (candidate faster 38/120). This strong drift defeats a reliable steady-FPS claim despite consistent structural saving and graphical parity. No product change, engine pin change or Windows claim follows. A future repetition needs a stable warm-cache/clock environment and should explain the A1→A2 drift before promotion.

Cache validation after the runs found one new Mesa shader-cache file and a changed index in each profile relative to the seed. The seed was not fully warm; this further weakens the timing comparison. The four runs still establish matched route geometry and image parity, but not a reproducible FPS improvement.

A [fully warm repeat](facade-trim-batch-warm-repeat-amd-20261220.md) kept all four shader caches byte-identical and found the grouped candidate slower in both matched pairs. The helper is rejected as an FPS change on this route.
