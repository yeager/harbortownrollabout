# Trionn 530 side profile

The [CLAAS TRION 530 field photograph on PDF page 8, printed page 15](https://www.claas.com/caas/claas/media/90110/data/ea62e596ab606ea1aa7a9e669ed225c7#page=8) shows the lower body rising behind the front wheel and leveling out above the steering axle. The original model had a straight diagonal between the wheels. Four cross sections now roll the green sill inward, the threshing housing follows the cutaway, and the pale side cover steps up from the front fender. The flat upper surfaces retain the service door, lettering, grille and cooling screen. The reference belongs to CLAAS. No photograph, decal or mesh was copied into the game.

![Original at left and revised at right in Kornvik, seen from both sides](../verification/trionn-swept-sill.jpg)

## Build

Based on 351a40070f5f7a147b5f757afc662d98bcfde61f. Blender 5.3.1 ran tools/build_trionn.py with [Bob](https://github.com/Bndrwe/bob) 0.1.5. To preserve unrelated UVs the saved scene takes only the generated Leaf panel, Threshing housing and Upper side cover meshes into the original scene. All three are closed with consistent winding and positive volume. GLB positions, normals and indices match the full build. Nodes, materials and unrelated mesh streams match the baseline.

The model has 87,928 triangles (+130), 433 meshes, 438 material primitives and 16 materials. The GLB is 4,176,460 bytes (+11,180). Repeated exports of the saved scene matched SHA-256 `b551ea737c9aed9bb467c29e4f299cf43da2033fbe50178c2f13ffb7b48cdb93`.

```sh
blender -b source_blender/trionn_530.blend --python-exit-code 1 --python-expr 'import bpy,sys,os; sys.path.insert(0,os.path.abspath("tools")); import build_vehicles as v; v.export_vehicle(bpy.data.objects["Claars Trionn 530"],"trionn_530.glb")'
```

## Verification

Godot NG 4.8 build 2 (26443087b) imported both models under fresh Linux profiles. The folded and swept collision bounds matched, as did model bounds at 0°, 22.5°, 45°, 67.5° and 90° of auger rotation. The steering rake and harvest delivery tests covered boarding, driver pose, blocked exits, driving, harvesting, unloading and checkpoint resume. The graphical comparison used Wayland Compatibility with Mesa llvmpipe. No GPU benchmarking was performed. Windows and gameplay frame cost remain unverified.
