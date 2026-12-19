# Separate render thread on the AMD workstation — 2026-12-19

The older Radeon workstation showed promising frame times with Godot's experimental separate rendering thread but also an AMDGPU context loss. The new AMD workstation has different hardware, so the existing 120-frame bakery route was run locally with pinned Godot NG `a1e61e917` and `--render-thread separate`. The game and graphics defaults were unchanged.

The render callback reported a distinct thread and the route reached a focused X11 start, but the first process aborted with exit code 134 before recording a measured frame. The log first reported `FATAL: Index p_index = 0 is out of bounds (size() = 0)` in `CowData::get`, then a prohibited call to `propagate_notification()` on `/root` from another thread, followed by Godot's signal 4 crash report. A second fresh run of the pinned editor completed 120/120 focused frames with a 20.77 ms median and no logged error. The crash is intermittent; the successful run does not cancel the stability failure or establish a paired FPS gain.

A local symbol-bearing debug build with the same renderer source completed three focused separate-thread routes. One earlier attempt lost focus for all 120 frames and was excluded. A fifth attempt was rejected when two draws completed during one measured interval at frame 41. A direct `frame_post_draw` cleanup hypothesis in the game was tested and reverted because the separate-thread graphical scenario still crashed. The engine and game defaults remain unchanged. Do not enable separate rendering in normal gameplay on this evidence.

Local logs: `~/.cache/harbortown-separate-amd` and `~/.cache/harbortown-separate-debug`. The strict scenario launcher and existing project rules require runtime errors to count as failures even if gameplay startup messages appear. These Linux results do not establish Windows behavior.

A later local editor build from `godot-ng/main` (`b94e81d9b`) used `debug_symbols=yes`, `lto=none`, `accesskit=no` and `disable_path_overrides=no`. Its separate-thread graphical `equipment_warmup` scenario exited 0 with all equipment checks and no remaining warmup viewport. The source between the pinned revision and this build adds workflow documentation and a Wayland activation guard; the build settings and binary still differ from the installed pin. This one clean run does not explain or negate the pinned editor's intermittent crash. Build log: `~/.cache/harbortown-render-debug-build/build.log`.

## Local atlas race investigation

Built a second local editor from the same `godot-ng/main` source without debug symbols. The executable `.text` and `.rodata` sections match the symbol build byte for byte. The symbol build completed a 132-transition vehicle and locale soak; the no-symbol build intermittently crashed. GDB with the matching symbol file showed the render thread reading `CowData<unsigned char>` in `GLES3::TextureStorage::_texture_set_data` while the main thread rasterized a glyph into `TextServerAdvanced`'s atlas image. This is consistent with the asynchronous texture update retaining the mutable atlas image. The backtraces are in `~/.cache/harbortown-render-gdb/short-gdb{1,2}/run.log`.

A locally built engine candidate duplicates the atlas image before queuing it from a different render thread in the four advanced text server texture paths. It builds locally. A private render-only soak completed 40 vehicle and locale transitions and 960 drawn frames with no crash; the regular graphical soak reached 14 transitions before the window failed to regain focus. A private variant requesting focus still failed that focus check at step 20. The render-only soak had 40 focus losses, so it is evidence about the atlas crash, not a fully focused gameplay test. The candidate passed the graphical `equipment_warmup` scenario in both safe and separate rendering modes, including all material checks and no remaining temporary viewport. Its captured menu showed readable text and intact vehicle images and background. Logs and the image are in `~/.cache/harbortown-render-gdb/candidate-*`. The source fix was pushed to `yeager/godot-ng/main` as `a92cc804c2` after a staged and outgoing-history secret scan.

## Fixed-scale frame-time comparison

Four fresh-profile X11 runs used that same local editor, the same seeded shader cache, the bakery driving route, dry night, the Performance preset, a fixed 100 m view and fixed 0.75 render scale. The run order was safe / separate / separate / safe. All 480 measured frames retained focus; every run had the same per-frame route positions and traffic and tram trajectory checksums. The 120-frame medians and p95 values were:

| Render thread | Median frame | P95 frame | Median draws |
| --- | ---: | ---: | ---: |
| Safe 1 | 27.00 ms | 30.48 ms | 9,022 |
| Separate 1 | 20.21 ms | 22.30 ms | 9,018 |
| Separate 2 | 19.78 ms | 21.95 ms | 9,018 |
| Safe 2 | 26.30 ms | 28.37 ms | 9,022 |

The paired median savings were 6.79 and 6.52 ms. Separate was faster in 115/120 frames of the first pair and 120/120 of the second. Rendering counters differ slightly between thread modes because they are sampled on different sides of the asynchronous pipeline. Endpoint images are visually intact and were inspected for both modes; they are not byte-identical. Even the two safe-mode images differ, so pixel equality is not claimed. CSVs, logs and images are in `~/.cache/harbortown-render-gdb/frame-pair/{safe2,separate2,separate3,safe3}`. An earlier pair with adaptive render scaling was excluded from this fixed-settings comparison.

These are local Linux frame times from a source build, not the installed pinned editor or Windows measurements. Safe rendering remains the game default. The lock and packaged export templates remain at `a1e61e917`; updating them requires a separate matched build and verification without making a release.

## Local Linux export templates

Built `template_release` and `template_debug` locally from engine `a92cc804c2` with x86_64, no debug symbols, no LTO, `accesskit=no` and `disable_path_overrides=no`. Both binaries report `4.8.stable.custom_build.a92cc804c`. The release template SHA-256 is `ad76e300c967884406020806ca628d521a3bef81bf6bd1e9f5e52beed1f3c6f8`; the debug template SHA-256 is `7e995efa27cbcce930660dc80d8562769571273d8d74cac376b42edfe128c40d`. The release template passed `tests/weather_transition.gd` headless and `tests/equipment_warmup.gd` graphically with separate rendering. The debug template passed the graphical warmup too. Both warmups reported all equipment checks and zero remaining temporary viewports; the release-template menu capture was visually inspected. Build and test logs are under `~/.cache/harbortown-render-gdb/template-*`.

These are local Linux binaries, not a complete replacement for the pinned Linux, Windows and macOS package set required by `tools/install_godot_engine.py`. No release, installer change, or engine-lock change was made.

## Repeatable atlas regression

Added graphical `tests/render_thread_atlas.gd` to change eight labels across Latin, Greek and Cyrillic glyph ranges for 300 steps. It checks which thread renders and waits for each draw without depending on window focus. Run it with `--render-thread separate --script res://tests/render_thread_atlas.gd -- --expect-separate`, or without the expectation flag in safe mode, using a fresh `XDG_DATA_HOME`. The exact test on the unmodified local `b94e81d9b` editor aborted twice at step 0 with `CowData` index and `propagate_notification()` thread errors, exit 134. The fixed `a92cc804c2` editor passed two separate-thread runs (464 and 465 rendered frames) and a safe-thread run (300 frames). Its locally built Linux release and debug templates passed the separate-thread test with 464 and 466 rendered frames. None logged a runtime error. Logs: `~/.cache/harbortown-render-gdb/atlas-regression`.

This isolates the atlas regression more reliably than the long gameplay soak, whose focus check can fail independently. It does not replace focused driving measurements or Windows testing.
