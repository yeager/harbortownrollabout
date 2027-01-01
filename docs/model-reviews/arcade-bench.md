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

## Oak boards

The [Broxap Litchard seat](https://www.broxap.com/litchard-seat.html) shows long grain along separate timber boards and dark metal supports. The game keeps the existing two back boards and three seat planks. The Oak import override uses the existing wood texture along local X. The back has a separate texture offset, the grain affects roughness and the sawn ends keep their original darker vertex colors. The steel, bolts, mesh and collision shapes are unchanged.

[Original left and revised right](../verification/bench-oak.jpg). The first three pairs show the school and the last three show Glasgården. The timber reads more clearly in shade and the front edge remains distinct in sunlight. The treatment has no raised grain or separate end rings. Provisional material response rises from 55 to 60 and overall to 60/100.

On Linux Godot NG 26443087b Compatibility with eight llvmpipe workers at 960 × 760, the isolated bench took two draws in all variants. Test three local camera positions (0.82,1.08,1.47), (-0.25,0.78,0.62) and (-1.6,1.55,3.8) looking at (0,0.5,0) with a 47° field of view. Four eight-frame blocks per finish followed four settling frames each. For the close-up, median block means in milliseconds were 7.69 original, 8.42 anisotropic and 6.11 linear mipmapped. In the distant view they were 2.32, 3.11 and 3.60. Linear mipmapping retained the visible grain in the close-up and was selected for the final material. The distant sample was slower and the city trials ran under variable memory pressure. No general FPS gain is established.

The city sheet above shows the anisotropic prototype. All six pairs had equal draw counts. The full city rerun with the final filter was stopped under severe memory pressure. [Final linear mipmapped comparison](../verification/bench-oak-final.jpg) uses the imported scene in isolation, first as an ordinary mesh and then in a two-instance MultiMesh as at the school. Eight blocks per pose alternated revised and original in BAAB ABBA order. Both paths retained two draws. The three median block means in milliseconds were 3.45 → 2.71, 5.10 → 3.19 and 1.85 → 1.86 for the ordinary mesh and 2.82 → 2.70, 9.16 → 4.79 and 5.16 → 3.34 for the batch. The shopping centre test checked that the two arcade seats and the school batch share the same mesh with one oak and one steel surface. School finishes also passed.

## Sawn oak ends

The [white oak cross-section](https://woodgears.ca/wood_grain/white_oak_s.jpg) and [hardwood photographs](https://woodgears.ca/wood_grain/ringed.html) show curved pore rows and lighter radial rays. The original GLB had dark, uniform cut ends. Give each of the five boards a different section through the trunk, keep the long grain on the other faces and raise the end roughness by 0.09. Filter both patterns by screen footprint. This reuses the wood texture and adds no geometry. The effect suggests pores without modelling individual holes. The lack of raised grain and wear around bolts still limits the provisional material score to 65.

[Original, revised and sixfold absolute differences](../verification/bench-end-grain.jpg). The first two rows show school shade and arcade sun on AMD Linux Compatibility with Godot NG 26443087b. The camera looks from local (1.46, .75, .22) towards (.89, .54, .035) at 47 degrees. Greyscale standard deviation inside the cut end at x [175,245), y [559,584) in the 960 × 760 frames rose from zero to 6.12 and 11.30. The remaining rows show the isolated backrest, a Forward+ seat close-up with a second light direction and the distant view. The distant isolated pair differed by at most three channel levels on Compatibility and one on Forward+.

All eight city pairs matched draw counts. The isolated bench retained two draws across seven poses on each renderer. Four 24-frame timing blocks per version with four settling frames produced mixed results. For example, distant Compatibility median block time was 0.283 → 0.282 ms and 0.308 → 0.351 ms in reverse order. No speed gain claimed. Shopping centre checks cover all ten cut faces on the shared mesh, and school finishes passed.
