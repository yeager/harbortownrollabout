# First-use GLES shader cache writes — AMD, 2026-12-19

Scope correction: these controlled frame probes omitted `--warm-equipment`, whereas the normal splash already schedules `scripts/equipment_warmup.gd`. The frame-88 cold-cache spike is therefore a benchmark-path finding, not proof of a stutter after normal game startup. The [targeted follow-up](fire-checker-shader-first-use-amd-20261219.md#normal-game-startup-already-prewarms-this-shader) verified the existing offscreen warmup and a clean graphical startup.

Pinned Godot NG `a1e61e917` ran the 120-frame bakery junction route in X11/OpenGL Compatibility, safe render thread, evening rain, Performance preset, 100 m view, 75% 3D scale, fixed 60 Hz simulation, no adaptive graphics or radio, and on the 96 MiB L3 cluster. All accepted runs had 120/120 focused frames, matching player/traffic/tram checksums and no runtime error or warning lines.

The Linux draw-thread `/proc/thread-self/io` counter recorded 2,301,952 block-written bytes on frame 88 and zero on adjacent frames. Hiding traffic models kept that exact write count and the frame-88 spike (30.63 versus 29.69 ms). Turning off Mesa's shader cache with `MESA_SHADER_CACHE_DISABLE=true` also kept the exact write count, but raised median frame time from 16.26 to 18.93 ms and frame 88 to 180.16 ms in this one diagnostic run. Neither traffic geometry nor Mesa disk caching accounts for these writes.

An `strace -ff -ttt -yy` diagnostic found a uniquely matching 2,295,265-byte `write()` burst late in the route to a single file under `user://shader_cache/SceneShaderGLES3/…/*.cache`. The block-I/O counter is rounded and recorded 2,301,952 bytes on frame 88. The traced run had substantial syscall overhead and is used only for file attribution, not an FPS comparison. The exact frame-to-syscall timing, shader variant and scene material that first requests it remain unknown.

Keeping the same isolated `XDG_DATA_HOME` and its Godot shader cache for later runs, while removing only the benchmark-generated `preferences.cfg` that the harness rejects, yielded:

| Run | Median | P95 | Over 16.67 ms | Frame 88 | Draw-thread writes |
| --- | ---: | ---: | ---: | ---: | ---: |
| Cold cache | 15.80 ms | 21.27 ms | 28/120 | 29.70 ms | 11,735,040 B |
| Reused cache 1 | 15.83 ms | 17.69 ms | 21/120 | 22.01 ms | 0 B |
| Reused cache 2 | 18.27 ms | 23.11 ms | 89/120 | 24.91 ms | 0 B |

All three end PNGs were byte-identical. Cache reuse removed the shader-file writes and reduced frame 88 in both later runs, but the variable full-route times do not prove a general FPS improvement. No game default, engine pin or launcher changed. First-use shader variant attribution and a controlled startup precompilation trial are the next steps before a production change. These Linux results do not establish Windows performance.

Private logs, CSVs and images: `~/.cache/harbortown-frame88-isolation/{base,hide,cacheoff,reused,strace_marked}/`.

## Godot cache disabled in a separate project copy

An isolated local copy of the active game used `override.cfg` with `rendering/shader_compiler/shader_cache/enabled=false`; the active project and its setting were not changed. The copied project was reimported with pinned Godot NG and run with a fresh XDG profile under the same X3D scenario. No `SceneShaderGLES3` cache files were created and the draw thread recorded zero block writes during the 120-frame route. Its checksum and final PNG matched the cold-cache control, with 120/120 focused frames and no runtime warnings or errors.

| Variant | Median | P95 | Over 16.67 ms | Frame 88 | Draw-thread writes |
| --- | ---: | ---: | ---: | ---: | ---: |
| Normal cold cache | 15.80 ms | 21.27 ms | 28/120 | 29.70 ms | 11,735,040 B |
| Godot cache disabled | 16.53 ms | 20.86 ms | 56/120 | 27.22 ms | 0 B |

The cache-disabled route still compiled shaders on first use and had more slow frames overall. This single comparison gives no reason to disable Godot's cache globally. A repeatable solution must address first-use compilation, not merely suppress its file writes. Private evidence: `~/.cache/harbortown-frame88-isolation/{cacheoff-project,cacheoff-run}/`.

A final isolation seeded only `user://shader_cache/` from the completed cold route into a fresh XDG profile, leaving preferences and other user data absent. This 120/120-focused run had the same checksums and byte-identical final PNG as the cold control, zero draw-thread block writes, 15.81 ms median, 17.87 ms P95, 20/120 frames over 16.67 ms and 21.92 ms at frame 88. This matches the first reused-cache run closely and confirms that shader files alone explain removal of the recurring write bursts. Cache binaries are driver- and engine-specific, so this is not a distributable asset or a Windows result. Private evidence: `~/.cache/harbortown-frame88-isolation/seed-only/`.
