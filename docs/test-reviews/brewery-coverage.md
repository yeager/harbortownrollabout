# Kornvik production hall visibility

The opaque 24 × 7.6 × 13 m box behind the loading doors now has a visibility blocker inset 18 cm on every face. The cladding shader leaves the box closed. This uses the building occlusion setting and the shared camera guard. No geometry, collisions or materials changed.

The building scenario checked 138 occluders, including the hall bounds, shader and guard registration. The camera guard scenario passed, and the harvest test delivered barley to Kornvik. On Linux Godot NG 26443087b Compatibility with Xvfb and eight llvmpipe workers, run tests/building_occlusion.gd with `-- --brewery-views` in a fresh profile. Six frozen daylight views with 55° vertical FOV and a 95 m far plane matched byte for byte across disabled, enabled and restored passes. Total draw calls went from 8,373 to 4,278 and back to 8,373. Entering the core disabled culling.

## Sawmill experiment

The trial covering both buildings failed the full-image check at (−342, 6.28, 48). Of 920 changed pixels in a diagnostic capture, 917 lay over the adjacent rescue basin and three near the logs. The largest RGB channel difference was two. Restoring the original state still changed 1,107 pixels over the basin. Freezing simulation time and separately allowing 16 frames per position did not resolve the mismatch. The sawmill remains unchanged. A future test should control the basin shader clock separately and investigate the log edges.

## West wall timing

[Return pose](../verification/brewery-coverage.jpg) at offset (−19, 0, 2) from the hall center. Toggle the brewery core alone in ABBA BAAB order. Settle 16 frames per block and measure eight frames moving 8 cm per frame, reversing after four. All eight return PNGs matched exactly.

| Coverage | Block means in ms | Mean ms | Mean draws |
| --- | --- | ---: | ---: |
| Disabled | 30.93, 30.74, 44.39, 39.95 | 36.51 | 2,036.13 |
| Enabled | 22.39, 21.88, 29.01, 30.64 | 25.98 | 499.50 |

Mean frame time fell 28.8% with the wall filling the view. This isolated renderer measurement excludes active simulation and guard updates. It cannot establish citywide, hardware GPU or Windows gains.
