# Trionn 530 straw outlet

The [wide spread tailboard photograph](https://www.sloanex.com/media/catalog/product/cache/57012e4ec5a8edf6d9b172f2b5552aae/w/e/web-wsd95-t-c.jpg) shows a fan of guides on a plate. The [TRION discharge view](https://cdn.claas.com/app/2021/trion/images/videos/XB2w3jidc2o.jpg) informed the slope under the housing. The revised Trionn has a tapered housing, a dark throat and six flared guides on a descending tray. These are fixed visual parts. The existing straw effect is unchanged.

![Kornvik rear and rear-quarter views before and after the change](../verification/trionn-outlet-20261222.jpg)

Bob 0.1.5 built seven closed shapes. Blender 5.3.1 mirrored the cheeks and vanes, joined the assembly and exported the model. Rebuild with Bob on PATH and `blender -b --factory-startup --python-exit-code 1 -P tools/build_trionn.py`. Compared with c3f34594 the GLB grew from 4,124,644 to 4,139,760 bytes and 87,150 to 87,366 triangles. Both have 433 meshes, 437 primitives and 16 materials.

Blender game QA passed for the 300-triangle outlet. The four n-gons cap flat rigid sections. The outlet mounts 1.397 m above ground. Individual unwraps share UV space after joining (90.86% overlap). These parts use solid colors and need repacking before a shared texture bake. Color and wire views showed the vanes seated in the tray.

An isolated AMD Linux archive imported both versions with pinned Godot NG build 2 (26443087b). The original strict collision comparison failed. At all five auger angles from 0° to 90° the revised AABB length was 0.000477 mm shorter, one float step. Godot approximate equality passed at each sample. No collision code changed.

Fresh data profiles passed `tests/harvest_delivery.gd`, `--resume-harvest` and `--harvest-profiles` including ladder entry, blocked exits, recovery, wheel travel and delivery. X11 Compatibility captures from `tools/trionn_ingame_review.gd -- --review-unloading` showed the revised outlet and Axel seated below the roof. Windows and frame rate remain unmeasured.
