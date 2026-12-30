# Restaurant upper window frames

The [upper glazing pass](../model-reviews/quay-restaurant.md) showed two slower night views. The frames around those panes still submitted each of 56 fixed boxes separately. Share the oak and frame finishes and use six MultiMeshes for the surrounds, mullions, jambs, rails, flashings and drip lips. The shader, pane geometry and all lights stay unchanged.

[Individual boxes left, groups right](../verification/quay-sash-groups.jpg). Pinned Linux Godot NG 26443087b Compatibility, Xvfb, eight llvmpipe workers. A single frozen scene alternated original boxes and groups in ABBA BAAB order. Four settling frames and eight timed frames per block after 16 initial frames per view. The baseline uses the same shared finishes and revised panes. Pixel differences count all changed RGB pixels in the original PNGs.

| View | Draws | Mean ms | Changed pixels |
| --- | --- | --- | ---: |
| Day front | 427 → 358 | 77.94 → 73.47 | 0 |
| Day oblique | 2,554 → 2,453 | 116.83 → 123.38 | 2 |
| Night front | 751 → 652 | 81.76 → 81.08 | 0 |
| Night oblique | 1,436 → 1,354 | 84.46 → 82.81 | 1 |

The single changed night pixel had a maximum channel difference of 199. No missing frame was apparent. The south quay scenario passed headless and graphically, including all six groups, material identity, bounds, 56 distinct sources, graphical transforms, lighting and patrol completion.

## Moving night comparison

Reject both grouping strategies. On the same frozen night scene, aim at the center pane from offset (−11, −3, 7) with 55° vertical FOV and 95 m far plane. Move three metres along negative Z and return over 32 frames following a half sine wave. Settle ten frames before each block in BAAB ABBA order with grouping enabled in B. Include four passes per variant. All eight return PNGs matched within each variant but differed between variants.

| Trial | Individual ms | Grouped ms | Individual draws | Grouped draws |
| --- | ---: | ---: | ---: | ---: |
| Six MultiMeshes | 81.78 | 100.29 | 1,299.23 | 1,207.82 |
| One mesh with three surfaces | 81.25 | 89.85 | 1,299.23 | 1,201.82 |

The second trial merged all 672 triangles by material using the fixed assembly helper. Neither approach established a moving-view improvement. The cost of the glass shader itself remains unisolated. A future comparison should hold geometry and draw order constant while varying the shading work. These are Linux software-renderer results only.

For the merged mesh the same four static views averaged 61.32 → 59.25, 110.57 → 113.42, 80.81 → 81.87 and 82.95 → 82.13 ms. Static results alone would have missed the moving-view regression.
