# Trionn 530 wheel pressings · 21 December 2026

The [TRION 530 side photograph](https://www.njuskalo.hr/image-w920x690/kombajni/kombajn-claas-trion-530-slika-246852184.jpg) guided the red wheel proportions. The dished rim, raised lip and eight hex heads around the stepped cap are a fictional interpretation. Opposite wheels share a rim and a hub mesh per axle. The original tire, tread and rolling pivots remain in place.

| Kornvik crops | Main 7ff3ea6a | Revised |
| --- | --- | --- |
| Parked | [Before](../verification/trionn-wheel-before-left.jpg) | [After](../verification/trionn-wheel-after-left.jpg) |
| Harvest | [Before](../verification/trionn-wheel-before-harvest-side.jpg) | [After](../verification/trionn-wheel-after-harvest-side.jpg) |

With Bob 0.1.5 on PATH, run Blender 5.3.1 with `-b --factory-startup --python-exit-code 1 -P tools/build_trionn.py`. Both [Bob solids](../../tools/trionn_wheel.bob) are watertight. Blender game QA passed for all four pairs, supplemented by random-color and wireframe views. Each rim uses 448 triangles and each hub 432. The eight planar hex caps per hub can stay as n-gons because they are rigid and triangulated on export. Both axle heights trigger expected ground warnings because only the tires reach the soil.

The GLB retains 447 mesh instances, 451 instanced primitives and 16 materials. Unique meshes fall from 447 to 443. Counting every instance gives 90,854 triangles, down from 91,142.

Pinned Godot NG 26443087b passed import and `--headless --script res://tests/harvest_delivery.gd` with isolated XDG profiles. X11 OpenGL on AMD ran `--display-driver x11 --rendering-method gl_compatibility --script res://tools/trionn_ingame_review.gd` before and after. The candidate also used `--render-thread safe` and appended `-- --review-unloading`. Harvest, auger extension and delivery passed. The lip and step show at both wheel sizes while individual bolt highlights are subtle at night. No performance or Windows comparison was made.
