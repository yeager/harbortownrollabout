# Parked-shadow cost isolation on X3D — AMD, 2026-12-19

The Performance preset already limits shadows from parked vehicles to about 24 m. The existing benchmark flag `--no-parked-shadows` initially produced four apparently comparable bakery drives, but the normal game's parked-shadow updater can restore nearby casters after that flag runs. Those first frame times cannot isolate the no-shadow condition and are excluded.

A cache-only copy of `tools/station_frame_times.gd` corrected the diagnostic: it set every parked-car geometry shadow mode to off, disabled the game's parked-shadow updater and cleared its pending restoration set before the route. No active game source or default changed. Four pinned Godot NG `a1e61e917` OpenGL Compatibility runs used the 96 MiB L3 X3D cluster in control/no-shadow/no-shadow/control order, 120 focused frames each, fresh profiles with the same seeded shader cache, the existing equipment warmup, evening rain, 960 × 600, fixed 60 Hz simulation, Performance preset, 130 m view, 75% 3D scale, adaptive graphics off and no radio. All runs exited 0 without runtime warnings/errors or draw-thread shader-cache writes. Player, traffic and tram checksums matched.

| Measure | Control 1 | No parked shadows 1 | No parked shadows 2 | Control 2 |
| --- | ---: | ---: | ---: | ---: |
| Median frame (ms) | 17.581 | 18.404 | 17.367 | 17.159 |
| p95 frame (ms) | 20.116 | 25.127 | 19.631 | 18.959 |
| Median render setup CPU (ms) | 5.490 | 5.927 | 5.745 | 5.412 |
| Median draws | 10,596 | 9,403 | 9,403 | 10,596 |
| Median primitives | 1,570,217 | 1,506,146 | 1,506,146 | 1,570,217 |

The corrected diagnostic disabled shadow casting on 18,389 parked geometry parts and removed 1,193 median draws plus 64,071 median primitives. The first candidate was slower than its adjacent control; the second was only 0.208 ms faster than the following control, less than the 0.422 ms drift between controls. Median draw-thread running time likewise did not show a reliable reduction. End images were inspected and retained the main vehicle, buildings, parked cars, lights and HUD; rain particles differed even between same-mode captures, so these images cannot establish shadow equivalence. Removing near shadows has a visual cost and is not justified by these timings. The performance preset remains unchanged. Linux results do not establish Windows performance.

Private CSVs, logs, images and isolated diagnostic script: `~/.cache/harbortown-parked-shadow-x3d/`, especially `corrected/`.
