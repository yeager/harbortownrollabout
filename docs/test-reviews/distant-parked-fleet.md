# Stand-ins for distant parked vehicles

Parked vehicles more than 50 m away took 21 to 37% of render-thread CPU time and 28 to 41% of the triangles in four city views. The ladder truck alone submitted about 1,100 draws from 145 m. Earlier trials merged one vehicle at a time and saved 50 to 600 draws, which run-to-run variation hid. This change covers the whole fleet.

[parked_far_models.gd](../../scripts/parked_far_models.gd) builds one merged mesh per parked vehicle. The engine shows it from 50 m and hides the original parts through their visibility parent. Nothing on the vehicle changes, and the stand-ins live under their own node, so code that searches a vehicle does not find them.

- Each part uses the native detail level it already shows at that distance. Parts smaller than the accepted error are left out.
- Plain opaque materials share one palette texture. Textured parts merge per material.
- Glass, shader materials, labels, lamps with render priority and MultiMesh parts keep drawing as before.
- The fleet is prepared during play with a target of 1 ms per frame. Meshes are read on the main thread and merged on a thread of their own. Loading does not wait for it.
- Each vehicle is rechecked in turn, one per second, and before the player gets 50 m away from it. A fitted body, new paint, cargo or a moved part rebuilds the stand-in.

For comparisons, start with `-- --no-distant-stand-ins`.

![Left original, right stand-ins, enlarged six times](../verification/distant-parked-fleet.jpg)

## CPU time

Game `1f7779e2`, a local engine build of `70aa3b7b8` with empty GL draw calls, two cores, 960 × 760, Compatibility renderer. Stand-ins off and on in one process, 120 frames each, in two processes with opposite order. Median frame:

| View | Draws | First order | Reversed |
| --- | --- | --- | --- |
| Spawn street | 18,911 → 11,258 | 48.2 → 34.9 ms (−28%) | 48.3 → 35.5 ms (−27%) |
| West avenue | 13,704 → 9,609 | 35.5 → 31.3 ms (−12%) | 37.7 → 31.5 ms (−17%) |
| Tram station | 21,908 → 11,892 | 52.8 → 34.5 ms (−35%) | 54.5 → 35.9 ms (−34%) |
| Practice yard | 18,173 → 8,909 | 50.8 → 32.8 ms (−36%) | 46.7 → 30.9 ms (−34%) |
| Night spawn street | 18,694 → 11,051 | 55.8 → 40.2 ms (−28%) | 50.1 → 36.0 ms (−28%) |

One night run overlapped with other tests, showed −11% and was replaced. Triangles changed by −3% to +1%. These CPU timings exclude driver draw cost and GPU time. See the Radeon replay below.

## Images

| View | Pixels above 12 of 255 levels, of 729,600 |
| --- | ---: |
| Spawn street | 227 |
| Practice yard | 199 |
| Night spawn street | 153 |

The crops above show the areas with the most differences. A first version darkened a red door panel because parts without tangents got a direction parallel to their normal, which the compressed vertex format cannot hold. The test now covers this.

## Cost

- 78 of 90 parked and display vehicles get a stand-in: 19,668 parts become 804 surfaces.
- 104 MiB of extra vertex and index memory.
- Preparation took about 2,600 steps with a median of 1.1 ms on the slow test machine. The longest single step was 52 ms, on two cores shared with the merge. A recheck costs about 3.4 ms per second, spread over frames.

## Checks

`tests/parked_far_models.gd` covers bounds, normals, rechecks, hiding, moving, repainting, the build limit and leaving during a build. `parked_vehicle_lod`, `parked_vehicle_batch`, `winter_display_batch`, `parked_snapshot_cost`, `vehicle_body_catalog` and `fitted_body_detail` passed on the pinned engine. Two fitted vehicles completed the gallery drive.

Two existing failures appear with and without this change: `graphics_quality` counts 99 building occluders where it expects another number, and the gallery's parked-car check exceeds its 45 second limit on this machine.

