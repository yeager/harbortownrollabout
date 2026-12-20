# Native engine candidate check — AMD Linux, 2026-12-20

Godot NG source `0cfbb8ebe` is being built by [native workflow 50654486568](https://github.com/yeager/godot-ng/actions/runs/50654486568) after pinning the macOS Vulkan SDK version with MoltenVK. At this review, the Ubuntu 22.04 Linux debug and release template jobs had succeeded; the editor, Windows and macOS jobs were still running. The game stays pinned to `a1e61e917` with safe rendering.

The downloaded Linux debug and release artifacts both report `4.8.stable_harbortown1.harbortown.0cfbb8ebe` and a maximum `GLIBC_2.35` requirement. Local SHA-256 values are `ca5d932c37965f9c2fa0af0ae6d6c876b3b16c74f7c5e00008e6b29535d9f09b` (debug) and `547eb6ff663fbb88050aacc4b330cfb51f43e93635c9db4aea3d9b6821c63b9e` (release). The debug template passed `tests/weather_transition.gd` headlessly with an isolated XDG profile. Its X11/OpenGL Compatibility `tests/render_thread_atlas.gd` run used the 96 MiB X3D CPU group, verified the separate rendering thread, completed all 300 text updates and 464 drawn frames, and exited zero without a runtime error. The engine still prints its experimental separate-thread warning.

The release template has `disable_path_overrides=yes`, so direct `--path`, `--main-pack`, and source-tree script checks are unavailable. A headless one-frame launch with an existing exported PCK logged `res://main.tscn` missing; the published pinned release binary produced the same error under that command. The one-frame attempt exited during the splash-to-main transition and is excluded. With the candidate template named `harbortown` beside that PCK, an isolated headless `--quit-after 3000 --verbose` run loaded the exported `res://main.tscn`, exited zero and logged no `ERROR` or `SCRIPT ERROR` lines. This verifies local packaged startup of the prior exported game, not current-game behavior or Windows/macOS FPS.

Private downloaded artifacts and logs are under `~/.cache/engine-native-50654486568/`. Native Windows and macOS build results and candidate gameplay/quality gates remain open.

## Native debug-template dry-route comparison

The downloaded `0cfbb8ebe` Linux debug template ran an isolated current-runtime game copy: committed `1750c8b8` archive with `scripts/main.gd` replaced by current committed `b330f112` and only `project.godot` changed to OpenGL global light capacity 64. `git diff 1750c8b8..b330f112` shows no other product-runtime file changes. The accepted X11/OpenGL Compatibility Station A/B/B/A used the 96 MiB X3D CPU group, fixed 60 Hz simulation, Performance preset, 130 m view, 75% 3D scale, dry night, no radio, adaptive graphics off, safe versus separate render thread, 180 measured frames and fresh XDG profiles seeded with the same Godot/Mesa shader caches. The benchmark's one-completed-draw gate passed in every interval. All 720 intervals retained focus, with identical player path and traffic trajectory checksum `2612399225`; CPU pressure averaged 0.00 in each run.

| Run | Render thread | Median frame | P95 frame |
| --- | --- | ---: | ---: |
| A1 | Safe | 15.18 ms | 17.09 ms |
| B1 | Separate | 11.20 ms | 12.57 ms |
| B2 | Separate | 11.52 ms | 13.90 ms |
| A2 | Safe | 15.89 ms | 18.16 ms |

Paired per-frame median savings were 4.00 and 4.22 ms, with 179/180 candidate frames faster in each pair. The safe runs had 9,030 median draw calls and 788,860 primitives; separate runs reported 9,035.5 and 789,135, so submission counters were not exactly equal. Final PNGs were byte-identical within each mode and differed by nine RGB pixels across modes; the road, ambulance, buildings, lights and HUD were visually intact. The small counter difference and dry endpoint do not clear live-rain parity or all rendering quality gates.

An earlier series in the same cache was rejected for this conclusion: its second separate run coincided with 12.73% CPU pressure and heavy I/O pressure, measured 40.15 ms median, and captured the previous keyboard-guide resize position. A later low-pressure series without `--no-radio` measured a similar timing gain but varied in radio-card visibility. The accepted series removed that visual and resource confound. Raw logs, CSVs and images are under `~/.cache/native-cap64-current/{safe5,separate5,separate6,safe6}/`. These measurements are local Linux evidence only; Windows/RTX and macOS FPS remain unmeasured, and no pin or default changes follow.
