# Pedestrian update attribution — 2026-12-27

An isolated AMD Linux instrumentation run used the **older `/home/yeager/Dokument/ChatGPT/Axel spel` checkout** at `038beba7` with pinned Godot NG `26443087b`. The authoritative game checkout is `/home/yeager/Dokument/ChatGPT/Harbortown Rollabout/source`; this run does not establish current-main operation counts. Neither worktree was edited. A 130-update-frame headless drive produced identical player displacement, road and tram traces in clean and instrumented copies, with no script errors.

`_near_parked_vehicle` ran 2,765 times but entered only 357 parked-slot candidates; the existing broad phase rejected all of them. `_foot_height` ran 3,285 times (all road branch), while `_animate_steps` ran 2,860 times (1,950 full poses, 910 offscreen, 260 pushing poses). This route does not justify another parked-footprint scan optimization. The other call counts do not identify a safe, dominant subpath.

Instrumentation and concurrent host load prevent a frame-rate conclusion. No code change was made. The patch, exact traces and logs remain in `/home/yeager/.cache/ht-pedestrian-attribution-20261227/RESULT.md`. Reprofile a focused subpath before making a pedestrian performance edit. Linux counts do not establish Windows performance.

## Direct head tilt

On the active Harbortown Rollabout checkout at 7c671efe, walking actors restored each head part to upright before applying the next tilt. Keep the original basis until the lean ends, the pose is skipped or the delta is zero. Restore the jacket separately before computing shoulder yaw.

Linux headless Godot NG 26443087b, CPUs 0–7 and 16–23, fresh XDG paths per launch. Use tools/update_phase_profile.gd with --drive --samples=960. Extend the drive hash with each walker_data actor's local transform followed by each gait upper_body key's local transform in iteration order, after the update timer. All four runs matched over 98.54 m with 16 vehicles and ten warmup steps included (hash a9199e147e64164bcf2058d5ec58699108633b9d1fda181fecfc07dd80a99ef6).

The separate baseline and candidate processes measured 726 and 754 µs median for pedestrians. To control for changes in host speed, temporarily keep the original advance function alongside the candidate and switch all actors together by frame number modulo four. Reverse the order on a second launch. Each implementation covers 480 samples per run.

| Order (A original, B direct) | Median A/B µs | p95 A/B µs | Total A/B ms |
| --- | --- | --- | --- |
| ABBA | 735 / 726 | 810 / 789 | 357.345 / 352.022 |
| BAAB | 735 / 725 | 796 / 789 | 356.681 / 351.850 |

The paired results support a small CPU saving within the pedestrian update. Separate runs did not establish an end-to-end speedup. No hardware FPS or Windows conclusion follows.

After 300 fixed driving steps, the driving image, four close pedestrian views and traffic trace matched byte for byte in software OpenGL. The gait grip, player gait and quay walker tests passed, including repeated tilt followed by offscreen or zero-delta restoration.

## Combined head transforms

Baseline 273801d1. While leaning, set each head part's basis and position through one local transform. Keep the existing jacket rotation, shoulder swing, pelvis and upright restoration paths. Two preliminary benchmark launches failed to select the comparison function and were discarded. The working harness preloaded the gait script and switched a static flag before each process step.

Pinned Godot NG 26443087b on AMD Linux, isolated profiles, CPUs 0–7 and 16–23. The seeded drive used 10 warmup steps and 960 measured steps at 1/60 s. Each implementation handled 480 calls per run. Time covers the entire pedestrian phase. A is the original, B the combined transform.

| Order | Median A/B µs | p95 A/B µs | Total A/B ms |
| --- | --- | --- | --- |
| ABBA | 734 / 726 | 926 / 907 | 364.496 / 359.829 |
| BAAB | 736.5 / 730 | 834 / 804 | 359.647 / 354.874 |

Both drives covered 98.54 m with matching simulation traces. Separate uninstrumented llvmpipe runs after 300 steps matched the driving view, four pedestrian close-ups and the vehicle trace byte for byte. This is a small Linux CPU saving. Hardware frame rate and Windows performance remain unverified.
Gait grip equivalence, player gait, quay walkers and fitted local portraits passed, including 270 grip states and off-camera recovery.

## Shared portrait motion

Baseline 2a91b0cc. The earlier combined transform change still applied the same tilt, translation and scale to three separate nodes. Selected fixed-hair pedestrians now attach the facial details and hair to Face at identity. Their neutral lips are already in the portrait, so these walkers also skip the invisible smile anchor used by player avatars. This reduces the number of upper-body nodes moved by the gait from 11 to 8. Drivers, avatars, Santa, wheelchair and rollator users keep independent hair and the old hierarchy.

Pinned Godot NG 26443087b on AMD Linux, isolated profiles. The paired headless test on CPUs 8–15 and 24–31 constructed two groups of 12 walkers using the same labels, coordinates and initial phases. Before timing, 400 frames of walking, running, stopping and reversing with intermittent off-camera updates matched the world transforms of each face, hair, eyelid, facial feature, jacket and trouser seat. Each block below timed 300 updates of 12 walkers at 0.021 m per step and 1/60 s. Results are medians of four block means per version in microseconds per group update.

| Order | Independent | Shared | Reduction |
| --- | ---: | ---: | ---: |
| ABBA BAAB | 141.47 | 131.46 | 7.1% |
| BAAB ABBA | 153.04 | 133.98 | 12.5% |

In separate headless processes on CPUs 0–7 and 16–23, the seeded drive used 10 warmup and 960 measured steps. The pedestrian phase median went from 1.736 to 1.536 ms and p95 from 2.426 to 2.351 ms. The two processes experienced different background load, so use the paired test to estimate animation cost. The drive covered 98.54 m with 16 vehicles. The traffic and walker trace included face, hair, eyelid and facial feature world transforms and matched exactly (`5645ed8722902b7d6d8eb07670a63fd10f5fb16d0b1e46acc7004782398a71cf`). The four-car tram trace also matched.

After 300 fixed driving steps, Linux Compatibility with llvmpipe produced identical RGB pixels in the driving view and seven close-ups of the child, parent, jogger, walking neighbour, park visitor, pushchair user and first quay resident. The permanent grip test checks 240 paired portrait poses, including off-camera recovery. These measurements establish CPU savings in the walking solver. They do not measure hardware FPS or Windows performance.
