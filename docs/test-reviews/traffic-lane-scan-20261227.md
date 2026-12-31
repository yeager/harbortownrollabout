# Traffic lane checks on AMD Linux

Baseline cac1231b, Godot NG 26443087b. Each traffic update collects the transforms and dimensions of visible city and avenue vehicles once. Forward and reversing drivers refresh their transform before the next driver moves. A single conservative bound covers every obstacle. Projecting each basis axis onto a unit direction cannot exceed its length, so the sum of the scaled half dimensions bounds the lateral projection even on a tilted road. Keep the largest bound seen during the tick. Queue blockers bypass this rejection because a vehicle outside the lane can block the junction exit.

## Paired update times

A temporary copy of the original traffic function alternated with the candidate inside the seeded headless drive in `tools/update_phase_profile.gd -- --drive --samples=1200`. The timer surrounded the whole traffic function including list preparation. Ten warmup updates preceded each run. Fresh XDG directories, CPU affinity 0–7 and 16–23, 16 city vehicles and four avenue vehicles. Each row has 600 calls per implementation. The order column describes the repeating four updates starting at simulation step zero. A denotes baseline.

| Candidate | Order | Median µs A / B | p95 µs A / B | Total ms A / B |
| --- | --- | ---: | ---: | ---: |
| Shared transforms and deferred actor reads | ABBA | 1344 / 1301 | 1873 / 1796 | 848.743 / 823.488 |
| Same | BAAB | 1336 / 1294 | 1797 / 1767 | 831.203 / 807.812 |
| Also reject outside the lane | ABBA | 1333 / 1257 | 1692 / 1652 | 822.904 / 780.362 |
| Same | BAAB | 1347 / 1277 | 1884 / 1766 | 846.650 / 797.344 |

The final candidate reduced median traffic time by 5.2–5.7%. All four mixed runs matched both trajectory hashes over 128.81 m. Adjacent steps differ, so the reversed order checks sensitivity to which steps each implementation received. These CPU timings do not establish rendered FPS or Windows performance.

## Verification

- `traffic_projection` tested the lane bound in both directions for 8,192 pose pairs, including scaled and tilted actors, alongside the existing exact footprint and pedestrian comparisons.
- `junction_queue` cleared two- and three-vehicle deadlocks and the blocked exit. `traffic_network_contacts` covered 480 moving steps, an independent braking check and standing and broken supports.
- `emergency_traffic` and `scooter_emergency_yield` verified emergency approach, refuge and release.
- Separate baseline and candidate drives advanced 490 steps at 1/60 s with seed 74. The ambulance transform and speed plus traffic transforms, speeds and route distances produced the same SHA-256 trace. The first 960 × 600 llvmpipe overhead comparison showed different paint on ordinary traffic cars. Their palette uses its own random generator.
- Repeating both runs with the benchmark palette offset of zero produced byte-identical PNGs at steps 110, 220, 330 and 490. The game retains its normal randomized paint.

## Street furniture queries

From 7a6023f6 on AMD Linux with Godot NG 26443087b and separate XDG directories, check spatial overlap before reading the live broken flag. Keep the candidate order and check each intersecting support independently.

In tests/strike_candidates.gd on CPUs 0–7 and 16–23, the two indexed passes of 4,000 queries took 7,717 and 7,910 µs before and 6,299 and 6,284 µs after. Mean elapsed time fell 19.5%. All passes returned 11,860 supports. The test compares ordered results with exhaustive queries and changes fixture membership and breakage. tests/traffic_network_contacts.gd passed 480 moving steps, independent braking and broken post checks.

With seed 74 and daytime ambulance acceleration for 300 steps at 60 Hz, the player transform and traffic transforms, distances and speeds matched byte for byte. The final HUD-free 960×600 OpenGL llvmpipe PNG also matched. These measurements establish query savings only. Overall FPS and Windows performance remain unmeasured.

A separate packed vehicle position list was discarded. Alternating the two traffic loops over 1,200 steps gave median times of 1,251 versus 1,241 µs and 1,234 versus 1,234 µs with reversed order. The position list added synchronization work without a consistent benefit.

## Street crossing signals

Base a20757ba, pinned Godot NG 26443087b on AMD Linux. Two or six street crossings can show green together. Collect visible parked bounds once within advance during those phases. Exclude grounded containers to preserve the original vehicle-only check. Independent pedestrian and tram checks still read current positions. An empty snapshot falls back to live lookup.

A temporary timer alternated the original advance body and snapshot version with the same optional-argument helpers in tools/update_phase_profile.gd, seed 74, CPUs 0–7 and 16–23, fresh XDG paths. The final 1,200 driving updates per run gave 600 samples per path. Reversing the order checked odd/even step effects.

| Order | Live median µs | Shared median µs | Live p95 µs | Shared p95 µs |
| --- | ---: | ---: | ---: | ---: |
| First | 75 | 41 | 197 | 69 |
| Reversed | 74 | 42 | 198 | 75 |

Both runs covered 128.81 m with matching traffic traces. Separate uninstrumented before and after runs with daytime acceleration at 60 Hz matched every walk signal, ambulance transform and traffic transform, route distance and speed for 600 steps. The final 960×600 HUD-free llvmpipe PNG matched byte for byte. These CPU savings do not establish overall FPS or Windows performance.

Tests passed for tram_signals including a bus placed on, hidden at and removed from each crossing without ticking the clock, pedestrian_crosswalk_broadphase with 36,720 cases, and bumper_contact including restored signals.

## Moving traffic at walk signals

Baseline 8428319f. During one light update, append visible traffic footprints to the parked bounds. Check the player directly first. Pedestrian entry and tram clearance still check current player and traffic transforms before collecting fresh parking bounds. The single-query path can now compute more parking bounds if an early parked car blocks the crossing.

Using the same alternating 1,200-step method above, the six-crossing phase median fell from 68.5 to 50 µs and from 62 to 48 µs with reversed order. The two-crossing phase changed little (41 to 40 and 39 to 39 µs). Across all phases the mean fell from 39.9 to 34.9 and 38.4 to 33.6 µs. Both drives retained the preceding trace hash. These timings cover signal updates only.

