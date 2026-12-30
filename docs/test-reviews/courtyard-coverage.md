# Western courtyard visibility

Baseline 9b407adf. The pair of courtyard homes has separate 4.8 × 5.7 × 6.6 m opaque walls. Their collision volumes extend into the roof. Save the wall boxes before mesh batching and inset each by 18 cm on all faces, leaving the central passage clear. Both use the villa camera guard and the existing building occlusion setting.

## Regression checks

The headless building check verified the expanded corners against the actual batched vertices, core placement and camera registration. All 137 registered occluders passed. The camera guard scenario and all 39 city infill access checks passed.

In fresh Linux Godot NG 26443087b Compatibility profiles, run tests/building_occlusion.gd separately with `-- --courtyard-views` and `-- --villa-views`. The rendering checks compare whole pixel buffers after 16 initial settling frames per pass and two frames per following view. Entering either courtyard core disabled occlusion. The 95 m far plane and 55 degree vertical field of view stayed fixed. The game simulation was frozen.

| Test | Positions | Disabled draws | Enabled draws | Restored draws | Differing images |
| --- | ---: | ---: | ---: | ---: | ---: |
| Courtyard | 12 | 11,240 | 6,829 | 11,248 | 0 |
| Villas | 16 | 35,047 | 21,385 | 35,058 | 0 |

## Moving camera

The test followed the [villa timing protocol](villa-coverage.md#moving-camera) at offset (10, 0, −2) from the eastern courtyard wall center. An initial run with six settling frames overlapped other tests and showed the first three frames still at the original draw count when enabling. The repeat ran separately with 16 settling frames per block and eight measured frames, moving 8 cm per frame and returning to the starting pose.

| Coverage | Block means in ms | Mean ms | Mean draws |
| --- | --- | ---: | ---: |
| Disabled | 77.39, 78.07, 72.93, 76.80 | 76.30 | 1,564.09 |
| Enabled | 58.96, 60.00, 62.06, 62.52 | 60.88 | 681.13 |

The [return pose](../verification/courtyard-coverage.jpg) matched byte for byte. Mean frame time fell 20.2% on this short camera path with eight llvmpipe workers. These timings exclude normal simulation and guard updates and do not establish citywide, hardware GPU or Windows gains.
