# Fitted road vehicle rendering trials

Linux, integrated Radeon, Mesa Compatibility, 960 × 760 under Weston, X3D cores 8–15 and 24–31, Godot NG 28e967b39, game 5803df11. VSync was disabled. The simulation step was fixed at 60 Hz. These are elapsed render replay timings, not Windows results or sustained driving FPS.

## Parked alloy wheels

The experiment built native mesh LODs for four alloy designs. The benchmark kept three fitted cars (69, 72 and 85) and their twelve wheels in the same city. Each distance used two repetitions of ABBA BAAB, then a separate process with the order reversed. Each sample had 12 warm-up frames and 48 moving frames. Compare the median of eight block means per condition. A positive change takes longer.

| Distance | Triangles | Frame time | Reversed frame time |
|---|---:|---:|---:|
| 5 m | −3.18% | −2.99% | +1.93% |
| 10 m | −3.00% | +3.59% | +0.43% |
| 20 m | −2.23% | +10.67% | −4.25% |
| 36 m | −2.38% | −1.82% | +2.41% |

Draw counts did not change. Cold LOD generation took 4.39–22.03 ms. At 5 m, 728 pixels changed and 142 had a channel difference above 16. Keep the full-detail wheels. Reconsider only with offline generation and evidence of a triangle bottleneck.

## Shorter exterior shader

A scratch copy of the stainless coupe material removed unused livery and specialist vehicle branches at compile time. The city was paused, seed 74, and only the active mesh material changed. The camera looked at the coupe from four fixed offsets. Each block moved it about 1.04 m and turned it about 8°. Use the wheel trial order above, with 12 warm-up frames before a 48-frame sample, then repeat with 96 frames and half the step size.

| Camera offset in metres | 48 frames | Reversed | 96 frames | Reversed |
|---|---:|---:|---:|---:|
| 1.7, 1.7, 6 | −5.43% | +2.98% | −12.71% | +0.67% |
| −3.5, 1.25, −5 | +6.35% | −2.01% | −0.63% | −0.23% |
| −2.6, 0.6, 1.8 | −3.38% | −11.91% | −3.23% | −1.89% |
| 0.34, 2.4, 8 | −3.38% | −2.60% | +0.15% | +2.85% |

The 96-frame close view gained 2.81% and 2.41% in GPU time. Draw counts matched. At most two pixels per captured pose had a channel difference above 16. The normal chase view slowed down in the longer trials and its GPU time changed direction. Keep the existing shared shader. Only revisit specialization with a confirmed fragment bottleneck.

## Pickup route

Compared Linux 26443087b (A) with 84f437b4b (B) on the integrated Radeon of the 9950X3D, Mesa 26.2.4, Compatibility at 960 × 760 under Weston. Used cores 8–15 and 24–31, VSync off, fixed 60 Hz simulation, adaptive resolution off, seed 74 and traffic colour offset zero. Game 7bb9b54e included the interim midsize fit with 56,096 triangles, before the final dashboard and pillar changes. Only the midsize body was enabled. Both pilots were excluded after one stalled on exit. Releasing the throttle and allowing extra frames before shutdown gave eight clean runs in BAAB ABBA order.

After 60 warm-up ticks, the pickup accelerated 36.453 m from the station. Each of six sections lasted 60 frames. Discarded three frames following each capture. Values are medians across four runs per engine, in milliseconds.

| Section | A frame | B frame | A p95 | B p95 | A GPU | B GPU |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 52.95 | 56.44 | 66.38 | 70.67 | 22.54 | 22.84 |
| 2 | 41.69 | 45.42 | 54.36 | 73.42 | 20.03 | 21.20 |
| 3 | 49.43 | 48.89 | 64.69 | 66.34 | 21.30 | 20.84 |
| 4 | 52.15 | 59.47 | 149.86 | 171.70 | 21.55 | 21.51 |
| 5 | 57.73 | 51.58 | 117.29 | 90.98 | 20.29 | 20.18 |
| 6 | 52.24 | 48.50 | 93.81 | 94.12 | 17.49 | 17.36 |

Seven poses per pair matched pixel for pixel in all four comparisons. Draw counts matched. B reported 1.01–2.08% more primitives. Three sections improved and three regressed. This does not establish a general frame-rate gain or predict Windows performance. The uniform and index probes also matched all 12 images, but two B index runs stalled after writing the last image. Keep the release pin unchanged.

## Grouped parked wheels

Rejected a MultiMesh trial on Linux Radeon Compatibility 84f437b4b. With 26 fitted parked cars, 16 sets of four matching wheels shared draws. The paused city camera moved 25 mm sideways and 38 mm forward per frame near bay 72. At each distance two ABBA BAAB cycles used 12 warm frames and 72 timed frames per block.

| Distance (m) | Frame time | GPU time | Draws | Primitives |
|---|---:|---:|---:|---:|
| 5 | +0.38% | +0.16% | −4.11% | +1.61% |
| 12 | −0.66% | −0.48% | −4.77% | −0.01% |
| 25 | −0.38% | −0.30% | −4.67% | +0.53% |
| 48 | −0.02% | +0.50% | −4.14% | +1.05% |

At 5 m, 899 and 2189 pixels changed by over 16 channel levels at the start and end. The process stalled during shutdown after all 64 blocks and was stopped. No second launch or speed claim. Keep independent wheel detail and culling.
