# Tower curtain wall

[Original and revised views](../verification/tower-curtain-wall.jpg) show the rear from inside the city boundary, the corner above the lobby, a street approach and the roof. The previous window rails ended at every pane. Looking diagonally between floors exposed the backs of adjacent windows. The [Viracon spandrel section](https://viracon.com/products/spandrel/) informed the recessed panel between vision areas. This is a simplified visual treatment. The block behind the glass still represents multiple construction layers.

The two wings now use 147 pairs of continuous rails, 147 opaque panels, 948 upright mullions and six corner and seam closures. The shared mesh drops from 3,300 to 1,395 boxes, saving 22,860 triangles per full submission. The copper fins and lit office geometry remain separate. The repeating desk layout, flat opaque panels and lack of an exact building reference limit the rating.

## Linux comparison

Pinned Godot NG 26443087b in Compatibility mode with Xvfb and eight llvmpipe workers. A frozen city alternated reconstructed per-pane rails and the revised batch in ABBA BAAB order. Four settling frames preceded eight timed frames per block at 900 × 720. A separate trial splitting profiles and fixtures by elevation added 10–14 draws and gave mixed timings, so the existing batch boundaries remain.

| View | Draws both | Original ms | Revised ms |
| --- | ---: | ---: | ---: |
| Rear | 48 | 58.06 | 63.21 |
| Corner | 59 | 71.43 | 74.62 |
| Street | 88 | 71.42 | 64.08 |
| Above | 408 | 72.20 | 70.34 |

The street view improved by 10.3% in this run. Both close views slowed down. The main benefits are closed floor edges and less geometry. These short software-rendered comparisons cannot establish a general frame rate improvement.

The south quay scenario passed headless and graphically. The graphical run also verified the placement and widths of 147 panels against their rails because the headless renderer cannot read back instance transforms. The building occlusion scenario passed.
