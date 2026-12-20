# Trionn 530 body service details — 2026-12-20

The game's Claas-inspired combine has a broad plain side cover and rear hood. An independent [CLAAS TRION 530 field photograph](https://claascdn.co.uk/testimonials/369064/20211013154804_cls2607-scott-hamilton-article.pdf#page=3) informed a modest detail pass: paired service-door seams, latches and short cooling-slot banks, plus a rear door inset, latch and slight hood crown. These are game-scale interpretations, not a claim of exact manufacturer geometry.

Blender 5.3.1 regenerated the editable `source_blender/trionn_530.blend` and `vehicles/trionn_530.glb` from `tools/build_trionn.py`. The new accents are joined into five shared mesh objects by material/part. glTF inventory changed from 442 meshes and 89,300 triangles to 447 meshes and 89,612 triangles. The model was inspected in a pinned Godot NG a1 GL Compatibility close [side view](../verification/trionn-body-side-20261220.png) and [rear view](../verification/trionn-body-rear-20261220.png). The front view remained intact; the close views show the service outlines without obscuring the cab or header.

The pinned engine imported the GLB cleanly in the active game. `tests/harvest_delivery.gd` passed boarding, motion, harvesting and delivery after integration. These checks do not establish an FPS change or finish the full combine model-quality review.
