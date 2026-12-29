# All-terrain vehicle hardware

Only mesh sharing at import is retained. The [paired captures](../verification/quad-import.jpg) compare separately imported original and shared scenes. Both contain the same 308 mesh nodes. The test matched transforms, every surface array and imported LOD data by scene path. Three of six angles matched exactly. The other three had one differing pixel each. The isolated quad averaged 828.56 draws and 162,167 primitives in both cases. The picture-menu drive test checks all 106 visible parts and wheel parentage.

The Godot scene cache entry shrank from 2,289,955 to 1,523,323 bytes. The source GLB is unchanged. Five local cache-ignored ResourceLoader reads per version in ABBA BAAB AB order had medians of 16.57 and 13.12 ms. These are warm file reads, not complete vehicle selection times.


The imported model had 72 separate tread meshes, 20 spoke meshes and 14 footboard rib meshes. Each family contained identical surface arrays. The post-import script also compares primitive type, format, material and LOD data before sharing a mesh. A rejected runtime experiment also grouped the three families at vehicle selection. Each moving wheel retains its own 18 tread blocks and five spokes. The 14 ribs stay on the body. The original nodes remain hidden for inspection. No shape, material or quality score changed.

A second process measured 15.32 and 10.83 ms median reads. The [warmed import-only rendering comparison](../verification/quad-import.csv) used the isolated path described below, ten settling frames per block and no screenshots. After two warm-up passes, BAAB ABBA with B shared measured 25.25 to 29.62 FPS. The shorter ABBA capture run gave 29.11 to 25.58 FPS. Only file size and read time improved consistently. No general gameplay or Windows FPS gain is established.

## Rejected runtime grouping


Run the pinned engine with fresh absolute XDG directories and the following commands from the game root.

```sh
godot-4.8 --headless --import
godot-4.8 --headless --script res://tests/vehicle_gallery_drive.gd -- "--vehicle=All-terrain vehicle"
```

The menu selection, drive, steering, signals, braking and reversing passed. The graphical trial checked actual instance transforms because the dummy renderer returns identity for MultiMesh transform queries.

## Camera path

Use Linux Godot NG 26443087b Compatibility on llvmpipe with eight workers at 960 × 760. Select road ID 50, pause the daylight city, hide UI and move a 52° camera with 65 m far plane around the vehicle. For frame i from 0 to 35 set t = i/35, a = 3.4t − 0.65 radians and r = 2.1 + 3t metres. Aim from model-local (r sin a, 0.63 + 1.6t, r cos a) towards (0,0.62,0). Rotate wheels through one turn about local X and steer the front pivots by 0.38 sin(πt) radians about Y. Allow ten settling frames per pass. Measure time waiting for frame_post_draw, capturing every seventh pose outside the timer.

Toggle source and group visibility on the same imported geometry. Run 0 uses original, grouped, grouped, original. Run 1 reverses the order and compares all 106 world transforms with the source nodes before timing each frame. This measures rendering separately from asset import or selection cost.

[City samples](../verification/quad-motion.csv) and [original left, grouped right](../verification/quad-motion.jpg). Across 144 measured frames per state, mean draws fell from 8,813 to 8,605 and primitive submissions from 1,440,724 to 1,404,834. Five of six poses matched RGB exactly. At the last pose a small area around the wheel differed by 39 luminance pixels. Group bounds can change the selected level of detail. The full city timing was order dependent. The first pass of each process was unusually slow. Mean throughput changed from 2.52 to 4.14 FPS in the first run and 4.76 to 2.87 in reverse. Combined median frame times were 227.2 and 228.6 ms.

## Isolated follow-up

Use the imported quad alone on the same path with wheel spin, no steering and a shadow-casting directional light rotated (-42,30,0) degrees. Skip two complete warm-up passes and five settling frames per block. Record eight 36-frame blocks in ABBA BAAB order and reverse the order in a second process. No screenshots during this measurement.

The [first isolated run](../verification/quad-isolated.csv) and [reverse](../verification/quad-isolated-reverse.csv) both reduced mean draws from 829 to 573. Throughput fell from 27.23 to 26.72 and 30.54 to 28.61 FPS. Do not retry this runtime grouping without a new reason.

## Moving wheel merge

At 5009ffe8, a second [seat](../model-reviews/east-fleet.md#quad-saddle) close-up run confirmed the software rendering cost. Median times across eight blocks of 16 frames went from 34.54 to 43.27 ms in bright light and 42.14 to 50.50 ms in dim light. A Lambert variant with vertex grain coordinates and linear seam ramps changed the edges and gave mixed close-up times (28.60 to 28.58 ms and 29.02 to 29.17 ms in a separate process). Keep the original finish.

Turning off shadow casting on 106 detail meshes changed 2,867 to 6,941 pixels per view by over 15 RGB levels in at least one channel. Keep those shadows.

A separate trial used parked_vehicle_batch.build with local coordinates and explicit selections on each moving wheel (18 lugs and five spokes) and the body (14 ribs). Unlike the earlier MultiMesh experiment, this produced five ArrayMesh nodes with nine surfaces. The [six paired views](../verification/quad-merge.jpg) show original on the left and merged on the right. Only one pixel across all six pairs differed by over 15 levels.

The [moving samples](../verification/quad-merge.csv) used Godot NG 26443087b, Compatibility, Linux llvmpipe, eight workers and 960 × 760. Each block settled for eight frames before measuring 36 frames from a 43-degree camera sweeping from −0.65 to 2.75 radians at radii 2.1 to 5.1 m. Wheels rolled one turn with front steering up to 0.38 radians. The isolated ATV stood over a plane under one shadowed directional light.

| Order (B merged) | Original FPS | Merged FPS | Original median ms | Merged median ms |
| --- | ---: | ---: | ---: | ---: |
| ABBA BAAB | 26.80 | 26.01 | 36.06 | 38.78 |
| BAAB ABBA | 28.27 | 27.19 | 35.28 | 36.55 |

Average draws fell from 657 to 456 while primitives rose from 133,615 to 137,044. Both orders lost throughput. Reject the merge pending new evidence such as a hardware profile identifying submission as the bottleneck. No Windows or full-city speedup was measured.
