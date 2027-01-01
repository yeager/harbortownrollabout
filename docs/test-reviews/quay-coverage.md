# Restaurant upper floor and camera guard

The opaque 10.2 × 3.3 × 15.2 m timber box above the dining room contains a visibility blocker inset 18 cm on each face. Its bottom is at 3.31 m. The transparent ground floor and roof lantern are outside it.

In a fresh profile on pinned Linux Godot NG 26443087b Compatibility with Xvfb and eight llvmpipe workers, run tests/building_occlusion.gd with `-- --restaurant-views`. Six frozen daylight views including a 1.68 m high camera facing the dining room matched byte for byte with the blocker disabled, enabled and restored. Draw totals were 9,764, 6,437 and 9,764. The guard disabled culling inside the upper floor. The headless check covered 140 occluders. South quay, traffic camera range and rotated core checks passed.

## Setup

Previously, guard registration ran eight recursive name searches over the entire scene and two more over individual neighborhoods. A single filtered scene traversal still scanned unrelated nodes. Solid cores now join a dedicated group. Guard registration takes only members descended from the current game. The test checks the set against a full traversal and puts a foreign core in the same scene tree to check isolation.

Headless Linux ABBA BAAB, four refreshes per block on an already built scene, including static bound preparation. Original searches plus direct lookup of the restaurant averaged 69.48 ms per refresh (46.53 to 120.77). Group lookup averaged 0.013 ms (0.009 to 0.014). Both returned the same 29 nodes on every block. This measures repeated setup work, excluding initial group insertion, not total startup or per-frame CPU cost.

## Moving view

[West windows](../verification/quay-coverage.jpg) at offset (−10, 0, 0) using the [brewery timing protocol](brewery-coverage.md#west-wall-timing). All eight return PNGs matched exactly. Only the restaurant blocker changed.

| Coverage | Block means in ms | Mean ms | Mean draws |
| --- | --- | ---: | ---: |
| Disabled | 76.76, 83.49, 73.23, 67.27 | 75.19 | 546.75 |
| Enabled | 64.80, 63.61, 78.07, 74.40 | 70.22 | 351.50 |

Mean frame time fell 6.6% but block timings overlap. This short software-rendered path with paused simulation does not establish a general or Windows FPS improvement.

## Ground floor kitchen

An inventory of large opaque boxes without child occluders found a 5.70 × 2.82 × 14.69 m kitchen behind the restaurant tables. Keep the existing upper floor blocker. Inset a separate box 18 cm inside each kitchen face. Only the kitchen occluder changes between measurements. The camera guard bypasses culling inside the box. The adjacent tables, windows and doors remain outside it.

On Linux Godot NG 26443087b, Radeon integrated graphics, Mesa 26.2.4, Compatibility at 960 × 760 under private Wayland, run the following with fresh user data.

```sh
godot-4.8 --display-driver wayland --audio-driver Dummy --rendering-method gl_compatibility --resolution 960x760 --windowed --disable-vsync --fixed-fps 60 --script res://tests/building_occlusion.gd -- --police-occluder --kitchen-views
```

All eight fixed positions matched byte for byte with the blocker disabled, enabled and disabled again. Draws totalled 11,204, 7,500 and 11,195 respectively. The headless building check verified 155 volumes and camera guard membership. The south quay scenario passed.

For moving views, replace `--kitchen-views` with `--kitchen-timing`. The two exploratory eight-frame trials showed first-visit spikes in either mode. One exploratory process stalled during teardown after all captures. Neither trial contributes to the timings below. The benchmark warms both states per side, then runs ABBA BAAB and BAAB ABBA with A disabled and B enabled. Settle 16 frames per block and measure 48 frames moving 8 cm per step, reversing after four steps. Each mode gets 384 timed frames per side. Compare the return image after each block outside the timed interval.

| Run and camera offset | Mean draws off → on | Mean frame ms off → on | FPS off → on | Faster pairs |
| --- | ---: | ---: | ---: | ---: |
| 1, east +9 m | 2111.85 → 659.75 | 7.81 → 6.14 | 128.00 → 162.91 | 7/8 |
| 1, west −12 m | 695.38 → 535.00 | 8.40 → 8.55 | 119.07 → 116.93 | 4/8 |
| 2, east +9 m | 2111.85 → 659.75 | 11.74 → 7.97 | 85.15 → 125.40 | 8/8 |
| 2, west −12 m | 695.38 → 535.00 | 13.02 → 12.88 | 76.83 → 77.63 | 5/8 |

Both processes completed all 32 timed blocks and matched the return frames. East of the building, mean frame time fell by 21.4% and 32.1%. From the dining-room side, the two runs disagree on timing despite fewer draws. FPS is the reciprocal of mean frame time. These measurements cover a short camera movement with paused simulation on Linux Compatibility. They do not predict whole-city, Forward+ or Windows performance.

The first timed process exited normally. The second stopped responding after its final timing line and was terminated. Its complete measurements are retained separately. The private Wayland teardown issue remains unresolved.
