# Trionn 530 feeder and crop dividers

The old cap sat above the end of a rectangular rail, leaving daylight between them. The two divider shoes now slope from the rear of the header down to the sickle. Each has a green upper edge and a continuous pale nose. The central intake narrows as it rises from the backboard towards the chassis.

The [CLAAS TRION 530 and CERIO 620 field photograph](https://www.claas.com/caas/v1/media/66226/data/d9428f021a68f180b0cdc640e734a89a#page=7) informed the relationship between the combine and its header. The [MAXFLEX divider close-up](https://www.claas.com/caas/v1/media/66226/data/d9428f021a68f180b0cdc640e734a89a#page=15) shows the pointed profile approaching the ground. This fictional header keeps the existing red deck and reel equipment.

![Kornvik front and divider views, 615e32ac on the left and revised geometry on the right](../verification/trionn-feeder.jpg)

## Geometry and review

Astra 6.3 used Bob 0.1.5 for the four profiles and Blender 5.3.1 for mirrored pairs, edge finishing, UVs and export. Rebuild with Bob on PATH using `blender -b --factory-startup --python-exit-code 1 -P tools/build_trionn.py`.

The first export had degenerate faces along the two long bevels. Applying those bevels in Blender resolved the errors. Game QA passed on the four edited meshes in the source and on the GLB reimported with merged vertices and flat shading. The fixed pressings retain editable polygon faces in Blender and export as triangles. Their lowest point is 0.31 m above ground because the header rides above the soil. Colour and wireframe sheets show seven closed shells.

The paired shoes use 416 triangles, the green edges 360, the pale noses 256 and the feeder 76. Total triangles across instances fell from 89,054 to 88,846 with 16 materials. Position buffers, triangle indices and material names matched on all 433 other mesh nodes.

Pinned Godot NG 26443087b passed import and the default, resume and independent profile scenarios in `tests/harvest_delivery.gd` with separate fresh profiles. Reusing an already delivered crop had tripped the receipt assertions. The X11/OpenGL gameplay review on AMD covered the resting combine, boarding, harvesting, partial and full auger extension and completed delivery. The two comparison views use the same camera placements. The HUD balance differs between runs. Windows rendering and frame rate remain unmeasured.
