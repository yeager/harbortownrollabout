# Stationary hull updates

On 95d78781, every water update wrote height, pitch and roll to the inactive patrol boat or motorboat. The pinned engine propagates a transform change from both Node3D setters even when the value is identical. Compare the resulting vectors at engine precision before writing. Retain the current heading and horizontal position, and combine pitch and roll in one write. Recompute wave forces every tick, including after switching boats.

[Boat wakes](../../tests/boat_wakes.gd) counts local transform notifications for a stationary boat, tiny changes, both directions, repeated values and settling. It also checks both playable boats in the water. Ferry motion replay passed three runs of 128 snapshots and the negative control.

![Patrol boat and civilian launch at rest, in a wake and after settling](../verification/berthed-boat-wakes.jpg)

In a single paused city, compare the two implementations from the same initial pose in each column. Apply a radial packet of strength 0.26 at an XZ offset of (−0.31, −0.15) m in the middle column. All six 960 × 760 Linux Radeon Compatibility pairs matched in both hull transform and RGB pixels.

## Driving measurements

Godot NG 26443087b on AMD Linux. In the seeded night drive from tools/update_phase_profile.gd, switch the implementation of _apply_boat_waves inside the complete moorings phase. Ten warmup ticks precede 1,200 updates at 60 Hz. A is original. B skips unchanged transforms. Each version receives 600 samples per run. Traffic, walker, rail, ferry and both launch transforms contributed to the matching traces over 128.81 m.

| Order | Median µs A → B | p95 µs A → B | Total ms A → B |
| --- | ---: | ---: | ---: |
| ABBA BAAB | 387 → 367 | 498 → 475 | 208.348 → 197.433 |
| BAAB ABBA | 392 → 362 | 485 → 457 | 209.752 → 196.142 |

The total time spent in the moorings phase fell by 5.2% and 6.5%. Concurrent local work varied between runs.

Two separate 1,210-step daytime city drives using llvmpipe had identical motion digests. The 960 × 760 RGB frames at steps 125, 350, 600, 779, 930 and 1,209 matched exactly.

## Rendered drive

In a separate Radeon Compatibility drive, start with seed 74 and the ambulance, fixed daylight, user interface hidden, resolution scale 1, adaptive resolution and vertical synchronization disabled. Use private Xwayland, 960 × 760. After 35 settling frames and ten driving steps, measure 600 consecutive focused frames with throttle held at a fixed 60 Hz simulation rate. Switch the hull implementation by step in the same orders used above. Each row has 300 frames per version. Measure the scripted update call separately from the wall time through frame_post_draw.

| Order | Median update ms A → B | Median frame ms A → B | Mean frame ms A → B | p95 frame ms A → B |
| --- | ---: | ---: | ---: | ---: |
| ABBA BAAB | 8.207 → 8.122 | 48.886 → 48.252 | 50.173 → 50.468 | 68.877 → 70.040 |
| BAAB ABBA | 7.424 → 7.239 | 43.039 → 42.397 | 44.719 → 44.188 | 62.890 → 61.272 |

The two runs matched the ambulance, camera, ferry and patrol boat trace. Median frame time fell by 0.634 and 0.642 ms, larger than the isolated CPU saving. Mean and p95 moved in opposite directions between runs. Adjacent steps have different workloads, frame submission is pipelined and the first run overlapped a software renderer. Treat the median difference as an observation. A sustained FPS improvement remains unproven. Windows was not measured.

## Moving hulls and buoys

Base 46b6ffab, Linux AMD, Godot NG 26443087b. The ferry, launch, seven mooring buoys and south quay boats used two successive rotation assignments for pitch and roll. Apply one rotation while preserving yaw. Keep the ferry's initial travel and heave assignment before the engine sound check. Only add the second vertical displacement when another vessel contributes a nonzero wake height. All simulation steps and water samples remain active regardless of camera position.

Use the night drive protocol above with CPUs 0–7 and 16–23. Switch the whole _update_moorings implementation, including its call to _apply_boat_waves. Include each moored hull, buoy, eye, splice and line transform in the motion trace. Both orders and both process cadences matched over 1210 steps. The first pair yields to the scene tree every 60 updates, when many transforms are already dirty. The second yields every step and better represents normal play.

| Updates per process frame | Order | Median µs before → after | p95 µs before → after | Total ms before → after |
| ---: | --- | ---: | ---: | ---: |
| 60 | ABBA BAAB | 89 → 80 | 128 → 125 | 57.522 → 52.519 |
| 60 | BAAB ABBA | 92 → 84 | 131 → 122 | 59.134 → 53.924 |
| 1 | ABBA BAAB | 416 → 405 | 586 → 569 | 249.958 → 242.278 |
| 1 | BAAB ABBA | 405 → 391 | 466 → 455 | 240.542 → 232.523 |

The moorings phase used 3.1% and 3.3% less total CPU time with a process frame per step. This amounts to about 13 µs per step.

Repeat the rendered drive above with 300 samples per variant. Both motion digests matched. Other local CPU tests overlapped this run.

| Order | Median frame ms before → after | Mean frame ms before → after | p95 frame ms before → after |
| --- | ---: | ---: | ---: |
| ABBA BAAB | 46.556 → 46.593 | 45.284 → 45.746 | 62.539 → 60.184 |
| BAAB ABBA | 44.786 → 44.888 | 45.355 → 45.126 | 65.146 → 65.224 |

Both frame medians rose slightly. Mean and p95 moved in opposite directions between runs. Retain the simpler rotation assignments for the measured CPU saving. No rendered FPS improvement or Windows result established.

The boat_wakes, ferry_motion_replay and ferry_passenger scenarios passed. The replay matched 3 × 128 wake, pose and shader snapshots and detected the dirty history control. All seven sets of lines held through 58 wave samples and the passenger retained pier footing at both landings.

