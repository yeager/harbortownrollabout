# Traffic-slot fleet prototype CPU cost — 2026-12-22

The isolated persistent workspace `/home/yeager/.cache/ht-circulation-persistent` is based on game `351a4007` and contains an unpublished traffic-slot lease prototype. Locked Godot NG build2 ran four seeded headless tests in control/candidate/candidate/control order, each with a fresh absolute XDG profile. All completed without script errors. This is CPU attribution, not graphical FPS or Windows evidence.

Each test called traffic and pedestrian updates 600 times at 0.05 s. The player and camera were held far from the test area. The candidate substituted fleet car 7 into one existing traffic slot and completed its 41.98 m route; both variants retained 11 slots. Traffic trajectories intentionally differ, so this is not identical-world performance parity.

| Run | Traffic median | Pedestrian median | Mean fitted placement |
| --- | ---: | ---: | ---: |
| A1 control | 948 µs | 490 µs | — |
| B1 lease | 1,015 µs | 489 µs | 99.19 µs |
| B2 lease | 994 µs | 480 µs | 96.79 µs |
| A2 control | 917 µs | 481 µs | — |

Paired traffic overhead was 67–77 µs; pedestrian medians differed by -1 µs. Placement timing includes wheel-plane fitting and current spatial/traffic clearance validation, rather than only the roughly 37 µs fitting calculation. A separate regression asserts that the static parked-grid object remains unchanged while the leased car moves and that the live traffic inventory still blocks walking through the car.

Production-path route probes for cars 7/8/9 measured maximum tyre residuals of 0.161/0.185/0.128 mm over 600 steps, with repeated-fit stability and visual-envelope containment. These replace an earlier 82.5 mm support defect. A tight-barrier probe rejected a proposed fitted pose and restored the prior collision state. These narrow tests do not establish safe full-fleet circulation.

Evidence remains in the workspace: `cpu-pair-{A1,B1,B2,A2}.log`, `total-fit.log`, `actual-fit-{7,8,9}.log`, `fleet_support_probe-safe-state.log`, `fleet_fit_rollback-safe-state.log`, and their scripts under `tests/`. Runtime code remains unpublished pending save/failure-path review, graphical/performance checks and broader fleet routes. No FPS gain is claimed.
