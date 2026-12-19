# Police station entrance glass — 2026-12-19

The [Taktilprofil example picture](https://www.taktilprofil.se/wp-content/uploads/2022/11/Kontrastmarkering-glas-svartvita-prickar-600x401.webp) shows a line of alternating light and dark circles on glass. [Taktilprofil's product page](https://www.taktilprofil.se/kontrastmarkering-rund-for-glasparti-50mm/) and [Visuella Fabriken's description](https://www.visuellafabriken.se/kontrast-glas-sma-prickar-svart-vit/) describe 50 mm markers. The station uses two rows of 50 mm circles on the door leaves and fixed sidelights to make the extent of the glass visible against both the desk and the recess. The lower row clears the door pulls. The placement is a visual choice for the game.

![Station reception viewed in the running game](../verification/police-glass-20261219.png)

## Geometry and source

The old editable file contained only 96 meshes and returned 60 Asset QA errors. The previous game GLB already contained 285 meshes and passed. Blender 5.3.1 rebuilt the station from the current generator using `--police-only`. The updated source and GLB both contain 286 meshes and 57,780 triangles. The 44 discs share one mesh with two existing finishes and add 1,760 triangles. Across the previous 285 GLB mesh nodes, positions, indices, normals, transforms and assigned material names matched. Re-export changed UV coordinates by at most 0.00000012. The hospital was excluded.

Source and reimported GLB passed Asset QA with zero errors and 27/300 warnings. The discs reuse UVs because they have solid finishes. Split vertices on reimport preserve the hard edges and seams. Existing flat n-gons, empty wall material slots, touching internal faces and text vertex duplicates remain for separate cleanup. Random-color and wireframe Blender sheets were checked. No final quality score or speedup is inferred.

## Game check

A first cache copy lacked the material import script. Its results were excluded. Restoring the project tools and forcing a fresh police GLB import produced clean logs and a matching source checksum. Pinned Godot NG `a1e61e917` passed `tests/police_station_gates.gd` headlessly, including window placement, walking clearance and vehicle access. In the full X11 Compatibility game the entrance was inspected from inside the yard and through the gate. The markers sit on the glass without crossing frames or handles. The fence partly blocks the outside view. Windows and frame-rate effects were not tested.

Private evidence is under `~/.cache/police-glass19/`, including the before/after QA reports, UV comparison, Blender sheets, import and gate logs, and two game views.
