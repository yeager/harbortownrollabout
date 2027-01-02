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

## The great duck launch

The regular motorboat has a separate phone mission. Collect the toys beside the police landing and slow to at most 1 m/s within 5 m of the orange buoy. The map follows the current target. The launch reveals 200 ducks per second for five seconds and pauses with the game. A new run reuses the same batch.

The small toys simplify the [classic duck](https://sunnysideducks.com.au/products/classic-yellow-duck) above. Each uses 236 triangles with vertex colors for the body, bill and eyes. One MultiMesh holds all 1,000 transforms. The surface rocks as a group without individual physics, shadow casters or per-frame transform uploads. The marker uses an elongated orange float for visibility, inspired by the [Polyform marker buoy](https://polyformus.com/products/cc-series-mooring-buoys-cc-2).

The first view showed obvious spiral rows. The revised layout varies size, heading and spacing, leaves gaps and reserves the hull footprint plus 25 cm at release. A channel-boundary check moved the buoy two metres east. The layout stays fixed horizontally after release, so a moving boat can pass through the toys.

[Release view](../verification/duck-launch.png). Visual rating 62/100. The orange bills and high contrast yellow bodies read clearly against the water. In close view the heads are faceted, highlights wash out some color, and the simplified ducks lack separate wings and tails. Some curved rows remain visible.

The phone scenario in tests/duck_launch.gd passed on Linux 26443087b and 84f437b4b. It steers to both targets and sets the speed to zero at each stop. It checks the speed gate, pause at 500, all 1,000 positions against the channel and hull, completion, replay and reset. The pinned Compatibility run checked each MultiMesh transform against the layout and captured the overview and close view. The existing police duck rescue also passed on the pinned engine.

## Distance detail for the release

The complete flock at close range still uses 236 triangles per toy. A second index buffer draws a simpler yellow body, head and orange bill with 108 triangles once the screen error allows 2.5 cm. The eyes disappear at this distance. Both levels share one surface and the same 1,000 instance transforms. That removes 128,000 triangles for a fully visible distant flock. Count the indices times the instance count here. The Compatibility primitive monitor reported 108 for the entire distant batch even though the captures clearly show the flock.

In an isolated comparison with 492f79b6, use the family lighting and projection above. Center the flock at the origin and exclude the rectangle from (67, 89) to (69, 94) in the original canal coordinates. Look at the origin from the camera positions below. Alternate old and new in the same scene, reverse the starting order on the second launch, drop one warm-up pair and compare eight pairs per distance per launch. Each block settles for eight frames and takes the upper median of 30 frames.

| Camera | Original GPU ms | Revised GPU ms | Median paired change |
| --- | ---: | ---: | ---: |
| (0, 8, 32) | 0.216 / 0.222 | 0.124 / 0.130 | −42.7% / −41.7% |
| (0, 10, 60) | 0.203 / 0.204 | 0.105 / 0.106 | −48.3% / −47.8% |

At (0, 6, 12) all pixels matched. OpenCV masks with red minus blue above 40 returned 94.1% and 94.4% intersection over union in the two distant views. An 84-triangle trial saved more GPU time but matched only 92.8% and 93.5% of the silhouette. The rounder version won all 32 paired GPU comparisons against the original. Elapsed time improved in only 18 pairs. These measurements do not establish city-wide FPS gains.

[City pairs](../verification/duck-launch-distance.jpg) with the original on the left. At 960 × 760 the waterline view matched exactly. In the overview only 93 pixels changed, all above the flock in the top 55 rows. The last two pairs show the lower detail level across the canal. The phone scenario checked the actual index count, bounds and orange bill on Linux builds 26443087b and 84f437b4b.
