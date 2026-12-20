# Raised ambulance door · 20 December 2026

The [Hörmann industrial door photograph](https://www.hoermann.de/presse/detail/hoermann-industrie-sektionaltore-neue-baureihe-60-oeffnungsgeschwindigkeit-bis-zu-1-m-s/) and [SPU F42 detail images](https://horsklep.pl/4088-brama-przemyslowa-segmentowa-spu-f42-pl) informed the panel spacing, rows of hinges and curved guides.

The old raised door covered 1.08 m of the ceiling. Eight sections on a 500 mm pitch now span the depth needed for the opening. The tracks curve into six hangers set 12 mm into the roof. Four wall clips steady the uprights. The luminaires sit behind the raised door with 135 mm to the nearest end of the guide. The shutter remains stationary. Ward doors, collision and roof weather shading are unchanged.

Run `blender -b --factory-startup --python-exit-code 1 -P tools/build_hospital_shutter.py` with [Bob 0.1.5](https://github.com/Bndrwe/bob) on PATH. The builder checks 95 closed parts with positive volume. Blender 5.3.1 game QA passed for the source and reimported GLB. The single mesh has 3,476 triangles and three finishes. Both checks flag the foot plates at −20 mm, the actual apron height. The GLB has 3,419 coincident vertices at export splits and no loose vertices. Four random-colour and wire views were reviewed. A second wire pass with even offset disabled removed spikes caused by the review modifier.

An exact staged-tree archive passed `hospital_handoff` and `hospital_helicopter` under Godot NG a1e61e917 with separate data directories. An active-worktree `doctor_seating` check was excluded because that script is not tracked in the published tree. The handoff test checks floor and roof contact, all four lights and a clear central opening 7.6 m wide to 3.89 m above the hospital origin. X11 on AMD showed the approach, the outward view, full wetness and night.

![Daylight approach, interior looking out, wet approach and night](../verification/hospital-shutter-20261220.jpg)
