# Combine reel rendering diagnostics

AMD Linux, Compatibility, game 7f8c3b95 in an isolated copy. The requested 960 × 600 window produced 960 × 563 captures. A 90-step cab drive led into a paused camera sweep. Horizontal offsets were 3, 6, 12, 24, 48 and 96 m at 0°, 55° and 80° from the front. Height above reel centre was 27% of horizontal distance. The far views extend beyond the playable area and test culling only.

For each camera, set the reel to 0 then 0.42 radians. Render the original pivot, a substitute with the same transform, neither, then the original again. Wait four draws per state. Discard comparisons where original and restored draw or primitive counts differ. Some first poses were still settling. The table uses the second pose. Pixel counts compare substitute against restored original with an absolute difference above 10 in any RGB channel.

The pinned engine 26443087b undercounts instanced LOD geometry. Six visible tines reported the same primitive total as one. The independent [fork regression and correction](https://github.com/yeager/godot-ng/commit/586d12fa51) preserve the game lock. Use pinned runs for gameplay and timing. The table uses a local diagnostic build of that fork change solely for attribution. Values are within-process differences from each original.

| Offset and azimuth | 15 groups of 6 tines, draws / primitives / pixels | Two full-width groups, draws / primitives / pixels |
|---|---:|---:|
| 3 m, 0° | −150 / 0 / 0 | −187 / +9650 / 0 |
| 3 m, 55° | −189 / +2550 / 6 | −243 / +32478 / 254 |
| 3 m, 80° | −205 / +3108 / 54 | −259 / +27822 / 171 |
| 6 m, 0° | −225 / 0 / 0 | −282 / +12960 / 140 |
| 12 m, 0° | −150 / 0 / 0 | −188 / 0 / 0 |
| 24 m, 55° | −150 / +192 / 0 | −188 / +1632 / 16 |

The first substitute groups tines by local X in centimetres, retaining each local transform and leaving the bars separate. All 90 source position, normal and index buffers match. The source has nine UV variants and an untextured graphite finish. Check imported mesh and material equivalence before sharing, particularly after future texture changes. The second substitute runs the mixer hardware helper on a duplicate pivot, grouping 96 parts into two batches. Its wider bounds substantially increase close-range geometry cost.

Prioritize lateral groups for a moving cab and external-view comparison against unchanged main and the earlier 18-chunk model. Keep all candidates isolated until guarded timing, visual checks and restore tests pass. No FPS or Windows conclusion follows from these counters.

## Moving cab and restoration checks on 7ca7e787

The isolated 15-column implementation checks imported geometry, LODs and materials before sharing each column's first mesh. The existing static batching helper grouped 90 tines into 15 batches of six under the rotating pivot. Pinned NG 26443087b passed harvest_delivery and trionn_restore_lifecycle. No production asset or engine change was required for this trial.

At steps 0, 180 and 360 of a 361-frame drive, pause and compare source, instances and source again in three views at 960 × 600. All 90 instance transforms and materials matched the source parts. Restored source captures matched exactly. Draw reductions were 178 in the cab, 150 behind the vehicle and 177/176/176 in the close oblique view. Cab and rear RGB matched. The oblique view changed 22/22/15 pixels by more than ten in at least one channel.

A private hardware-accelerated Weston GL kiosk with Xwayland retained focus after direct desktop runs lost it. Use the same compositor type throughout a series. The four-core diagnostic used CPUs 4–7 and 20–23, fresh profiles with identical shader caches, seed 74, fixed traffic paint and 120 warm-up frames. Actual drives took under nine seconds with a ten-second PID guard, following a 30-second preflight. No complete series passed. One final baseline exceeded the 0.25 unrelated-core limit at 0.27. Retain the timing requirement before integration.

## Guarded cab drive on 971474e9

**Timing invalid for fixed-light comparisons.** The system clock changed lighting after warm-up in this fixture. See the daylight diagnosis below. Neither order supports a production FPS claim.

A fresh low-load interval allowed a full ABBA on CPUs 6–7 and 22–23. Use pinned NG 26443087b, AMD Linux OpenGL Compatibility, private Weston GL/Xwayland at 960 × 600, VSync off, fixed 60 Hz simulation, seed 74 and traffic colour offset zero. Enter the combine from the ladder, select cab view, set day phase to 0.5 and warm up 120 frames. After a 30 s preflight, require an 8 s PID settling check per process and a 10 s PID guard spanning all 361 measured post-draw intervals per drive. Hold throttle with the game process stepped once per frame. Use a fresh profile and identical shader cache seed each time.

All four runs held focus for 361 frames, harvested 12 cells and matched traffic hash 645548869 and combine position hash 180897394. B changes only the 90 tines to 15 columns.

| Order | FPS | Mean ms | Median ms | p99 ms | End draws |
| --- | ---: | ---: | ---: | ---: | ---: |
| A1 | 79.456 | 12.586 | 12.904 | 17.882 | 347 |
| B2 | 79.322 | 12.607 | 12.432 | 17.288 | 290 |
| B3 | 82.497 | 12.122 | 12.070 | 19.318 | 290 |
| A4 | 80.132 | 12.479 | 12.207 | 18.587 | 347 |

Across 722 frames per variant, throughput moved from 79.79 to 80.88 FPS (+1.36%). The paired mean frame times changed by +0.021 and −0.358 ms. At the endpoint 173 and 258 pixels differed by more than 10 channel levels across paired versions. The two A captures differed by 295 pixels and the two B captures by 123. These moving images do not establish pixel equivalence. See the paused checks above.

Exclude the entire reverse BAAB attempt. Its second drive reached 1.01 unrelated cores at guard second eight, above the 0.25 limit. The mixed paired results warrant a full independent reverse series before integration. No Windows result.

## Independent reverse comparison

After a new quiet interval and a fresh 30 s preflight, all four BAAB drives passed the same process, focus, route, traffic and harvest checks. The rejected attempt above contributes no frames.

| Order | FPS | Mean ms | Median ms | p99 ms | End draws |
| --- | ---: | ---: | ---: | ---: | ---: |
| B1 | 82.139 | 12.174 | 12.105 | 16.832 | 288 |
| A2 | 79.975 | 12.504 | 12.619 | 17.407 | 345 |
| A3 | 94.593 | 10.572 | 10.154 | 19.177 | 345 |
| B4 | 85.864 | 11.646 | 11.082 | 17.675 | 288 |

Reverse throughput fell from 86.67 to 83.96 FPS. The endpoint differences above 10 channel levels were 316 and 259 pixels across versions and 271 (A) and 436 (B) within versions. The final cab view retained the header and crop rows.

Pooling both accepted orders gives 1,444 frames each. A averaged 83.09 FPS and B averaged 82.39 FPS. Median frame time increased from 11.655 to 12.011 ms. The 99th percentile (higher sample) fell from 18.408 to 17.660 ms. Both orders saved 57 endpoint draws, but the throughput gain did not repeat. Retain the original reel. Every run had exactly one interval above 25 ms, always the first measured frame (48.918–60.193 ms). Keep these samples in the comparison.

## Daylight diagnosis

The scratch drive set day_phase to 0.5 while leaving time_mode at its default 3 (SYSTEM_TIME). That phase represents midnight. The one-second clock throttle can defer the return to local morning until after the drive starts because game processing is disabled during warm-up and settling. The two orders also differed by two endpoint draws within each variant. Keep the route and draw observations, but reject these timings for deciding a fixed-light speedup.

On the original reel, the existing update_phase_profile.gd PhaseProbe isolated 40.846 ms in the first daylight call and 0.055 ms in the next. A separate guarded diagnostic logged the default mode as 3, then set time_mode to 0 and day_phase to 0 before updating lighting and warming up. Daylight took 0.035 and 0.019 ms. The first complete interval changed from 63.389 to 20.193 ms. Both diagnostics matched the two route hashes, 361 focused frames and 12 harvested cells. This isolates a fixture problem. It does not show a gameplay improvement.

For fresh comparisons, select fixed day or fixed night explicitly before warm-up and assert that mode and rendered night factor remain unchanged on every measured frame. Keep the full first frame and recheck endpoint draws and images under the selected lighting.

## Fixed noon comparison

Repeat the 971474e9 cab protocol above with time_mode and day_phase set to zero before the daylight update and 120 warm-up frames. Reject any measured update where time_mode, day_phase, last_night or rendered_street_light_and_tree_night differs from zero. Both orders passed separate 30 s preflights. Each drive passed the settling and PID checks, held focus for all 361 samples and matched traffic 645548869, poses 180897394 and 12 harvested cells. First intervals ranged from 18.065 to 23.762 ms and remain included.

| Order | Original FPS | Grouped FPS | Original p99 ms | Grouped p99 ms |
| --- | ---: | ---: | ---: | ---: |
| ABBA | 77.99 | 74.93 | 19.358 | 20.529 |
| BAAB | 83.07 | 88.24 | 23.178 | 20.107 |
| Both | 80.45 | 81.04 | 22.602 | 20.430 |

Throughput uses total frames divided by total elapsed time. Each pooled variant contains 1,444 samples. Percentiles use the higher sample. Grouping increased mean frame time by 0.609 and 0.436 ms in ABBA and reduced it by 1.332 and 0.077 ms in BAAB. Pooled median time increased from 11.438 to 11.630 ms. Both throughput and p99 changed direction between orders.

All four original endpoints had 326 draws and all four grouped endpoints had 270. All eight 960 × 600 PNGs were byte-identical (SHA-256 `75f99d25e4a933a659125a47ee564573cc024eac61b1bca39dcfeea572ffa3d5`). The cab view retained the header and crop rows. This checks only the endpoint. Keep the original reel. The draw reduction did not deliver a repeatable AMD Linux speedup. Revisit only with a different implementation or new profiling evidence.