An initial version collected all bounds even for independent player-blocked queries, raising time from about 0.54 to 15.8 µs per query. Reject that approach. In the final independent path, two sets of 2,000 queries in reversed order at the first street crossing took 1.11/1.07 ms before and 1.03/1.04 ms after with the player present. With the player hidden and the crossing empty, using the existing typed parking collector reduced 45.93/45.87 ms to 36.57/36.60 ms. This independent path was tuned after the paired light timings and does not run when the light update supplies nonempty bounds.

The final 600-step replay matched the retained baseline signal and vehicle trace and the final llvmpipe PNG byte for byte. tram_signals checked rotated, hidden and relocated traffic at all eight crossings, including visibility changes between signal updates. pedestrian_crosswalk_broadphase and bumper_contact also passed.

## Independent crossing checks

Baseline ca163e40. For one pedestrian or tram query, scan visible parked vehicles in the owning script and return on the first intersection. This removes the temporary array and preserves the exact transformed AABB check. Simultaneous walk signals continue to use shared bounds.

With Godot NG 26443087b on AMD Linux, CPUs 0–7 and 16–23, a temporary headless probe alternated the original and new _road_vehicle_in methods in ABBA order. Each block made 3,000 calls at the first street crossing with the player hidden. Moving one parked vehicle to the zone center gave 3,000 hits in every occupied block and zero with no blocker.

| Parking slot | Before µs per query | After µs per query |
| --- | ---: | ---: |
| Clear | 18.39 | 14.16 |
| 0 | 15.90 | 6.03 |
| 38 | 17.10 | 10.04 |
| 76 | 18.56 | 14.46 |

The 600-step daytime drive matched the ca163e40 traffic, player and signal trace and final llvmpipe PNG byte for byte. The independent query benchmark measures CPU cost only. Neither frame rate nor Windows performance was measured.

tram_signals passed with rotated and hidden blockers in slots 0 and 76. pedestrian_crosswalk_broadphase passed 36,720 cases and bumper_contact passed signal restoration and assisted stops.

## Traffic visibility radius

At bc82f07d the visibility check rebuilt the diagonal of each traffic footprint every frame. Store it when spawning traffic, including the road scooter. Keep shadow allowance, hysteresis, mirror tests and camera planes dynamic.

On AMD Linux with Godot NG 26443087b, seed 74 and freeze processing after starting play. In a temporary harness, run copies of both visibility functions against the same 16 live models at the starting camera pose with viewport rendering disabled. Time 6,000 calls per block in ABBA BAAB order. Mean microseconds per call in each block were 8.540, 8.621, 9.166, 9.153 before and 8.048, 8.219, 8.471, 8.329 after. The median fell from 8.89 to 8.27 µs. This small CPU difference does not establish a driving FPS gain.

All cached radii equaled the previous calculation. Across 720 half-degree yaw steps the updated function preserved the hidden set immediately after the baseline. Enable rendering and compare four headings 90 degrees apart after three frames each. All four 960 × 760 RGB pairs matched exactly on Xvfb with llvmpipe Compatibility.

Fresh headless bucket_mirror_traffic and scooter_traffic_route scenarios passed.

## Shared junction vehicle order

At 843ee9dc the traffic pass collected visible vehicles twice and built a dictionary mapping each city actor to a junction obstacle slot. Use the existing visible road list for both purposes. Recovery loads remain first. City and avenue bounds then follow the road list in order, followed by parked and special obstacles. Restore each driver's temporarily removed bounds before testing blockers. Update its slot after moving or backing up so later drivers see the latest footprint.

On AMD Linux with pinned Godot NG 26443087b and CPUs 0–7 and 16–23, run the headless update_phase_profile drive with 1,200 samples after ten warmup steps. Use a temporary subclass containing the original traffic and junction functions. Alternate baseline A and production B each measured group of four. Discard a preliminary run that replaced the script on an existing instance and leaked resources. Instantiate the subclass directly for both measured runs.

| Order | Traffic median µs A / B | p95 µs A / B | Total ms A / B |
| --- | ---: | ---: | ---: |
| BAAB | 1225 / 1214 | 1589 / 1542 | 766.696 / 756.335 |
| ABBA | 1225 / 1213 | 1492 / 1474 | 752.702 / 751.341 |

Both drives covered 128.81 m with matching traffic, pedestrian and rail traces. Median traffic CPU time fell about 1%. Total savings varied from 0.18% to 1.35%. These timings do not establish an FPS gain.

For the independent graphical comparison use fresh profiles with the same warm Mesa cache, Xvfb, Compatibility and eight llvmpipe workers at 960 × 760. Seed 74, traffic colour offset zero, daylight, throttle held and UI hidden. Step 900 times at 60 Hz. Hash player pose and speed plus all city and avenue poses, speeds, route distances or offsets, yield offsets and reversing timers. The traces matched. All six RGB pairs captured every 150 steps matched exactly. The junction_queue, traffic_network_contacts and heavy_recovery scenarios passed.

## Projecting junction bounds from the current pose

From df745934, test whether the same pose used for lane checks can also provide the origin and heading for the junction box. Keep scalar half-width and reach until projection to avoid rounding dimensions through an intermediate Vector2. Use the refreshed pose after both forward and reverse movement.

First reject a separate trial that passed pose and size arrays through the turn-search functions. In a 1,200-step paired drive that trial increased median traffic time from 1,221 to 1,223 µs and p95 from 1,361 to 1,404 µs.

For the junction projection, follow the shared-order procedure above with a temporary subclass alternating the original traffic update and production implementation. Each row measures 600 steps per variant after ten warmup steps. A is original and B reuses the pose. The first pair overlapped the software-rendered drive. Repeat with no concurrent game checks and balance the four-step patterns over eight steps.

| Measured order | Median µs A / B | p95 µs A / B | Total ms A / B |
| --- | ---: | ---: | ---: |
| ABBA | 1245 / 1235 | 1532 / 1595 | 768.566 / 763.410 |
| BAAB | 1233 / 1228 | 1517 / 1547 | 765.121 / 758.723 |
| ABBA BAAB | 1218 / 1206 | 1514 / 1524 | 753.064 / 751.586 |
| BAAB ABBA | 1214 / 1199 | 1347 / 1313 | 736.530 / 726.267 |

Median traffic time fell 5–15 µs and total time fell in all four comparisons. The 95th percentile increased 10–63 µs in three runs and decreased 34 µs in one. There is no evidence of a consistent tail improvement or higher rendered FPS.

