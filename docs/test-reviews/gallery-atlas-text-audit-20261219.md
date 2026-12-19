# Vehicle gallery atlas: baked text audit

`vehicles/menu_thumbnails.png` is a 1536 × 768 image: six columns and six rows of 256 × 128 tiles. `scripts/main.gd` uses `picture_index` in the gallery, so the first 26 atlas indices map directly to `VEHICLE_NAMES_ALL`; indices 26–28 show the three extra gallery vehicles, and indices 29–33 show five later road vehicles. Indices 34–35 are empty. All 36 cells were visually inspected at native size, and text-bearing candidates were enlarged for inspection.

| Atlas index (column,row) | Gallery subject | Readable fixed text | Source / treatment |
| --- | --- | --- | --- |
| 0 (0,0) | Ambulance | `AMBULANS` | `vehicles/ambulance.glb`; `tools/build_vehicles.py`; live `LocalizedVehicleMarkings.AMBULANCE` |
| 1 (1,0) | Police car | `POLIS` on bonnet and door | `vehicles/polisbil.glb`; `tools/build_vehicles.py`; live `LocalizedVehicleMarkings.PATROL` |
| 12 (0,2) | Volva HT-6 police SUV | `POLIS` | `vehicles/police_suv.glb`; `tools/build_police_suv.py`; live `LocalizedVehicleMarkings.PATROL_SUV` |
| 17 (5,2) | Monster truck | `MONSTER` | `vehicles/monster_truck.glb`; `tools/build_monster_truck.py`; live `LocalizedVehicleMarkings.MONSTER_TRUCK`; translates to Monstruo/Monstre/Hirviö |
| 22 (4,3) | Food truck | `KAJENS BURGARE` | `vehicles/food_truck_road.glb`; `tools/build_food_truck_road.py`; live `LocalizedVehicleMarkings.FOOD_TRUCK` |
| 24 (0,4) | Garbage truck | `SJÖSTADEN` | `vehicles/refuse_truck.glb`; `tools/build_refuse_truck.py`; city branding fixed in current thumbnail |

Other atlas cells 2–11, 13–16, 18–21, 23, 25–33 had no clearly readable language-dependent service text at their native gallery resolution. Brand names/model marks such as `VOLVA` and `DAX`, and the miniature racing livery, were not counted as service translation defects. Cells 34 and 35 are empty.

## First reproducible render trials

An isolated project copy rendered tiles 0 and 1 from the existing GLBs using pinned Godot NG `a1e61e917` in a 256 × 128 transparent SubViewport. The trial script is in `~/.cache/harbortown-police-motorcycle-neutral/tools/render_atlas_trials.gd`; its images are `~/.cache/atlas-trial-ambulance.png` and `~/.cache/atlas-trial-police.png`. It hides `Ambulansdekal*` and `Door police lettering*` respectively. Both test renders completed with exit 0 and show complete vehicles, but their angle, scale and lighting do not yet match the original cells; the police car is noticeably smaller. They are **not** replacement atlas tiles, and the active atlas was not changed.

Next, calibrate camera and lighting against the source cells; hide all localized text meshes for each affected model, including police bonnet/rear, before composing a deterministic six-column atlas. Compare all changed cells visually at gallery scale and run the seven-locale gallery test with a negative control. The garbage truck needs separate research because the visible city name is not in the live vehicle marking definitions.
