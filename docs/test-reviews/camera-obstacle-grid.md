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

## Ferry bridge clearance

At bf9006f9 each bridge-aware query still transformed its endpoints into the local coordinates of all 276 deck and edge beam boxes. Keep construction order and merge every eight consecutive world boxes into one bound at startup. Query the 35 groups with the ray's enclosing box. Each bridge part is unscaled, so a local clearance of c around its box expands any world axis by at most sqrt(3) × c. Round the factor up to 1.74 and add 5 cm for the 4 cm minimum camera retreat. Surviving parts still use the original local segment tests and current near plane.

On pinned Godot NG 26443087b, Linux headless, CPUs 0–7 and 16–23, record 3,517 bridge-aware queries in the ferry idle scenario. Replay identical endpoints and near planes against a full scan and the grouped path. After a warmup per variant, four interleaved runs gave median totals of 243.92 and 18.18 ms respectively. The 11,797 exact comparisons include the recorded rays and ten directed segments per part at near planes of 4, 5 and 30 cm. All matched, with 8,659 shortened views.

Measure the entire camera update during 1,500 wave-driven steps at each landing. Alternate the two functions in ABBA BAAB order and invert it at the second landing. After 20 warmup steps each variant had 740 samples per landing. Median camera update time fell from 95 to 20 microseconds at landing 0 and from 95 to 26 at landing 1. Corresponding p95 values fell from 136 to 27 and 131 to 35 microseconds. These are CPU timings for the ferry camera only.

[Linux Compatibility views](../verification/bridge-camera-groups.jpg) show the two landing and two onboard viewpoints on llvmpipe with the baseline on the left. All four printed camera transforms matched. The independent launches differ in water shading and cabin occupants. The images support a framing comparison only. The ferry bridge height, idle camera and full walking route scenarios passed. The height test now compares against an ordered full scan at three near planes for every deck and beam.

## Roadside recovery

Query walking building cells along the projected sightline with a 5 cm margin. Retain the exact 3D segment test. On Linux Godot NG 26443087b the original scan and grid agreed on 2,000 sampled segments with a 10 m horizontal reach and 4 m rise, including 161 blocked views. The crash tow scenario passed both approaches and now tests a newly appended obstruction.

At the clear approach near x = −200, alternate full camera updates in old/new/new/old groups of ten with snapping enabled. After 40 warmup rounds, 400 measured rounds gave median CPU times of 70.8 and 5.2 microseconds per update and p95 of 71.1 and 5.4. This isolated result does not measure overall FPS or Windows performance.

[Before and after](../verification/tow-camera-grid.jpg) on Linux Compatibility with llvmpipe show matching vehicle framing and identical logged camera transforms.
