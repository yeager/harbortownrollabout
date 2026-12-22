# Trionn 530 grain tank covers

The [CLAAS TRION side photograph on PDF page 20](https://www.claas.com/caas/claas/media/373930/data/67b40a2a65bb0903e113d7d70febcb14#page=20) shows the tall pale wing rising above the auger. The [overhead unloading view on PDF page 16](https://www.claas.com/caas/claas/media/373930/data/67b40a2a65bb0903e113d7d70febcb14#page=16) shows panel divisions and lower end sheets. The game model interprets those details as two beveled pressings and two steel hinge barrels per wing. The wings remain open and stationary.

![Original at left and revised at right in Kornvik, viewed from the side, rear and during unloading](../verification/trionn-sectional-covers.jpg)

## Geometry and reproduction

Built from f905d2f12df8510077397cfb56d0993cc1294388 using Blender 5.3.1 and Bob 0.1.5. The full generator uses Bob for the existing body and wheel parts. Blender creates the continuous wing panels and hinge geometry. The guard mesh has consistently wound manifold edges and positive signed volume. The revised GLB has 87,470 triangles (+200), 433 meshes, 438 material primitives and 16 materials. Its size increases by 11,448 bytes to 4,145,124 bytes.

Full procedural builds can change UV coordinates across unrelated meshes. To retain the original UVs, the saved scene takes only the generated guard mesh into the original Blender file and reuses the original material slots. Only the guard assembly changes position, normal, UV and index streams. All GLB nodes and materials match the original. Two independent exports of the delivered Blender file produced the same SHA-256 digest as the delivered GLB, `61ce624118503fa646d82617b3b3896133cf580c3c8ecdd54e841295a18e6fcc`.

Run from the root of a clean copy with the candidate files in place.

```sh
blender -b source_blender/trionn_530.blend --python-exit-code 1 --python-expr 'import bpy,sys,os; sys.path.insert(0,os.path.abspath("tools")); import build_vehicles as v; v.export_vehicle(bpy.data.objects["Claars Trionn 530"],"trionn_530.glb")'
```

## Verification

Godot NG 4.8 build 2 (26443087b) on AMD Linux imported both GLBs. Bounds matched exactly after cab arrangement at 0°, 22.5°, 45°, 67.5° and 90° auger rotation. The crest stays at 4.1835 m. Each run used a fresh profile. The X11 Compatibility comparison shows the side seam and both hinges most clearly in the first row. The bevel is subtler in shade.

Steering rake and harvest delivery passed in the default, resume and independent profile scenarios. The graphical review captured 13 views for each model, including the driver, harvesting and partial and full auger extension. Both runs completed delivery.

A separate 1280 × 800 static model test on the AMD integrated GPU used 35 warm-up frames and 150 measured frames per leg in original, candidate, candidate, original order. Each leg reported 442 draw calls. The primitive count rose from 40,572 to 40,772. All median frame intervals were 16.665 ms despite requesting disabled VSync. This pacing prevents a reliable estimate of the added render time. Windows and uncapped gameplay performance are unverified.

## Attribution

Reference photographs appear in the [CLAAS TRION brochure](https://www.claas.com/caas/claas/media/373930/data/67b40a2a65bb0903e113d7d70febcb14), published by CLAAS. Copyright remains with the respective rights holders. No license to redistribute the photographs is assumed. The package contains original modeled geometry and in-game comparison images. It includes no CLAAS photography, decals or meshes. Bob 0.1.5 evaluated the existing trionn_body.bob and trionn_wheel.bob sources during the full build. The new pressings use Blender Python because their edges must share the existing wing perimeter and material slots.

[Harbor Town Rollabout](https://github.com/yeager/harbortownrollabout) uses [GPL-3.0-only](../../LICENSE). Third-party components retain their respective licenses.