All four drives matched the previous 128.81 m traffic, pedestrian and rail traces. The separate 900-step graphical drive matched the full movement trace and all six RGB captures from df745934. The traffic_projection test checked 16,384 junction boxes against the original expression, including scaled and tilted poses. junction_queue, traffic_network_contacts and heavy_recovery passed in fresh profiles.

## Following a turn after junction entry

Compared with 675580a3 on AMD Linux, Godot NG 26443087b. The entry scan still tests the first chord from the actual car and is allowed to skip only unreachable samples. Once a chord enters the box, its gap is fixed. Stop that box immediately if the car is already entering or the gap cannot beat the current blocker. Otherwise follow the one-metre samples to the first outside point. A box is convex, so two consecutive inside points need no intersection test. The reverse intersection on the exit chord still determines the precise outlet. Direct distances replace modulo only under the existing bounded, nonwrapping guard.

The first version only removed interior intersections and rejected uncompetitive entries. Total traffic time rose 0.3% in one order and fell 1.6% in the other. Reject two additional experiments that cached nearby parked bounds. Copying filtered lists up front increased traffic time by 4.2% and 3.6%. Delaying those copies until exit still increased it by 0.2% and 0.4%. Neither cache ships. Parking, obstacle order and the full driver list remain unchanged.

The final split scan matched 65,536 previous gap and blocker results including 2,576 finite gaps. Seed 14791 used 16 city routes and 16 synthetic curves, varied bake intervals, displaced starts, offsets beyond both ends, five obstacles and alternating emergency checks. The expanded junction_route_steps test covers a turn to a blocked outlet, reversed box order, an already-entering car, and a lookahead ending inside the box. Junction_queue and traffic_network_contacts also passed with two- and three-car queues, a blocked exit, 480 moving steps, independent braking and broken post handling.

### CPU measurements

Fresh XDG directories per run, affinity 0–7 and 16–23. A temporary subclass used identical copies of the city traffic update calling either the previous or revised junction query. The headless update_phase_profile drive used seed 74 and ten warmup steps followed by 1,200 fixed steps at 60 Hz. Each variant contributed 600 samples. Both orders covered 128.81 m with matching traffic, pedestrian and rail traces.

| Order | Traffic median µs old → new | p95 µs old → new | Total ms old → new |
|---|---:|---:|---:|
| ABBA BAAB | 2509 → 2456 | 3272 → 3150 | 1488.894 → 1458.908 |
| BAAB ABBA | 2043 → 2034 | 2738 → 2630 | 1273.022 → 1244.033 |

The traffic phase took 2.0% and 2.3% less total time. A separate 490-step drive captured 7,389 actual city queue calls with copies of their obstacle arrays. Every answer and blocker matched on replay. Three ABBA BAAB cycles yielded median full-batch times of 151.91 ms before and 138.93 ms after, a reduction of 8.5%. These are CPU measurements. They do not establish rendered FPS or Windows performance.

Two separate graphical drives switched the city query between the old and new implementations for all 1,210 steps. Seed 74, daylight, traffic colour offset zero, held throttle, 60 Hz simulation, Xvfb Compatibility and eight llvmpipe workers with the same initial Mesa cache. Both traces of player, camera, road vehicles and pedestrians matched. After six settling frames at each checkpoint, [steps 40, 180, 360, 600, 900 and 1209](../verification/junction-turn-scan.jpg) matched exactly in all RGB channels at 960 × 760.

## Lane filtering on a blocked approach

Baseline 28c463ee, pinned Godot NG 26443087b on AMD Linux. A vehicle needs to identify a blocker outside its lane only when the junction gap is at most 0.1 m. Move that existing condition ahead of the obstacle loop. Braking still uses the full queue gap at every distance. The lane bound rejects only vehicles whose forward gap is infinite. At the stopping threshold the original obstacle order, overlap checks and cycle recovery are unchanged.

An alternative searched the obstacle array for the first matching blocker and handled ties before filtering. The six RGB captures and movement trace matched, but traffic totals varied by +0.8% and −2.2% and the extra indexing added complexity. Retain the simpler threshold check.

The headless update_phase_profile drive used seed 74, fresh XDG paths, CPUs 0–7 and 16–23, ten warmup steps and 1,200 timed steps at 60 Hz. A temporary subclass alternated original and revised traffic methods. Each row has 600 samples per method. Both runs matched the 128.81 m drive and traffic, pedestrian and rail digests.

| Order | Traffic median µs old → new | p95 µs old → new | Total ms old → new |
|---|---:|---:|---:|
| ABBA BAAB | 2788 → 2777 | 4034 → 3998 | 1688.040 → 1682.476 |
| BAAB ABBA | 3135 → 3124 | 4139 → 4195 | 1859.322 → 1861.052 |

Both medians fell by 11 µs. Total time and p95 were mixed under concurrent CPU load. These measurements establish no reliable frame-rate gain.

Separate daylight runs used seed 74, colour offset zero, held throttle and 1,210 fixed steps in Compatibility on llvmpipe. Of 19,360 driver updates, 1,405 reported a queue blocker and 103 met the stopping threshold. In the other 1,302 cases the lane filter skipped 22,289 calls to _moving_vehicle_gap. Player, road traffic, pedestrian and avenue car traces matched. After four settling frames, all six 960 × 760 RGB images matched exactly at [steps 40, 180, 360, 600, 900 and 1209](../verification/blocked-approach.jpg). Both versions show a dark spike near the pavement in step 900. Its cause remains unverified.

The traffic_projection, junction_queue and junction_bumper_release scenarios passed. The depot outlet cleared after the outside cruiser reversed. The vintage car rebounded 0.851 m with zero measured traffic penetration.

## Junction box dimensions in the route loop

Tested against ce126f15 on AMD Linux with Godot NG 26443087b. The trial moved zone.get_center() and zone.size * .5 out of the route sampling loop. This saves repeated calculations when the same zone needs multiple steps, but also computes dimensions when wrapping disables skips or the first chord enters immediately.

Seed 14791 produced 65,536 identical gap and blocker results, including 2,576 finite gaps. The cases covered city routes and sixteen synthetic curves with displaced starts, varying bake intervals, wrapping and a long fallback. The junction_route_steps regression passed. In 20 alternating paired rounds of 15,664 approach queries each, the candidate won 12 rounds. The median paired saving was 1.90% but the separate medians were 145.544 ms original and 145.835 ms candidate.

