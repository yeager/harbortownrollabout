# Ground work after mowing

The shared RGB texture stores ploughing, mowing and grit. Only grass reads the green channel. At startup the city registered one grass material and 56 other materials. Keep the texture bound to each material, but leave the winter readers inactive until snow clearance or grit reaches the texture. Update their bounds when first activated even if the uploaded region stayed the same. Thawing can disable winter sampling while retaining the saved meadow.

## CPU comparison

Pinned Linux Godot NG 26443087b, headless, comparing the original ground work script at 972b97df and the revised script in the same process. Each block used 40 fresh maps, each with 57 ground materials and 32 sweeps, alternating ABBA BAAB. Time only update(0.15, 0) immediately after each sweep. Each strip was two metres wide and two metres long, starting at (-150,1) in XZ on a 320 × 64 m map.

| Movement between strips | Original mean µs | Revised mean µs |
| --- | ---: | ---: |
| 8 m, expanding the upload each time | 4.74 | 2.21 |
| 0.25 m, mostly reusing the region | 1.31 | 1.04 |

The first strip includes activation. The small absolute CPU saving applies to work updates, which normally run at most ten times per second.

## Rendering comparison

Linux Compatibility llvmpipe at 960 × 760 with a paused city and a 56 m far plane. Compare all readers enabled with grass alone in ABBA BAAB BAAB ABBA order. Settle six frames and time twelve per block, 96 frames per state per view. The small patch used a three-metre pass at (-25,53). The wide case added synthetic two-metre passes at (-135,-68) and (135,85) so that the 1120 × 672 texel upload also covers the paving under test.

| Camera | Small patch mean ms | Wide patch mean ms |
| --- | ---: | ---: |
| Venue close day | 30.11 → 31.27 | 29.31 → 29.28 |
| Venue street night | 19.56 → 19.56 | 18.81 → 18.71 |
| Promenade day from (98,1.8,81) | 35.77 → 36.86 | 34.40 → 34.91 |
| Promenade night from (117,2,81) | 38.69 → 39.59 | 37.64 → 37.49 |

The final RGB pairs matched in all eight comparisons. The small patch had slower means in three views, with individual revised blocks above 39, 44 and 47 ms respectively. The wide patch had mixed means. This supports a CPU update saving only. There is no verified FPS gain or Windows result.

The Venue, weather transition, tractor grit and mower perimeter tests passed. The transition test checks a plough and spreader operating inside an existing meadow upload, followed by a thaw with grass still cut.
