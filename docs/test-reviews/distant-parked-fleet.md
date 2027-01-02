# Stand-ins for distant parked vehicles

Parked vehicles more than 50 m away took 21 to 37% of render-thread CPU time and 28 to 41% of the triangles in four city views. The ladder truck alone submitted about 1,100 draws from 145 m. Earlier trials merged one vehicle at a time and saved 50 to 600 draws, which run-to-run variation hid. This change covers the whole fleet.

[parked_far_models.gd](../../scripts/parked_far_models.gd) builds one merged mesh per parked vehicle. The engine shows it from 50 m and hides the original parts through their visibility parent. Nothing on the vehicle changes, and the stand-ins live under their own node, so code that searches a vehicle does not find them.

- Each part uses the native detail level it already shows at that distance. Parts smaller than the accepted error are left out.
- Plain opaque materials share one palette texture. Textured parts merge per material.
- Glass, shader materials, labels, lamps with render priority and MultiMesh parts keep drawing as before.
- The fleet is prepared during play with a target of 1 ms per frame. The render thread reads the meshes and a thread of its own merges them. Loading does not wait for it.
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

A second version read on the main thread and merged on a thread of its own. That removed the freeze, but with a render thread every read stalled the main thread until the renderer had finished its frame, and debug builds logged a warning per frame. The sections below were measured with that version. Reading on the merge thread instead managed one read per frame.

The render thread now reads the meshes itself through `RenderingServer.call_on_render_thread`, about 1 ms per frame. The merge thread reads nothing. No thread waits for the renderer and the pool keeps its workers. Without a render thread the same call runs at once on the main thread.

Checks on two hardware threads:

- The start script froze the first version within seven minutes on Godot NG `262b13d9`. It finished with this version with and without a render thread, and under AddressSanitizer, with no synchronisation warnings.
- `tests/parked_far_models.gd` passed in both thread modes on the pinned engine. It now fails if the script uses the worker pool or reads a mesh outside the batch function.
- Preparation steps kept a median of about 1.2 ms. The longest was 52 ms, as in the first version.

Machines with more hardware threads kept a free worker and should not have frozen. The read steps that took up to 92 ms on the workstation under load have not been measured again there.

## Repeated distance levels

Several error limits can select the same triangles. For each part, reuse the previous list of destination indices when its source indices repeat. Changing parts resets both lists, so vertex offsets and mirrored winding remain local. Mesh reads stay on the main thread and merging stays on the dedicated thread introduced by ff401a01.

On pinned Linux Godot NG 26443087b compare 05c1fb37 (A) with the change (B) in a single frozen city per process. Leave fitted bodies disabled, put the camera at (0, 500, 0), disable rendering and build the fleet from scratch eight times without advancing the scene. Drop the visibility parents between builds. Time each call to the group merge function inside the dedicated thread and sum over a fleet. The table gives the median of four totals per version, excluding reads, hashing, upload and thread scheduling between calls.

| Order | Original | Optimized | Change |
| --- | ---: | ---: | ---: |
| AABB ABBA | 5,435 ms | 3,816 ms | −29.8% |
| BAAB ABBA | 4,675 ms | 3,501 ms | −25.1% |

All 825 groups, 1,458 additional index levels, 815 packed surface arrays and both palettes gave matching hashes within each process. The regression test exercises a repeated fine level, a switch to fewer indices and repeated coarse levels on two instances of one surface. It checks the second instance's offset and reversed winding.

Keep the scene frozen for comparisons. In a control with a frame between builds, the original code alone produced a different vehicle at (−508.9, −0.018, 47.0). Both implementations returned equal arrays and distance levels for identical inputs across all 1,650 groups in that control.

Parts smaller than the first 3 cm threshold still participate in material selection and near visibility. Skipping their unused geometry reduced mesh reads from 14,612 to 13,205. Median total read time changed from 1,352 to 1,320 ms in the first process and from 1,093 to 1,144 ms in the second. There was no consistent read time improvement.

The parked fleet scenario passed on Linux builds 26443087b and 84f437b4b with 79 vehicles, 19,672 parts and 815 surfaces. It checks that a tiny fitting stays in the original parts list without requiring a second mesh read.

For a graphical check on Linux, drive the fitted vacuum truck from spawn in daylight on Compatibility at 960 × 760 with seed 74 and adaptive resolution off. Advance at 1/60 s per frame with throttle held through frame 360 and stop measuring at 60 wall seconds. All four PNGs at frames 1, 120, 240 and 360 matched byte for byte. The original drew 649 frames and the candidate 568 under heavy CPU contention. The 95th percentile of read steps rose from 54 to 92 ms. A reverse-order repeat matched at the first three checkpoints, but the original did not reach frame 360 within the minute and required termination during shutdown. Exclude that repeat from timing. The merge savings do not establish a gameplay FPS improvement.

The 1 ms read budget is checked after each item. On the pinned engine both RenderingServer.mesh_get_surface and ArrayMesh.surface_get_arrays call mesh_get_surface internally.

## Single surface read

ArrayMesh exposes both decoded arrays and raw detail levels. Reading those through separate calls retrieves the same position, attribute and index buffers twice. The optional path requests both from one surface snapshot using `RenderingServer.mesh_surface_get_arrays_with_lods` when available. Older engines including 26443087b keep the original two calls. Primitive meshes keep their own surface accessors. Neither the render-thread handoff nor the 1 ms batch target changes.

On Linux Radeon Compatibility at 960 × 760, freeze the city after starting with seed 74 and disable frame rendering. Use the existing scan and grouping stages once per eligible parked vehicle, with the camera at (0, 500, 0) and fitted bodies disabled. Keep the same list of sources for every pass. Compare decoded arrays, raw levels and index width directly before timing the two implementations of `_fetch` across that list. All 14,298 sources matched, including 13,215 ArrayMesh surfaces and 46,392 additional detail levels. Sources used by multiple vehicles can appear once per vehicle. No merging, uploads or frame waits are included in these timings.