The seed 74 headless update_phase_profile drive used CPUs 0–7 and 16–23, ten warmup steps and 1,200 measured steps split evenly. Both orders matched the 128.81 m drive and traffic, pedestrian and rail traces.

| Order | Traffic median µs old → trial | p95 µs old → trial | Total ms old → trial |
|---|---:|---:|---:|
| ABBA BAAB | 1958 → 1956 | 2744 → 2716 | 1218.457 → 1223.562 |
| BAAB ABBA | 2895 → 2882 | 5208 → 5009 | 1934.138 → 1912.843 |

Separate Compatibility runs with llvmpipe matched the full 1,210-step movement trace and all RGB pixels at steps 40, 180, 360, 600, 900 and 1209. CPU and memory pressure varied substantially. Keep the original loop because neither the query timings nor traffic totals show a consistent saving. Revisit only if profiling shows repeated box calculations dominate long approaches.

## Parking snapshots for 77 vehicles

Baseline 77c81353, AMD Linux with pinned Godot NG 26443087b. The traffic, tram and collision queries need fresh bounds because parked cars can move and change visibility. Allocate a new array at fleet size, walk the typed car array directly, fill the visible prefix in fleet order and trim it. Append the grounded container last when requested. No snapshot survives into the next call as mutable shared storage.

Run tests/parked_snapshot_cost.gd headless via tools/run_godot_scenario.py with fresh XDG paths and CPUs 0–7 and 16–23. The reference reproduces the previous inline transform and append loop. Each run uses ABBA BAAB with 2,000 calls per block. The test moves, rotates and hides each car, checks empty, alternating and full layouts, checks that earlier snapshots stay unchanged and moves the grounded container to two locations.

| Run | Reference median µs | Revised median µs |
| --- | ---: | ---: |
| 1 | 9.850 | 9.092 |
| 2 | 9.573 | 8.886 |
| 3 | 10.160 | 8.967 |

The median of the twelve block means per version went from 9.850 to 8.967 µs. This saves about 0.88 µs per snapshot. No whole-frame or Windows speedup is established.

[Six daytime checkpoints](../verification/parked-snapshot-drive.jpg) from two independent Compatibility drives using Xvfb, llvmpipe, eight workers, seed 74, traffic color offset zero and held throttle at 60 simulation steps per second. Player, traffic, avenue and pedestrian movement matched over 1,210 steps. All RGB pixels matched at steps 40, 180, 360, 600, 900 and 1209.

### Other junction trials

Keep the existing junction query. On the same baseline, skipping two inner samples with a 2.5 m inset matched all 65,536 seed 14791 gap and blocker checks (3,055 finite) but won only ten of twenty 15,664-query rounds. Median batch times were 83.612 and 83.710 ms. Using the approach grid for overlap membership did not reduce total traffic time in either seed 74 drive order. Removing the separate approach check alone saved 0.75% and 0.02%. Keeping a temporary non-intersecting driver slot instead of removing and reinserting it matched the same 65,536 queries, movement trace and six images. Traffic totals fell by only 0.14% and 0.51% while p95 rose from 1.812 to 1.841 and 1.746 to 1.757 ms. None of these trials ship.

## Curved street heights

Baseline 11657a14, Godot NG 26443087b, AMD Linux, CPUs 0–7 and 16–23. Reuse the same 8 m grid cell for walkway and road polygons. Use a constant empty array for missing cells. Walkways retain priority and higher surfaces still win.

A temporary probe kept the old methods alongside the candidate. Seed 74, fresh XDG paths. Compare walkway membership and exact heights at incoming levels −0.2, 0 and 0.2 m. All 54,454 points matched. Time only the height loop at −0.2 m, alternating ABBA BAAB ABBA. Median of six batches per implementation.

| Input | Points | Raised | Before ms | After ms |
| --- | ---: | ---: | ---: | ---: |
| All indexed road and walkway vertices including duplicates plus 30,000 random points within ±220 m X and ±160 m Z | 33,884 | 4,040 | 14.971 | 12.3535 |
| Player and 16 city vehicle positions over 1,210 drive steps | 20,570 | 1,583 | 8.130 | 6.747 |

The drive replay took 17% less CPU time in this lookup alone. Actual surface queries can skip this path. No frame rate or Windows improvement established. Both tram_signals and traffic_network_contacts passed.

A separate packed vehicle origin list was again inconclusive with the current lane filter. Over 600 calls per variant in each seed 74 drive, traffic totals changed from 1158.583 to 1150.098 ms and from 1343.130 to 1344.661 ms in reverse order. Keep the existing transform list alone.

Separate daytime Compatibility drives on Xvfb and llvmpipe with traffic colour offset zero and held throttle at 60 Hz matched player transforms and all city vehicle transforms, distances and speeds byte for byte. All RGB pixels matched at steps 40, 180, 360, 600, 900 and 1209.

## Street furniture cell ranges

Base 8db475f4. The zero-margin strike lookup used to grow an AABB by zero and dispatch two point lookups. Calculate both inclusive cell limits directly and preserve the original AABB expansion for nonzero margins. The strike index, fixture order, precise intersection and live broken flags stay unchanged.

Pinned Godot NG 26443087b on AMD Linux, headless, CPUs 0–7 and 16–23, fresh XDG paths. Use the first 40 mast centers and the ten query positions per center from tests/strike_candidates.gd. Repeat those 400 queries 50 times per batch, summing standing_supports_near result sizes. Discard one warmup batch per launch and take the median of eleven batches. Each batch returned 59,300 supports. A is the previous helper and B is the direct calculation.

| Run order | First launch ms | Second launch ms |
| --- | ---: | ---: |
| AB | 32.534 | 31.657 |
| BA | 30.471 | 33.106 |

The average of the two launch medians fell from 32.820 to 31.064 ms per 20,000 queries. This measures the support lookup alone. It does not demonstrate a rendered FPS or Windows improvement.

The regression test compares 1,755 cell ranges with the original point helper at positive and negative boundaries including degenerate boxes and expanded margins. The exhaustive support comparison, fixture addition and breakage, pedestrian_parked_grid and traffic_network_contacts passed.

