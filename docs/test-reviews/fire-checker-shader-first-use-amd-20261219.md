# Fire-checker shader first use — AMD, 2026-12-19

The recurring bakery-route spike at frame 88, world X about −24.0, was narrowed to the parked fire engine's `Locker reflective checker band`. The 2,295,265-byte `SceneShaderGLES3` cache-file write seen under `strace` corresponds to 2,301,952 block-written bytes in the draw-thread counter. The cache file contains the unique uniform names `m_retroreflection_strength`, `m_offset_z`, `m_red` and `m_yellow`, matching `environment/fire_checker.gdshader` used by `scripts/fire_locker.gd`. A temporary local-engine trace showed shader hash `8585c42e1bc6e61773bfde5bfa8512331999b7ff` requesting specialization `26477171` immediately after `Route frame | 88`. The trace code was removed and the local editor rebuilt; the engine worktree is clean.

A separate local copy of the active game changed only the benchmark script for isolation. Hiding the one matching parked mesh by setting its render layers to zero left route checksums and the final PNG identical to the control, while frame 88 changed from 30.51 ms and 2,301,952 written bytes to 16.62 ms and zero. The hidden reflector would be visibly missing when driving beside the fire engine, so this is attribution, not a game candidate.

The next diagnostic preserved the reflector. Before sampling, it temporarily placed the camera close to that mesh, set its layers to one, waited for a draw, then restored camera transform and layers. The traced shader specialization compiled during this warmup rather than at frame 88. With pinned Godot NG `a1e61e917`, X11/OpenGL Compatibility, safe render thread, 96 MiB X3D L3 cluster, evening rain, Performance preset, 100 m view, 75% 3D scale and fixed 60 Hz simulation, four fresh-profile runs in control–warm–warm–control order yielded:

| Measure | Control 1 | Warm 1 | Warm 2 | Control 2 |
| --- | ---: | ---: | ---: | ---: |
| Median frame | 15.57 ms | 15.60 ms | 16.01 ms | 15.62 ms |
| P95 frame | 20.01 ms | 18.60 ms | 21.89 ms | 19.86 ms |
| Frames over 16.67 ms | 26/120 | 18/120 | 32/120 | 19/120 |
| Frame 88 | 28.69 ms | 15.82 ms | 15.18 ms | 30.27 ms |
| Draw-thread writes at frame 88 | 2,301,952 B | 0 B | 0 B | 2,301,952 B |

Both warmups cost 105–111 ms before the measured route. All 480 frames retained focus; player, traffic and tram checksums matched; no runtime errors or warnings were logged. Control PNGs matched each other and warm PNGs matched each other, but the control/warm endpoint differed in 700 pixels, mostly dynamic visual details. A separate dry-night control/warm pair gave 30.53 versus 14.90 ms at frame 88, zero writes in the warm run, and 569 differing endpoint pixels. Visually the dry-night views were intact. The extra pre-route draw can advance visual state or affect capture timing, so pixel equivalence is not proven. Overall median and P95 gains did not repeat reliably.

The trial proves one first-use specialization causes most of this specific spike. It does not justify moving the live camera during startup or changing the material. The next viable design is an offscreen precompile that preserves the live camera and visible reflector, followed by matched graphics and frame-time checks. No game default, engine pin or installed launcher changed. Linux measurements do not establish Windows performance. Private logs, CSVs, images and isolated scripts: `~/.cache/harbortown-shader-trace-amd/` and `~/.cache/harbortown-fire-checker-isolation/`.
