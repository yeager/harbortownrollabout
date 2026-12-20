# GLES3 material-bind query candidate, AMD, 20 December 2026

The active game and Godot NG source remained unchanged. A detached engine worktree at e3d2808d90 built two otherwise identical Linux editor dev binaries (`opengl3=yes`, `vulkan=no`, safe rendering thread): control and the isolated `query.patch`. The candidate replaces **one** `glBindTexture` call in `bind_uniforms_generic` in `drivers/gles3/storage/material_storage.cpp`; its five canvas/spatial/particle call paths remain covered. It checks actual OpenGL binding after selecting the texture unit for 2D, 2D array, 3D, and cube targets. External textures and unknown targets retain the original bind. Render-target frame marking and filter/repeat updates still run. Because it queries actual context state on every material bind, it is correct regardless of other 236 GLES3 direct bind/active-unit sites or context switches, but it does not reduce API traffic.

The prior same-route diagnostic counted 942,641 material binds across startup, warmup and the drive, 91.16% already equal. This candidate replaces those calls with a similar number of `glGetIntegerv` queries plus unequal binds. Exact candidate query count was not separately instrumented; it follows the source path and is not an FPS result.

Four fresh XDG profiles seeded only the same Godot shader-cache directory. Each ran the same committed game snapshot (308fe90d), dry night bakery 120 focused frames, fixed 60 Hz simulation, 960×600, Performance preset, 100 m view, 75% render scale, X3D cores 0–15, OpenGL Compatibility, warm equipment. Run order was control / query / query / control. All exited 0 with identical per-frame positions, darkness, draw calls, primitives, scale and view; traffic trajectory checksum 1298381367. Timing was on the same dev build configuration and is comparative only.

| Run | Median frame ms | p95 ms | 120-frame sum ms | End PNG SHA-256 prefix |
| --- | ---: | ---: | ---: | --- |
| control 1 | 65.109 | 67.907 | 7838.700 | 4a32c5a216c1eed0 |
| query 1 | 71.113 | 74.440 | 8573.718 | 4a32c5a216c1eed0 |
| query 2 | 68.587 | 70.878 | 8236.834 | 4a32c5a216c1eed0 |
| control 2 | 65.352 | 68.190 | 7861.229 | 4a64c553ee0a5401 |

The first three PNGs are byte-identical. Control 2 differs in eight HUD pixels at x393–500, y580–586 by at most one channel value; its 3D image is the same. The same-image query is slower by 3.2–6.0 ms median. An earlier rainy pair was also slower (69.346 query versus 65.006 ms control), though rain endpoint images differed. Reject the query shortcut. A state cache would have to cover all GLES3 texture mutation and context-switch paths; a local material-only cache is unsound. No engine pin, game default, or public source changed. These local Linux data do not establish Windows performance.

Evidence: `query.patch`, `build.log`, `build-control.log`, `bin/`, and per-run `frames.csv`, `run.log`, `end.png` under this directory.
