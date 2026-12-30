# Restaurant upper floor and camera guard

The opaque 10.2 × 3.3 × 15.2 m timber box above the dining room contains a visibility blocker inset 18 cm on each face. Its bottom is at 3.31 m. The transparent ground floor and roof lantern are outside it.

In a fresh profile on pinned Linux Godot NG 26443087b Compatibility with Xvfb and eight llvmpipe workers, run tests/building_occlusion.gd with `-- --restaurant-views`. Six frozen daylight views including a 1.68 m high camera facing the dining room matched byte for byte with the blocker disabled, enabled and restored. Draw totals were 9,764, 6,437 and 9,764. The guard disabled culling inside the upper floor. The headless check covered 140 occluders. South quay, traffic camera range and rotated core checks passed.

## Setup

Previously, guard registration ran eight recursive name searches over the entire scene and two more over individual neighborhoods. A single filtered scene traversal still scanned unrelated nodes. Solid cores now join a dedicated group. Guard registration takes only members descended from the current game. The test checks the set against a full traversal and puts a foreign core in the same scene tree to check isolation.

Headless Linux ABBA BAAB, four refreshes per block on an already built scene, including static bound preparation. Original searches plus direct lookup of the restaurant averaged 69.48 ms per refresh (46.53 to 120.77). Group lookup averaged 0.013 ms (0.009 to 0.014). Both returned the same 29 nodes on every block. This measures repeated setup work, excluding initial group insertion, not total startup or per-frame CPU cost.

## Moving view

[West windows](../verification/quay-coverage.jpg) at offset (−10, 0, 0) using the [brewery timing protocol](brewery-coverage.md#west-wall-timing). All eight return PNGs matched exactly. Only the restaurant blocker changed.

| Coverage | Block means in ms | Mean ms | Mean draws |
| --- | --- | ---: | ---: |
| Disabled | 76.76, 83.49, 73.23, 67.27 | 75.19 | 546.75 |
| Enabled | 64.80, 63.61, 78.07, 74.40 | 70.22 | 351.50 |

Mean frame time fell 6.6% but block timings overlap. This short software-rendered path with paused simulation does not establish a general or Windows FPS improvement.
