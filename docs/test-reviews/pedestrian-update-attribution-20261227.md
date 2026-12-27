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