[Daylight drive comparison](../verification/support-cell-drive.jpg), baseline left and revised right. Seed 74, palette offset zero, held throttle, 1,210 updates at 60 Hz with six Xvfb Compatibility captures on llvmpipe. Player and camera transforms, speed, road and tram vehicle transforms and motion state, pedestrian transforms and upper-body poses produced identical traces. At steps 40, 180 and 360 the 960 × 760 frames differed at 4, 27 and 157 pixels respectively around distant vehicle details, including the bus display. The source of those pixel differences was not isolated. Steps 600, 900 and 1209 matched exactly.

## Shared surface grid

Base 05a489ff. A single-support shortcut combined with a dictionary get slowed the same 20,000-query workload from 30.800 / 30.712 to 35.363 / 34.808 ms (ABBA). Flattening supports into per-cell batches gave inconsistent results (BAAB 31.323 / 32.696 / 37.092 / 36.151 ms) and would retain extra arrays. Neither change shipped.

The chosen change moves the unchanged cell calculation to a shared static function. A hit no longer needs to find the parent node and dispatch a method on it. Grid creation and reindexing use the same calculation. Cache misses still use the parent for grid access.

Pinned AMD Linux headless setup as above. With concurrent load varying, alternate copies of the old and new standing support and slot functions inside each process, sharing a warmed index. The old path calls the original parent helper. Check equality on all 400 queries before timing. Discard the first four batches in each process. Each batch returned 59,300 supports.

| Order | Batches per version | Old median ms | New median ms | Faster four-batch groups |
|---|---:|---:|---:|---:|
| BAAB | 48 | 32.638 | 31.5715 | 19/24 |
| ABBA | 22 | 30.845 | 30.1015 | 10/11 |

Median query time fell 2.4–3.3%. These figures cover CPU support lookup only. Rendered FPS and Windows performance remain unmeasured.

The strike candidate, junction route, pedestrian parked grid and traffic network contact scenarios passed. [Repeated daylight comparison](../verification/shared-grid.jpg) under the same drive conditions as above showed equal motion traces over all 1,210 steps. At 960 × 760 the first three pairs differed by 4, 27 and 157 pixels respectively, repeating the earlier pattern. The last three frames matched exactly. The source of the small visual differences remains unresolved.

## Model cache comparison

The earlier 4, 27 and 157 pixel discrepancies are resolved. At 3f8e753e the two working directories used the same game scripts but differed in the imported vintage car scene. The active cache still recorded an older GLB source. With the new grid code held constant, replacing just the active foord_t import with a fresh Godot NG 26443087b build reproduced all six comparison frames exactly. The location of the differences near the bus was misleading. The experiment identifies the asset responsible, without isolating the rendering mechanism.

Run `python3 tools/check_model_imports.py` before visual tests. Use `--compare /path/to/other/project` to check two identical asset sets before a code-only comparison. Python 3.11 or later reads Godot's source and destination MD5 records. A mismatch flags a need to inspect or rebuild the cache. It does not imply a visual defect. The command checks binary identity and can flag equivalent reimports. It does not cover external textures, shader changes, post-import script versions or other dependencies.

The remaining 27 cases were 26 mismatched scene records and one missing school bus record. Fresh local imports used current GLBs and unchanged import settings. An intermediate import generated texture UID fallback warnings on four vehicles. Including the existing texture sidecars during reimport resolved those warnings. The 28 refreshed scenes instantiated without warnings. Mesh counts and index counts matched the previous set after the vintage correction. No source artwork or generated cache files were committed.

Both workspaces passed all 244 GLB checks across vehicles, environment and characters. The CLI tests cover edited source and scene bytes, missing files and independently valid but different caches. The school material check passed on 18 surfaces. The touring intersection test checked 68,400 traffic pairs and measured a 0.602 m projected gap at step 180.

The final 1,210-step drive matched the earlier comparison trace and all six RGB captures exactly on Linux Compatibility with llvmpipe. No performance inference was made from these captures.

## Reuse the standing support result within a traffic tick

Base 2ae64e1b. Allocate one typed output array per traffic update. Each driver consumes its own support list before the next query clears it. Callers that omit the optional output continue to receive independent arrays. No obstacle geometry, order, broken state or turn samples carry over between drivers.

On AMD Linux with pinned Godot NG 26443087b, fresh XDG paths and CPUs 0–7 and 16–23, compare the previous method and the caller-owned output on the same street signal node with a shared warmed index. Check exact array equality for all 400 mast queries from tests/strike_candidates.gd. Repeat them 50 times per batch. Discard four warmup batches and compare 22 paired batches per order. All measured batches returned 59,300 supports. A preliminary two-node comparison counted 59,400 and is excluded because adding a second signal node changed the fixture population.

| Order | Original median ms | Reused median ms | Faster pairs |
| --- | ---: | ---: | ---: |
| ABBA | 30.588 | 29.344 | 22/22 |
| BAAB | 29.778 | 28.819 | 22/22 |

Median time for 20,000 lookups fell 3.2–4.1%. This measures lookup CPU time only. It does not establish a rendered FPS gain or Windows performance. The strike, junction queue, junction route and traffic network scenarios passed, including live support breakage and 480 moving steps.

The seed 74 daylight drive matched the baseline vehicle and pedestrian trace for 1,210 steps at 60 Hz. All six 960 × 760 RGB frames matched exactly under Linux Compatibility with llvmpipe. [Paired views](../verification/support-reuse.jpg) show the center crops.

## Lane rejection for standing supports

At da0023cc a seed 74 drive made 19,360 per-driver dictionaries over 1,210 updates. Only 692 initialized a route probe, 567 straight and 125 curved. Reuse one dictionary per update and clear it after lateral movement before processing each driver. Keep the route poses for the same driver's subsequent vehicle checks. Dictionary reuse with deferred straight-road pose allocation alone gave mixed timings. Calling the generic forward helper before the full gap check also gave no consistent gain.

A post or gantry support has identity orientation. Its lateral projection is the absolute X and Z components of the driver's right axis times the corresponding half extents. Use the same non-strict edge rejection as the forward gap helper, including when a support is directly abeam. Keep the original sweep and route checks for close obstacles. The unfiltered supports still go to the turn safety check.

