# Renderer comparison and remaining driving cost — 2026-12-12

## Outcome

Do not change the default renderer or OpenGL light limit from these measurements. Forward+ improves the measured held views locally, but repeated normal-driving captures vary and do **not** establish a stable speedup. Both modes remain too slow in this local exercise. The Windows RTX 4060 issue and intermittent blue-surface report remain unresolved.

The investigation uses source `35ebde494` before the small capture-column extension described below. Game geometry, rendering defaults and published 0.3.1 artifacts are unchanged. Experiments for parked geometry, pumps, mall materials and tram seats are off throughout.

## Controlled held views

Godot 4.8 RC 2 / actual Radeon Renoir, 960 × 600 borderless window, fixed daylight/dry, original geometry, 3D scale 1, bilinear scaling, mesh LOD threshold 1, anisotropy enum 2, MSAA/post-AA/TAA off, occlusion off, sun shadows on with 45 m range. Glow, SSAO, SSIL, SSR and SDFGI are explicitly off. The actual renderer is asserted to prevent treating a fallback as the requested mode. Forward+ uses Vulkan/RADV; Compatibility uses OpenGL/radeonsi. Internal renderer behavior and shading still differ; matching selected controls does not make the renderers pixel-equivalent.

Two fuel-station camera views use four blocks each, with 60 settling frames and 80 samples per block. The main callback is stopped and time scale is zero. All four blocks retain the same normal geometry; the inherited CSV `batched` label is unused here. Each of four separate invocations completed 640/640 focused samples and clean exit: 2,560 held samples total. Process order was Forward+, GL/32, GL/8, Forward+ repeat. This is not a randomized or fully balanced cross-process trial. CPU/GPU clocks, background activity and compilation caches are not held constant.

| Run | Overview median ms | Close-view median ms | Overview / close calls |
| --- | ---: | ---: | ---: |
| Forward+ | 26.448 | 38.116 | 13141 / 19089 |
| Compatibility, existing limit 32 | 36.080 | 56.520 | 15828 / 24377 |
| Compatibility, diagnostic limit 8 | 34.672 | 49.639 | 15828 / 24377 |
| Forward+ repeat | 27.617 | 40.590 | 13141 / 19089 |

Primitive totals match all four runs: 1,313,782 and 2,453,048. Forward+ CPU-render medians were 16.089 / 23.740 ms initially and 16.239 / 24.420 ms in the repeat; GPU medians were 11.470 / 13.512 and 14.309 / 22.547 ms. GL/32 CPU-render medians were 33.315 / 54.005 ms, GPU 31.829 / 51.731 ms. Held engine setup medians stayed below 0.2 ms across these runs. These are different timer scopes, not independent pieces to add to frame wall time.

Forward+ overview block medians were 25.804 / 27.196 / 26.559 / 26.675 ms; its repeat 26.473 / 26.192 / 28.157 / 28.005 ms. Close-view values were 39.154 / 37.460 / 37.873 / 40.105, then 40.928 / 40.919 / 39.400 / 40.245 ms. GL/32 overview values were 35.674 / 35.974 / 36.229 / 36.519; close values drifted 61.584 / 58.971 / 54.336 / 54.025 ms. The local held-view direction supports trying the other API, but does not establish a portable speedup.

The light-limit trial uses a cache-only project file with exactly `limits/opengl/max_lights_per_object=32` changed to `8`, linked to the same runtime assets/scripts/imports. The production project file is unchanged. The configured value is asserted after startup. GL/8 block medians were 34.058 / 35.408 / 36.745 / 30.290 and 53.334 / 49.481 / 48.442 / 48.755 ms. Both held comparison images versus GL/32 were pixel-identical, but the timing drift and missing night/blue-light checks prevent attributing a reliable gain or reducing the default limit. A daylight match does not prove equivalent multi-light behavior at night.

The Forward+ and GL overview images, Forward+ repeat close-up and both live final views were inspected. Their shading/tonal differences are visible. No broad blue opaque covering appears in these selected final frames; they do not reproduce or disprove an intermittent Windows defect.

## Normal driving changes the conclusion

A separate harness leaves the real main callback, actors, traffic, audio and HUD running and uses ordinary throttle/brake actions along x ≈ −209 to −189, z = −42. It releases the brake once stopped before reversing. Both invocations use fresh saves and the controlled rendering settings above. The capture records 30 seconds after the initial gameplay interval. No batch candidate is active, no tow reset replaces driving, and both invocations exit cleanly.

