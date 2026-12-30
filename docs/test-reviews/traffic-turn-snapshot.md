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
