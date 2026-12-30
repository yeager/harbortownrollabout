# Police fleet and taxi rendering

The [earlier yard grouping](police-minibus-hardware.md) changed the combined detail transitions. The new import retains the existing meshes and visibility. It selects backface culling on closed opaque parts after splitting the patrol and taxi rear glass. The minibus uses its original finishes. Reimport the three models when using a cached project.

Compared with d3dc5daf, all 1,077 mesh instances kept their transforms, surface arrays, detail indices, finish names and albedo. A separate directed-edge and signed-volume check passed on 3,724 index buffers. The patrol glazing, closed surface, police gate, display distance, taxi dispatch and two gallery drive scenarios passed. The door lettering adjustment was tested separately.

| Model | Selected | Double-sided | Selected full-detail triangles | Detail buffers |
| --- | ---: | ---: | ---: | ---: |
| Patrol car | 248 | 135 | 53,824 | 1,034 |
| Estate taxi | 265 | 90 | 54,588 | 1,182 |
| Police minibus | 297 | 71 | 63,346 | 1,508 |

## Isolated views

[Same isolated setup](station-fleet-backfaces.md#alternating-isolated-views) with Godot NG 26443087b, Linux Compatibility on eight llvmpipe workers at 960 × 760. Median block means in milliseconds. Each pair retained draw and primitive counts. The last column gives changed RGB pixels by view.

| Model | Front quarter | Side | Rear quarter | Close | Changed pixels |
| --- | ---: | ---: | ---: | ---: | --- |
| Patrol car | 82.65 → 72.94 | 67.34 → 64.73 | 73.19 → 65.31 | 98.07 → 81.78 | 4, 6, 2, 4 |
| Estate taxi | 71.24 → 64.69 | 72.03 → 67.62 | 70.28 → 71.64 | 79.24 → 61.86 | 15, 2, 8, 1 |
| Police minibus | 46.80 → 39.16 | 40.92 → 34.95 | 43.93 → 37.07 | 54.92 → 50.18 | 3, 6, 7, 3 |

## Moving camera

The daylight city used seed 74 and a paused simulation. Each pass held its first pose for six frames then measured twelve camera steps. After two warm-up passes, culling alternated in ABBA BAAB order. Only the culling mode on 80 imported finishes changed. Each row shows mean frame time over 48 samples per setting. The first, middle and last captures came from steps 0, 5 and 11 of the last pair.

The townhouse sweeps from the previous review used a 56 m far plane. The houses obscured the yard. A second pair moved across the yard facing the vehicles, spanning 6 m about X −36.55 with a 45 m far plane.

| View | Original ms | Culling ms | Changed pixels |
| --- | ---: | ---: | --- |
| Elevated townhouses | 105.62 | 93.67 | 0, 0, 0 |
| Street townhouses | 87.77 | 91.00 | 0, 0, 0 |
| Elevated yard | 263.84 | 285.34 | 4, 4, 0 |
| Street yard | 303.24 | 259.33 | 6, 2, 4 |

[Police yard camera sweeps](../verification/police-backfaces.jpg). All measured passes within each view submitted the same total draws and primitives. Eleven of twelve isolated views were faster. The moving city comparisons were mixed, with considerable variation between passes. This establishes no general FPS improvement or Windows performance result.