| Read order (A separate, B combined) | Median A | Median B | Change |
| --- | ---: | ---: | ---: |
| ABBA BAAB | 3,797 ms | 3,074 ms | −19.0% |
| BAAB ABBA | 13,500 ms | 7,651 ms | −43.3% |

The machine was busy. Compare within each process only. The parked fleet scenario produced 79 stand-ins for 19,672 parts in 815 surfaces on the pinned build and the modified Linux editor.

The same editor (Godot NG [37be8df413](https://github.com/yeager/godot-ng/commit/37be8df41367e34e1181ecbfee871cf299458640), built locally before commit) also passed the surface probe on headless, Radeon Compatibility and Vulkan Mobile. The fleet scenario passed with a separate render thread as well.

For a live comparison, drive the fitted three-rear-axle vacuum truck from spawn under daylight with seed 74 and adaptive resolution off. Start immediately, hold the accelerator for 360 fixed 1/60 s steps and measure elapsed time between rendered frames, excluding explicit screenshot reads. The truck travelled 29.97 m every time. Frames 1, 120, 240 and 360 matched pixel for pixel in all four runs. The separate path recorded 12.36 FPS and the combined runs recorded 9.24 and 9.74 FPS. The final separate run stalled on shutdown after writing all four views and was terminated. Its timings are excluded. Time outside the fleet update rose from 75.54 to 101.22 and 95.94 ms per frame. The fleet update took under 0.5 ms on the slowest frame in each successful run.

Two further drives alternated the path every frame in repeating ABBA BAAB order and its inverse. Each ran 600 steps with throttle released after step 360 and no screenshot reads. Both covered 37.64 m and finished with three stand-ins. Count only frames with positive progress that began and ended in the fetch stage. Update times include the fleet bookkeeping. FPS here is the reciprocal of mean frame time on those frames alone.

| Order | Path | Frames | Sources | Median update | p95 update | FPS |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| ABBA BAAB | Separate | 279 | 291 | 6.31 ms | 34.76 ms | 10.01 |
| ABBA BAAB | Combined | 278 | 287 | 6.66 ms | 37.62 ms | 9.69 |
| BAAB ABBA | Separate | 281 | 295 | 5.23 ms | 14.46 ms | 10.56 |
| BAAB ABBA | Combined | 278 | 285 | 4.95 ms | 10.90 ms | 10.64 |

Adjacent frames read different meshes. The live results changed direction with order and establish no consistent FPS gain. Leave separate reads enabled by default. To repeat with one read on a compatible editor, pass `-- --combined-fleet-reads` after the engine arguments. The pinned editor ignores the switch. No Windows measurements were made.

## Static mesh upload cache

A first read can stall even when the renderer only requests each buffer once. [Godot NG 2d6a069d3b](https://github.com/yeager/godot-ng/blob/2d6a069d3bb3658811a8fe317413f2068988a10e/misc/harbortown/STATIC_MESH_CACHE.md) can now retain static Compatibility mesh uploads up to 64 KiB each under a shared payload limit. Use a test project copy with `gl_compatibility/static_mesh_cache_mib.linux=256` under `[rendering]` to repeat the experiment. Leave the game and engine defaults at zero. The game pin lacks this cache.

On Linux Radeon Compatibility use the live fitted vacuum truck setup above with separate surface reads. Use one editor, independent profiles and the same shader cache, and measure 360 frames from the first drive input. Count the frames entering the fetch stage before the first stand-in appears and sum the time inside the fleet update on those frames. The first job advanced 182 sources before its transition frame in each trial.

| Budget | First fetch frames | First fetch total | Stand-ins after 360 | FPS | p95 frame |
| --- | ---: | ---: | ---: | ---: | ---: |
| 0 | 181 | 794.0 ms | 1 | 12.10 | 104.86 ms |
| 256 MiB | 14 | 27.2 ms | 8 | 10.11 | 132.72 ms |
| 256 MiB | 13 | 23.0 ms | 8 | 10.70 | 112.42 ms |
| 0 | 178 | 917.6 ms | 1 | 10.40 | 116.71 ms |

All four runs covered 29.97 m and matched the four baseline images exactly. Two additional trials at 128 and 256 MiB hung after capture during shutdown and required termination. Exclude both from timing. The last three timed runs used the truck replay's 48 drain frames after capture and before exit. A standalone probe also experienced a shutdown stall with the cache disabled.

The first job consistently finished its reads sooner. Upload order affects coverage, and individual later jobs still took over 100 fetch frames. Driving FPS changed in opposite directions between pairs under load. This does not justify using the extra memory by default or predict Windows performance.

Both renderer probes passed at 0 and 256 MiB. In the frozen city setup above, hash each ArrayMesh raw surface dictionary and each source's decoded arrays in scan order with SHA-256 using Godot var_to_bytes. For the cached run, also write the same first four vertex bytes back where available and compare the raw dictionary after invalidation before decoding. Both runs produced `b7ca61aa5b1c9a60fae19e3cdd8a130cdc78da4caed3e4a5dee379135e4e3e1e` over 14,298 sources, including 13,215 ArrayMesh entries with 46,392 additional detail levels. Of those entries, 12,876 fit the 64 KiB size limit. This count includes repeated sources and does not measure cache hits.

## Remaining

Profile preparation during the first minute on an idle system, especially GPU mesh reads. Repeat on the RTX 5070 Ti when available. Moving traffic and construction machines are outside this comparison.
