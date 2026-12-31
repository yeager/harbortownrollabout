# South quay workboat wheelhouse

[In-game comparison](../verification/workboat-wheelhouse.jpg), with the original on the left. The [Gladding-Hearn tug photographs](https://gladdinghearn.com/products/tug-boats/) show angled outer windscreens, light pillars and inset glazing. The [Damen Stan Tug](https://www.damen.com/vessels/tugs/stan-tugs) provides a second reference for the white front and dark window surrounds. This is a class comparison. The existing [low roof](../test-reviews/south-quay-tubes.md#wheelhouse-roofs), hull, mast and deck remain.

## Build and fit

Run `python3 tools/build_workboat_wheelhouse.py` with Bob 1.3.1 on PATH, then import the OBJ with the pinned editor. The first direct OBJ export produced five degenerate triangles after import and blended normals across the corners. The builder now preserves Bob's STL triangulation, assigns flat normals and projects metre-scale UVs along the plates. A second build in a clean directory produced an identical OBJ. Bob inspected the source and a triangle export of the imported mesh. Both have 608 welded positions, 1,272 triangles, closed edges and no non-manifold edges. No imported triangle had zero area or a face to first vertex normal dot product below 0.9.

The outer panes sweep back 340 mm over 1,010 mm. The three wipers use individual glass planes. Move the helm and chair together 300 mm aft and shorten the floor at the bow. Cut 14 rounded openings including the two stern windows and door port. The door remains fixed. Recess each pane and combine the opaque seals in one mesh without separate rubber shadows. The south quay scenario probes the wall and seals around every pane, tests the wiper planes and checks console, counter and floor edges against the shell. Steering rake and boat wake scenarios also passed.

## Rendering

Compare 6e055016 with the rebuilt cabin on Linux AMD Raphael, Godot NG 26443087b Compatibility. Use the [south quay setup](../test-reviews/south-quay-tubes.md#fixed-views) with aim (84, 1.09, 66 + Z). Settle 18 frames and measure 80. The ten views include the helm, front, sides, stern, two night angles and two views in time mode 2. OpenCV differences and crops exposed the original shading fault and made the solid door port apparent after the first glazing pass. Whole-scene draws fell by 49–90 in the final captures. Submitted primitives rose by 740–6,922. Nine of ten separate-launch mean frame times increased.

For the paired check build both cabins under the same hull. Alternate visibility in original, revised, revised, original, revised, original, original, revised order. After 18 warm frames measure 64 intervals per block. The third view uses night mode and the last uses time mode 2.

| View | Z | Offset from aim | Draws in separate captures | Paired median ms |
|---|---:|---|---:|---:|
| Forward quarter | −0.5 | −3.9, 0.8, −3.9 | 2083 → 2007 | 5.945 → 6.050 |
| Door | 4.5 | −3, 1.1, 3 | 1980 → 1896 | 8.038 → 8.275 |
| Night | 1.9 | 6, 1, −6 | 1228 → 1158 | 6.470 → 6.515 |
| Wide | 1.9 | −10, 4, −10 | 2574 → 2503 | 7.826 → 8.128 |

The two-segment alternative reduced shell triangles to 822 but introduced visible facets on the seal corners. All four paired medians were still slower than the original cabin with the block order inverted. Keep four segments per quarter circle. A separate trial of per-vertex lighting on the panes gave mixed results against the original cabin. Median time rose by 0.124 and 0.214 ms in the two close views, then fell by 0.011 and 0.052 ms in the remaining views. Keep per-pixel glass.

The new profile, clear windows and aligned controls raise the provisional score from 60 to 65. The material score still reflects flat areas on the hull, simple fenders and a lack of highlights on the rails. This is a visual improvement with a small rendering cost on Linux.
