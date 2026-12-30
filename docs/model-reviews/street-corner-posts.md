# Street corner signs

[Five paired views at Lindgatan](../verification/street-corner-posts.jpg) show the previous fittings on the left. The two close views look down and up at the mounting bands. The remaining views cover pedestrian distance, the crossing and evening light.

The [previous enamel review](bakery-whole-building-20261227.md#lindgatan-corner-and-enamel-street-signs) used [Stockholm street signs](https://commons.wikimedia.org/wiki/Category:Street_signs_in_Stockholm_(standardized_model)) for the faces. The [round tube sign clamp](https://nadrogi.pl/pl/p/Uchwyt-dwustronny-do-znakow-drogowych-aluminiowy-rura-fi-60%2C3/2323) informed the raised metal bands. The in-game post retains its 72 mm shaft width and 2.87 m height. Each sleeve extends into the blank blade margin at two heights. The zinc color and roughness maps come from the [quay hardware](mooring-zinc-bake-20261226.md).

The assembly moves from 60 to **65/100**. Shape scores 70 for the turned cap and round shaft, detail 65 for the band profiles, color 70, material 65, likeness 65 and integration 65. The sleeves omit the split and tightening bolts. The panel fasteners are still flat and the type differs from the photographs. Only one junction received this close visual review.

## Geometry and rendering

The 75 posts share one mesh, replacing 225 box instances. Bob and Blender checked both index sets after welding the UV seam. Both were closed with no self-intersections. The near post uses 832 triangles and the distance version 176, up from 36 for the three boxes. Reducing the number of draws costs more triangles.

Godot NG 26443087b ran the same paused city at 960 × 760 under Linux Compatibility with llvmpipe. For each pose, the script toggled old and new fittings in ABBA BAAB order. Each block settled for four frames and timed ten. Values are median block times per frame. The figures include the rest of the city.

| View | Draws before → after | ms before → after |
|---|---:|---:|
| Above | 339 → 337 | 84.16 → 82.05 |
| Below | 1203 → 1197 | 84.01 → 81.16 |
| Sidewalk | 336 → 334 | 83.05 → 81.59 |
| Across the junction | 3545 → 3541 | 160.28 → 160.00 |
| Evening | 168 → 166 | 101.36 → 98.48 |

All five medians fell slightly, with variation between blocks exceeding the measured differences. The consistent result was two to six fewer draws. Hardware GPU, driving and Windows frame rates remain unverified for this change.

The street address scenario checked 75 corners, 18 street names and 76 addresses. It verified that both bands meet each panel and that striking one post removes its obstacle. The tram signal scenario passed at all six crossings in all eight phases.
