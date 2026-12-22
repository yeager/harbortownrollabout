# Trionn 530 chassis, tires and header

The [CLAAS TRION field view on PDF page 8](https://www.claas.com/caas/claas/media/90110/data/ea62e596ab606ea1aa7a9e669ed225c7#page=8) shows the lower green cutterbar, red reel ends and turned-down divider tips. The [opposite profile on page 26](https://www.claas.com/caas/claas/media/90110/data/ea62e596ab606ea1aa7a9e669ed225c7#page=26) shows the pale body folding inward above the drive tire and the rising underside between the axles. Those photographs informed the proportions. The fictional markings, seat positions, header width and unload path remain specific to the game.

![Swept sill baseline at left and revised running gear at right in Kornvik](../verification/trionn-running-gear.jpg)

The new keel drops at the axle seats and draws up between them. The service cover rolls into the fender instead of ending in a thin square slab. Both fender pairs extend inward to meet the frame. Each axle shares a crowned tire mesh with 22 pairs of swept cleats. The header has a lower rolled backboard, opposed flights around the feed shaft and two webbed six-arm spiders on the existing reel pivot. The feed screw remains static, as before. The reel and four wheels rotate in game.

## Rebuild

Astra 6.3 modeling pass on game revision 816776cef7161597f4ed8dc64d963e4bbf396c61 with [Bob](https://github.com/Bndrwe/bob) 0.1.5 and Blender 5.3.1 on Linux. Run in an isolated checkout with Bob on PATH. The script writes the source scene and game GLB.

```sh
blender -b --factory-startup --python-exit-code 1 --python tools/build_trionn.py
blender -b source_blender/trionn_530.blend --python-exit-code 1 --python-expr 'import bpy,sys,os; sys.path.insert(0,os.path.abspath("tools")); import build_vehicles as v; v.export_vehicle(bpy.data.objects["Claars Trionn 530"],"trionn_530.glb")'
```

The build and two scene re-exports produced SHA-256 `ea11b89dafae551e5b3c6c8e374426b0bd595a2f2a0c67ad29d1f1ea580f5508`. The table distinguishes unique file meshes from all instances in Godot.

| Metric | Baseline | Revision |
|---|---:|---:|
| GLB bytes | 4,176,460 | 3,426,104 |
| Unique meshes | 433 | 333 |
| Primitives | 438 | 338 |
| Materials | 16 | 16 |
| Unique triangles | 87,928 | 72,358 |
| Imported surfaces across instances | 442 | 344 |
| Imported triangles at full detail | 89,688 | 78,862 |
| Imported triangles at coarsest available detail | 8,600 | 8,370 |

## Checks and limitations

Blender game-profile QA across all meshes went from 33 errors to zero. The lettering received UVs and a smaller offset. The cab sill and side vent clear the glass end and folded chute pin. Mirror glass and extinguisher handle gaps were closed. Twenty-four angular samples per tire and reel spider found no static mesh crossings outside the intended axle seats. The feeder flights clear the rotating spider envelope by over 20 mm. Random-color, material and wireframe sheets were inspected from six directions.

The 85 warnings cover planar end caps on rigid parts, stacked UVs in joined assemblies using constant colors, four coincident grille vertices, hidden contact faces at the drive motor, pedals and extinguisher, and the original 14 mm tread penetration. These are accepted for this opaque painted geometry and existing ground contact. Revisit the overlapping UVs before texture baking. Main Blender triangle counts are 2,372 per tire, 316 for the chassis with axles, 248 for both pale covers, 136 per arch pair, 204 for the header backboard, 188 for the deck, 476 for the shaft, 1,032 for the flights and 376 for both spiders.

Pinned Godot NG build 2 (26443087b) used fresh absolute XDG profiles. The folded and swept collision bounds and model bounds at 0°, 22.5°, 45°, 67.5° and 90° matched the baseline. The steering rake, harvest delivery, resume-harvest and harvest-profiles scenarios passed. The graphical run of tools/trionn_ingame_review.gd with --review-unloading used an isolated Wayland display with Mesa llvmpipe. Thirteen views covered both profiles, front, rear, boarding, harvesting, the moving pivot and unloading. The tall cab, flat door center and open hopper still read as angular from some views. Hardware draw calls, frame time, Windows rendering and final art approval remain open.
