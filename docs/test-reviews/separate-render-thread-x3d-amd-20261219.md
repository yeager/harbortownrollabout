# Separate render thread on X3D — local engine diagnostic, 2026-12-19

The locally built Godot NG editor `2101d3dd7` includes the previously tested text-atlas synchronization fix. This is **not** the game's pinned `a1e61e917` editor or export-template package. On the local Ryzen 9 9950X3D, four X11/OpenGL Compatibility runs per route compared the same engine binary in safe and separate render-thread modes in ABBA order. They used the 96 MiB L3 cluster, fresh XDG profiles, fixed 60 Hz simulation, Performance preset, 100 m view, 75% 3D scale, adaptive graphics off, no radio, and 120 focused frames per run. Player, traffic and tram checksums matched within each route; all 11 traffic actors moved. No runtime errors occurred. The separate mode prints Godot's experimental-feature warning, so these are diagnostics rather than clean project gates.

| Route | Mode | Median A1 / B1 | Median B2 / A2 | P95 A1 / B1 | P95 B2 / A2 | Over 16.67 ms, both runs |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Bakery, evening rain | Safe | 16.04 ms | 16.05 ms | 20.74 ms | 20.20 ms | 32/120, 32/120 |
| Bakery, evening rain | Separate | 12.00 ms | 11.97 ms | 16.83 ms | 16.68 ms | 7/120, 7/120 |
| Station, dry night | Safe | 13.30 ms | 14.49 ms | 15.74 ms | 19.08 ms | 6/120, 17/120 |
| Station, dry night | Separate | 9.09 ms | 11.13 ms | 10.61 ms | 16.41 ms | 2/120, 4/120 |

The bakery improvement repeated closely across both pairs. The station also improved in both pairs, though its absolute times varied more. These are local Linux results on one CPU/GPU and do not establish Windows performance. The station end PNG was byte-identical across all four runs. Bakery PNGs matched within each mode but differed across modes by 2,796 pixels, visually involving dynamic rain and other moving details; the separate thread reports slightly different draw and primitive counters at the endpoint. This needs a synchronized capture check before claiming pixel-equivalent rendering for that weather route. Both screenshots were visually intact.

Keep the game's pinned engine and safe render-thread default. Before adoption, build a complete matched editor and export-template set from one exact fork revision, verify the atlas test and graphical gameplay on all target platforms, and resolve the experimental-warning policy. No release was made. Private logs, CSVs and PNGs: `~/.cache/harbortown-separate-x3d-amd/` and `~/.cache/harbortown-separate-x3d-station-amd/`.
