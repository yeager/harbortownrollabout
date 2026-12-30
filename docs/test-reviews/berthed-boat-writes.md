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
