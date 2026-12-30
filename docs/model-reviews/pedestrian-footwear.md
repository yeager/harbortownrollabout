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
