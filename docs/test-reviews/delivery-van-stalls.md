# Delivery van signage on the shopping avenue

The two unresolved submissions in the [pavilion drive](pavilion-warmup.md) were absent from the mesh inventory because the van uses a Sprite3D and Label3D nodes. Rotating the local positions in [kebab_van.gd](../../vehicles/kebab_van.gd) by −90° around Y and adding the parked position (−63.5, −0.015, 61.5) reproduces the traced coordinates.

| Frame | Surface | World position | Traced bind |
| --- | --- | --- | ---: |
| 109 | Positive side emblem | −63.46, 1.745, 62.578 | 105.194 ms |
| 110 | Negative side title | −62.825, 1.851, 60.42 | 145.673 ms |

A used d95696fc. B added duplicate(0) copies of the first Kebab emblem and the first localized title to the street warmup viewport at (−1.25, 0, −3) with identity basis. Both kept their shaded flags and the title stayed single-sided. The splash check counted one of each, preserved the eight ordinary sign passes and found no remaining warmup views. Both vehicle sides passed tests/kebab_van_livery.gd in seven languages.

## First drive results

Same pinned Linux Compatibility setup, script arguments and isolated profiles as the pavilion drive. Each run used 150 frames at 960 × 600 on llvmpipe with eight workers. The [first series](decal-warmup.csv) and [reverse series](decal-repeat.csv) retained identical positions, per-frame draw counts, primitive counts and final RGB images across all eight drives. Player and traffic checksums were 2657388991 and 2178687816. The captured 1280 × 720 menu also matched the pavilion control.

| Run | Equipment ms | Mean ms | Median ms | p95 ms | Emblem ms | Title ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| A1 | 4706.20 | 61.56 | 57.78 | 73.63 | 159.33 | 202.47 |
| B1 | 5022.97 | 70.53 | 70.46 | 83.01 | 60.31 | 63.13 |
| B2 | 5566.41 | 67.75 | 67.05 | 89.58 | 55.49 | 56.18 |
| A2 | 4536.00 | 66.95 | 59.93 | 93.35 | 159.68 | 201.16 |
| B3 | 4989.51 | 60.23 | 59.15 | 72.79 | 56.82 | 55.92 |
| A3 | 4542.72 | 61.08 | 57.80 | 74.95 | 157.94 | 204.06 |
| A4 | 4653.36 | 62.15 | 58.39 | 73.41 | 160.48 | 207.17 |
| B4 | 4920.20 | 71.12 | 67.35 | 90.73 | 87.83 | 89.52 |

Across 600 frames per version the combined target frames averaged 363.07 → 131.30 ms per drive. Frames over 150 ms fell from eight to zero and p99 fell from 159.33 to 100.04 ms. However, pooled throughput fell from 15.89 to 14.83 FPS. Both series favored A on throughput. Equipment preparation averaged 4.610 → 5.125 seconds. Preparation plus the measured drive averaged 14.05 → 15.24 seconds.

Rejected for default use. Run-to-run variation prevents attributing the entire slowdown to the samples. The test gives no hardware GPU or Windows estimate. Keep the two stalls open. A different approach could test reusing existing shaded sign programs while retaining the original lettering, illumination and viewing distance.
