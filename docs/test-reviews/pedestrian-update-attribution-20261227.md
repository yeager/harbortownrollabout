# Pedestrian update attribution — 2026-12-27

An isolated AMD Linux instrumentation run used the **older `/home/yeager/Dokument/ChatGPT/Axel spel` checkout** at `038beba7` with pinned Godot NG `26443087b`. The authoritative game checkout is `/home/yeager/Dokument/ChatGPT/Harbortown Rollabout/source`; this run does not establish current-main operation counts. Neither worktree was edited. A 130-update-frame headless drive produced identical player displacement, road and tram traces in clean and instrumented copies, with no script errors.

`_near_parked_vehicle` ran 2,765 times but entered only 357 parked-slot candidates; the existing broad phase rejected all of them. `_foot_height` ran 3,285 times (all road branch), while `_animate_steps` ran 2,860 times (1,950 full poses, 910 offscreen, 260 pushing poses). This route does not justify another parked-footprint scan optimization. The other call counts do not identify a safe, dominant subpath.

Instrumentation and concurrent host load prevent a frame-rate conclusion. No code change was made. The patch, exact traces and logs remain in `/home/yeager/.cache/ht-pedestrian-attribution-20261227/RESULT.md`. Reprofile a focused subpath before making a pedestrian performance edit. Linux counts do not establish Windows performance.
