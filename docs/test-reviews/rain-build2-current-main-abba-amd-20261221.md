# Published engine build 2 rain timing on current game main — AMD Linux

Two isolated archives of game main `a5e8f10d` were imported with the respective engines. The baseline uses locked Godot NG source `a1e61e917` and the candidate applies the six-file rain simulation patch plus the released `harbortown-4.8-stable-2` lock (`26443087bfe952f18f84f3a1973f9c3bd2ad66eb`). The baseline used the CLI `--render-thread safe`, and the candidate used `--render-thread separate`; this diagnostic comparison did not by itself enable the separate mode in the shipped default. Both used the same `tools/station_frame_times.gd` rainy 120-frame drive at fixed 60 FPS, OpenGL compatibility, 75% 3D scale, 100 m view, short sun shadows, no adaptive graphics, and CPUs `0-7,16-23`. Each run used a separate absolute XDG profile and configuration-specific warm shader cache. Order was baseline/candidate/candidate/baseline.

| Run | Median frame | p95 frame | End position |
| --- | ---: | ---: | --- |
| Baseline A1 | 20.086 ms | 25.295 ms | (-19.560, 2.672) |
| Candidate B1 | 14.514 ms | 29.068 ms | (-19.560, 2.672) |
| Candidate B2 | 14.327 ms | 17.200 ms | (-19.560, 2.672) |
| Baseline A2 | 19.188 ms | 22.282 ms | (-19.560, 2.672) |

Paired median savings are 5.572 and 4.861 ms. B1 had a p95 spike, so the test supports a median gain rather than an across-the-board tail-latency claim. All four runs retained window focus; logs show no script errors. End PNGs match byte for byte within each configuration (baseline SHA256 `a42cb3f1...`, candidate `42b4f2de...`). Both reviewed views show the same road, traffic, ambulance, buildings, UI and rain; individual rain streaks differ because the particle clocks differ. Logs, CSVs and images are under `/home/yeager/.cache/rain-sim-a5-{a1,b1,b2,a2}/`; runner scripts are `/home/yeager/.cache/run_rain_sim_a5_{pinned,candidate}_perf.py`.

This is an AMD Linux check on the specific route. It does not establish Windows or macOS FPS or all-weather graphical equivalence.
