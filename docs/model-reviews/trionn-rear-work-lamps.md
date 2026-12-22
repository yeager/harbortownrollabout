# Trionn 530 rear hood and work lamps

The [rear photograph on page 17 of the CLAAS TRION brochure](https://www.claas.com/caas/claas/media/373930/data/67b40a2a65bb0903e113d7d70febcb14#page=17) shows two round lamps in each dark pocket beneath the hood crown. Green shoulders flank the narrow pale service panel. The previous gameplay view showed a pale hatch spanning almost the full width and left the upper corners blank. The revision narrows the pressed hatch, exposes the green shoulders and seats four beveled lenses in two tapered housings. These are fixed visual details with no emitted light. The lower red reflectors stay in place.

![Original at left and revised at right in the parked rear, elevated rear and unloading views](../verification/trionn-rear-work-lamps.jpg)

## Geometry and reproduction

Built from 74b22b63f5c9d9373c81b682cb246560c5db2703. Bob 0.1.5 lofted the seal, hatch and lamp pocket and revolved the lenses. Blender 5.3.1 mirrored the housings and optics into the existing service door assembly. The revised assembly has consistently wound manifold edges and positive signed volume. The GLB adds 328 triangles and 20,156 bytes for totals of 87,798 triangles and 4,165,280 bytes. Mesh, material and primitive counts stay at 433, 16 and 438.

The procedural generator can change UV coordinates across unrelated meshes. The saved candidate uses the generated rear service door mesh and green rear hood finish in the baseline scene. Positions, indices and normals match a full generator build. Only the service door assembly changes vertex streams relative to the baseline. Two exports from the saved scene matched GLB SHA-256 `2b0eb1cad39b70a347fa800e8f05894c42fe97c097f5bdd2dab176b2e810ad01`.

SHA-256 checksums for the delivered files follow.

```text
2b0eb1cad39b70a347fa800e8f05894c42fe97c097f5bdd2dab176b2e810ad01  vehicles/trionn_530.glb
39da2110f52ecad26a6e0c151f22f4c80a5345b0374db707d224396553aa61f8  source_blender/trionn_530.blend
b6a6fcf667266e62a0baa0b5aed30193613be352b9c5ce33fb1427b969afca0f  tools/build_trionn.py
23b1651fc1ffbd43080020391f6874112f1fa1407257f264450b4408de23ac61  tools/trionn_body.bob
```

Run from the root of a clean copy containing the candidate.

```sh
blender -b source_blender/trionn_530.blend --python-exit-code 1 --python-expr 'import bpy,sys,os; sys.path.insert(0,os.path.abspath("tools")); import build_vehicles as v; v.export_vehicle(bpy.data.objects["Claars Trionn 530"],"trionn_530.glb")'
```

## Verification

Godot NG 4.8 build 2 (26443087b) on AMD Linux imported both GLBs. Bounds matched exactly after cab arrangement at 0°, 22.5°, 45°, 67.5° and 90° auger rotation. Collision geometry and gameplay code are unchanged. Fresh profiles passed steering rake, default harvest delivery, resume and independent driver profiles. The X11 Compatibility gameplay review captured 13 views for each model, including the seated driver, harvest and partial and full auger extension. Both runs completed delivery.

A separate uncapped 1280 × 800 static rear view used 35 warm-up frames and 300 measured frames per leg on the AMD integrated GPU. In original, candidate, candidate, original order, median frame intervals were 716, 714, 758 and 766 microseconds. The static view recorded 442 draw calls throughout. Reported primitives rose from 40,772 to 41,100. Variation between runs exceeds the observed difference. This probe cannot establish a gameplay FPS effect. Windows remains untested.

## Attribution

The reference photograph is published by CLAAS. Copyright remains with the respective rights holders. No license to redistribute the photograph is assumed. The package contains original modeled geometry and game captures. It includes no CLAAS photographs, logos or meshes. [Harbor Town Rollabout](https://github.com/yeager/harbortownrollabout) uses [GPL-3.0-only](../../LICENSE). Third-party components retain their respective licenses.
