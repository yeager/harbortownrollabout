# Recovery truck backface culling

The recovery truck had the most eligible parts among the six remaining vehicles using the solid enamel importer. The [A-tractor check](a-tractor-backfaces.md) now runs on both vehicles during import. All 17 Rescue red enamel panels keep their two-sided finish. The deck traction surface and three winch cable sections also remain two-sided. The [rail and locker review](../model-reviews/early-fleet.md#recovery-truck-enamel) still applies. The thin rear edge and cab seams remain visible, so the visual score stays at 60/100.

Of 587 imported surfaces, 456 passed the single-shell check and 131 retained their old settings. The selected surfaces contain 90,256 triangles at full detail. Backface culling leaves the geometry intact. An independent check of 2,269 index buffers across all levels of those 456 surfaces matched directed edge pairs and checked signed volume per connected component.

Against c5cdb653, the truck retained all 583 local mesh transforms, all 587 surface arrays and all detail indices. Material names, albedo, roughness and normal map enablement matched. Reimporting the A-tractor through the shared script preserved all 521 transforms, 530 surface arrays, detail indices and culling settings.

## Linux comparison

Godot NG 26443087b, Compatibility, eight llvmpipe workers, Xvfb at 960 × 760. The same imported vehicle alternated between its previous double-sided setting and backface culling on the selected materials. Figures are medians of block means. Pixel differences compare one settled frame from each version.

In isolation, the camera moved laterally at 6 mm per frame with directional shadows. Four settling frames and twelve timed frames per block in ABBA BAAB BAAB ABBA order.

| View | Original ms | Revised ms | Changed pixels | Largest channel difference |
| --- | ---: | ---: | ---: | ---: |
| Front | 104.12 | 99.20 | 17 | 237 |
| Rear | 94.65 | 91.07 | 5 | 205 |
| Side | 87.03 | 80.91 | 3 | 54 |
| Dim front | 146.73 | 133.59 | 10 | 139 |

In the city, the player vehicle was stationary at the start location. After fourteen frames per camera change, each block used two settling frames and four timed frames in ABBA BAAB BAAB ABBA order. The camera and simulation were held fixed for each pair.

| View | Original ms | Revised ms | Changed pixels | Largest channel difference |
| --- | ---: | ---: | ---: | ---: |
| Front | 175.59 | 165.30 | 24 | 197 |
| Rear | 325.28 | 311.77 | 30 | 124 |
| Side | 239.80 | 243.91 | 3 | 57 |
| Night | 250.39 | 252.05 | 21 | 133 |

The [city views](../verification/recovery-backfaces.jpg) use seed 74, fixed resolution and a 39-degree field of view. The assembled truck comparison toggled 22 materials across 450 surface uses. Gameplay can replace imported materials. Draw and primitive counts matched within each camera pair. Every changed city pixel was isolated, including diagonal neighbours. The largest connected change in isolation was a five-pixel highlight on the front trim.

Isolated median frame times fell by 3.8–9.0%. The city front and rear views took 5.9% and 4.2% less time per frame. The winch close-up and night view took 1.7% and 0.7% longer. The spread between blocks was substantial. These mixed results do not establish an overall driving speedup or predict Windows or hardware GPU performance.

The closed vehicle surface checks, recovery truck gallery drive and warning lamps scenario passed. The recovery route at seed 2 and fixed 60 Hz completed two deliveries with traffic. Both paid once. The loaded flatbed, score and wallet survived reopening.
