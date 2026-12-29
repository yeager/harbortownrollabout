# Workshop courtyard visibility

On top of 84d6fa37, register the four workshop houses when building occlusion is enabled. Keep the three x = 136 candidates behind the existing option. Use the same 18 cm inset from the closed box beneath each roof and the shared near-camera guard.

## Candidate screen

After startup, pause the city in daylight and disable the seven optional cores. Test one at a time, off/on/off with five settling frames per block and 12 positions looking at the building from 3 m above its base. For x = 136 move along z from −15 to +12.5 relative to the house at a lateral offset of 26 m. For the workshops move along x from −14 to +13.5 at a z offset of −13 m. Use 2.5 m steps. Totals include all draws in the frame.

| Site x, z | Off | On | Restored |
| --- | ---: | ---: | ---: |
| 136, −35 | 31,274 | 29,690 | 31,289 |
| 136, 34 | 20,197 | 19,176 | 20,189 |
| 136, 48.5 | 25,502 | 23,422 | 25,518 |
| −36, −66 | 28,544 | 23,970 | 28,670 |
| −16, −72 | 32,316 | 24,758 | 31,859 |
| 17, −70 | 39,684 | 18,215 | 39,948 |
| 36, −66 | 44,193 | 27,533 | 44,294 |

## Group verification

Linux Godot NG 26443087b, Compatibility, Xvfb 900 × 720, llvmpipe with eight workers. Run tests/building_occlusion.gd with --workshop-views after the argument separator. All 48 images including the last nine midnight views matched byte for byte with the four cores off, on and off again. Draws totaled 137,353 / 67,016 / 138,339. The headless scenario checked 131 occluders, the eight default sites and idempotent expansion to all 11. The stockholm_occlusion_core scenario verified all four shell variants at three rotations.

## Timing

Use the paused daylight setup above without readback. Sweep the uncapped camera from (−46, 3, −81) in 32 steps of 3 m along x, with a 55° vertical field of view and 95 m far plane. Look along (0, 0, 13) for path 0 and (22, −2, 12) for path 1. Alternate off and on in ABBA BAAB order. Hold the first pose for ten untimed frames per block. Measure after camera and guard updates until frame_post_draw.

[Samples](workshop-courtyards.csv) include 128 frames per condition per path. Values below show disabled → enabled.

| Path | Draws | Primitives | Mean ms | Median ms | p95 ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| Across | 3,978 → 3,496 | 679,848 → 564,760 | 174.03 → 139.12 | 159.27 → 141.18 | 281.56 → 186.86 |
| Diagonal | 2,665 → 1,929 | 574,896 → 456,255 | 158.99 → 121.04 | 121.88 → 121.66 | 308.25 → 151.83 |

The first disabled blocks were unusually slow. Excluding the first off/on pair changes mean times to 159.77 → 136.58 ms across and 119.33 → 120.72 ms diagonally. Draw submissions fell consistently. Only the across path shows a robust time benefit here. These paused camera sweeps do not establish gameplay or Windows performance.
