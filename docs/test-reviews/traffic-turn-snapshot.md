# Turning with the current traffic snapshot

The [earlier turn search](traffic-turn-shared-list-20261226.md) shared a list of vehicle records. In 7acf83af every sample still read the other actors and their dimensions from those records. The lane scan already gathers their transforms and half sizes once per tick, including tram avenue traffic. Both normal movement and reverse escape update the corresponding transform before the next driver moves.

Use that same ordered snapshot for turn clearance. Skip the current driver's slot because its lateral yield may have moved it since the snapshot. Its starting transform still comes directly from the actor. Queries outside the traffic tick build fresh arrays for each search so moving an obstacle between calls takes effect immediately.

## Checks and CPU timings

Pinned Godot NG 26443087b on AMD Linux, isolated profiles, CPUs 0–7 and 16–23 for headless measurements. The [turn test](../../tests/traffic_turn_probe_cache.gd) compared 7,200 cases with the frozen reference, including 628 shortened moves. Both snapshot orders matched on all 6,480 positive distances. Cases include reversing the order of the vehicle list, crossing the route seam, yield offsets, parked cars, supports and the player.

For the focused comparison, use the test's 30-actor scene with the blocker close and then at (1000, 0, 1000). Compare the original and revised turn limits with the same precomputed route sample at 0.75 m and 0.15 m requested travel. Supply the original with the shared vehicle list and the revision with the lane scan arrays. Each block contains 1,024 calls, alternating in ABBA BAAB BAAB ABBA order. Check each total against the frozen search.

| Case | Original median ms | Revised median ms | Reduction |
| --- | ---: | ---: | ---: |
| Obstructed | 82.179 | 48.098 | 41.5% |
| Clear | 12.449 | 6.069 | 51.2% |

Two seed 74 night drives alternated complete traffic updates in ABBA BAAB order and its inverse. Each measured 600 steps per version after ten warm-up steps. Traffic medians were 2.690 → 2.678 ms and 2.864 → 2.831 ms. The 95th percentiles were 4.699 → 5.007 and 3.704 → 3.672 ms. Player, walker, vehicle and rail traces matched over 128.81 m. Other local tests ran concurrently. The overall timing difference is small and the tails are mixed. These CPU results establish no city FPS or Windows improvement.

A separate instrumented night drive checked the snapshot against every other live actor immediately before each turn. The 6,943 searches with a heading change all returned the same travel distance. None required shortening on this route, so the conflict fixture above matters. Alternating the first implementation on each turn and calling each version eight times gave 879,863 → 678,219 µs total (22.9% less time in the search, about 3.6 µs saved per turn). The instrumentation and repeats are excluded from the complete traffic timings above.

The turning body, network contacts, junction queue, reverse steering and emergency traffic scenarios passed. Two independent 1,210-step seed 74 daytime drives with the Linux Compatibility software renderer matched the motion trace. All 960 × 760 RGB frames captured at steps 125, 350, 600, 779, 930 and 1,209 matched pixel for pixel.

## Nearby parked obstacles

Base 11fa0dab. Each turn sample still scanned the full list of parked vehicles, grounded freight and deployed supports. On each change to that list, the parking cache now indexes the boxes in their original order. Each box covers the 16 m cells touched by its XZ footprint expanded by 8 m. A query with less than 8 m between its centre and every edge must have its centre inside the expanded box if it intersects the original box. The centre cell therefore contains every possible blocker. Each sample still runs the original interval checks and oriented collision test. Larger queries and callers without the current read-only snapshot use the full list.

[Parking tests](../../tests/parked_clearance_cost.gd) matched 8,192 ordered scans and 19,200 lane queries. Cases include negative coordinates, exact cell boundaries, zero-size and spanning boxes, in-place changes, obsolete snapshots and the full-scan fallback. The turn test now passes the actual indexed snapshot through both driver orders. The 7,200 reference cases still include 628 shortened moves. Turning body, network contacts, junction queue and parked cargo scenarios passed.

