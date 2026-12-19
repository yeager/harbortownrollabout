# Shorter parked-vehicle view distance on AMD — 2026-12-19

The performance preset already hides parked vehicle geometry beyond 80 m. The existing benchmark-only `--parking-view-60` changes just that threshold to 60 m through the normal parked-distance updater. Two separate control–candidate–candidate–control series used pinned Godot NG `a1e61e917` on the AMD Radeon, X11 Compatibility, safe render thread, fixed 60 FPS simulation, evening rain, 100 m camera view, 0.75 3D scale, performance settings and adaptive graphics off. Both routes recorded 120/120 focused frames in each run, with identical player positions, traffic/tram checksums and effective settings. Logs, CSVs and images are under `~/.cache/harbortown-parking60-{amd,station-amd}/`.

| Bakery route | Median frame | p95 | Median draws | Median primitives |
| --- | ---: | ---: | ---: | ---: |
| 80 m 1 | 26.718 ms | 30.517 ms | 9,178 | 1,269,300 |
| 60 m 1 | 26.587 ms | 31.419 ms | 9,178 | 1,269,300 |
| 60 m 2 | 26.957 ms | 31.408 ms | 9,178 | 1,269,300 |
| 80 m 2 | 26.345 ms | 28.540 ms | 9,178 | 1,269,300 |

The shorter range changed no measured geometry at the bakery route. Candidate median times were 0.131 ms faster and 0.612 ms slower in adjacent pairs. The matching-message final pair was pixel-identical; the other pair included changing rain/HUD pixels.

| Station route | Median frame | p95 | Median draws | Median primitives |
| --- | ---: | ---: | ---: | ---: |
| 80 m 1 | 21.751 ms | 23.899 ms | 7,194.5 | 597,854 |
| 60 m 1 | 22.585 ms | 23.876 ms | 6,959 | 594,736 |
| 60 m 2 | 21.965 ms | 23.565 ms | 6,959 | 594,736 |
| 80 m 2 | 21.859 ms | 23.781 ms | 7,194.5 | 597,854 |

The candidate removed 235.5 median draws and 3,118 median primitives at the station, but took 0.834 and 0.106 ms longer in adjacent median comparisons. The matching-message second end-image pair was pixel-identical; the candidate view was inspected. The first pair differed in rain/HUD pixels. These normal-driving Linux results do not support changing the game's 80 m performance-preset range and do not predict Windows RTX 4060 behavior.
