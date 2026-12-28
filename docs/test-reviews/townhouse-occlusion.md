# Townhouse visibility

The five opaque houses meet at four party walls. Insetting each box separately left four 36 cm gaps in their combined coverage. Two boxes now cover the continuous row and part of the enclosed attic. Collision, materials and visible geometry stay unchanged. The camera guard bypasses viewport culling inside or close to the row.

## Comparison

Linux, pinned Godot NG 26443087b, Compatibility, llvmpipe with eight threads, 960 × 760. The city was paused in daylight with UI hidden and a 56 m far plane. The camera tracked (-31.2, 2.7, -38) while moving from x = -43.2 to -19.2 in 32 steps. Each pass held its first pose for 12 settling frames. A restored the five original boxes with 18 cm insets and hid both new boxes. B reversed that selection. Both included the camera guard.

The screenshot run compared every second step. All 48 RGB pairs matched exactly. An eye at (-31.2, 5.6, -38) disabled culling and all exterior sweeps enabled it. The separate timing run used warmed shaders, no screenshots and ABBA BAAB per path, 128 frames per variant per path. Times run from after camera setup to the next frame_post_draw signal. p95 uses nearest rank. Values show A → B.

| Path (y, z) | Mean draws | Mean ms | Median ms | p95 ms |
|---|---:|---:|---:|---:|
| Elevated (8.7, -59) | 5973 → 5398 | 69.27 → 63.22 | 68.34 → 61.48 | 80.14 → 75.72 |
| Street (2.7, -56) | 6766 → 6399 | 66.25 → 62.23 | 66.27 → 60.97 | 75.22 → 73.37 |
| Rear (3.7, -23) | 1306 → 1281 | 59.20 → 58.81 | 57.44 → 57.56 | 81.63 → 81.70 |

Elevated and street mean frame times fell 8.7% and 6.1%. The rear path was effectively flat with slightly higher median and p95. This measures rendering in one neighborhood. Live driving, hardware GPU and Windows performance remain unverified.
