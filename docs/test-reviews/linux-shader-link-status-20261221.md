# GL program status stall attribution — isolated build2, 2026-12-21

Pinned Godot NG build2 `26443087bfe952f18f84f3a1973f9c3bd2ad66eb` and game main `387aa510` were copied into isolated directories. The temporary engine probe times `glLinkProgram` separately from its following `glGetProgramiv(GL_LINK_STATUS)` call, along with shader compilation and cache stages. It runs only with `HARBORTOWN_SHADER_SPANS=1`; neither active repository nor the installed editor was changed.

Two fresh profiles ran the same 600-frame graphical bakery route on AMD Linux/OpenGL Compatibility with a separate render thread, fixed 60 Hz simulation, 960 × 600, evening rain, Performance preset, 100 m view, 0.75 3D scale, 24 m sun shadows, equipment warmup, and VSync off. The second profile was seeded only with the first profile's Godot and Mesa shader caches. Both kept focus for 600/600 frames, matched each frame's player position, draw calls, and primitives, matched player/traffic checksums, and produced byte-identical final PNGs (SHA-256 `4cb86101d896d070362f6d42d57dc39565e1d55e76d25d43579984b98c405a98`).

| Measure | Fresh | Seeded |
| --- | ---: | ---: |
| Median / p95 / p99 | 24.57 / 45.41 / 153.78 ms | 23.08 / 26.52 / 30.44 ms |
| Maximum | 304.63 ms | 40.50 ms |
| Frames over 100 ms | 20 | 0 |

| Frame | Fresh total | `glLinkProgram` calls | `glGetProgramiv` link-status queries | Cache buffer writes | Seeded total |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 160 | 242.39 ms | 0.040 ms | 153.93 ms | 0.46 ms | 33.80 ms |
| 219 | 304.63 ms | 0.049 ms | 209.16 ms | 0.80 ms | 32.90 ms |
| 409 | 241.00 ms | 0.033 ms | 153.74 ms | 0.48 ms | 30.44 ms |

The OpenGL driver defers most first-use program work until the link-status query. File buffer writes are small by comparison. Seeded runs load program binaries and have no corresponding large stall. This is a first-use stutter finding; the near-unchanged median does not show a steady FPS gain. The instrumentation adds logging and changes absolute timing.

Cache-key tracing identified these specific first-use programs in a second fresh 600-frame run:

- Frame 160: `ed5894951eddeb77033bc9c3fd82ec40e3740321` is `environment/mooring_buoy_shell.gdshader`, identified by its unique `shell_color`, `collar_color`, and `band_color` uniforms. A second key `76f3d225...` has no unique material uniforms and remains unidentified.
- Frame 219: `1ead20dd...` and `f3a405b1...` have no unique shader uniforms. Their source materials are not established.
- Frame 409: `d6b4ba827723336a767f4c619b1f8fe14b4147eb` is `environment/drain_cast_iron.gdshader`, identified by `rope_pull` and `rope_contact_height`. A second key `e6e2f84f...` remains unidentified.

For the named buoy and drain shaders, most query time occurred while initializing four color/depth variants of the default specialization key `41943584`; the later spot-lit additive specialization `26477175` cost less. The existing splash warmup calls `sample_shader` for both resources, yet the trace records **zero** occurrences of these exact cache keys before route frame 1. Therefore the concrete candidate is to verify that the existing offscreen samples are actually in view, then prewarm the **live material instances** for the buoy shell and drain casting in that viewport before measurement. Keep the samples offscreen and their render state out of the game world. Accept the candidate only if the exact keys appear before the route, their route-time status stalls disappear, the endpoint PNG remains identical, and matched fresh-profile repeats show the benefit. The two unidentified keys at each spike need separate material attribution before extending that candidate. No prewarm change was made.

Limits: the probe does not time the Mesa internal disk cache; `glGetProgramiv` can include driver synchronization beyond program link; and Linux results do not prove Windows behavior. A later source-specific review should inspect both named materials in the real splash, since a standalone benchmark warmup may differ from normal startup.

Evidence: `/home/yeager/.cache/harbortown-shader-split-600/` and `-warm/` contain `run.log`, `frames.csv`, and `end.png`. The cache-key specialization follow-up is `/home/yeager/.cache/harbortown-shader-spec-600/run.log`. Isolated engine source is `/home/yeager/.cache/godot-ng-shadertrace-build2/drivers/gles3/shader_gles3.cpp`; isolated benchmark timestamp change is `/home/yeager/.cache/driver-roof-audit-387/game/tools/station_frame_times.gd`.
