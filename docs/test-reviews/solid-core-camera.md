# Camera clearance scan

Against 879c8ea2, read the camera position and near-plane clearance once per viewport refresh. Read the typed solid core only after checking instance validity. A typed loop variable failed before the validity check when a building had been freed. The regression test now covers removal and different near planes on two cameras.

Pinned Godot NG 26443087b on AMD Linux. Fresh headless runs explicitly installed the seven clinic cores with _add_building_occluders and enabled both guards. For each of 900 fixed 1/60 s driving steps, run 40 refreshes of each guard, alternating order by step. All decisions agreed. Values are microseconds per refresh from each group of 40.

| Run | Previous median | Revised median | Previous p95 | Revised p95 |
| --- | ---: | ---: | ---: | ---: |
| 1 | 1.750 | 1.425 | 1.850 | 1.525 |
| 2 | 1.750 | 1.425 | 1.825 | 1.500 |
| 3 | 1.750 | 1.425 | 1.850 | 1.500 |

Separate software OpenGL runs with seed 74 and held acceleration matched all RGB pixels at steps 150 through 900 in increments of 150. The player and traffic trace SHA256 was 7a4181b7faff31c5b9b75caa5722506b6db0c0f682d9c99b270d952ac66564c4 in both. The measured saving applies only to the scan. No whole-frame or Windows speedup established.

Passed solid_core_occluder, building_occlusion and traffic_camera_range.

## Static world bounds

At 49f4ea84 the same driving fixture now visits 20 registered shells. A first attempt storing bounds on individual nodes barely improved the median (3.575 to 3.500 µs). Storing the boxes together lets the common 1 m clearance case reject distant shells before reading any node. Transform the enlarged local box into world space once at registration and add 1 cm for rounding. A candidate still requires the exact parent-space test. A larger near plane or unprepared list uses the original check. Rebuild the bounds when changing static transforms, shell dimensions or list order.

Three fresh runs on pinned Godot NG 26443087b repeated the 900-step headless protocol above. All paired viewport decisions agreed.

| Run | Previous median µs | Revised median µs | Previous p95 µs | Revised p95 µs |
| --- | ---: | ---: | ---: | ---: |
| 1 | 3.650 | 1.075 | 4.225 | 1.225 |
| 2 | 4.050 | 1.125 | 4.375 | 1.250 |
| 3 | 3.750 | 1.075 | 4.025 | 1.150 |

The solid_core_occluder test now includes an eye inside the world box but outside the rotated wall. The building_occlusion scenario checks all eight clearance corners for each registered shell. Both passed. The measured saving is a few microseconds per viewport refresh. Whole-frame and Windows impact remain unmeasured.

For the software GL check, compare the old, revised and restored guard at 0.85 m and 4 m beyond each of 20 shell faces, looking toward the centre. All 40 decisions matched. After 20 settling frames and three frames per image, 38 positions matched byte for byte. At both near-clinic positions the second and third images differed from the first even with the original guard restored. Pixel stability there remains unverified.
