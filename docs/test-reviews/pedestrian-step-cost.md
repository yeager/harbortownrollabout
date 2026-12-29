# Pedestrian step cost

Against c6f5688d, reuse each pedestrian's starting position and heading within a step and defer driveway detection until the player vehicle blocks movement. Preserve the later wheelchair heading rollback. No pose sampling or collision margins changed.

On AMD Linux with pinned Godot NG 26443087b and separate XDG roots, a temporary main subclass alternated the original and revised pedestrian methods during a seed 74 drive. After ten warmup steps each run measured 600 updates per method through the pedestrians phase probe. Times in microseconds cover the whole pedestrian phase.

| Order repeated | Median before | After | p95 before | After |
|---|---:|---:|---:|---:|
| ABBA BAAB | 693 | 686 | 803 | 824 |
| BAAB ABBA | 687 | 677 | 717 | 711 |

Median CPU savings were small and p95 was mixed. Headless results establish no rendered FPS or Windows gain.

Separate fixed daylight drives at 60 simulation steps per second produced identical player, camera, pedestrian, traffic and tram state digests over 1,210 steps. Compatibility llvmpipe RGB captures at 960 × 760 matched exactly at steps 40, 180, 360, 600, 900 and 1209 counting from zero.

Passed pedestrian_crosswalk_broadphase (36,720 cases), pedestrian_parked_grid, neighbour_crossing (two green crossings and 277 red wait frames), pedestrian_aid_wheels and wheelchair_meeting.

## Parked vehicle candidates

Baseline bc70d506, AMD Linux with pinned NG 26443087b. Read the cached cell directly when no parked vehicle is tilted. A missing cell uses the grid’s unbounded list. Concatenate only when both lists are needed. The list is never edited during traversal.

Seed 74, CPUs 0–7 and 16–23, fresh user directories. Record twenty walkers for 300 simulated steps after ten warmup steps at 60 Hz. Replay at 0.4 m clearance against the final parked layout. For the mixed set, add 32 local points per parked vehicle. Rotate the first vehicle around X for the second pass. Median microseconds over eight batches per implementation in repeated ABBA BAAB order. Graphics checks ran on separate cores.

| Points | Tilt in radians | Hits per batch | Original µs | Revised µs |
|---|---:|---:|---:|---:|
| 6000 | 0 | 0 | 5276.5 | 4661 |
| 6000 | 0.18 | 0 | 6076.5 | 5544 |
| 8464 | 0 | 1932 | 8701.5 | 7685.5 |
| 8464 | 0.18 | 1932 | 11446 | 10400 |

The lookup alone took 9–12% less time. Two 1200-step drives alternated the implementations in opposite orders after ten warmup steps. The complete pedestrian phase took 789.969 vs 785.390 ms and 413.493 vs 413.470 ms over 600 calls each. Substantial run-to-run variation and a negligible second difference preclude a general frame rate claim. Both drives covered 128.81 m with matching traffic, pedestrian and rail traces.

The parked grid matched full scans on 29,524 queries and 2,970 dynamic cases. The 36,720 crosswalk checks and container walking test passed.

Separate uninstrumented daytime drives on llvmpipe Compatibility at 900 × 720 matched the trajectory hash across 1,210 steps. All RGB pixels matched at steps 40, 180, 360, 600, 900 and 1209.

## Upper-body registration

On f5d7daf2 the walking and seated pose loops looked up rest positions by node and searched the arm list for every upper-body part. Register the node, its rest position and arm membership together when the gait is created. Refitting a local portrait updates its existing rest position. The node order and pose equations stay unchanged.

A temporary copy of walking_gait.gd retained both loops and switched all actors together before each process step. The AMD Linux headless run used pinned 26443087b on CPUs 0–7 and 16–23, seed 74 and separate XDG profiles. Each order repeated over 1,200 measured updates at 1/60 s after ten warmup steps. A is the previous loop and B uses indexed arrays. The probe covered the entire pedestrian phase. Times below are milliseconds for 600 samples per variant.

| Order | Median A/B | p95 A/B | Total A/B |
| --- | --- | --- | --- |
| ABBA BAAB | 1.443 / 1.408 | 1.923 / 1.947 | 839.081 / 823.344 |
| BAAB ABBA | 1.460 / 1.421 | 1.843 / 1.816 | 858.476 / 837.972 |

Both drives covered 128.81 m. The traces of 16 vehicles, pedestrian roots and upper-body transforms matched, as did the separate tram traces. Median pedestrian time fell by 2.4–2.7%. The p95 change varied by order. These timings do not establish an overall FPS improvement or Windows performance.

Player gait, 270 grip equivalence states and local portrait checks passed. The fresh profiles had no private avatars. A synthetic portrait was registered and refitted at three heights, with a seated hinge and return to the latest rest position after each fit.

Separate uninstrumented daytime runs on llvmpipe Compatibility matched the 1,210-step trace including upper-body transforms. All 960 × 760 RGB pixels matched at steps 40, 180, 360, 600, 900 and 1209.