On pinned Godot NG 26443087b, AMD Linux, affinity 0–7 and 16–23, compare alternating traffic updates in a single headless drive. After ten warmup frames, each implementation handled 600 frames. A is baseline. The first ten frames start the indicated order.

| Order | Traffic median ms A → B | p95 ms A → B | Total ms A → B |
| --- | ---: | ---: | ---: |
| BAAB | 1.805 → 1.805 | 2.063 → 2.026 | 1061.175 → 1056.668 |
| ABBA | 1.892 → 1.904 | 2.151 → 2.204 | 1086.907 → 1087.553 |

Whole traffic time was effectively flat. An instrumented replay compared both clearances and route dictionaries before each driver checked moving vehicles. They matched throughout. The lane test retained 968 of 10,128 supports for the full check.

A focused replay repeated the support loop 12 times per ABBA block entry per driver, restoring incoming clearance each time. Accumulated loop time dropped from 222.366 to 81.926 ms across 24 repetitions per version. That saves about 4.8 microseconds per simulated update. This excludes the support query and shared axis setup. No overall FPS or Windows claim follows.

The projection, route cache, junction queue and traffic network scenarios passed. The separate daylight drive matched the preceding [support reuse captures](../verification/support-reuse.jpg) byte for byte at all six endpoints with an identical 1,210-step vehicle and pedestrian trace.

## Vehicle overlap at junctions

At 6aabc4a9 each membership query scanned up to 31 static junction boxes. A seed 74 drive collected 19,360 city vehicle bounds from 1,210 updates at 60 Hz. The existing 55 m approach grid reduced median lookup cost by 6.9% but still included distant junctions. A separate index of the same zones with an 8 m margin needs only the vehicle centre cell for footprints up to 16 m on each horizontal axis. Any intersecting zone must be within that margin on both axes. Test the original 3D boxes in that cell. Keep the full scan for larger vehicles or an empty index.

Pinned Godot NG 26443087b on AMD Linux, headless, CPUs 0–7 and 16–23. Compare the original script with the indexed version on the same captured boxes inside one process. Discard one warmup per version. Median milliseconds per complete replay over eight samples per version follow.

| First measured pair | Full scan | Vehicle grid | Reduction |
| --- | ---: | ---: | ---: |
| Grid first | 10.839 | 5.768 | 46.8% |
| Scan first | 10.859 | 5.830 | 46.3% |

Both orders matched each individual answer, with 5,675 positives. The saving amounts to about 4.2 microseconds per set of 16 lookups. This excludes index construction and other simulation work. No whole-frame or Windows speedup is established.

The route test compares 10,767 footprints against a direct scan, covering negative coordinates, cell edges, the exact size limit and oversized loads. It also checks vertical separation and rebuilding after clearing zones. Junction queues, tram road yield, contact yield and 480 moving network steps passed.

The two Linux Compatibility drives under llvmpipe produced identical 1,210-step vehicle and pedestrian traces. All [six sampled frames](../verification/junction-footprints.jpg) matched byte for byte at steps 40, 180, 360, 600, 900 and 1209.

## Separate centre array rejected

Starting from 95d78781, try reading a PackedVector3Array of obstacle positions before copying a Transform3D. Update the centres on forward and reverse motion. Retain the full transform for lane candidates and stopped queue checks. The existing snapshot also serves turn samples, so this extra array requires its own setup.

On Linux Godot NG 26443087b, seed 74, night drive, 16 city and four avenue actors, ten warmup steps and 600 samples per version. ABBA BAAB changed median traffic update time from 1.832 to 1.835 ms and total time from 1097.582 to 1099.255 ms. Inverse order changed the median from 1.810 to 1.807 ms and the total from 1020.894 to 1022.411 ms. Both motion digests matched across the 128.81 m runs. Both totals increased, so keep the original snapshot.

## Bounding the upcoming route

Baseline 1a1ce6bd, Linux on Ryzen 9 9950X3D, Godot NG 26443087b. The rejected parked shortlist copied obstacles for every query. Instead, rule out junctions the next 55 m of the curve cannot touch before reading the obstacle array.

On linear baked curves, the path distance from the middle sample to either end is 27.5 m. No individual horizontal axis can move farther than that. Use the existing two-metre allowance for baked distance rounding under the same length and point-count limits. Expand the box to include the actual car and pad by 1 cm for boundary contact. Every chord between those points stays in the box, including the first chord of a displaced car. Straight rays, wrapping routes, negative offsets and curves outside the precision limits retain their original scans. No persistent route data or invalidation hooks.

### Traffic CPU time

Seed 74, night drive, full throttle, radio disabled, 60 Hz simulation, CPUs 0–7 and 16–23. A temporary signal subclass alternated the previous implementation (A) and the new query (B) by step. Ten settling steps, then 600 measured steps per implementation in each run. Both orders covered 128.81 m and reproduced the baseline player, 16 traffic vehicles, pedestrians and four tram cars.

| Order | Median ms A / B | p95 ms A / B | Total ms A / B |
| --- | --- | --- | --- |
| ABBA BAAB | 1.860 / 1.799 | 2.016 / 1.953 | 1077.665 / 1046.547 |
| BAAB ABBA | 1.864 / 1.800 | 2.078 / 1.992 | 1094.916 / 1060.055 |

### Rendered drive

Daylight, fixed 960 × 760 Compatibility on integrated AMD Raphael under Weston and Xwayland, UI hidden, adaptive resolution and VSync disabled. Measure wall time from the start of the fixed update through the frame post-draw signal. Each launch settles for 96 frames and measures two blocks of 256 frames, reversing the alternating order at the midpoint. The second launch inverts both orders. Each cell below represents 128 frames.

| Launch and block | Median ms A / B | p95 ms A / B | Mean ms A / B |
| --- | --- | --- | --- |
| 1 · 1 | 50.529 / 50.640 | 74.592 / 76.709 | 53.876 / 53.711 |
| 1 · 2 | 46.580 / 43.583 | 71.791 / 67.733 | 47.918 / 46.646 |
| 2 · 1 | 47.306 / 48.152 | 75.606 / 73.004 | 49.379 / 51.231 |
| 2 · 2 | 48.932 / 48.484 | 64.400 / 70.008 | 49.653 / 49.651 |

