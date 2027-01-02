# Rubber ducks at the marina

The [classic toy photograph](https://sunnysideducks.com.au/products/classic-yellow-duck) guided the round head, dark eyes, orange bill and yellow body. The game uses exaggerated sizes for visibility. The three landing toys used to have rectangular eyes and no wings. The family in the rescue mission had separate oval parts and a rounded lump for a tail.

[Isolated comparison](../verification/duck-family.jpg). Before is on the left. The new toy has a flat base, upturned tail, a two-lobed bill, raised wings, round eyes and small painted highlights. All seven instances reuse one vertex-colored mesh. The four moving toys retain their original parent transforms, scale ratio, wake response and towline. The rescue shell is wider across the water than the small props in proportion to its length.

Bob 1.3.1 inspected an OBJ exported from the runtime surface indices with winding reversed for OBJ. The mesh contains 1,600 vertices and 3,160 triangles. The ten overlapping closed parts have no open or non-manifold edges. This check does not imply a printable solid. The three landings together use 9,480 triangles in place of 38,088 before culling and shadows.

## Isolated rendering

On Radeon Linux with Godot NG 26443087b in Compatibility at 960 × 760, switch between the old and new rescue family in one scene. Place the parent at the origin and three smaller toys at X 1.85 and Z −1.2, 0 and 1.2. Use 55° vertical FOV, ambient energy 0.66 and a directional light rotated −44°, −36°, 0°. Compare eight pairs per camera after discarding the warm-up pair. Each block settles for eight frames and measures the upper median of the next 60. Reverse initial visibility on the second launch.

| View | Paired elapsed change, runs 1 / 2 | Paired GPU change, runs 1 / 2 |
| --- | --- | --- |
| Front quarter | −14.22% / −10.95% | −17.89% / −15.92% |
| Close side | −39.44% / −0.49% | −1.71% / −1.54% |

The isolated family fell from 40 draws and 24,960 primitives to four draws and 12,640 primitives. Side elapsed time varied greatly. These measurements cover the toys alone. City-wide FPS and Windows performance remain unverified.

## Installed toys

[City comparison](../verification/marina-ducks.jpg) from the post, boardwalk, floating jetty and water. Each pair uses a fixed camera with the old model on the left. The small toys retain the original resting heights. The rescue duck retains its waterline. The dark eyes now remain round from the side. The bill has a visible opening at its leading edge.

The original landing toys rated 55/100 for limited detail, including box eyes and a missing tail. The original rescue toys rated 60/100 for the plain oval bill and tail. The revised set rates 65/100. The paint still has a uniform gloss, bright sunlight washes out some yellow, and the wings lack feather grooves.

Blender 5.3.1 found all nine expected contacts on the exported runtime triangles. The head, wings and tail meet the body. The bill and both eyes meet the head. Each highlight meets its eye. The regression test checks all seven mesh references, a flat resting base, waterline, triangle budget and contact within 5 cm of the towline endpoint.

The rescue trip, wake limits, return and phone replay passed on Linux with 26443087b and 84f437b4b. The pinned south quay scenario also passed, including berths, night lights, police boat guidance and the patrol reward. An earlier developmental preview stalled at shutdown after saving its images and was stopped. Both final timing runs and the full city capture exited normally.
