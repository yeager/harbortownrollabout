# A-tractor backface culling

The [earlier paint review](../model-reviews/mixed-fleet.md#satin-white-in-direct-sun) identified open edges on the bodywork. The [wheel review](traffic-tractor-distance.md#rolling-fasteners-on-the-traffic-a-tractor) grouped fasteners but left the two-sided finish in place. The new importer checks individual opaque parts before gameplay adds dirt, lamps and moving controls. It leaves the shared paint and all transparent surfaces untouched.

Exact vertex positions reconnect split normals and UVs for the check only. Each directed edge must occur once, have a reverse edge and belong to one connected shell with outward winding. Every imported detail level must pass. The radiator fins, for example, contain separate shells and retain their original material. A separate inspection of the runtime vertex and index buffers checked the accepted surfaces with a directed edge count, connected components and signed volumes.

The importer selected 459 of 530 surfaces, representing 87,624 full-detail triangles. It leaves 71 double-sided. Together the selected surfaces passed 2,219 checks including the full meshes and lower detail levels. A direct comparison with 80d021bd matched 521 local transforms, 530 full surface arrays and all native detail indices. The Blender source and GLB are unchanged. The importer adds work when Godot processes the asset. The checks do not run during driving.

## Linux comparison

Godot NG 26443087b, Compatibility, eight llvmpipe workers, Xvfb at 960 × 760. The same imported vehicle alternated between its previous double-sided setting and backface culling on the selected materials. Figures are medians of block means. Pixel differences compare one settled frame from each version.

In isolation, the camera moved laterally at 6 mm per frame with directional shadows. Four settling frames and twelve timed frames per block in ABBA BAAB BAAB ABBA order.

| View | Original ms | Revised ms | Changed pixels | Largest channel difference |
| --- | ---: | ---: | ---: | ---: |
| Front | 114.85 | 97.97 | 4 | 73 |
| Rear | 122.77 | 90.04 | 6 | 84 |
| Door | 103.55 | 79.50 | 3 | 3 |
| Dim front | 145.79 | 120.06 | 7 | 118 |

In the city, the player vehicle was stationary at the start location. After fourteen frames per camera change, each block used two settling frames and four timed frames in ABBA BAAB BAAB ABBA order. The camera and simulation were held fixed for each pair.

| View | Original ms | Revised ms | Changed pixels | Largest channel difference |
| --- | ---: | ---: | ---: | ---: |
| Front | 307.61 | 301.38 | 7 | 144 |
| Rear | 302.80 | 299.63 | 10 | 160 |
| Door | 274.33 | 253.39 | 1 | 5 |
| Night | 428.61 | 408.70 | 7 | 44 |


The [city views](../verification/a-tractor-backfaces.jpg) use seed 74, a 39-degree field of view and fixed resolution. The replay switched 30 materials across 464 surface uses including reused parts. An initial run with only two settling frames after camera changes showed unstable draw counts. After the longer warmup, draw and primitive counts matched within each pair. The changed pixels appeared as isolated spots. No continuous gaps were visible.

Median frame times fell by 14.7–26.7% in isolation and 1.0–7.6% in the stationary city views. The smallest differences may be measurement noise. Moving traffic, hardware GPUs and Windows performance remain unverified. The visual rating stays at 65/100.

The closed vehicle surface test rejected missing and repeated faces, reversed winding, disconnected shells and a lower detail level with a missing face. It also checked 114 other vehicle surfaces. The A-tractor gallery drive, traffic camera range and paint workshop tests passed.
