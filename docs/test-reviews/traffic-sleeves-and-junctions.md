# Two rejected traffic experiments

Linux, Godot NG 26443087b, baseline 405ba0dc. Both experiments remain outside the game.

## Driver sleeves

Tested paired upper sleeves and forearms as MultiMeshes on ten seated drivers. Five fixed views at 960 × 760, 39° field of view, Compatibility on AMD Raphael. Each view used ABBA BAAB, ten settling frames and 65 measured frames per block. Median of block medians in milliseconds, in view order.

| Original draws | Paired draws | Original ms | Paired ms |
| ---: | ---: | ---: | ---: |
| 524 | 499 | 4.4345 | 4.4075 |
| 846 | 803 | 2.6845 | 2.7625 |
| 591 | 551 | 1.3280 | 1.3275 |
| 835 | 775 | 1.0855 | 1.1005 |
| 590 | 556 | 3.1750 | 3.1580 |

Two views slowed down. Four views had worse 95th percentile times. Avoid further pairing without evidence from a different workload.

## Junction obstacles

Cached parked bounds within 16 m of each junction, with full fallback for wider outlets. Copied moving bounds each query to append parked candidates and incident vehicles in priority order. On the fixed night drive, seed 74, 16 vehicles, four trams and 1/60 s steps, both orders produced matching traces. The separate graphical runs matched across 1210 steps and all six RGB captures at steps 125, 350, 600, 779, 930 and 1209.

Headless traffic CPU time, ten warmup steps then 1200 alternating steps per run, 600 per implementation. ABBA BAAB and its inverse gave median changes of 1.764 to 1.778 ms and 1.861 to 1.888 ms. The corresponding 95th percentiles fell from 1.986 to 1.979 ms and 2.379 to 2.355 ms. The median regression rules out adoption. Profile array construction separately before revisiting. These timings do not measure rendered FPS.
