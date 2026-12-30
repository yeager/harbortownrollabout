# Road height lookup on AMD Linux

Godot NG 26443087b, baseline bb1163a1. The 480-sample headless drive put traffic, movement and pedestrians at 2.156, 1.600 and 1.471 ms median respectively. All use ground heights. Only the driving surface index changed. Walking obstacle and junction cells stay at 16 m.

A temporary recorder collected both double precision inputs to every `_surface_height` call during 180 measured updates of `tools/update_phase_profile.gd -- --drive --samples=180` after ten warmup updates. Replaying all 9,622 pairs against the same 529 surfaces gave identical height arrays. The probe varied the road cell size at runtime in ascending and descending blocks, rebuilding before each replay. Lookup times include storing the results.

| Cell width | Cells | Candidates | Median replay ms | Median rebuild ms |
| --- | ---: | ---: | ---: | ---: |
| 16 m | 734 | 54663 | 11.127 | 0.902 |
| 8 m | 2858 | 36665 | 9.856 | 2.496 |
| 4 m | 11129 | 29377 | 9.374 | 8.277 |
| 2 m | 43634 | 23714 | 8.797 | 27.156 |

At 8 m the replay took 11.4% less time, about 7 microseconds saved per measured update. Smaller cells cost substantially more memory and rebuild time when paving completes. No whole-frame FPS claim.

With the production constant, `tests/road_height_grid.gd` matched the full scan at 13,225 samples including seam tolerance boundaries. `tests/paving_job.gd` passed through save and resume. The 480-sample drive matched the original vehicle and tram hashes with 16 traffic vehicles and four tram road cars.

At 960 × 600 on llvmpipe the first held view changed even between two identical exhaustive scans during startup. After one extra 18-draw settling block, exhaustive and indexed chase views matched byte for byte at x = −496, −488 and −480 m on the eastbound lane.

## Eastern limit of curved tram surfaces

Baseline 78d2591f, pinned NG 26443087b on AMD Linux. The [existing tram grid](traffic-lane-scan-20261227.md#curved-street-heights) already shares a cell between road and walk polygons. This pass skips the call from `_surface_height` east of the last indexed column or when the current surface already reaches the highest possible curved pavement. The upper X boundary includes the entire last cell from either grid (−136 m in this build). An empty road cell uses a shared read-only array. Rectangular roads, junctions and the off-road course still run their own checks.

A temporary recorder collected the X and Z doubles passed to the height function during a seed 74 night drive. Each run used ten warmup steps and 1,200 measured steps at 60 Hz. The two versions alternated ABBA BAAB, then in reverse order. Each run replayed its own coordinates against both implementations eight times each. Every result agreed exactly. Another 11,652 comparisons per run tested indexed curved polygon vertices including duplicates and X offsets of ±0.00001 m. Both drives matched the pedestrian, traffic and player trace starting with `dd46ef626006` and the tram trace starting with `62344670c7e0`.

| Run | Queries | Median batch ms, old → new | Median recorded update ms, old → new | Total for 600 recorded updates ms, old → new |
| --- | ---: | ---: | ---: | ---: |
| First | 64,783 | 66.110 → 57.834 | 7.583 → 7.610 | 4,679.609 → 4,642.746 |
| Reverse | 64,784 | 64.501 → 56.039 | 7.011 → 7.027 | 4,286.838 → 4,259.724 |

The lookup saved about 7 µs per update. Total recorded CPU time fell slightly and median updates rose slightly. The runs included recorder overhead and overlapped graphical checks on separate CPU cores. No reliable whole-frame or Windows gain established.

The road grid test checked both curved indexes against the limit and matched unrestricted scans at 13,600 seam and interior points.

The tram signal scenario passed all eight phases. Paving persisted after saving and resuming. Standard quay walkers passed both pivots with zero drift. The private Tripo menu route passed 1,600 steps, ten reversals, greetings and ferry crew clearance.

Separate daylight runs on Linux Compatibility with llvmpipe, seed 74 and traffic colour offset zero used 1,210 fixed steps at 60 Hz. The vehicle, camera, pedestrian and traffic trace matched (prefix `c84ffa8c7eb0`). All six 960 × 760 RGB captures matched pixel for pixel at steps 125, 350, 600, 779, 930 and 1209 after four draws each.

## Highest overlapping road surface

Baseline 2c559ada, pinned Godot NG 26443087b on AMD Linux. The 8 m grid used to check every surface in a cell, even after finding the top one. Sorting a copy of the surfaces by descending top height before indexing makes the first footprint containing the point the highest match. The source order stays intact for paving jobs. A temporary surface still forces an exhaustive scan. The parking ramp, curved tram streets, crossings and course corrections retain their precedence.

A temporary recorder captured 64,783 double precision coordinate pairs in 1,200 driving updates after ten warmup steps at 60 Hz with seed 74. Replaying both implementations on the same inputs reduced candidate tests from 240,866 to 109,376 (54.6%). Every height matched. Checks at 11,652 curved polygon vertices and offsets also matched. The test for the road grid compared 13,600 seam and interior points against exhaustive search and exercised overlapping replacements and stable indices. Both rollers completed the paving job and the road, reward and receipt survived reopening and resuming.

While other checks ran, two processes alternated implementations on successive driving ticks in ABBA BAAB and inverse order. Both travelled 128.81 m with matching traffic, pedestrian, player and tram hashes. Whole update medians were mixed at 8.980 → 9.029 ms and 9.318 → 9.308 ms. Replaying each process's own coordinates eight times per version took 80.79 → 51.11 ms and 96.85 → 77.13 ms respectively. Timing varied considerably under load.

After all other game checks exited, one more drive with traffic color offset zero produced a single set of 64,783 queries. Median replay times were 57.42 → 45.81 ms in ABBA BAAB order and 57.25 → 45.47 ms in inverse order, with eight replays per version per order. That saves about 9.7–9.8 microseconds per simulated update. A grid rebuild rose from 1.438 to 1.892 ms across 12 samples per version. Rebuilding happens at startup and when paving changes the surface. The whole update median in this run rose from 6.960 to 7.045 ms. Only the lookup showed a repeatable saving. There is no demonstrated gain in rendered FPS or Windows performance.

[Six daylight driving views](../verification/road-height-order.jpg) matched pixel for pixel at steps 125, 350, 600, 779, 930 and 1209 in separate baseline and revised runs. Both used Compatibility on llvmpipe with eight workers, 960 × 760, seed 74 and color offset zero. The 1,210-step camera, player, pedestrian and traffic trace matched with prefix c84ffa8c7eb0.
