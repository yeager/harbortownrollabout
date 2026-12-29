# Commercial truck rim detail

The lift, timber, pump, road marking and vacuum trucks use the shared 0.5 m wheel. The pressed rim accounts for 2,280 of 4,524 triangles in each full-detail wheel. Use its imported lower detail levels earlier with a 0.65 bias. Keep the hub, fasteners, tyre and rolling pivots unchanged. An initial 0.5 trial on both metal parts changed 1,214 pixels by more than 16 channel levels at 9 m. The rim-only setting reduced that to 269. The existing snow blower wheel uses a different path.

[Pump truck crops](../verification/carrier-rim-lod.png) show the original on the left and the revised version on the right. Pinned Godot NG 26443087b, Linux Compatibility, llvmpipe with eight workers, directional shadows, 960 × 760. On the assembled eight-wheel pump truck at 58° vertical FOV, toggling only the rim setting gave these end-frame renderer counts. Small changes to the vent outlines and reflections are visible. No new gaps were apparent.

| Lateral offset | Original primitives | Revised | Pixels with any RGB channel delta above 16 |
|---|---:|---:|---:|
| 3.2 m | 151352 | 147932 | 181 |
| 6 m | 215380 | 206260 | 177 |
| 10 m | 177806 | 176096 | 75 |
| 15 m | 188054 | 188054 | 0 |

[Rolling wheel crops](../verification/carrier-rim-rolling.png) at 39° show six wheels spaced 1.15 m apart, two steering and four drive. At 1.6 and 5 m the captured frames were identical. At 3.8 m the primitive count fell from 37,692 to 30,852 and at 9 m from 55,392 to 53,112.

For timing, alternate the same scene in BAAB ABBA order with B using 0.65. Skip eight frames, then time 32 per block with rotating wheels and a moving camera at 39°. The full pump truck at 3.2, 6, 10 and 15 m gave mean ms of 35.05 → 32.91, 46.20 → 40.31, 46.44 → 50.75 and 37.32 → 38.41. Even the 6 m end frame with identical pixels and counts showed substantial timing variation under concurrent CPU load. Retained for the reduced geometry workload. No reliable FPS gain established.

The shared wheel and cold/warm carrier assembly scenarios passed. No change to source models or ratings.