Using the same pinned Linux setup and paired night drive as above, all 6,943 turn searches agreed. Eight repeats per implementation at each turn, alternating which ran first, took 429,826 → 234,126 µs in total. This saves 45.5% in the search alone, about 3.5 µs per call. The drive saw 85 boxes and one index build in 1,210 steps. A separate stress test changed one of 85 synthetic boxes every step. Median time per rebuild over four blocks of 200 changes rose from 6.06 to 86.68 µs. Continuous relocation could outweigh the benefit.

Whole traffic phase timings in ms, 600 samples per version after ten warm-up steps, with separate lane caches per version and other local work running concurrently.

| Order | Original median | Revised median | Original p95 | Revised p95 |
| --- | ---: | ---: | ---: | ---: |
| ABBA BAAB | 1.989 | 1.982 | 2.797 | 2.781 |
| BAAB ABBA | 1.855 | 1.848 | 2.545 | 2.508 |
| ABBA BAAB, repeated after guarding the initial empty snapshot | 1.738 | 1.731 | 1.991 | 1.951 |

The motion and rail traces matched across all three runs. Separate daytime drives before and after the change matched the full 1,210-step trace and all six RGB captures at the steps above. The observed saving for the complete traffic phase was small. No overall FPS or Windows gain was established.

## Reject distant vehicles before reading sizes

Baseline 6b612449, Godot NG 26443087b on Linux, Ryzen 9 9950X3D, fitted bodies enabled. The traffic snapshot already tracks the largest sum of half width and full length for junction checks. This covers the sum of any neighbour's half width and half length. Add the turning car's own half dimensions and 1 cm for float32 rounding. Reject centres farther away on either horizontal axis before reading individual sizes. Close pairs still use the original radius rejection and the same oriented penetration tests. Standalone searches collect a fresh bound alongside the poses.

### Paired CPU checks

Use the seed 74 throttle drive from tools/update_phase_profile.gd at 60 simulation steps per second. Ten warmups plus 1,200 measured steps covered 129.24 m. Compare the original and revised turn sample twelve times each at every call, alternating which runs first on CPUs 8–15 and 24–31. Reverse the order in a second launch. All 6,975 decisions matched per launch. Total sample times were 326.562 → 296.867 ms and 332.158 → 303.586 ms across repetitions, down 9.1% and 8.6%.

For the whole traffic phase, switch versions once per update on CPUs 0–7 and 16–23. Both orders matched the player, 16 city vehicles, walkers and four tram road cars. Other local checks ran concurrently.

| First eight updates | Median ms A → B | p95 ms A → B | Total ms for 600 updates A → B |
| --- | ---: | ---: | ---: |
| ABBA BAAB | 2.133 → 2.127 | 3.022 → 2.969 | 1316.327 → 1316.288 |
| BAAB ABBA | 2.125 → 2.099 | 3.103 → 3.134 | 1325.454 → 1317.575 |

The phase totals changed by less than 0.6% and p95 was mixed. These CPU results establish no rendered FPS or Windows improvement.

Two earlier junction experiments were dropped. On the same drive, pair 24,735 queue queries in alternating ABBA and BAAB order. Validating the last positive obstacle slot per junction cost 0.3% more time in aggregate with four calls per block. Splitting the route box into four shorter boxes cost 3.9% more with two calls per block. Neither changed the vehicle traces.

### Driving and camera checks

The turn probe matched 7,200 reference searches including 628 shortened moves. It now exercises the finite bound in both driver orders and compares it with an unrestricted check at six separations from an 18 m bus. The turning body, network contact and junction queue scenarios passed, including broken posts and a blocked outlet.

The daylight replay on Compatibility with six llvmpipe workers matched the 1,210-step vehicle and walker trace. OpenCV found no changes at steps 180, 360, 600, 900 and 1209 at 960 × 760. At step 40, 311 pixels differed within a 50 × 15 area on a parked car behind the police SUV.

Repeated step 40 with both test drivers waiting for each pending parked model to decode before the next simulation step, servicing render commands during the wait. The movement traces and PNG files then matched exactly. Only the comparison script waited. The game still loads parked models asynchronously. A final uninterrupted 1,200-sample headless run of the revised game reproduced both vehicle traces from the paired turn checks.
