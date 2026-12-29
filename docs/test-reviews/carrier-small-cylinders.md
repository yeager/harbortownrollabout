# Small work truck cylinders

The shared yard builder previously used 24 sides even on 10 mm radius screws. Up to 32 mm radius, 16 sides limit the maximum radial error to 0.615 mm, from r × (1 − cos(π/16)). Multiples of four preserve the four axial extrema. Larger cylinders retain 24 sides. Positions, axes, collision shapes and paint are unchanged.

[Highest-difference crops](../verification/carrier-small-cylinders.png) follow the table row order. Each pair shows original left and revised right. The columns show a driving distance view, rear and front. Each crop is centered as closely as possible on the largest RGB channel difference in that view. In a tie at zero the crop starts at the top left. The vacuum truck ladder and its shadow show the largest local change. No detached hardware was apparent.

| Truck | Layer-enabled triangles before → after | Submitted primitive reduction, distance / rear / front | Pixels changing by over 16 channel levels |
|---|---:|---:|---:|
| Pump | 96,166 → 94,534 | 2,772 / 2,432 / 3,664 | 8 / 0 / 69 |
| Marking | 85,046 → 83,414 | 2,772 / 2,432 / 3,664 | 7 / 0 / 69 |
| Vacuum | 100,822 → 97,878 | 3,448 / 672 / 3,932 | 89 / 655 / 85 |
| Bucket | 75,880 → 73,992 | 1,848 / 1,384 / 476 | 27 / 12 / 83 |
| Timber | 88,398 → 86,766 | 48 / 2,432 / 3,664 | 2 / 0 / 69 |
| Container | 83,776 → 82,240 | 2,940 / 2,048 / 2,736 | 3 / 1 / 44 |

Linux pinned Godot NG 26443087b, Compatibility, eight llvmpipe workers, directional shadows, 960 × 760, 39° vertical field of view. Separate processes for baseline a97e6c83 and revision avoided shared geometry caches. Cameras at (9,4,10), (−1.6,2.4,7) and (1.7,1.8,−7) looked at (0,1.9,0), (0,1.8,3.8) and (0,1.55,−3.6). Counts after five frames include shadow passes.

For the pump truck, switch visibility between two assemblies in ABBA BAAB order and then the reverse. Each block settled for ten frames and followed the same 96-frame camera arc at 12 m horizontal radius and 5 m height. End-frame primitives fell from 310,266 to 306,022. Mean ms per frame went from 33.83 to 36.13 and from 32.49 to 32.50. The first run was slower and the second essentially flat. Retained for lower geometry submission only. No FPS improvement established or Windows inference.

Passed six-carrier cab LOD reuse, cold/warm assemblies, frame fit, cab fit, bucket parts, vacuum body clearance, 96 hydraulic poses, 95 rear sweep poses, assisted work and road marking jobs. Ratings unchanged.
