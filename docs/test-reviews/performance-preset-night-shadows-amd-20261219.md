# Performance preset night shadows on the AMD workstation — 2026-12-19

The game's Performance button explicitly selects the 24 m short sun-shadow choice. That explicit choice bypasses the existing Compatibility night fade to 12 m. The former Radeon workstation had shown a benefit from 12 m at night, so the existing `--near-sun-shadows` benchmark override was checked on this AMD workstation before considering a preset change. No game code or default changed.

Four local X11 runs used pinned Godot NG `a1e61e917`, OpenGL Compatibility, 960 × 600, fixed 60 Hz simulation, dry night, 100 m view, the Performance preset and a common seeded shader cache. Order was 24 m / 12 m / 12 m / 24 m. All 480 measured frames had focus and both pairs matched per-frame player positions, traffic and tram checksums and all other graphics settings. The two 24 m endpoint PNGs matched exactly. The 12 m images differed from them at about 122,000 pixels; the shorter shadows are clearly visible in the reviewed game view.

| Run | Median frame | P95 frame | Median draws | Median primitives |
| --- | ---: | ---: | ---: | ---: |
| 24 m control 1 | 26.851 ms | 28.922 ms | 9,025 | 1,243,765 |
| 12 m trial 1 | 27.793 ms | 30.005 ms | 5,687 | 945,302 |
| 12 m trial 2 | 27.877 ms | 30.117 ms | 5,687 | 945,302 |
| 24 m control 2 | 30.262 ms | 32.846 ms | 9,025 | 1,243,765 |

The 12 m setting removed 3,338 median draws and 298,463 primitives. Paired frame savings were −0.850 ms and +2.252 ms in opposite orders, with 36/120 and 107/120 faster frames. Host/runtime variation exceeds a stable time benefit. All runs missed the 60 FPS budget. The preset remains unchanged pending a repeatable frame improvement and acceptance of the visible shadow change. Linux measurements do not establish Windows RTX performance.

Private logs, CSVs and images: `~/.cache/harbortown-near-shadow`.