Pooled mean frame time moved from 50.206 to 50.310 ms (19.92 to 19.88 FPS).
The two launches disagree on the direction of the frame time change. Keep the 3.3–3.4% traffic median reduction as a CPU improvement only. This evidence establishes neither a rendered frame rate gain nor Windows performance.

### Behavior

The comparison with the previous query matched gaps and first blockers in 65,536 cases, including 3,055 finite gaps. Seed 14791, 2,048 queries per route on the 16 city routes and 16 synthetic curves. The latter included different bake intervals, slopes and a route over 4 km. Alternate the clear-entry requirement with five randomized obstacle boxes and offsets spanning the wrap.

The extended junction_route_steps scenario covers a displaced car whose first chord crosses a junction entirely outside the baked lookahead box. The junction_queue, junction_bumper_release, traffic_turn_probe_cache and traffic_network_contacts scenarios also passed.

The everyday_traffic scenario reported zero moving and parked overlap. A separate 1,210-step graphical replay matched the baseline movement digest and all 960 × 760 RGB values at steps 125, 350, 600, 779, 930 and 1209. Reviewed the six views across the fire station junction, crosswalks and bridge approach.

## Turn samples against standing supports

Each turn sample now skips signal post boxes outside its padded X/Z bounds before testing oriented overlap. The original penetration check still handles nearby posts.

Compared with e93139cd on Linux, Godot NG 26443087b, seed 74, default drive at 60 simulation steps per second. Paired both versions on every turn sample, 12 calls each, alternating which ran first and reversing that order on the second drive. All 6,952 decisions agreed per drive. The 2,531 samples with supports took 200.87 → 179.73 ms and 190.85 → 172.24 ms cumulatively across repeats. Including empty samples, the savings were 4.9% and 5.6%.

Whole traffic medians over 1,200 steps after 10 warmups went from 2.853 → 2.873 ms in ABBA BAAB order and 2.583 → 2.575 ms in reverse order. Some runs overlapped other checks on the host. No demonstrated FPS gain.

The turn probe passed 48 new edge cases and 7,200 reference searches. Traffic network contacts, junction queue and everyday traffic passed. The graphical replay matched the movement digest over 1,210 steps and every RGB pixel at steps 40, 180, 360, 600, 900 and 1209. Reviewed all six views at 960 × 760 on Radeon OpenGL Compatibility.

## Reusing vehicle positions when yielding

Baseline 153239b2 on AMD Linux with Godot NG 26443087b. Each driver now uses its current pose and the projected extents already computed for the junction box. The player travel frame is constant during the traffic update, including when reversing. Skip lateral movement only when both the current offset and target are zero. With no responding vehicles, check junction membership only for a nonzero avoidance request. Drivers already displaced still check clearance on returning to their lane.

Two other experiments against this baseline were discarded. Caching parked obstacles by outlet box and scanning moving, parked and trailing groups separately changed total traffic time by +1.87% and −0.08%. Reading the tram crossings into typed objects once per update changed it by −0.35% and +0.36%. Neither consistently reduced cost.

A temporary paired script alternated the original and revised `_update_traffic` in the same headless process. Use fresh profiles, CPUs 0–7 and 16–23, seed 74, traffic colour offset zero, daylight, throttle held and 1,210 calls to `_process(1.0 / 60)` with automatic processing disabled. After ten warmups each order gives 600 updates per version. For the second fixture, switch off lights and siren and set each city driver's emergency flag to false before the drive. A is baseline. The p95 column uses nearest rank.

| Fixture | Order | Median µs A / B | p95 µs A / B | Total ms A / B | Reduction |
| --- | --- | ---: | ---: | ---: | ---: |
| Standard | ABBA BAAB | 1083.5 / 1067.5 | 1509 / 1501 | 710.066 / 704.105 | 0.84% |
| Standard | BAAB ABBA | 1024 / 1016 | 1442 / 1398 | 653.214 / 641.772 | 1.75% |
| No responders | ABBA BAAB | 1041 / 1009 | 1325 / 1300 | 643.117 / 622.880 | 3.15% |
| No responders | BAAB ABBA | 1024 / 992 | 1115 / 1080 | 621.104 / 603.272 | 2.87% |

These are traffic CPU measurements under concurrent local workloads. Whole-frame and Windows performance remain unmeasured. Both orders matched the movement digest within each fixture. A separate seed 924 comparison matched all 65,536 lateral offsets, including 15,890 nonzero results, across both sides, forward and reverse travel and contact recovery.

Passed contact_yield_probe with a stale lateral target inside a junction, emergency_traffic, scooter_emergency_yield, traffic_network_contacts, traffic_projection, everyday_traffic, junction_queue and traffic_turn_body.

The independent 1,210-step graphical replay matched the original player, traffic and walker digest. Every RGB pixel matched in all six 960 × 760 captures at steps 40, 180, 360, 600, 900 and 1209. Reviewed the junctions, pedestrian crossings and bridge approach on Linux using Xvfb, OpenGL Compatibility and llvmpipe.

## Reusing parked bounds across driving queries

Baseline 6e9471ab, Godot NG 26443087b on AMD Linux. The fleet now has 86 parked roots. Traffic, trams, signals and collision checks repeatedly asked for the same bounds. The roots notify the game synchronously on local movement and visibility changes. Equipment changes invalidate the same snapshot in `_set_parked_footprint`. Keep the roots in the tree and route footprint changes through that setter. Each caller gets its own array in parking order. Grounded cargo is appended on demand, so a moving container never depends on a parked vehicle notification.

A separate trial reused reverse state from the active driver loop and skipped empty blocking chains. Traffic phase time changed by +1.66% and −0.37% with responders, −0.28% and +0.43% without. That change was discarded.

### Paired simulation cost

Run `tests/parked_snapshot_cost.gd` via `tools/run_godot_scenario.py` headless on CPUs 0–7 and 16–23. Use `-- --drive` then `-- --drive --flip` for the two orders. With seed 74, colour offset zero, daylight and held throttle, alternate the old preallocated loop and the cache within the same process in ABBA BAAB order or its inverse. Each run skips 10 warmups and measures 600 calls per variant to the full game `_process(1.0 / 60)`. The notification mechanism stays active in both paths. Every 60 steps compare the cached array with a fresh ordered scan outside the timed interval.

An independent paired harness also hashed vehicle and pedestrian motion. The quiet fixture disabled lights and siren and cleared the emergency flags. Each pair of orders produced matching movement digests.

