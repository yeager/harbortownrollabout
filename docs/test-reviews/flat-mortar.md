# Flat mortar shading

At b156a49d the library and shopping centre use the brick shader with the default zero recess. Skip the height derivatives, tangent construction and slope division in this uniform case. Keep normal normalization. Omitting it changed up to 13 pixels by one colour level in the flat wall samples. Glasgården and the workshop retain the original relief path at 3 and 0.8 mm.

Linux on the AMD workstation, pinned Godot NG 26443087b, Compatibility, eight llvmpipe workers, Xvfb at 960 × 760. Alternate ABBA BAAB in one scene and invert the order in a fresh launch. Average milliseconds per frame over four blocks per version per view. Discard six frames per block.

## Wall comparison

Use a 14 × 8 × 0.35 m box with the library colours, shadowed directional light and 48 timed frames per block. Aim at the origin. All eight final RGB capture pairs matched exactly.

| Camera in metres | Recess mm | First old → new | Reverse old → new |
| --- | ---: | ---: | ---: |
| 0.1, 0, 5 | 0 | 9.43 → 8.83 | 9.86 → 9.37 |
| −6, 1, 3 | 0 | 6.35 → 6.25 | 6.01 → 5.93 |
| 1, 0.7, 5 | 3 | 9.67 → 9.36 | 9.24 → 9.56 |
| 5, 1, 4 | 0.8 | 6.46 → 6.35 | 6.97 → 6.62 |

## Paused city

Use seed 74, vehicle 2, daylight and a 40 m far plane. Switch the shared shopping centre masonry, first library brick wall and arcade upper storey shaders while preserving material parameters. Time 12 frames per block. The arcade view includes the adjacent library. Draw and primitive counts matched within each comparison.

| Camera | First old → new | Reverse old → new | Different RGB pixels in each order |
| --- | ---: | ---: | ---: |
| Shopping centre end | 56.14 → 52.25 | 37.77 → 42.81 | 2 |
| Shopping centre corner | 56.99 → 56.92 | 41.83 → 39.18 | 3 |
| Library | 282.52 → 299.11 | 201.84 → 185.30 | 0 |
| East arcade alley | 84.04 → 81.14 | 61.51 → 56.58 | 1 |

The flat wall shows a repeatable saving. City timings vary with view and order. The few differing city pixels include large colour changes. The precise cause is unresolved. No hardware, Windows or game-wide speedup is established. The shopping centre and library approach scenarios passed.

The first library view submitted 1,225,273 primitives. A nearby mesh inventory found multiple spruce branch meshes with 144,704 source vertices each. Check actual draw and LOD contributions before attributing cost to them. Consult the previous junction tree LOD and street tree shadow trials first.