| Metric | Forward+ | Compatibility / 32 |
| --- | ---: | ---: |
| Focused post-entry intervals | 298 / 298 | 271 / 271 |
| Moving adjacent intervals | 271 / 297 | 268 / 270 |
| Median frame ms | 100.015 | 87.895 |
| p95 / p99 ms | 110.220 / 118.211 | 115.344 / 433.782 |
| Maximum post-entry ms | 133.021 | 4401.486 |
| Entry interval ms, excluded | 236.549 | 28631.937 |
| Main game callback median ms | 9.712 | 8.369 |
| Viewport CPU-render median ms | 40.130 | 57.579 |
| Viewport GPU-render median ms | 32.123 | 56.143 |
| Draw-call median | 22396 | 24369 |
| Primitive median | 2724549 | 2719514 |

Both captures report actual 960 × 600, scale 1, camera range 220 m, LOD threshold 1, 45 m sun range, V-Sync/frame cap off and occlusion off. NPC trajectories are not reset to identical wall-time states across different renderers. A car behind the ambulance eventually constrains reversing; this is a short road exercise, not a city-wide route. Final viewpoints differ slightly and are not pixel-comparison pairs.

The 4,401 ms GL interval records 9.380 ms in the main callback and about 58 ms in each viewport render timer. No pipeline counter increase is recorded during the GL post-entry capture; Forward+ records two specialization increases. This does not rule out driver compilation, scheduling, I/O or uninstrumented engine work. It also does not assign the missing wall time to a particular subsystem. Held scenes alone are insufficient to predict ordinary-driving performance. Keep renderer choice user-selectable and investigate native scene/update/synchronization and host pressure directly.

## Additional capture instrumentation

The optional development capture now appends `frame_setup_cpu_ms` from RenderingServer and `physics_process_ms` from the last reported physics monitor. The summary tool prints them on slow rows when present and still accepts earlier CSVs. Only the opt-in capture node performs these reads; ordinary gameplay defaults are unchanged. Engine monitor availability/update cadence varies by build, and the physics value is one reported physics frame rather than the sum of all catch-up ticks in a gameplay interval. Zero alone is not proof of no cost. These snapshots must not be added to wall time or treated as complete attribution.

The extended source capture completed another actual 30-second drive with a clean exit and 382/382 focused post-entry intervals. Every row has all 36 columns; both new fields are finite and nonnegative. Median frame time was 77.654 ms (p95 86.636, p99 100.537, maximum 113.521); entry was 165.736 ms. Median viewport CPU/GPU times were 30.422 / 16.024 ms, main update 7.345 ms, setup CPU **13.418 ms**, and last reported physics frame **0.143 ms**. Calls/primitives medians were 22,385.5 / 2,720,266.

This repeat is faster than the first Forward+ drive despite the extra diagnostic reads. No optimization was made between them, so the change is evidence of run-to-run variability, not a gain caused by the capture change. Setup time is substantial compared with the under-0.2-ms held samples, while the reported physics frame is small. Views and processing states differ between held and live runs; this does not isolate transform propagation as the cause. Native scene preparation/update and synchronization need direct profiling. The summary tool successfully parsed both old 34-column captures and the new 36-column output and printed the additional values for slow frames. No localization catalogs changed.

## References and evidence

Primary references: [Godot renderer overview](https://docs.godotengine.org/en/latest/tutorials/rendering/renderers.html), [OpenGL per-object light limit](https://docs.godotengine.org/en/latest/classes/class_projectsettings.html#class-projectsettings-property-rendering-limits-opengl-max-lights-per-object), [CPU rendering setup metric](https://docs.godotengine.org/en/latest/classes/class_renderingserver.html#class-renderingserver-method-get-frame-setup-time-cpu), [Performance monitors](https://docs.godotengine.org/en/latest/classes/class_performance.html). Latest documentation may describe unreleased features; API calls and settings above were exercised in the actual 4.8 RC 2 executable.

Under `~/.cache/harbortown-tests/`:

- `renderer-controlled-profile.gd`, `renderer-light8-controlled-profile.gd`; four corresponding `renderer-{forward,gl,gl-light8,forward-repeat}-controlled.log` files and `renderer-*-controlled-20261212/{paired.csv,summary.json,snapshot-*.png}`. Reproduction requires the expected-renderer argument and an absolute output directory through the isolated graphical launcher.
- `render-light8-project-20261212/{project.godot,diagnostic-manifest.json}` records the sole configuration change; runtime resources are local symlinks.
- `live-renderer-controlled-profile.gd`, `live-renderer-{forward,gl}-controlled.log` and `live-renderer-{forward,gl}-controlled-20261212/{performance-capture.csv,summary.json,final-view.png}` retain normal-drive evidence. Add `--capture-performance` and the matching `--expected-renderer` argument.

The extended source validation uses `live-renderer-forward-setup-controlled.log` and `live-renderer-forward-setup-controlled-20261212/{performance-capture.csv,summary.json,final-view.png}` with the same live harness.

The diagnostic eight-light project is not packaged or enabled in the game. Mobile renderer, normal night/weather driving, Windows/NVIDIA and controlled resource-pressure traces remain open.
