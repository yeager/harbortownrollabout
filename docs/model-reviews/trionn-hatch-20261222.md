# Trionn 530 rear hatch and shoulders

The old tail ended in a flat rectangle. The new shell rounds both corners into a tapered, raised service hatch. Its dark gasket seats inside the hood, and the latch moved out to meet the raised surface. The outlet, reflectors and stowed auger keep their placements. The lower chopper is still angular.

![Matched Kornvik close-up and rear quarter crops](../verification/trionn-hatch-20261222.jpg)

The [Gardsdrift field photograph](https://www.gardsdrift.no/claas-provekjort-tresker/claas-trion-530-stueren-legdetresking-selv-i-kupert-terreng/1472858) and [E-FARM Trion 530 gallery](https://e-farm.com/en/used-farm-machinery/combine-harvesters/claas/trion-530/w7dqheq/) were visual references for overall proportions. The pressed hatch is an original interpretation.

Rebuild with Bob 0.1.5 on PATH and Blender 5.3.1 using `blender -b --factory-startup --python-exit-code 1 -P tools/build_trionn.py`. Compared with c4f638ee, the GLB grew from 4,119,948 to 4,124,644 bytes and 87,086 to 87,150 triangles. Both have 433 meshes, 437 primitives and 16 materials.

Bob reported closed solids. Blender game QA passed for the rear hood (116 triangles) and hatch assembly (100). The six n-gons are flat caps on rigid parts. Joined hatch parts have overlapping UVs (84.42%) because each uses its own unwrap with solid colors. A shared texture bake would require repacking. The lower bound at 2.145 m is expected for a mounted hood. Color and wire views were inspected.

On AMD Linux the isolated archive imported with pinned Godot NG build 2 (26443087b). Both GLBs returned identical collision bounds at 0°, 22.5°, 45°, 67.5° and 90° auger swing using the game's cab arrangement and bounds functions. Fresh data profiles passed `tests/harvest_delivery.gd`, `--resume-harvest` and `--harvest-profiles`, including ladder entry, blocked landing, recovery and delivery. The X11 Compatibility run of `tools/trionn_ingame_review.gd -- --review-unloading` showed Axel seated and the auger extended. Boarding still switches poses instantly. No gameplay change, Windows test or FPS measurement was made.
