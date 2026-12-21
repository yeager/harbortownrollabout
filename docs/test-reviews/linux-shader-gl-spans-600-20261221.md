# Isolated GL shader timing on the 600-frame bakery route

Source: game `387aa510` extracted into `/home/yeager/.cache/driver-roof-audit-387/game/`; pinned Godot NG build2 `26443087bfe952f18f84f3a1973f9c3bd2ad66eb` copied to `/home/yeager/.cache/godot-ng-shadertrace-build2/`. Only those isolated copies were edited. `HARBORTOWN_SHADER_SPANS=1` enables temporary microsecond spans in `drivers/gles3/shader_gles3.cpp`; the installed editor and active engine/game repositories were untouched.

The engine probe brackets vertex and fragment `glCompileShader` plus status queries, `glLinkProgram` plus status query, `glProgramBinary` plus status query, `glGetProgramBinary`, cache open/create, and `FileAccess::store_buffer`. The isolated game benchmark prints an epoch timestamp at each route frame. Timings are CPU wall time on the rendering thread; a stage can include GL driver synchronization. The trace emits text and changes measured times, so it is for attribution, not shipping FPS comparison.

Two fresh absolute XDG profiles ran X11/OpenGL Compatibility, separate render thread, fixed 60 Hz simulation, 960 × 600, evening rain, Performance preset, 100 m view, 0.75 3D scale, 24 m sun shadows, equipment warmup, VSync off, and 600 focused bakery driving frames. The second profile received only the first run's Godot and Mesa shader caches. Player positions, per-frame draw calls and primitives, player checksum `3378601536`, and traffic trajectory checksum `1327399636` matched. No frame lost focus.

| Measure | Fresh shader caches | Seeded shader caches |
| --- | ---: | ---: |
| Median frame | 22.82 ms | 22.64 ms |
| p95 / p99 | 41.46 / 147.89 ms | 25.34 / 29.46 ms |
| Maximum | 252.98 ms | 39.05 ms |
| Frames over 33.33 ms | 52 | 3 |
| Frames over 100 ms | 20 | 0 |

Every one of the 20 fresh-run frames over 100 ms contained timed link work. Across those 20 frames the median summed `glLinkProgram` plus status time was 78.26 ms, versus 0.24 ms median summed cache buffer write time. Across all 600 fresh frames, link plus status totaled 2183.7 ms, vertex/fragment compile plus status 652.9 ms, `glGetProgramBinary` 115.1 ms, and cache buffer writes 12.9 ms. These are accumulated stage times, not additive frame-time components when render work overlaps other threads.

| Frame | Fresh total | Fresh link + status | Fresh compile + status | Fresh binary retrieval | Fresh cache buffer write | Seeded total |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 160 | 228.54 ms | 144.30 ms | 43.84 ms | 4.06 ms | 0.44 ms | 30.87 ms |
| 219 | 252.98 ms | 175.33 ms | 38.60 ms | 4.60 ms | 0.49 ms | 33.87 ms |
| 409 | 227.74 ms | 147.15 ms | 41.59 ms | 3.89 ms | 0.41 ms | 31.56 ms |

The seeded run loaded cached GL binaries at these frames. It had no route-time cache misses and one cache create after a specialization update at frame 216; that frame reached 39.05 ms. The result narrows the dominant first-run stalls to GL program linking/status and associated compile work, rather than file write latency. It does not show whether `glLinkProgram` itself or its following `glGetProgramiv` synchronization dominates; those calls share one span. The cache probe also omits Mesa's internal cache operations. The two profiles ran sequentially, so driver/host state may differ. No exact screenshot was saved in this diagnostic pair, although the prior uninstrumented matched 600-frame pair had byte-identical final PNGs. Linux data cannot establish Windows behavior.

The justified next step is a narrower isolated trace splitting `glLinkProgram` from `glGetProgramiv`, then testing a small, visually safe prewarm or material-specific change for the recurring first-use programs. Compare fresh and seeded full-route runs and preserve final image checks. A steady FPS optimization would require separate warm-cache A/B measurements; the median barely changed here.

Evidence: `run.log` and `frames.csv` in `/home/yeager/.cache/harbortown-shader-spans-600/` and `-warm/`. The isolated engine patch is in `/home/yeager/.cache/godot-ng-shadertrace-build2/drivers/gles3/shader_gles3.cpp`; the timestamp-only benchmark patch is in `/home/yeager/.cache/driver-roof-audit-387/game/tools/station_frame_times.gd`.
