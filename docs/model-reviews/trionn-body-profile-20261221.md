# Trionn 530 body profile · 21 December 2026

The original broad green case ended in a straight line above the rear wheel. In the [side photograph](https://claascdn.co.uk/testimonials/369064/20211013154804_cls2607-scott-hamilton-article.pdf#page=3), the lower edge rises toward the rear, the pale panel dips behind the front wheel and an angled grille breaks up the green side. The [front photograph](https://claascdn.co.uk/testimonials/369064/20211013154804_cls2607-scott-hamilton-article.pdf#page=2) shows the outturned hopper wings and a red extinguisher beside the cab.

[Four matching views](../verification/trionn-body-profile-20261221.jpg) show the revised shape on the right. [Harvesting at Kornvik](../verification/trionn-body-harvest-20261221.jpg) shows the exposed rear axle, curved mudguards and the retained straw outlet. Both fictional names now sit clear of the stowed tube. The existing controls, header and ladder retain their original placements.

## Geometry and cost

Astra 6.3 modeled the main forms in [Bob 0.1.5](../../tools/trionn_body.bob). The [Blender generator](../../tools/build_trionn.py) imports the pressings, mirrors the paired panels and fits the existing service hardware. It saves the editable Blender file and exports the game GLB. With Bob on PATH, rebuild from the project root using `blender --background --factory-startup --python-exit-code 1 --python tools/build_trionn.py` in Blender 5.3.1.

| GLB | Base e453ae4a | Revised |
|---|---:|---:|
| Meshes | 458 | 451 |
| Primitives | 462 | 455 |
| Triangles | 90,946 | 91,210 |
| Materials | 16 | 16 |
| Bytes | 4,190,436 | 4,194,720 |

Bob reported all eleven parts watertight. Blender found consistent winding, positive volume and no open edges on each rebuilt part. All 582 lettering vertices sit 3 mm above the matching panel. A GLB comparison found matching local transforms, position buffers and indices on 387 retained nodes including the cab, header, wheels and auger.

## Checks on AMD Linux

Godot NG 4.8 build 2 (`26443087b`) imported the model in an isolated archive of e453ae4a. Bounds matched at all five auger angles used for collision. A rotation check in Blender sampled the tires every 5° and the auger every 1°. The tread blocks clear the guards. The inner chute hinge pin seats about 4 mm into the grille when folded and the tube root touches the panel inside its pivot bracket as it swings. The [unloading views](../verification/trionn-body-unloading-20261221.jpg) show the bracket and grain landing at the grate.

Fresh-profile `tests/harvest_delivery.gd` runs passed ladder boarding, blocked exits, wheel motion, harvest and delivery. The `--resume-harvest` and `--harvest-profiles` runs also passed. The former resumes partial harvesting and unloading and checks for a single payment. All 132 gameplay scenarios from the package workflow passed with the revised GLB and the pinned engine.

Reproduce the views with fresh absolute XDG directories and `godot-4.8 --rendering-method gl_compatibility --script res://tools/trionn_ingame_review.gd -- --review-unloading`. The harness writes PNGs to `user://trionn-review`. It holds normal game processing for the cameras, so the HUD does not track crop progress. It positions the loaded combine directly at the delivery mark for the unloading close-ups. The checks cover sampled views on Linux. Windows appearance and frame rate remain unmeasured.

## Published-main local smoke check

Exact published main `a8aa245d` was archived into an isolated local playable copy, keeping the dirty primary game folder intact. Its GLB SHA-256 matched the tested candidate (`81b9618f1b07706e63732a625b763ebfea2b8edd9cb69111dc8b29d5103cff7d`). The locked Godot NG build 2 imported it without errors. A fresh-profile graphical in-game run of `tools/trionn_ingame_review.gd` exited zero and captured the reshaped rest and harvest side views in Swedish. Mesh/primitives fell from 458/462 to 451/455 while triangles rose by 264; these asset counts do not establish an FPS change.
