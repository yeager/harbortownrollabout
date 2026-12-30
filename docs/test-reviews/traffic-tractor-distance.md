# A-tractor cabin and bed distance

The [small detail inventory](traffic-small-detail-inventory-x3d-amd-20261219.md) focused on parts without a range. This test instead targets the 40–70 m band where even already ranged cabin details still submitted geometry. The [earlier body batch](traffic-atractor-target-amd-20261219.md) is not used.

Only moving traffic receives the 35 m limit with 5 m hysteresis on cabin and load bed details. Wheel hardware and scuttle slots retain 75 m. The first experiment also limited the grille and other fittings. It lost visible grille bars and changed 29 front pixels at 44 m, so it was discarded.

## Comparison

Linux Godot NG 26443087b Compatibility on eight llvmpipe workers with 960 × 760 captures, directional shadows, 39 degree vertical field of view. Each view used ABBA BAAB with four settling frames and twelve measured frames per block. The camera moved laterally by 6 mm per frame and returned to the starting position. A used 75 m throughout and B used the revised ranges.

On the imported model alone the close view at 7.5 m held 1,060 draws. At 44 m the front fell from 1,060 to 890 and the side from 1,590 to 1,335. The rear oblique at 49 m fell from 1,475 to 1,220. Only one pixel changed across four captures, in the rear view by ten channel levels. The traffic camera range and junction queue scenarios passed.

## Assembled traffic model

A second run isolated the actual traffic model after game startup, held its pose and switched the range of the 85 affected meshes between blocks. [Enlarged crops, original left](../verification/traffic-tractor-distance.jpg). The raw PNG comparison again found only one pixel changed in the oblique view and none in the other three.

| View | Original draws | Revised draws | Original mean ms | Revised mean ms |
| --- | ---: | ---: | ---: | ---: |
| Near | 1171 | 1171 | 39.69 | 37.92 |
| Front | 1171 | 1001 | 26.80 | 23.29 |
| Side | 1749 | 1494 | 30.23 | 29.51 |
| Rear oblique | 1634 | 1379 | 30.40 | 27.69 |

Distant submissions including shadows fell 14.5–15.6%. Even the unchanged near view showed timing variation, so the small side timing difference is inconclusive. The isolated test does not establish a whole-city or Windows FPS gain.

## Wheel hardware and antenna

The original body batch excluded wheels. This follow-up targets 40 rotating lug nuts and recesses on moving A-tractors only. In the first assembled comparison they saved 80–120 draws at 42–49 m. Inspection of both versions also showed isolated dots above the bed. The two antenna sections there measure 13.5–16.4 mm across their bounding boxes, well under a pixel at these distances. Both now follow the same 35 m end range and 5 m margin. The rubber foot stays on the bed. Scuttle slots retain 75 m. Wheel rotation, rims, lights, the warning triangle and the player vehicle are unchanged.

[Enlarged distant crops, original left](../verification/traffic-tractor-fasteners.png). The final assembled comparison used the same Linux software renderer, lighting and camera motion as above, switching only these 42 ranges on one vehicle. Times are medians of four twelve-frame block means per condition. Pixel counts compare full 960 × 760 captures.

| View | Original draws | Revised draws | Original ms | Revised ms | Changed pixels |
| --- | ---: | ---: | ---: | ---: | ---: |
| Near | 1116 | 1116 | 56.96 | 57.13 | 0 |
| Front | 946 | 862 | 18.60 | 17.69 | 1 |
| Side | 1415 | 1289 | 32.62 | 35.41 | 6 |
| Rear oblique | 1300 | 1184 | 37.99 | 34.35 | 5 |
| Opposite side | 946 | 862 | 30.48 | 29.66 | 11 |
| Front oblique | 946 | 862 | 30.74 | 28.37 | 12 |

Draw counts dropped about 9% at distance. One side view slowed down and the largest single channel change was 121 in the front oblique view. The camera range, wheel roll (6,720 checks) and junction queue scenarios passed. No city-wide or Windows FPS conclusion follows.

## Rolling fasteners on the traffic A-tractor

The [earlier body trial](traffic-atractor-target-amd-20261219.md) excluded the wheels. The 35 m limit still left 40 individual fastener draws per full pass nearby. A first trial joining the meshes changed the direction of the brushed finish in a close view. The final version retains the source meshes, drawing five graphite recesses and five metal nuts in two MultiMeshes per wheel. The 35 m cutoff and 5 m margin still apply. The player model stays unchanged. The five positions around the centre cap are visible in the [wheel removal reference](https://www.ifixit.com/Guide/1985%2B1986%2B1987%2B1988%2BVolvo%2B740%2BBrake%2BPads%2BReplacement/3850). The material score remains 60.

The comparison uses the assembled traffic model in isolation on Linux, Godot NG 26443087b, Compatibility, eight llvmpipe workers, Xvfb at 960 × 760 and directional shadows. The original parts were attached to the same rolling pivots and visibility switched between versions. Each view ran ABBA BAAB BAAB ABBA. Each block settled for four frames, then rolled the wheels and moved the camera laterally for twelve measured frames. Times are medians of eight block means per version. Pixel counts compare one full frame per version at the same final angle.

| View | Original draws | Revised draws | Original ms | Revised ms | Changed pixels |
| --- | ---: | ---: | ---: | ---: | ---: |
| Wheel detail | 640 | 600 | 85.54 | 88.61 | 121 |
| Front oblique | 1171 | 1107 | 82.82 | 83.68 | 4 |
| Side | 1743 | 1650 | 80.24 | 80.70 | 9 |
| Rear oblique | 1249 | 1177 | 66.48 | 65.70 | 2 |
| Opposite side | 1171 | 1107 | 55.29 | 53.75 | 1 |
| Beyond cutoff | 1213 | 1213 | 47.90 | 49.34 | 0 |

[Front wheel comparison, original left](../verification/traffic-tractor-rings.png). The largest channel difference was 3/255 in this crop and 1/255 or less in every other view. The isolated test reduced draws by 40–93 where the fasteners were visible. Two of those five views were faster. The difference beyond cutoff, with identical draws and pixels, highlights timing variation. No reliable FPS gain or Windows result follows. A trial overlapping other graphical runs encountered swap pressure and was discarded before the standalone run.

Against 839fd01e, seed 74 matched all 1,210 steps of the city replay by transform digest and all pixels at steps 125, 350, 600, 779, 930 and 1209. The camera range scenario compared geometry and materials against a second import and checked all forty local transforms on the graphical renderer. The dummy renderer returns identity for these transforms. Wheel roll passed 6,720 checks and the junction queue scenario passed.
