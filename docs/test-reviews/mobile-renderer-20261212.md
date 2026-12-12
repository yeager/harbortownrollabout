# Mobile renderer follow-up — 2026-12-12

## Controlled held views

Source `3a7903c82`, Godot 4.8 RC 2, actual Radeon Renoir with Vulkan/RADV. The existing cache-only `renderer-controlled-profile.gd` harness was reused without candidate toggles. Actual `mobile` method is asserted; fallback invalidates the run. The same 960 × 600, daylight/dry, scale 1, bilinear, native mesh LOD 1, anisotropy enum 2, sun shadows 45 m and disabled AA/occlusion/post-effects controls from [the earlier comparison](renderer-comparison-20261212.md) are retained.

All 640 samples remained focused and the process exited cleanly. The main callback is stopped and time scale is zero. Four blocks per view contain 60 settling frames and 80 measured frames. The inherited `batched` CSV field has no effect; all blocks retain ordinary geometry.

| View | Frame median ms | Render CPU ms | Render GPU ms | Setup CPU ms | Draw calls | Primitives |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Overview | 31.098 | 18.926 | 15.0525 | 0.160 | 15432 | 1313782 |
| Close | 43.7555 | 27.433 | 23.173 | 0.153 | 23035 | 2453048 |

Overview block medians: 33.110 / 29.526 / 31.031 / 31.194 ms. Close: 43.831 / 43.8305 / 43.963 / 43.162 ms. Primitive totals match previous Forward+ and Compatibility runs. Earlier Forward+ medians were 26.448–27.617 / 38.116–40.590 ms. These sequential, different-source invocations are contextual comparisons, not a randomized speedup estimate. Rendering timers have different scopes and must not be added to wall time.

The host-pressure snapshot taken during the held run reported memory PSI some/full avg10 about 1.41/1.30% and I/O some/full about 6.50/5.83% (I/O avg60 33.42/29.16%). Other compiler processes were active. The snapshot is not frame-aligned and cannot assign a particular slow frame to a process. No unrelated process was stopped.

Both final view images were inspected: the scene, pump assemblies and buildings are visible, with backend shading differences. These two daylight images do not verify night lighting, all materials or the reported intermittent blue-surface defect.

Evidence remains in `~/.cache/harbortown-tests/renderer-mobile-controlled-20261212/`: `paired.csv`, `summary.json`, PNG captures and `host-pressure-snapshot.json`; the sibling `.log` records clean completion. No screenshots, captures or private host details are published.

The [Godot renderer overview](https://docs.godotengine.org/en/latest/tutorials/rendering/renderers.html) describes Mobile as usable on desktop, with different feature and light limits. The latest documentation may describe unreleased behavior; the tested executable and asserted runtime method are authoritative here. No graphics default or release package changed.

## Ordinary driving

The existing `live-renderer-controlled-profile.gd` retained ordinary gameplay callbacks, traffic, occupants, audio and HUD. It drove the same quarter-throttle forward/reverse fuel-station segment, x −209 to −189.478 m, with fresh user data and the same selected rendering controls. Reverse travel can be constrained by the car behind; this is a limited route, not a city-wide benchmark.

The first run completed its real-time 30 second window and exited cleanly: 312 intervals, 311/311 focused after excluding the 533.543 ms entry interval. The vehicle moved in 282/310 adjacent focused intervals. Frame median/p95/p99/max: 90.825 / 147.746 / 162.150 / 164.956 ms. First/second-half medians: 98.908 / 87.8235 ms. Median main update 10.927 ms, render CPU/GPU 33.618 / 40.048 ms, global setup 19.331 ms, last physics monitor 0.139 ms. Median draw calls/primitives: 23961 / 2720046. Do not sum those timer scopes.

There were 165 cumulative specialization-counter increases after entry, and no surface/draw/canvas/mesh-counter increases. That motivates a warm repeat; it does not prove that compilation caused every slow frame. The final image was inspected and shows the normal scene with another vehicle constraining the rear, consistent with the harness's limited travel.

Cache evidence: `~/.cache/harbortown-tests/live-renderer-mobile-controlled-20261212/`, containing `performance-capture.csv`, `summary.json`, `final-view.png` and host-pressure snapshots, plus its sibling `.log`. The existing summary tool parsed the 36-column capture successfully.

The first attempted warm repeat exited cleanly and moved through the route, but all 263 post-entry intervals lacked window focus. Its times are excluded rather than treated as valid performance evidence. The summary tool correctly reported `In focus: 0/263`; a one-off median script initially failed on that empty sample and produced no summary. The existing capture and final image are retained in `live-renderer-mobile-repeat-controlled-20261212/`. A cache-only harness variant explicitly requests and asserts window focus before the next attempt; ordinary game source is unchanged.

The focused repeat also completed cleanly: 252/252 focused post-entry intervals, 233/251 moving adjacent intervals. Entry was 708.828 ms; frame median/p95/p99/max 118.976 / 154.523 / 170.528 / 182.027 ms. Half medians were 131.947 / 101.5085 ms. Median main update 13.735 ms, render CPU/GPU 44.4785 / 42.189 ms, setup 24.255 ms, last physics 0.876 ms; 23879.5 draw calls and 2719470 primitives. The final image was inspected. All 36 CSV fields were complete, numeric and finite; the normal summary tool parsed it successfully.

This repeat still recorded 162 specialization-counter increases. Reusing the renderer does not establish a compilation-free warm measurement with fresh user data. It also did not reproduce a stable frame time. Evidence is retained in `live-renderer-mobile-focused-repeat-20261212/` and its sibling `.log`. `mobile-renderer-manifest-20261212.json` records the tested game commit and harness hashes. Initial host-pressure snapshots are diagnostic context, not continuous measurements.

## Decision and limits

Do not change the default renderer on this evidence. Mobile did not provide acceptable frame times in this local limited driving exercise; this is neither a renderer ranking for all hardware nor a Windows/NVIDIA result. The failed-focus repeat is excluded, and the focused repeat does not remove shader-compilation or host-load uncertainty. No game rendering setting, geometry or public package changed. Continue reducing structural scene/render preparation cost and verifying ordinary driving; the RTX lag and blue-surface report remain unresolved.
