# Isolated shader stall diagnostic — 2026-12-21

The pinned Godot NG build2 `26443087b` handles Compatibility shader first use in `drivers/gles3/shader_gles3.cpp`: `_initialize_version` tries `_load_from_cache`, otherwise compiles each variant through `glCompileShader` and `glLinkProgram`, then `_save_to_cache` obtains GL program binaries and writes them. This path makes a new `.cache` file a useful first-use marker, but file writes alone cannot separate GL compile/link from `glGetProgramBinary` or other renderer work. Earlier project reports identified the fire locker checker at a bakery spike and a separate driver-material first-use spike. The normal splash already warms some of those materials.

A local `git archive` of game main `387aa510` ran on the installed pinned editor, without changing either active project. I traced `openat`, `write`, and `pwrite64` syscalls in every thread using `strace -ff -ttt -T`, together with the benchmark's `--trace-route-frames`. Two fresh absolute XDG profiles ran the same 90-frame bakery drive with separate render thread, fixed 60 Hz simulation, 960 × 600, evening rain, Performance preset, 100 m view, 0.75 3D scale, 24 m sun shadows, equipment warmup, and VSync off. The second profile was seeded only with the first run's Godot and Mesa shader caches. Both completed 90 focused frames, with identical per-frame world positions, draw calls, primitives, player and traffic checksums. These traced times are diagnostic, not comparable to the untraced 600-frame benchmark.

| Measure | Fresh cache | Seeded cache |
| --- | ---: | ---: |
| Median | 26.85 ms | 28.70 ms |
| p95 | 48.13 ms | 32.01 ms |
| Maximum | 201.10 ms | 43.66 ms |
| Frames over 33.33 ms | 8 | 4 |
| Frame 72 | 81.28 ms | 31.73 ms |
| Frame 89 | 201.10 ms | 38.83 ms |

The fresh trace associates cache-file creations with measured frames 16, 27, 53, 61, 72, and 89. The seeded trace reads existing cache files at 72 and 89, with no route-time cache creations. Frame 89 creates `SceneShaderGLES3/8585c42e1bc6e61773bfde5bfa8512331999b7ff.cache`, the fire checker hash identified in the earlier focused report. Its failed cache open occurs at Unix time 1797827293.805176; the first create follows at 1797827293.937759, about 133 ms later. The observed `openat` calls take microseconds, and representative bulk `write` calls take tens of microseconds; the disk syscalls themselves do not explain the 201 ms frame. The interval can include shader compile/link, binary retrieval, and other render-thread work. Frame 72 similarly opens a missing `5f59e5be...cache` before creating it. The seeded run reads both files and has much shorter corresponding frames.

This establishes a first-use shader/cache-path association in the traced 90-frame route and rules out slow `openat`/`write` syscalls as the main measured delay there. It does not prove which GL operation dominates, and 90-frame sampling changes the path increment relative to the 600-frame drive. Tracing itself perturbs timing; a single pair cannot establish steady FPS or Windows performance.

Next minimal instrumentation: in an **isolated engine build**, guard a per-thread trace behind an environment variable around `_load_from_cache`, the vertex and fragment `glCompileShader` calls, `glLinkProgram`, `glProgramBinary`, `glGetProgramBinary`, and the file write phase. Log monotonic start/end times, shader name/hash, specialization key, and render thread ID. Align with the benchmark's route-frame markers; repeat fresh and seeded profiles on the exact 600-frame path. Keep tracing disabled in the shipping build. No engine source or product change was made for this diagnostic.

Evidence: `/home/yeager/.cache/harbortown-shader-diagnostic-387/` and its `-warm/` counterpart contain `run.log`, `frames.csv`, and per-thread `strace.*` files. The temporary game archive is `/home/yeager/.cache/driver-roof-audit-387/game/`.
