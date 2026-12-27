# Glasgården arcade benches

The [Vestre APRIL seat photos](https://vestre.com/uk/products/seating/april-seat) informed the open space under the seat, inclined timber back and continuous steel supports. The old panel legs filled the space under the boards and the uprights projected above the backrest. The new petrol-blue frames end behind the upper plank. A bevel softens the front edge.

[Daylight comparison](../verification/arcade-bench.jpg) shows the original above the candidate from the pavement and up close in Godot NG a1e61e917 on AMD X11. Both views use the same camera positions. Each bench now has one visible mesh, two surfaces and 136 triangles, previously twelve meshes, twelve surfaces and 144 triangles. These counts exclude the hidden collision proxy. No frame-rate change was measured.

## Historical rebuild and verification

With Bob 0.1.5 on PATH run `blender -b --factory-startup --python-exit-code 1 -P tools/build_arcade_bench.py`. The [Bob profile](../../tools/arcade_bench.pipe) makes seven closed solids. The gaps reported by Bob are intentional drainage and backrest clearances of 16 and 20 mm. Blender 5.3.1 game QA passed the source without warnings. The reimported GLB also passed. Its 123 coincident vertices at hard edges and UV seams are acceptable because the source is closed and neither mesh has loose vertices, degenerate faces or measured UV overlap. Four random-colour and wire views were reviewed.

The isolated shopping_center scenario passed. A separate scene check found one original 1.86 × 0.94 × 0.61 m collision box at each position. The visible bounds are 1.86 × 0.836 × 0.564 m, sit at paving level and fit inside those boxes.

## Waiting seats, 28 December 2026

The [Vestre APRIL photographs](https://www.vestre.com/uk/products/seating/april-seat) show pale boards, slim continuous supports and foot plates. The [Hässelby study, printed page 19](https://stud.epsilon.slu.se/12147/1/hulefors_e_171106.pdf#page=23) shows exposed fixings and variation between boards. These are design references for the game seats.

The school and arcade bench initially scored 70/40/55/40/55/70 in shape, detail, colour, material, design fidelity and fit. The revision adds two foot plates, six low bolt heads, eased seat edges, individual plank tones and darker sawn ends. It still lacks longitudinal grain and variation in surface roughness.

Rebuild with Bob 1.3.1 and Blender 5.3.1 using the command above. Bob needs the full report to check all 15 closed parts. Blender game QA passed after lifting the leg bottoms inside the plates to remove coplanar faces. Reimport found one UV-mapped mesh with two surfaces, 348 triangles up from 136 and zero degenerate faces. Collision definitions are unchanged. Godot NG 26443087b passed shopping_center and school_finishes in isolated profiles. The Linux Compatibility captures used llvmpipe. No frame rate claim.

[Before and after, then school and arcade in daylight](../verification/waiting-seats-20261228.jpg). Both sites retain open leg space. The seat fasteners remain visible and the back boards still look flat.

The initial tram bench score of 45 was provisional and based on the [19 December close-up](../verification/tram-bench-seat-20261219.png), [asset notes](tram-bench-seat-20261219.md) and current shelter assembly. The broad twin boards and exposed heads follow the Hässelby photo, but the reddish seat and ochre back disagree and neither shows convincing grain. Two new camera positions were obstructed. See the [subsequent four-stop check](tram-bench-seat-20261219.md#timber-revision).
