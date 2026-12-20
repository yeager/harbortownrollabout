# Glasgården arcade benches

The [Vestre APRIL seat photos](https://vestre.com/uk/products/seating/april-seat) informed the open space under the seat, inclined timber back and continuous steel supports. The old panel legs filled the space under the boards and the uprights projected above the backrest. The new petrol-blue frames end behind the upper plank. A bevel softens the front edge.

[Daylight comparison](../verification/arcade-bench.jpg) shows the original above the candidate from the pavement and up close in Godot NG a1e61e917 on AMD X11. Both views use the same camera positions. Each bench now has one visible mesh, two surfaces and 136 triangles, previously twelve meshes, twelve surfaces and 144 triangles. These counts exclude the hidden collision proxy. No frame-rate change was measured.

## Rebuild and verification

With Bob 0.1.5 on PATH run `blender -b --factory-startup --python-exit-code 1 -P tools/build_arcade_bench.py`. The [Bob profile](../../tools/arcade_bench.pipe) makes seven closed solids. The gaps reported by Bob are intentional drainage and backrest clearances of 16 and 20 mm. Blender 5.3.1 game QA passed the source without warnings. The reimported GLB also passed. Its 123 coincident vertices at hard edges and UV seams are acceptable because the source is closed and neither mesh has loose vertices, degenerate faces or measured UV overlap. Four random-colour and wire views were reviewed.

The isolated shopping_center scenario passed. A separate scene check found one original 1.86 × 0.94 × 0.61 m collision box at each position. The visible bounds are 1.86 × 0.836 × 0.564 m, sit at paving level and fit inside those boxes.
