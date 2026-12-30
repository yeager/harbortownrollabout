# Camera clearance grid

Base de43891c. The normal chase camera scanned 106 tree and wash hall crowns and 3,055 building boxes on each call. A fixed library review camera bypassed this check. Its obstructed shot does not establish a gameplay camera defect.

Reuse the walking grid for buildings. Its 25 cm margin covers the camera's 18 cm wall clearance and moving gates and excavator bounds already update it. Build a separate 104-cell index for crowns. Query the horizontal rectangle spanning the original ray with 5 cm padding for axis-aligned rays and the 4 cm minimum camera distance. The ordered query deduplicates boxes spanning multiple cells, includes later additions and falls back to all boxes for a missing or shortened index. Keep exact 3D intersections in their original order and leave bridge checks unchanged.

## Measurements

Godot NG 26443087b on AMD Linux, seed 74, 60 Hz simulation. Headless measurements used CPUs 0–7 and 16–23. Replay 1,210 recorded camera rays, then test twelve additional rays per building or crown including vertical, axis-aligned, zero-length and 1 mm segments. Enable bridge clipping every seventeenth ray. All 39,142 results matched the full scan exactly, including 4,622 clipped views. Direct calls without recording, one warmup per version and four interleaved samples per version, took a median 144.79 ms versus 2.74 ms per 1,210-ray replay.

For the drive, alternate the original and revised clearance functions in ABBA BAAB order and invert the order on a second launch. Exclude ten warmup updates. Measure the complete camera update and the enclosing game script update in microseconds, 600 samples per version per run.

| Run | Camera median | Camera p95 | Game median | Game p95 |
| --- | ---: | ---: | ---: | ---: |
| First | 144 → 26 | 153 → 31 | 3084.5 → 2972 | 3281 → 3180 |
| Inverted | 142 → 26 | 157 → 30 | 3017.5 → 2901 | 3255 → 3110 |

Median game script time fell 3.6–3.9%. This excludes rendering and does not establish FPS or Windows performance.

Separate Compatibility drives on llvmpipe produced identical 1,210-step camera, vehicle and pedestrian traces. All [six sampled frames](../verification/camera-obstacle-grid.jpg) matched byte for byte at steps 40, 180, 360, 600, 900 and 1209. The default exterior camera, camera height, wash hall, police station gates, ferry bridge camera height and ferry idle camera scenarios passed. The exterior test covers a moving wall across a negative cell boundary, added obstacles and a camera anchor inside a crown.
