# Hospital entrance planters · 19 December 2026

[Belson's Form rectangular planters](https://www.belson.com/Form-Rectangular-Concrete-Planters) informed the pale coping, recessed foot and [exposed aggregate sides](https://www.belson.com/Images/Form-Rectangular-Concrete-Planter-001-M.jpg). The [planted example](https://www.belson.com/Images/Form-Rectangular-Concrete-Planter-002-M.jpg) shows grasses arching over the edge. Each hospital planter uses four clumps of five tapered blades around the existing three evergreen shrubs. The soil now sits 38 mm below the rim.

## Build and geometry

[Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) builds the trough, fill and blades from [hospital_planter.pipe](../../tools/hospital_planter.pipe). Run from the repository root with Bob on PATH.

```sh
bob eval --json --scene --out /tmp/planter.glb tools/hospital_planter.pipe
bob render --size 480x240 --spp 10 --out /tmp/planter.png tools/hospital_planter.pipe
blender -b --factory-startup --python-exit-code 1 -P tools/build_hospital_planter.py
```

All eleven parts are closed solids of positive volume. A Blender surface intersection check linked every part to the trough. One planter has 1,692 triangles and five material surfaces. Both instances share a mesh. Godot replaces the aggregate material with a weather-aware stone shader using three-axis projection. The existing rounded shrubs remain separate.

Blender 5.3.1 game QA passed with no source warnings. A 50-degree unwrap threshold removed 0.12% UV overlap in the first five-blade layout. The source and reimported GLB now report zero overlap and no loose vertices. The optional unwrap angle left both Dax GLB exports byte-identical on rebuild. The GLB warning covers 1,800 duplicate vertices along split seams. Six random-colour and wireframe views were inspected. Disabling even offset in a second wireframe check confirmed that spikes around narrow triangles came from the overlay.

## Game checks

The old 410 mm collision box stopped at the rim, so the torso-height walking probe missed it. The obstacle now reaches the 935 mm centre shrub. The original 720 × 1,840 mm footprint is unchanged. The leaves overhang the rim slightly but stay clear of the 6.60 m public walkway.

Godot NG a1e61e917 passed the hospital handoff and helicopter scenarios in an isolated main archive. The working tree also passed the handoff scenario. New assertions check both planters, the open path, shared geometry and the registered weather material. X11 inspection covered the entrance by day and night plus a close view of the concrete and foliage. Snow and rain were not visually tested. This review covers the planters only.

![Concrete planter and ornamental grass at the hospital](../verification/hospital-planter-20261219.png)
