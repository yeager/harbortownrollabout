# Tower fin end caps

Each convex octagonal cap uses six triangles anchored at an existing corner. The 228 fins retain the original outline and material. Each mesh now uses 28 triangles and 59 indexed vertices instead of 32 and 68. This saves 912 submitted triangles per full batch. The south quay scenario passed with checks for cap area and outward winding at both ends.

[Before and after](../verification/tower-fin-caps.jpg) on pinned Godot NG 26443087b, Linux Compatibility with eight llvmpipe workers. A frozen city alternated the original and revised mesh in ABBA BAAB order with four settling and eight measured frames per block. The rear view stays inside the city boundary wall at z=104. Three 900 × 720 images matched exactly. The corner differed at ten pixels by at most two channel levels.

| View | Draws both | Original ms | Revised ms |
| --- | ---: | ---: | ---: |
| Rear | 48 | 66.98 | 60.97 |
| Corner | 59 | 78.07 | 77.63 |
| Distant | 88 | 69.37 | 74.58 |
| Above | 408 | 82.60 | 75.33 |

Timings varied by view, including a slower distant sample. Only the geometry reduction is established.
