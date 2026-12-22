# Trionn 530 open hopper

The old upper body ended in a wide, flat cap with a short rectangular railing. The replacement lowers the tank floor and flares two pale wings above the end sheets. Each side rises toward the rear, with steel corner gussets and a turned lip. The wings stay open. Filling and folding remain outside this visual change.

![Kornvik rear, front and left views with the original on the left and the new hopper on the right](../verification/trionn-hopper-20261222.jpg)

The [CLAAS TRION 530 side view](https://www.claas.com/caas/claas/media/373930/data/67b40a2a65bb0903e113d7d70febcb14#page=20) shows the tall pale side extension over the auger. The [overhead unloading photograph](https://www.claas.com/caas/claas/media/373930/data/67b40a2a65bb0903e113d7d70febcb14#page=16) shows how the lower end sheets expose the tank interior. The rise, corners and thickness are game-scale interpretations.

## Reproduction

Use Blender 5.3.1 and Bob 0.1.5. Run `blender -b --factory-startup --python-exit-code 1 -P tools/build_trionn.py` from the project root to regenerate the editable model. The new wing mesh is closed, with consistent winding and positive volume. Relative to 33c2431e the GLB falls from 87,366 to 87,270 triangles and from 4,139,760 to 4,133,676 bytes. Mesh and material counts remain 433 and 16. The steel interior adds one primitive, bringing the total to 438.

Two independent full runs of the original generator varied in 244 texture-coordinate streams. The revised generator also has UV variation. For byte-identical output, export the saved scene directly. Two such exports matched the game asset with SHA-256 `f9e28520328a5f448950a616b58c43273587f96bfbb6878681b167aedd820695`.

```sh
blender -b source_blender/trionn_530.blend --python-exit-code 1 --python-expr 'import bpy,sys,os; sys.path.insert(0,os.path.abspath("tools")); import build_vehicles as v; v.export_vehicle(bpy.data.objects["Claars Trionn 530"],"trionn_530.glb")'
```

## Gameplay checks

Godot NG 4.8 build 2 (26443087b) imported the model on AMD Linux. The original and revised GLBs returned identical bounds after cab arrangement at auger angles 0°, 22.5°, 45°, 67.5° and 90°. The tank crest stays at 4.1835 m. Fresh profiles passed `tests/steering_rake.gd` and `tests/harvest_delivery.gd` in default, `--resume-harvest` and `--harvest-profiles` modes, including both driver poses, blocked exit, recovery and delivery.

The X11 Compatibility run of `tools/trionn_ingame_review.gd -- --review-unloading` showed the seated driver, hopper sides and extended auger during actual play. The comparison above uses matched crops. Windows and frame time remain untested. This is a review of the hopper only.
