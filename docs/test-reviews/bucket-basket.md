# Bucket truck basket submission trial

In the rejected candidate the floor, mounting yoke, two wings, two diagonal braces and control enclosure share the existing rail and tread batch. All 28 meshes move with the basket. The emergency stop stays separate. The leveling pivot remains independent of the boom and extension. The temporary fixed assembly test measures all four corners at each end of both braces after assembly. It also checks native distance meshes and the separate stop. The three jobs, steering clearance and shared carrier LOD tests passed.

## Measurement controls

Godot NG 26443087b on Linux Compatibility with eight llvmpipe workers. Four moving views cover the side and top of the basket, the front quarter of the truck and the rear quarter. The two complete truck comparison used ABBA BAAB order with four settling and eight measured frames per block. Baseline → grouped mean milliseconds were 28.27 → 29.14, 44.02 → 49.03, 43.88 → 45.95 and 43.28 → 45.56. Reversing truck creation and sampling order with 20 timed frames yielded 25.38 → 22.93, 54.47 → 50.34, 42.13 → 42.39 and 50.27 → 49.06. The direction changed in three views. These runs cannot separate build order, sample duration and load.

For the controlled comparison only the two baskets switch visibility on a single truck. Each ABBA BAAB block settles for six frames and times 18 frames with the same moving camera. Each view samples 72 frames per version.

| View | Draws before → grouped | Mean ms before → grouped | Changed pixels |
| --- | ---: | ---: | ---: |
| Basket side | 173 → 159 | 25.37 → 25.61 | 63 |
| Basket top | 947 → 912 | 58.80 → 54.39 | 57 |
| Front quarter | 495 → 478 | 42.30 → 45.84 | 0 |
| Rear quarter | 711 → 690 | 35.83 → 40.17 | 1 |

[Matched endpoints](../verification/bucket-basket.jpg) differed by at most one channel level. Reject the change. The two wider views took 8.4% and 12.1% longer despite fewer submissions. The front quarter was slower in all three trials. Retain the 21-part rail and tread group until a hardware profile shows a reason to revisit it.

## Paint control

Separately, a single truck alternated the four cab paint materials between the original and revised albedos. The camera and lights followed the [paint comparison](../model-reviews/south-fleet.md#compatibility-cab-paint), with six settling and 18 timed frames per block. With the candidate basket, means in milliseconds were 46.48 → 45.62, 39.49 → 45.12, 24.26 → 24.31 and 23.97 → 23.67. With the production basket restored they were 46.46 → 45.18, 42.20 → 43.71, 39.93 → 42.17 and 41.51 → 42.35. Only compare within each pair. The large variation between processes makes a general performance conclusion unreliable. The production door sample again dropped from 31,500 fully white pixels to zero. Retain the finish for its visual benefit and recheck the wider angles on hardware.
