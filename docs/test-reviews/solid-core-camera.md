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
