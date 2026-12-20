# GLES3 light-selection heap prototype — AMD Linux, 2026-12-20

This follows the [cap-32 light-limit diagnosis](render-thread-light-limit-amd-20261220.md) without changing the active game or engine. A cache-only Godot NG source archive at `~/.cache/godot-light-selection/` starts from `0cfbb8ebe`. The same SCons options built a clean Linux editor (`79772cffd809b7e88ae96c99c36738ab4bf255ec6848deb91172ba7b3d6b71e7`) and an experimental editor (`31b7ed66bd0ec2f9d64e5c137e84645b56e481d4582e783025f77f0f76b8b890`). The experiment changes only `drivers/gles3/rasterizer_scene_gles3.cpp` in that archive. No official Godot repository or product pin was touched.

At the rainy Bakery route's frame-60 camera, the unmodified global GLES3 cap kept the first 32 eligible spotlights before sorting. Position-tagged traces showed that safe and separate rendering retained different physical spotlights: safe included one at `(38.0, -37.57)` while separate included one at `(-21.81, -6.74)`. Four selected omni positions matched. Raw RID values varied by process, so the comparison used positions. The baseline safe/separate frame-60 images differed in 19,546 pixels, including 16,910 in the left station crop, as previously documented.

The prototype filters and ranks eligible lights before the per-type cap, keeping a bounded worst-first heap of 32 nearest candidates with a position tie-break. Its safe and separate frame-60 PNGs are byte-identical (SHA-256 `726dab5f1ebab53802a08c5a3d582c627cba1f67609fe517dac4cdf3ce3d2669`). Compared with the clean safe view, the candidate changes 33,332 RGB pixels, mainly night illumination; both views were inspected with vehicles, road, buildings and HUD intact. This is a material visual change, not automatic acceptance. The prototype still falls back to a process-local RID for completely coincident light positions, so its tie-break is not fully cross-process stable. The per-mesh light pairing path was not changed.

The safe-thread FPS gate used X11/OpenGL Compatibility, 960 × 600, fixed 60 Hz simulation, 100 m view, 75% 3D scale, Performance preset, evening rain, no adaptive graphics or radio, and fresh profiles with the same warm shader-cache seed. A/B/B/A and B/A/A/B each ran 120 focused frames; player path checksum `2959828472`, traffic trajectory checksum `3535524723`, and per-frame draw/primitive counts matched. The first linear worst-of-32 prototype was slower by 1.840/1.207 ms paired median and was discarded. The heap revision gave these frame medians:

| Order | Clean editor | Heap editor | Paired clean minus heap |
| --- | ---: | ---: | ---: |
| A1/B1 | 28.808 ms | 28.947 ms | -0.166 ms |
| B2/A2 | 31.374 ms | 28.582 ms | +2.823 ms |
| B3/A3 | 30.026 ms | 31.085 ms | -1.103 ms |
| A4/B4 | 28.888 ms | 29.119 ms | -0.117 ms |

Three of four adjacent pairs favor the clean editor, while the second pair is affected by control drift. Game-update medians overlap at 5.09–5.42 ms clean and 5.11–5.51 ms heap. The heap prototype establishes a way to remove this visual mismatch, but it does not establish an FPS improvement and is rejected as a performance/default change. The existing cap-64 option also changes night illumination. Continue seeking lower-cost selection or a graphics choice with wider visual acceptance; Windows/RTX performance is unmeasured. Raw CSVs, logs, screenshots and source diffs are under `~/.cache/godot-light-selection/`.
