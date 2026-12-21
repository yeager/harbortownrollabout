# Current-main Bakery baseline on AMD — 22 December 2026

The game source was archived from `main` at `b8a0778fb7f76c85023e611e032c226a25fd8af2` into `/home/yeager/.cache/hb-current-bakery-20261222/project`. Pinned Godot NG build2 `26443087bfe952f18f84f3a1973f9c3bd2ad66eb` imported it under fresh, absolute `XDG_DATA_HOME`, `XDG_CONFIG_HOME`, and `XDG_CACHE_HOME` directories. The active game checkout was untouched.

A headless Weston 16.0.0 GL kiosk compositor with Xwayland ran at 960 × 600. `WESTON_DATA_DIR` was `/home/yeager/.local/opt/harbortown-weston/usr/share/weston`. The compositor and game ran in the same shell session so the compositor stayed alive. The game used its X11 OpenGL compatibility renderer, AMD Mesa, VSync off, and this route command:

```sh
godot-4.8 --path /home/yeager/.cache/hb-current-bakery-20261222/project --display-driver x11 --rendering-method gl_compatibility --rendering-driver opengl3 --fixed-fps 60 --script res://tools/station_frame_times.gd -- --bakery --drive --frames=120 --performance-settings --view-100 --scale-3d-75 --short-sun-shadows --no-adaptive-graphics --warm-equipment --no-radio --require-focus --csv=/home/yeager/.cache/hb-current-bakery-20261222/run/frames.csv
```

All 120 frames retained focus at 960 × 600. The player path checksum was `2959828472`, ending at `(-19.55969, 2.671767)`; traffic trajectory checksum was `3535524723`. Both match the earlier `7ff3ea6a` control. Median frame time was 22.80 ms, p95 26.77 ms, maximum 33.02 ms; no frame exceeded the 30 FPS budget. Median game update CPU wall time was 5.37 ms, median draw calls 9,569, and median primitives 1,327,780. The route used 100 m view range, 0.75 3D scale and 24 m sun shadow range.

Raw evidence: `/home/yeager/.cache/hb-current-bakery-20261222/run/{frames.csv,run.log,weston.log}`. This single Linux AMD control establishes a current-main comparison point. It is not a paired performance result, and differences from the older control include intervening model changes and run variation. It does not establish Windows or macOS frame rate.