## Radeon replay

On Linux with the integrated Radeon, Mesa 26.2.4 Compatibility and pinned Godot NG 26443087b, use isolated profiles and fitted bodies at 960 × 760. The bench now checks the same queue as the builder. Within 44 m the vehicle stays detailed and defers its recheck. Previously even a single nearby vehicle could prevent `settled()` from returning true. The headless regression moved the camera to the ladder truck and away again, then verified reuse of its unchanged mesh. It counted 79 stand-ins for 19,768 parts in 815 surfaces across the full fleet.

### Truck route

Use `--disable-vsync --fixed-fps 60 --script res://tools/fitted_truck_replay.gd -- --settle-fleet` and add `--no-distant-stand-ins` for the control. Set `HARBORTOWN_VEHICLE_BODIES=res://vehicle_bodies`. These runs also used `--police-occluder` in both conditions. After 60 normal ticks the optional mode drains outstanding work with rendering suspended, then allows 12 rendered frames before the drive. This excludes preparation from timings.

Four launches in on/off/off/on order drove 29.97 m each. With 68 stand-ins ready versus zero, the mean draw counts were 6,633.8 vs 6,633.3 in the first pair and 6,633.3 in both runs of the second. The first pair showed different HUD notifications. All seven frames matched exactly in the second pair. Median of six leg medians in launch order was 67.66, 93.57, 58.70 and 55.12 ms. Another timing process saturated the GPU during parts of the experiment. This route provides no evidence of a frame rate gain.

An earlier unaccelerated preparation trial overlapped other GPU work. Its first frame took 46.2 seconds and only one stand-in appeared in 353 frames over 156 seconds. This trial was stopped. Repeat the first minute on an idle system before attributing stalls to the game.

### Station approach

Replay the same sedan poses along the street from x = −63 m, z = 2.35 m with the HUD hidden. Freeze the prepared fleet of 72 and switch its visibility threshold between 1,000 m (original parts) and 50 m. The median of four block means per condition uses 32 moving frames after 16 settling frames. Exclude both image capture blocks. The second launch inverted the order and extended the approach. Distances use the ladder truck mesh centre as a landmark. Other parked vehicles switch at different points.

| Distance (m) | Draws, original → normal | First pass ms | Reversed ms |
| --- | --- | --- | --- |
| 63.4–61.6 | 12,977 → 11,866 | 104.32 → 101.43 | 117.13 → 112.39 |
| 61.4–57.9 | 12,786 → 11,601 | 100.69 → 91.57 | 114.78 → 113.51 |
| 57.7–52.5 | 12,887 → 12,084 | 103.76 → 104.26 | 114.70 → 115.05 |
| 52.1–46.3 | 12,883 → 12,657 | — | 96.53 → 107.48 |
| 50.1–44.2 | 12,685 → 12,556 | — | 97.68 → 93.32 |

Draw counts use the first available pass. The first three segments saved 803–1,185 draws per frame. Elapsed time was mixed, including a slower block at the transition. These measurements do not establish a general FPS improvement.

Across 48 paired full frames in the first launch and 80 in the second, at most 143 of 729,600 pixels changed by more than 12 levels in any channel. The last two segments peaked at 21. No obvious jump appeared in the visible cars. The building obscures the ladder truck itself, so this is not a direct check of every ladder detail.

![Original parts left and normal threshold right at 55.4, 50.2, 49.8 and 48.2 metres](../verification/parked-station-boundary.png)

## Material grouping under the read budget

Previously a final unbounded loop assigned all the surfaces to materials after the last mesh read. Each surface now joins its group during the budgeted read. Parts sharing one source material reuse the palette coordinates and destination list for that build only. Unchanged vehicles skip material classification during their periodic scan.

### Main thread measurements