For graphical verification pause the city at water clock values 12.25 and 18.5 seconds. Compare the ferry, third mooring buoy and launch with no packet and with a radial packet of signed strength −0.26 at an XZ offset of (−0.31, −0.15) m. Allow six rendered frames per sample. All twelve 960 × 760 Radeon Compatibility pairs matched exactly in RGB and in the recorded hull, buoy, splice, eye and rope transforms. The bridge obscures part of the ferry at 12.25 seconds. The second sample shows the complete vessel.

## Ferry pose and engine range

The ferry has 893 mesh descendants on ff023cb8. The pinned engine recursively visits the hull’s children for each local pose write. Unlike the [seven small hulls](vehicle-pose-trials.md#moored-hull-transforms), the ferry can avoid two extra traversals when another vessel’s wake lifts it. Compute the stern and wake sample from the travel position, then apply lift, pitch and roll together on the unit-scale hull. Engine and wash range now use the completed pose. The wake regression places a listener 10 mm outside engine range and checks that the crest brings the engine into earshot on that same update, with the shader centre following the hull.

Use Godot NG 26443087b on AMD Linux, stock vehicles, CPUs 0–7 and 16–23, and the seed 74 night drive from tools/update_phase_profile.gd. In a private subclass, alternate the complete moorings update after ten warmups with one process frame per step. Each variant has 600 measured steps per run. A uses the original code and B combines the pose with audio checks after movement.

| Order | Median µs A → B | p95 µs A → B | Total ms A → B |
| --- | ---: | ---: | ---: |
| ABBA BAAB | 504 → 495 | 858 → 858 | 319.135 → 313.783 |
| BAAB ABBA | 484 → 471 | 729 → 688 | 298.578 → 283.855 |

Total moorings CPU time fell by 1.7% and 4.9%. Concurrent local work varied. This measures a single update phase, with no rendered FPS or Windows conclusion.

Alternating setters on the same node is suitable only for timing. The rotation setter recovers scale from the previous basis after a transform write. A separate 1,210-step roll test found 118 differences in the mixed sequence, with a maximum X-axis vector difference of 0.000000060. The two uninterrupted versions matched. For the route comparison run each version separately, yielding to the scene tree every 60 updates. Both covered 129.235 m. The 1,210-step trace of vehicle, walker, ferry, gate opening, ramp bounds, moored boat, buoy, eye, splice and rope state matched exactly, as did the separate tram trace.

[Revised views with calm water on the left and a passing crest on the right](../verification/ferry-pose.jpg). Two initial camera positions were obstructed by a bridge. That first set also had five changed channel values of at most 2/255 in one night pair. Repeat with clear views at water times 16, 1, 25.5 and 42 seconds, six settling frames per pose, 42° field of view, 960 × 760 Linux Compatibility on llvmpipe. For each fixed view test calm water and a launch packet of strength −0.26 offset by (−0.31, −0.15) m from the ferry. OpenCV found zero differing RGB values between the two implementations in all eight final pairs.

Passed boat_wakes, special_vehicle_audio, ferry_motion_replay, ferry_walk_full_route, ferry_landing_access and ferry_passenger. Minimum overhead clearance was 0.75 m across both crossings.

## Fixed ferry fittings

The [earlier trial](lotten-hidden-mesh-release-rejected-20261221.md) cleared mesh references while leaving invisible nodes under the moving ferry. In Godot NG 26443087b, Node3D propagates a transform change through its children regardless of visibility. The new implementation removes the 296 fixed leaf nodes represented by the [existing galvanised surface](lotten-static-batch-amd-20261220.md) before the ferry enters the tree. The stock ferry now starts with 599 mesh nodes instead of 895. Named lights, radar, passenger nodes and gate pivots remain intact.

The passenger test loads the original GLB separately. It checks that all 296 leaf paths are absent from the game instance, and the combined surface is visible at the origin. All 53,579 ferry-local vertex positions and 144,528 indices match exactly. Compare the surface arrays directly because Godot’s triangle queries can round positions when generating faces. The test then uses the verified source pin positions for the life rings. The hull bounds stayed at (−2.042479, −0.5, −6.460003) with size (4.084957, 5.95, 12.92001) m.

Repeat the night drive protocol above from f0ac371e. In a private probe, switch between the attached invisible fittings (A) and the same leaves removed from their parent (B) in 25-step blocks. Yield a process frame after switching, outside the measured interval. Both configurations retain the same visible surface. Each order has 600 measured steps per variant.

| Order | Median µs A → B | p95 µs A → B | Total ms A → B |
| --- | ---: | ---: | ---: |
| ABBA BAAB | 518 → 498 | 766 → 757 | 316.138 → 301.975 |
| BAAB ABBA | 524 → 476 | 842 → 802 | 323.968 → 299.412 |

Total moorings CPU time fell by 4.5% and 7.6%. Both runs covered 129.235 m and matched the two motion traces from the pose test. Other local work overlapped the runs. These are Linux CPU results. The Radeon was occupied, so no whole-frame or Windows speedup is inferred.

The production change also matched both traces in a separate run. [Comparison sheet](../verification/ferry-fixed-fittings.jpg) shows original, revised and maximum channel difference amplified 40 times. Repeat the four camera poses above in separate fresh profiles with calm water and a passing crest. All six daylight pairs matched exactly. Both night pairs changed only pixels (391, 227) and (390, 232) by at most 2/255. Draw calls and submitted primitives matched for all eight pairs.

Passed ferry_passenger, ferry_motion_replay, ferry_walk_geometry_stability, ferry_walk_local_geometry, ferry_walk_full_route, ferry_landing_access and ferry_vessel_labels. Both crossings retained at least 0.75 m overhead clearance.
