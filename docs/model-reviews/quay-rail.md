# Quay railings

The [Williamstown Pier installation](https://www.uni-fit.com.au/case-studies/case-study-williamstown-pier-galvanised-handrail-installation/) provides a waterfront two-rail comparison. The [Cope kit photograph](https://esafetysupplies.com.au/products/cope-modular-pedestrian-handrail-kit) shows two parallel rails, repeated uprights and bolted bases. The game uses darker posts and a different cap and bracket design. This is a class comparison, not a reconstruction or safety assessment.

The regular silhouette scores 70, detailed mounting plates and threaded studs 75, grey finish 65 and brushed material response 65. Likeness remains 60 due to the post profile and different attachment hardware. Integration scores 70 with open dock connections and seasonal snow. The provisional minimum is **60/100**.

[Earlier fitting comparison](../test-reviews/quay-fittings.md). [Tube comparison with original left](../verification/quay-tubes.jpg). Before relocating the endpoints, alternate the original cbb6fb3b tubes and the revised steel meshes using the same materials on the twelve rails. End caps and circumferential resolution were preserved. All bounding boxes matched. Geometry fell from 27,840 to 10,560 triangles. Linux llvmpipe Compatibility on pinned NG 26443087b at 960 × 760, paused city, ABBA BAAB, six settling and twelve timed frames per block. The wet and snow views use forced material parameters. The final column counts pixels differing by more than ten channel levels in the last PNG pair.

| View | Submitted primitives | Mean ms/frame | Pixels |
|---|---:|---:|---:|
| Promenade | 877326 → 857806 | 60.40 → 60.14 | 13 |
| End cap | 844107 → 831627 | 52.76 → 52.45 | 0 |
| Wet sleeve | 874390 → 861910 | 58.21 → 55.12 | 2 |
| Snow sleeve | 904514 → 892034 | 56.49 → 58.07 | 1 |

The snow view was slower. These held comparisons do not establish an overall gameplay speedup.

[Final paving clearance, promenade and full winter crest](../verification/quay-end-post.jpg). The six outer ends originally placed a 92 mm radius plate 70 mm in from the slab end. Moving those centers to 125 mm leaves 33 mm of paving beyond the rim. Internal joins retain their original spacing. The final headless and graphical weather tests checked rail geometry, seasonal visibility and walkway clearance. The winter capture followed the gameplay weather update with the snow crest visible at full scale.

## Distant fittings

The [Key Clamp end post photograph](https://keyclampshop.co.uk/products/railing-end-post-42-4-mm-pre-assembled-handrail-part) informed the distant outline of the base and rail supports. Each 24 m chunk switches at 38 m with a 3 m margin. The distant fittings keep the plate, ribs, sockets, cap and curved saddle. Separate fasteners and fine threads remain in the close model. The score stays at 60/100.

Bob checked the four reduced meshes individually from Godot surface buffers. All were watertight with zero boundary or non-manifold edges. Blender found no intersections within individual connected components after welding seams at one micrometre. Welded parts intersect by design. The weather scenario compares bounds, materials, counts and placement for all 69 pairs. The graphical run also reads back each transform. Quay pedestrian clearance and restart passed.

[Full detail on the left and distance switching on the right](../verification/quay-fitting-distance.jpg). The foot, saddle and promenade pairs matched pixel for pixel before JPEG encoding. The last row shows step 1209.

On Linux NG 26443087b, Compatibility, llvmpipe at 960 × 760, the seed 74 drive against 739e4a81 preserved the 1,210-step vehicle, camera, pedestrian, traffic and tram trace. At steps 125, 350, 600, 779, 930 and 1209 the game submitted 58, 58, 44, 32, 26 and 22 fewer draws. Respectively 0, 0, 1, 1, 4 and 17 pixels differed by more than ten channel levels. Paused city timings varied in both directions as other detail levels settled and concurrent work changed. No overall FPS or Windows gain established.

The isolated test used the same placement and geometry factories with plain materials and no other city geometry. Each order used eight settling and 24 timed frames per block. Values are median block means in milliseconds per frame, full detail → distance switching.

| Camera distance | Draws | Triangles | ABBA BAAB | BAAB ABBA |
|---|---:|---:|---:|---:|
| 45 m horizontal | 33 → 11 | 51,736 → 6,832 | 6.06 → 1.67 | 6.32 → 1.83 |
| 90 m horizontal | 57 → 19 | 83,624 → 10,944 | 9.26 → 2.15 | 10.52 → 2.48 |
| 160 m horizontal | 87 → 29 | 115,140 → 15,072 | 11.72 → 2.41 | 11.96 → 2.82 |