Pinned Linux 26443087b headless, comparing 8f876b68 with the change in one frozen city. Put the eye at (0, 500, 0), build each fleet from scratch, then flag every merged vehicle for an unchanged recheck. Time individual scan and read advances in microseconds, excluding worker waits and uploads. Use ABBA BAAB, then BAAB ABBA in a new process. Totals are medians of four runs per condition, and p99 pools the read steps per condition.

| Measure | First order, before → after | Reverse order, before → after |
| --- | --- | --- |
| Initial scan total, ms | 246.72 → 198.46 | 356.31 → 315.16 |
| Read and grouping total, ms | 523.44 → 482.55 | 798.68 → 713.40 |
| Read step p99, ms | 2.91 → 1.15 | 4.13 → 1.93 |
| Read steps over 2 ms | 64 → 7 | 120 → 25 |
| Unchanged rescan total, ms | 183.53 → 163.58 | 244.36 → 189.03 |

All 815 surface-array hashes and both palette hashes matched on every pass within each process. The parked fleet scenario also checks 12 alternating paint assignments on a shared mesh, including repainting just one material. A pilot that advanced the scene between builds failed the hash comparison, so the measured tests held the scene fixed. An interrupted reverse launcher was replaced with a fully supervised run. The 1 ms target remains a soft budget. A single mesh read or scheduling delay can exceed it.

### Unobstructed ladder truck

On the Radeon, move the parked truck and its stand-in together to z = 2.35 m on the adjacent road for testing only. With gameplay frozen, approach from the west at 0.15 m per frame. Capture every second frame from 55.5 to 46.2 m with the threshold first at 1,000 m, then at 50 m. The 1 m margin keeps the stand-in until the approach passes 49 m. The largest difference across the 32 pairs with the change was 94 pixels above 12 levels per channel. From 48.9 m inward no pixels exceeded that threshold.

The separate launches differed in background activity. Subtract the original-parts frame from the normal frame within each launch, then compare these signed differences across builds. The maximum change in that difference was one channel level across all 32 views. No obvious jump appeared in the cab, wheels or ladder.

![Original parts on the left and normal distance switching on the right at 55.5, 50.4, 49.2, 48.9 and 46.2 m](../verification/parked-ladder-clear.png)

Each launch also ran normal preparation for 60 wall seconds after its first drawn frame, before forcing completion for the camera test. Both produced only two stand-ins under high CPU load. Frame p95 fell from 181.7 to 149.8 ms but the worst interval rose from 2.37 to 3.23 s. These loaded runs do not establish smoother startup or sustained FPS.

## Freeze with a separate render thread

The first version merged in a worker pool task that also read large meshes. With `--render-thread separate` on a machine with two hardware threads, the game froze soon after start: the renderer waited for a free worker for occlusion culling while the only other worker waited for the renderer to answer its mesh read. A run under AddressSanitizer found it, and the same script froze a normal build of Godot NG `262b13d9` within seven minutes.

Reading on the main thread instead removed the freeze, but with a render thread every read stalled the main thread until the renderer had finished its frame, and debug builds logged a warning per frame. Reading on a thread of its own managed one read per frame.

The render thread now reads the meshes itself through `RenderingServer.call_on_render_thread`, about 1 ms per frame. The merge runs on its own thread and reads nothing. No thread waits for the renderer and the pool keeps its workers. Without a render thread the same call runs at once on the main thread.

Checks on two hardware threads:

- The start script froze the first version within seven minutes on Godot NG `262b13d9`. It finished with this version with and without a render thread, under AddressSanitizer as well, with no synchronisation warnings.
- `tests/parked_far_models.gd` passed in both thread modes on the pinned engine. It now fails if the script uses the worker pool or reads a mesh outside the batch function.
- Preparation steps kept a median of about 1.2 ms. The longest was 52 ms, as before.

Machines with more hardware threads kept a free worker and should not have frozen.

## Remaining

Profile preparation during the first minute on an idle system, especially GPU mesh reads. Repeat on the RTX 5070 Ti when available. Moving traffic and construction machines are outside this comparison.
