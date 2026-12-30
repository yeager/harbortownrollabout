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
