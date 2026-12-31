# Everyday traffic footwells

Ten moving everyday cars now stop drawing the seated driver's trousers, boots and trouser seat at 18 m with the existing 4 m margin. Head, hair, hands, jacket and controls retain their original ranges. A trial reducing jacket trim and eyelid range changed 37 pixels at 43 m and was discarded.

Godot NG 26443087b, Linux llvmpipe Compatibility 960 × 760. Seed 634, gameplay paused. Ten traffic models in two rows of five, 3 m between columns, 5.7 m between rows, 39° camera at 2.7 m. Toggle the five mesh ranges per driver between 65 and 18 m in the same scene. Four alternating AB/BA pairs per view with five warm-up frames and 28 measured frames per block. Median block means follow.

| Front row depth | Original draws | Revised draws | Original ms | Revised ms |
| --- | ---: | ---: | ---: | ---: |
| 10 m | 375 | 375 | 37.23 | 36.37 |
| 26 m | 460 | 370 | 37.96 | 35.19 |
| 43 m | 460 | 370 | 36.55 | 35.73 |
| 51 m | 460 | 370 | 28.38 | 28.03 |

All four paired captures had identical RGB pixels. Two additional full street views toward (-8, 1, 2.35) from 32 m west and 45 m east with a 70 m far plane saved 18 draws each with identical RGB. Street timing was noisy. The consistent result is fewer draws, with no established native GPU or Windows FPS gain. The everyday_traffic scenario checked all ten occupants, steering and 16,000 bridge contact samples.

## Traffic shoe shadows

Only the boots in ten everyday cars and six other enclosed traffic models stop casting shadows. The floor already shades the road below. Visibility distances and knee shadows stay unchanged. Hiding whole legs lost up to 265 pixels, hiding just shoes lost 36 and dropping the knee shadows changed 88. Those options were discarded.

Linux Radeon integrated graphics, Godot NG 26443087b Compatibility, isolated Xwayland 960 × 760, seed 634, fixed 60 Hz simulation, vsync disabled. Freeze the same daylight scene and alternate only the boot shadow flags. All 20 paired RGB captures matched exactly across street views, six staged vehicles and a second group of ten with a lower sun. The first ten views saved 6–120 draws, the second ten 0–54.

| View | Draws before → after | Frame ms before → after | GPU ms before → after |
| --- | --- | --- | --- |
| Street | 3953 → 3929 | 59.247 → 60.888 | 6.072 → 6.019 |
| Six cars, near | 4177 → 4108 | 62.213 → 61.337 | 7.141 → 7.127 |
| Six cars, farther | 7229 → 7133 | 30.933 → 30.843 | 4.770 → 4.718 |

Twelve paired blocks per view in balanced order, five warmup and 40 measured frames per block with GPU synchronization at the boundaries. Medians of block means for elapsed time and of block midpoints for GPU time. The machine was under load. Only 7, 7 and 6 pairs improved elapsed time, respectively. This verifies a draw reduction without establishing a stable FPS gain. No Windows timing was taken.

Isolated everyday traffic, emergency traffic and vehicle occupancy scenarios passed, including 172 player road selections.
