# Warehouse obstacle checks

The city now checks moving warehouse volumes against its typed actor arrays directly. The warehouse still builds the same door, loading and unloading volumes. Every check uses live transforms and visibility, including when the player is away.

Compared with f2f09279 on Linux using Godot NG 26443087b and isolated XDG directories. With seed 74 and world processing disabled after startup, compare the original warehouse method and the city method on the same game instance. Use 4 × 5 × 4 m boxes starting at offsets (-2, -1, z) from the forklift and truck for integer z from -8 through 7. Also probe every parked vehicle with a centred 2 m cube and each traffic actor and pedestrian with a 3 m cube starting one metre below its origin on each axis. All 146 decisions agreed, including 112 hits.

Time only the 32 warehouse boxes, 128 repetitions per block via bound callables in ABBA BAAB order. Median block means in microseconds per query follow.

| Linux run | Original | City |
| --- | ---: | ---: |
| Compatibility process during paused rendering | 33.76 | 28.05 |
| Headless | 36.30 | 28.92 |

Block times varied under load. This measures collision CPU cost only. Whole-frame FPS and Windows performance remain unverified.

The 960 × 760 llvmpipe views from the forklift plus (10, 8, 12) after ten frames showed the same forklift, load, truck and dock layout. Mean absolute RGB channel difference was 0.053 out of 255. Warehouse loading, warehouse resume and workplace selection passed.
