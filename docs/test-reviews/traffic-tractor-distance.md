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
