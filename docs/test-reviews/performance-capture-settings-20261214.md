# Performance capture in Graphics settings — 2026-12-14

The Graphics settings page now starts the existing 30-second performance capture with a button. It shows the CSV filename in the dialog and the full local save path as a tooltip and accessibility description. The button is disabled while recording and becomes available again afterward. The command-line capture uses the same start helper.

The first graphical check found that showing the absolute path in the dialog widened the page and introduced horizontal scrolling. The dialog now shows only `performance-capture.csv`, while retaining the complete path in the tooltip.

Verified with the pinned Godot NG editor and fresh `XDG_DATA_HOME`: `tests/performance_capture_settings.gd` passed button activation, focused gameplay rows, saved CSV, completion, and repeat recording. `tests/settings_localization.gd` passed all seven languages; `tests/graphics_quality.gd` and `tools/check_localizations.sh` passed. A 1280×800 live OpenGL settings capture was inspected after the layout change.

No Windows RTX 4060 capture has been received yet, and this UI change does not establish a frame-rate improvement.

## Launch timing in gameplay captures

The normal splash records five elapsed intervals and their total in the opt-in performance CSV. Starting the capture from settings later reuses the same launch. Direct scene tests bypass the splash and omit the line. The first gameplay interval now has a distinct label. The summary tool prints the launch line and accepts the exported frame_setup_cpu_ms column for segment medians.

Pinned Linux Godot NG Compatibility, isolated profiles seeded with the same local shader cache. Ran tests/equipment_warmup.gd with --capture-performance twice. With --log-city-startup, all five cumulative CSV intervals matched the console milestones within 0.04 ms including rounding, reaching the menu at 17722.96 ms. With console tracing off, the CSV recorded 17832.09 ms and 670.54 ms for the first gameplay interval. Both runs captured eleven intervals and excluded the first from focused statistics. The settings and summary tests also passed headless. These are capture checks, not Windows performance measurements.

## Local cache comparison after crosswalk warmup

Pinned Godot NG a1e61e917 on Linux Renoir, X11 Compatibility. Run tests/equipment_warmup.gd with --capture-performance --capture-menu --log-city-startup in an empty XDG_DATA_HOME, then copy its godot directory to a second isolated profile and repeat. Both tests exited 0 and the CSV launch headers agreed with the respective logs. Of 92 Godot cache files per profile, 91 matched by relative path and SHA-256 after both runs.

| Elapsed ms | Empty profile | Reused profile |
|---|---:|---:|
| Through resource load | 4214.19 | 3824.68 |
| City setup | 10955.32 | 9616.62 |
| Preparation frame | 17243.32 | 435.48 |
| First view | 29328.41 | 602.73 |
| Handoff | 30.67 | 42.92 |
| Total to menu | 61771.91 | 14522.44 |

The preparation frame and first view together account for 45.53 s of the 47.25 s difference. This includes rendering and waiting. Host I/O pressure was high (full avg60 26.31% near the second launch). Neither Mesa nor OS caches were cleared. One pair cannot isolate disk writes from compilation or quantify the marginal cost of the new samples. Compare the experimental deferred writer on these same two intervals before deciding on an engine update. City setup dominates repeat startup.

## Row-aligned images and gameplay segments on current main

An isolated exact-main candidate under `~/.cache/perf-capture-isolate/` adds the opt-in `--capture-images` flag. It retains at most 48 downscaled 480×300 images and saves them as `row-XXXXXX.png` beside a copy of the completed CSV in a dated `user://drive-*` folder. GPU readback affects frame times, so captures with images are for visual correlation rather than performance comparison. The normal CSV remains at `user://performance-capture.csv`, including the existing absolute path reporting in settings.

The CSV now labels `gameplay_segment` after pause, quit or focus interruptions. `frame_ms` spans consecutive main-update starts, and the same row carries the corresponding game update and following draw. The splash supplies launch milestones to a normal menu-launched capture. Direct scene tests omit that line.

Pinned Godot NG `a1e61e917` passed exact-main headless and X11/OpenGL settings tests. The graphical run saved 48 images for data rows 37–84 of an 84-row capture and four images for a repeated four-row capture. Both CSVs had 39 matching header/data columns, segments 1–4, focused rows, `game_update_ms ≤ frame_ms`, and an explicit GPU-readback warning. A normal graphical splash probe populated launch timing. The pinned Linux export built and launched graphically without parse errors; a headless exported WAV-preload failure reproduced on the unchanged baseline and is not an exported-runtime pass. Windows image capture and FPS remain unverified. Cache logs and CSVs remain under `~/.cache/perf-capture-isolate/`.
