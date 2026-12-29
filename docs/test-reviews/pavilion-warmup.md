# Pavilion and delivery van first appearances

The shopping avenue draw trace attributed 94.4 ms at frame 11 to the north pavilion glazing and 101.4 ms at frame 106 to the parked kebab van's woven cab backrest. Compatibility now draws each live surface once in the existing street viewport outside local light volumes under the splash. Geometry, paint, gameplay and model ratings are unchanged.

## Comparison

A uses the equipment script from 28ce6673. B prepares both surfaces. A preliminary pair overlapped during startup and was excluded. The [four sequential runs](pavilion-warmup.csv) use the pinned Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers, separate XDG profiles and identical initial Mesa caches. Each captures 960 × 600. Run tools/station_frame_times.gd with these arguments and separate output paths.

```
--vehicle=45 --shopping-center --expect-trajectory=2178687816 --view-130 --no-adaptive-graphics --daylight --no-radio --fixed-traffic-paint --drive --frames=150 --warm-equipment --engine-times --draw-scheduler --update-scheduler --min-drive-progress=15
```

| Run | Equipment ms | Mean ms | Median ms | p95 ms | Glass frame 11 ms | Seat frame 106 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| B2 | 4508.00 | 61.24 | 57.16 | 72.60 | 68.58 | 51.73 |
| A2 | 4481.48 | 64.00 | 58.85 | 74.93 | 173.88 | 157.92 |
| A3 | 4670.61 | 70.73 | 66.84 | 88.47 | 198.33 | 172.41 |
| B3 | 4645.19 | 65.58 | 61.71 | 90.44 | 76.15 | 53.26 |

Both targets improved in each pair. The number of frames exceeding 150 ms fell from eight to four across 300 frames per version. Frames 109 and 110 still exceed 150 ms. Pooled throughput rose from 14.84 to 15.77 FPS. Variation in median times and the higher p95 in B3 limit attribution to the two target stalls. Average equipment time differed by less than 1 ms, within run variation. This does not predict hardware GPU or Windows results.

All runs matched the traffic trajectory (2178687816), player path (2657388991), positions, draw calls and primitive counts per frame. Final road captures matched pixel for pixel in RGB.

The separate graphical equipment test found one sample per target and zero remaining warmup viewports. Its 1280 × 720 menu matched the preceding commuter test capture in RGB. Full menu handoff took 69.7 seconds on software rendering. The route equipment measurement above covers only a portion of startup.
