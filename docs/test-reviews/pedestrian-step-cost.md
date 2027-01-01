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

## Parking notifications for pedestrians

The seed 74 driving profile put pedestrians among the three most expensive simulation phases. The previous walker cache still read all 86 global vehicle transforms each step. The traffic snapshot already has synchronous parked-root notifications. Pedestrians now use those notifications with a separate dirty flag so a traffic query cannot consume their invalidation. The fast path checks the common parent transform, fleet identity and order, and local footprints. Vehicles outside the registered list or under another parent retain per-call pose checks. Returned bounds remain independent copies.

On AMD Linux with Godot NG 26443087b, compare against 2b03212d using the drive from [update_phase_profile.gd](../../tools/update_phase_profile.gd). A temporary subclass alternated the previous and revised bounds functions with independent arrays. Measure the helper inside the pedestrian phase. Use ten warm-up steps and 1,200 timed steps per launch, 60 Hz simulation, fresh profiles, CPUs 0–7 and 16–23. The two orders yielded identical traces of player, traffic, pedestrian and rail motion over 129.235 m.

| Repeating order | Bounds median µs, old → new | Pedestrian median ms | Pedestrian p95 ms | Pedestrian total ms per 600 steps |
|---|---:|---:|---:|---:|
| ABBA BAAB | 54 → 10 | 1.672 → 1.631 | 2.383 → 2.492 | 1036.649 → 1014.171 |
| BAAB ABBA | 63 → 12 | 1.911 → 1.883 | 3.197 → 3.059 | 1223.804 → 1189.161 |

Median pedestrian CPU time fell by 1.5–2.5%. The p95 change varied by order. These timings do not establish rendered FPS or Windows performance.

[Walker bounds reuse](../../tests/walker_bounds_reuse.gd) compared 11,181 rectangles with the frozen full calculation. New checks isolate footprint edits, a traffic read after a move, reparenting, parent motion and an unregistered moving node. The pedestrian parked grid matched full scans on 32,764 queries and 2,970 dynamic cases. The traffic parking snapshot test passed for 86 vehicles.
Automatic fleet parking and pedestrian aid wheel checks also passed. The rollator maintained hand contact through the turn and the stroller stayed on the kerb and crossing surfaces.

Two separate AMD Compatibility launches used the original and revised main scripts without timing probes. Seed 74, traffic colour offset zero, daylight and held throttle produced identical player, camera, pedestrian, traffic and tram road car traces over 1,210 fixed steps. All RGB pixels matched at [six checkpoints](../verification/walker-parking-notifications.jpg) at 960 × 760 (steps 40, 180, 360, 600, 900 and 1209).

## Dry ground beside the canal

On f6e767b3 the three east quay residents each ran four water checks per step despite staying at least 2.10 m from the edge. Reject a water intersection only when the footprint center is outside both water rectangles expanded by 19 cm. The original ±18 cm corner checks still handle all possible intersections. The extra centimetre covers rounding of Vector2 coordinates. Bridges, connected pier sections and moving ramps keep their original support rules.

AMD Linux, pinned Godot NG 26443087b. Repeat the seed 74 held-throttle phase profile with ten warmup steps and 1,200 measured steps at 60 Hz per run. A temporary copy of main switched between both functions in the same drive, accumulating helper microseconds per step. Each run made 3,630 calls including warmup and covered 129.235 m. Vehicle, pedestrian and tram digests agreed between orders.

| Repeating order | Support median µs, old → new | Support p95 µs | Pedestrian median ms | Pedestrian p95 ms | Pedestrian total ms per 600 steps |
| --- | ---: | ---: | ---: | ---: | ---: |
| ABBA BAAB | 8 → 4 | 12 → 7 | 1.532 → 1.506 | 2.399 → 2.256 | 961.002 → 947.463 |
| BAAB ABBA | 9 → 4 | 15 → 8 | 1.684 → 1.675 | 2.868 → 2.939 | 1,079.517 → 1,092.294 |

The support check saved 4–5 µs per step at the median. Total pedestrian time and p95 varied by order under concurrent workload. This does not establish a rendered FPS gain or Windows performance.

[Quay walkers](../../tests/quay_walkers.gd) compared the optimized result against the four-corner calculation at 13,156 points along all eight rectangle edges. The sample includes offsets immediately either side of 18 cm and the 19 cm guard. All decisions agreed, including 8,003 denials. Both ferry landings passed the complete boarding and alighting walk. The water exit scenario verified both banks, bridge exits, offshore safety and the motorboat pier checkpoint.

Separate uninstrumented AMD Compatibility runs used the same daylight drive. The 1,210-step digest matched for the player, camera, pedestrians, traffic and tram cars. OpenCV found zero differing pixels in the six 960 × 760 RGB pairs at steps 40, 180, 360, 600, 900 and 1,209.
