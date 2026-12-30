# Hospital ambulance bay visibility

Three inset boxes follow the solid side walls and roof. The camera guard handles close approaches. The building test checks that each box fits its mesh and stays outside the central 7.6 m wide, 3.85 m high lane. The separate ward entrance pilot saved only about 2.6% of draws in its own set of views, so those additional boxes were omitted.

## Visual comparison

Pinned Godot NG 26443087b, Linux Mesa 26.2.4 llvmpipe, eight software threads, Compatibility at 900 × 720, vertical FOV 55°, far plane 95 m. Gameplay paused in daylight with UI hidden. Only the three new boxes changed between passes. Each pass settled for 20 frames at the first position and three at subsequent positions.

[Fourteen paired views in row order, baseline on the left](../verification/hospital-intake.jpg). All full-resolution RGB captures matched exactly across disabled, enabled and restored passes. Total draws were 25,287, 16,573 and 25,295 respectively. The set includes the doctor car, entrance sign, approach, open exit, roof and deliberately wall-facing views.

## Camera motion

Eight sweeps in ABBA BAAB order with A disabled and B enabled. Each sweep settled for 20 frames at the first view and four at each subsequent view. The camera moved right 8 cm per frame for four frames then back for four. Times are medians of four eight-frame means per configuration. Coordinates are hospital-local metres. The first four views start at 1.65 m height and z = 4. The last starts at 1.6 m and z = 5. All aim at 1.68 m.

| Eye x | Target x, z | Disabled ms | Enabled ms |
| ---: | ---: | ---: | ---: |
| -7 | 0, 4 | 143.17 | 80.12 |
| 7 | 0, 4 | 127.26 | 79.87 |
| 0 | -5, 4 | 126.29 | 90.72 |
| 0 | 0, 15 | 132.69 | 136.10 |
| -2 | -5, 4 | 117.68 | 76.84 |

Wall-facing frame times fell 28–44%. Looking out the open lane cost 2.6% more in this sample with the same 806 draws. These targeted software-renderer measurements cannot establish citywide, hardware GPU or Windows gains.

The building occlusion, solid core guard, hospital handoff and hospital helicopter scenarios passed.