| Fixture | Order | Median µs before / after | p95 µs before / after | Total ms before / after | Reduction |
|---|---|---:|---:|---:|---:|
| Standard | ABBA BAAB | 2892 / 2835.5 | 4286 / 4136 | 1850.908 / 1807.321 | 2.35% |
| Standard | BAAB ABBA | 2806 / 2769 | 3508 / 3417 | 1733.294 / 1702.190 | 1.79% |
| Quiet | ABBA BAAB | 2802.5 / 2735 | 3748 / 3758 | 1758.805 / 1720.238 | 2.19% |
| Quiet | BAAB ABBA | 2776.5 / 2731.5 | 3363 / 3318 | 1709.832 / 1677.305 | 1.90% |

One quiet run had a slightly higher p95. Other workloads were active. These timings cover Linux simulation CPU work only. Rendered FPS and Windows performance remain unverified.

The checked-in driving probe repeated the standard run with 21 exact reference checks in each order. Totals were 2090.643 → 2040.273 ms (2.41%) and 2397.222 → 2363.625 ms (1.40%). A separate counter run on the revised path saw 4,600 requests and one rebuild during 1,210 steps. This route left the fleet largely stationary. The default probe also exercises rotation, translation, visibility, replacing a footprint, editing the returned array, and moving a grounded container independently.

Passed parked_snapshot_cost, fleet_parking, fleet_automatic, fleet_home_registry, north_parking_restore, junction_queue, traffic_network_contacts and tram_road_yield.

The independent baseline and revised game scripts produced matching movement digests across 1,210 steps. All RGB pixels matched at steps 40, 180, 360, 600, 900 and 1209 in 960 × 760 Linux Compatibility renders with Xvfb and llvmpipe. Reviewed the six views from the depot to the bridge.

## Reusing stop-line projections

Rejected on 46b6ffab with Godot NG 26443087b on AMD Linux. A scratch version of red_clearance reused the two tram heading projections in the stop-line calculation, delayed the occupied-entry lookup until a green signal and reused the eastbound projection for all five central lines. Emergency vehicles still checked blocked crossings. A seed 4179 comparison varied crossing angles, stages, blocked flags, approach and reach over 8192 inputs with all eight combinations of red-only, signals-only and emergency flags. All 65536 results matched exactly, including 22367 finite distances.

Four blocks per variant of 32768 normal queries on the same six-crossing fixture took 110.892–112.439 ms before and 102.205–104.179 ms after. For the full traffic phase use the seed 74 night drive, ten warmup steps and 600 updates per variant, CPUs 0–7 and 16–23. The ABBA BAAB order took 1043.029 → 1044.106 ms, the inverse 916.322 → 917.897 ms. Both runs matched player, traffic, walker and tram traces over 128.81 m. Keep the existing implementation given the two slightly higher totals. No city frame rate inference.

## Shared parked obstacles

On 69db4cd3 the seeded drive had 85 parked bounds and 31 junctions. Only 27 bounds intersected any junction expanded by 12 m. Keep a single ordered subset across drivers instead of copying a list per query. Rebuild when parking or junction geometry changes or the longest required reach exceeds the cached margin. Other clearance and reversing checks retain all parked bounds.

Godot NG 26443087b on AMD Linux, seed 74, local shells disabled. Alternated the original and new full traffic updates in the same headless drive using tools/update_phase_profile.gd. After ten warmup calls, each run measured 600 updates per version. Two initial runs saved 0.7% and 2.2% total time. The first overlapped a software render. Repeats without concurrent rendering gave the following results.

| First eight calls | Median µs old / new | p95 µs old / new | Total ms old / new |
| --- | ---: | ---: | ---: |
| BAAB ABBA | 1934.5 / 1899.5 | 2507 / 2501 | 1141.550 / 1123.494 |
| ABBA BAAB | 1855 / 1845.5 | 2314 / 2321 | 1091.512 / 1080.468 |

A is the original. Total traffic CPU time fell 1.0–1.6%. Tail latency was mixed. Gameplay FPS and Windows performance remain unmeasured. Both vehicle traces matched over 128.81 m. The 1,210-step Compatibility replay on llvmpipe matched the original player, traffic, camera and pedestrian trace. OpenCV found zero differing RGB values in [six 960 × 760 frames](../verification/junction-parked-union.jpg) at steps 40, 180, 360, 600, 900 and 1209.

Passed junction_route_steps, parked_clearance_cost, junction_queue, traffic_network_contacts, tram_road_yield and everyday_traffic. Coverage includes the outlet fringe, overlapping zones, stable order, larger vehicles and edited parking or junction bounds.

## Junction filtering trials

Keep the shared parked list from 9db8dabf. Two alternatives failed to reduce total traffic CPU time consistently.

- Single lookup moved driver exclusion and route setup inside the first matching junction. It also reused the post-yield pose for the rail query.
- Approach cache kept a smaller ordered subset of parked obstacles for each distinct list of junctions in the approach grid. Each driver appended that subset and the player and incident obstacles, then trimmed the list after querying.

AMD Linux, Godot NG 26443087b, local bodies disabled. Run the seed 74 headless drive in tools/update_phase_profile.gd with 1,200 samples, fresh profile directories and CPUs 0–7 and 16–23. Alternate the full traffic update between A (baseline) and B (trial) after ten warmup calls. Each row measures 600 calls per version.

| Trial | First eight measured calls | Median µs A / B | p95 µs A / B | Total ms A / B |
| --- | --- | ---: | ---: | ---: |
| Single lookup | ABBA BAAB | 1792 / 1773 | 2284 / 2148 | 1044.661 / 1028.438 |
| Single lookup | BAAB ABBA | 1789 / 1782 | 2218 / 2210 | 1034.308 / 1042.522 |
| Approach cache | ABBA BAAB | 1741 / 1750.5 | 2221 / 2215 | 1020.187 / 1033.372 |
| Approach cache | BAAB ABBA | 1748 / 1755.5 | 2283 / 2248 | 1024.217 / 1026.695 |

The single lookup saved 1.55% in one order and cost 0.79% in reverse. The approach cache cost 1.29% and 0.24%. All four drives matched both baseline vehicle traces over 128.81 m. Both trials were discarded before graphical testing. These timings do not measure rendered FPS or Windows performance.
