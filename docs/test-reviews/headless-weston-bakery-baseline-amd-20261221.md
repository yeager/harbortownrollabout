# Headless Weston Bakery baseline on AMD — 21 December 2026

The game source was archived from main `7ff3ea6a` to `/home/yeager/.cache/harbortown-main-7ff3ea6a`. Pinned Godot NG build2 `26443087b` imported the archive under a fresh absolute XDG profile. No active game files were changed.

A direct X11 run lost focus to another live game window and was rejected by the benchmark. A nested Weston X11 window kept focus but changed the requested 960 × 600 resolution to 1280 × 800. At 960 × 600, that nested setup produced 48 of 120 frame times above 900 ms. These runs are excluded from FPS comparisons. A second direct run lost three samples during focus transition; a third lost all 120. The other game window was restored after the direct tests.

The usable route ran Weston 16.0.0 with `-B headless --renderer=gl --shell=kiosk --xwayland --width=960 --height=600` and `WESTON_DATA_DIR=/home/yeager/.local/opt/harbortown-weston/usr/share/weston`. The child used `godot-4.8 --display-driver x11 --rendering-method gl_compatibility --rendering-driver opengl3 --fixed-fps 60 --script res://tools/station_frame_times.gd -- --bakery --drive --frames=120 --performance-settings --view-100 --scale-3d-75 --short-sun-shadows --no-adaptive-graphics --warm-equipment --no-radio --require-focus --csv=<absolute path>`. The editor binary reported AMD Mesa OpenGL, with the separate render thread active. The run used fresh absolute XDG config, data and cache paths.

All 120 frames retained focus at 960 × 600; the route ended at (-19.55969, 2.671767), player checksum 2959828472, traffic trajectory checksum 3535524723. Median frame time was 21.908 ms and p95 was 24.183 ms; maximum was 26.06 ms, with zero frames above 900 ms. Median draws were 9,569 and median primitives 1,327,780. Raw logs and CSV: `/home/yeager/.cache/hb-headless/{run.log,frames.csv,weston.log}`.

This is one Linux AMD control run, not a paired improvement or Windows/macOS result. The source predates the later Trionn, Venue and skid-steer model commits. A performance candidate needs a matching current-main control and candidate with warmed caches, equivalent focus, route checksums, and graphical review before publication.
