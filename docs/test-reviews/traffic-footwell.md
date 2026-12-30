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
