# GLES3 uniform lookup fast path — AMD, 2026-12-19

The local Godot NG GLES3 shader wrapper resolves a version RID, variant and specialization map for every uniform upload. A cache-only diagnostic engine counted 13,947,157 `SceneShaderGLES3` uniform lookups on a 120-frame bakery drive; all matched the currently bound shader tuple. A reversible local engine patch bypassed the repeated lookups only for that exact tuple, retaining the existing path otherwise. The patch also excludes queued-program fallback and invalidates the pointer before a shader version is replaced or freed. The game's pinned engine and default were not changed.

Both editor binaries were built locally from the same fork source code and options (`accesskit=no`, `debug_symbols=no`, `lto=none`, NVIDIA SDK configured). The source revision changed only documentation since the baseline binary. Four safe-thread OpenGL Compatibility runs per condition used the X3D 96 MiB L3 cluster, fresh user data with the same seeded Godot shader cache, the existing equipment warmup, evening rain, 960 × 600, fixed 60 Hz simulation, Performance preset, 75% 3D scale, adaptive graphics off, no radio and 120 focused bakery driving frames. All eight runs exited without warnings/errors, draw-thread cache writes, or mismatched player/traffic/tram checksums. Per-frame draw and primitive counters were identical across modes within each condition.

| View | Baseline 1 | Candidate 1 | Candidate 2 | Baseline 2 |
| --- | ---: | ---: | ---: | ---: |
| 100 m median frame (ms) | 16.992 | 16.665 | 17.526 | 16.666 |
| 100 m median render setup CPU (ms) | 5.668 | 5.362 | 5.928 | 5.190 |
| 100 m p95 frame (ms) | 20.265 | 17.530 | 19.306 | 18.196 |
| 130 m median frame (ms) | 18.407 | 18.824 | 18.374 | 18.212 |
| 130 m median render setup CPU (ms) | 5.950 | 6.199 | 5.960 | 5.856 |
| 130 m p95 frame (ms) | 21.569 | 27.715 | 20.580 | 19.571 |

The 100 m candidate helped in the first pair and hurt in the second. The 130 m view removes the 60 Hz floor for nearly all frames and submits 10,602 median draws instead of 9,063. It still showed candidates slower than their adjacent controls by 0.417 and 0.162 ms median. The final control and candidate images were visually inspected: vehicle, buildings, lights and HUD remained intact, while dynamic rain differed. Thus a perfect lookup hit rate does not establish a frame-rate gain, and the engine patch is not published. The experimental editor is retained only in the private cache; the active engine editor was rebuilt from clean source. These Linux results do not establish Windows performance.

Private binaries, patches, logs, CSVs and images: `~/.cache/harbortown-gles-uniform-fastpath/`. The isolated patches are `uniform-diagnostic.patch` and `uniform-fastpath.patch`; `run_abba.sh` and `run_heavy_abba.sh` reproduce the two comparisons.
