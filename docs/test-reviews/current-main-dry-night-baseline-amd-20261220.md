# Current-main dry-night baseline — AMD Linux, 2026-12-20

An isolated `git archive` of game main `df96dcdc` was imported and profiled with the locked Godot NG `a1e61e917` editor. The 180-frame Station drive used X11/OpenGL Compatibility, 960×600, fixed 60 Hz simulation, Performance preset, 130 m view, 0.75 3D scale, dry night, 24 m sun shadows, no adaptive graphics, a warmed route, CPU affinity 0–15, and fresh absolute XDG data/config/cache paths. It exited 0 with 180/180 focus and traffic trajectory checksum `2612399225`.

Median frame time was **27.34 ms** (p95 29.56 ms); game update median was 5.40 ms; root viewport CPU/GPU medians were 8.52/7.82 ms. This is a current baseline, not a paired improvement claim. The earlier 26.846 ms profile used older game source and different warmup state, so its difference cannot establish a regression. The separate-render candidate's paired rainy Bakery result is also a different route and engine and cannot be compared directly with this baseline. Windows/RTX frame rate remains unmeasured.

Evidence: `/home/yeager/.cache/current-main-profile/{import.log,night.log,night.csv}` and the exact archived project under `game/`. The active dirty worktree was excluded.
