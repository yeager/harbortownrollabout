# Street-tree foliage shadow isolation — rejected

Exact game main `8b25b51160245166a017a52af8dc3b887f24a16d` was imported under `/home/yeager/.cache/harbortown-sun-shadow-8b25/game`; the fixture-only candidate is `leaf-candidate/tools/station_frame_times.gd`. Pinned Godot NG build 2 `26443087b` ran on AMD Linux/X11/OpenGL Compatibility with the product's separate render thread. The active game and engine were untouched.

The candidate disabled sun-shadow casting on 101 `StreetTree_*` mesh instances using `environment/foliage.gdshader`, preserving visible foliage, bark, and tree collision. A baseline and candidate each ran the same 30-frame dry-midnight Bakery drive with 24 m sun shadows, 100 m view, 75% 3D scale, fixed 60 Hz simulation, Performance preset, equipment warmup, no adaptive graphics/radio, and fresh absolute XDG profiles. Both runs exited zero without script errors or lost focus. Player path checksum `1519447445`, traffic trajectory checksum `2032451610`, and per-frame player positions matched.

| Measure, median | Baseline | Leaf shadows off |
| --- | ---: | ---: |
| Frame time | 21.551 ms | 22.657 ms |
| Draw calls | 7,090 | 7,078 |
| Primitives | 1,106,289 | 956,001 |
| Viewport CPU | 9.014 ms | 9.450 ms |
| Viewport GPU | 11.947 ms | 12.245 ms |

Only 12 median draws were removed despite 150,288 fewer primitives. The endpoint images differ at 6,202 pixels, in `(0,95)–(421,330)` around the left-side foliage/building shadow. Both images were reviewed; the tree's leafy shading changes visibly. The one sequential pair cannot establish a frame-time change, and its candidate was slower. The small draw saving and failed visual parity do not justify a full timing A/B/B/A or product patch. The earlier full sun-shadow isolation remains a diagnostic, not support for removing tree shadows. These Linux results say nothing about Windows FPS.

Raw logs, CSVs and PNGs: `leaf-a/` and `leaf-b/`. Reproduce the two-run gate with `run_leaf_gate.py` in this cache directory.
