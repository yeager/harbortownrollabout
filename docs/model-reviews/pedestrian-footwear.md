# Street footwear and the missing shoe

![Original on the left and revised on the right, from pavement through return, carry and jogging](../verification/red-trainer.jpg)

## Red shoe and sock

The [red low-top reference](https://www.consortium.co.uk/converse-all-star-ox-red.html) informed the pale rubber toe, contrasting laces and coloured piping. The [cream ankle sock](https://kew.lk/products/ankle-socks-pastel-cream) informed the heel, instep and toe shape. The original dropped shoe had a raised disc for the opening, six box laces and a rounded sole. When worn, the bottom sat 75 mm below the ankle against a gait offset of 54 mm. The old sock had the same error.

All copies now use one closed 1,294-triangle mesh. The red canvas map shares the [passenger shoe](tram-passengers.md#passenger-trainers) normals and roughness. The clue keeps its oversized pavement silhouette for visibility. Pickup returns it to regular scale and raises a heel loop through the player's curled fingers. The missing foot wears a separate 1,000-triangle sock until the neighbour gets the shoe back. Each worn sole now sits within 0.2 mm of the gait offset before animation.

Provisional 65/100. The opening is shaded, the loop is rigid and the tongue and laces are still baked. The sock lacks visible ribbing. Run Blender with `-b --factory-startup --python-exit-code 1 -P tools/build_quest_sock.py` and Python with `tools/build_passenger_trainer.py` to rebuild the sock and colour maps. Existing passenger maps were byte-identical after regeneration.

Bob checked the closed sock. Blender checked the actual indexed Godot surface arrays for the sock, shoe, grip and loop. All four were closed without self-intersections. The strap touches both the heel and curled fingers. The heel itself clears the hand. A preliminary check via `get_faces()` gave a false intersection after rounding a small finger triangle. The regression test now checks the actual render vertices and indices of all 25 character OBJs.

## Street trainers

Seventeen pedestrians in the standard city use the shared canvas trainer, including the child, parent and joggers. The three external Tripo walkers retain their own shoes when enabled. Their route check passed ten reversals and greetings with 0.80 m minimum centre spacing. Both player models and their trim are unchanged. The provisional 65/100 reflects the improved fastenings and sole but also the repeated colourway and simplified lace relief.

The child and jogger test compares 720 animated foot poses at 1.4 and 3.6 m/s. Maximum change from the original mesh was 0.227 mm in model space. The lowest sampled vertex reached 1.70 mm below the nominal ground during roll. Checks passed for player gait, pedestrian aids, quay routes, crossing, quest audio, holding the shoe after restart and the single return reward.

## In-game comparison

Godot NG 26443087b on Linux, Compatibility, llvmpipe under Xvfb, 960 × 760, 52° field of view, 18 m far plane, daytime, seed 74. The earlier and revised city ran separately. Each camera settled for six frames before four five-frame blocks. Values are median frame time in milliseconds. Concurrent activity differed between runs. The carry camera follows the shoe, so its angle changed with the grip and its timing is excluded.

| View | Draws | Primitives | Frame time |
| --- | ---: | ---: | ---: |
| Pavement clue | 452 → 430 | 772846 → 769026 | 136.61 → 122.57 |
| Sock and single shoe | 462 → 424 | 751210 → 744830 | 138.59 → 140.43 |
| Returned pair | 484 → 424 | 756370 → 745418 | 91.81 → 112.96 |
| Jogger close | 1677 → 1667 | 651053 → 648083 | 106.00 → 181.82 |
| Jogger full body | 1295 → 1287 | 568268 → 564964 | 174.64 → 173.84 |
| Street | 806 → 724 | 925140 → 904340 | 207.15 → 188.02 |

A follow-up switched only the clue and jogger footwear inside one paused process, keeping the camera and pose fixed. Each ABBA BAAB block settled for four frames and timed five. Median times improved for the pavement clue (152.44 → 136.12 ms) and jogger close-up (199.17 → 184.84 ms). The full-body view slowed from 207.55 to 228.69 ms. Submission counts matched the separate runs. These results support reduced rendering work but establish no city-wide FPS improvement or Windows performance.

## Lost shoe footprint hint

The [shoeprint pictogram](https://commons.wikimedia.org/wiki/File:Shoeprints_icon.svg) provides a reference for the readable heel and forefoot. The hint uses alternating red prints leading to the shoe. The previous symmetric ovals lacked an arch, left and right soles and tread. Detail limited that version of this hint to 55/100. The red shoe itself is unchanged.

[Walking, overhead and close views](../verification/shoe-trail.jpg) show the previous clue on the left. The new clue uses one shared mesh for 13 steps. Each has a separate heel, a curved arch that faces the other foot, and cuts along the tread. The prints retain the same red finish, spacing and 18 mm thickness.

The shaped clue rates 65/100. The arches and heel gaps are visible from above, and the close view shows the tread. The thick solid edge and uniform finish still make it look like a raised marker. A tree obscures part of the overhead route.

The first trial kept both ovals and reduced each from 4,224 to 512 triangles. The walking view saved 204,160 primitives including shadow passes, but the two ovals still touched. The final mesh uses 208 triangles per complete step. That reduces the full trail from 109,824 triangles to 2,704 before culling and shadow passes.

For the comparison, start the city on pinned Godot NG 26443087b with the walker searching and the shoe hint enabled. Freeze the scene in daylight and switch visibility between the old marks reconstructed at the same positions and the new trail. Use Radeon Linux Compatibility at 960 × 760, 55° vertical FOV and a 96 m far plane. Relative to the first toe, look from (−2, 2.1, 0) to (3, 0, 0) and from (6, 9, 3) to (6, 0, 0). The close check looks from (0.1, 0.55, 0.42) to (−0.06, 0, 0).

For each timed view, discard a warm-up pair and compare eight pairs of blocks. Wait eight frames after each switch and take the upper median of the next 20 frame intervals and GPU times per block. Reverse the display order on the second launch. The close camera checks the outline only.

The cat and shoe quest test passed on 26443087b and 84f437b4b. It checks mesh sharing, triangle budget, nonzero faces, top area, mirrored placement, pavement clearance and the hint toggle before exercising pickup, checkpoint reload and reward.

| City view | Draw calls | Submitted primitives | Paired frame time change, runs 1 / 2 | Paired GPU time change, runs 1 / 2 |
| --- | --- | --- | --- | --- |
| Walking | 3,323 → 3,296 | 2,150,348 → 1,923,852 | +7.22% / +6.40% | −0.68% / −2.88% |
| Overhead | 5,879 → 5,854 | 2,387,368 → 2,181,368 | +8.06% / −7.35% | +6.74% / −5.19% |

Changes are medians of paired block ratios. The walking view took longer in both short runs despite submitting less work. In a separate control with only a pavement slab, one shadowed directional light and the trail, using 60 frames per block, GPU time fell in 30 of 32 pairs. Median paired GPU time fell 6.63% and 8.05% walking, 10.05% and 13.41% overhead. Elapsed time in that control still varied from a 6.37% saving to a 16.51% increase. The machine was under sustained CPU load.

A longer walking run measured total frame time, including slow frames. After a warm-up pair, use 16 pairs of 60 measured frames with 12 settling frames each. Across 960 measured frames per version the old trail delivered 36.86 FPS and the new trail 38.60 FPS (+4.7%). The new trail finished sooner in 10 of 16 pairs. This conflicts with the short elapsed-time comparisons. The geometry savings are repeatable, but a consistent FPS gain is unproven. This test covers a stationary Linux camera with the hint enabled only.
