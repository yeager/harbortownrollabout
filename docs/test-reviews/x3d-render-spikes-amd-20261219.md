# Remaining X3D render-frame spikes — AMD, 2026-12-19

The local 96 MiB L3 launcher substantially improved the bakery route, but did not make every frame fit a 16.67 ms budget. Two attribution runs used the pinned Godot NG `a1e61e917` editor, X11/OpenGL Compatibility, safe render thread, 960 × 600, fixed 60 Hz simulation, evening rain, Performance preset, 100 m view, 75% 3D scale, adaptive graphics off and no radio. Each measured 120 focused frames with matching player path and traffic/tram checksums and no runtime error/warning lines. The first sampled Linux per-thread draw/update counters; the second sampled viewport CPU/GPU timers and engine wall spans. These independent timers overlap and cannot be summed. These runs omitted `--warm-equipment`; the normal splash performs that offscreen warmup, so the cold shader spikes in this report should not be read as normal-startup stutters. [Follow-up attribution](fire-checker-shader-first-use-amd-20261219.md#normal-game-startup-already-prewarms-this-shader).

| Measure | Scheduler run median / P95 | Viewport-timer run median / P95 |
| --- | ---: | ---: |
| Full frame wall | 15.74 / 20.99 ms | 15.53 / 19.55 ms |
| Game update wall | 2.97 / 3.50 ms | 2.94 / 3.56 ms |
| Draw thread running | 8.71 / 12.70 ms | — |
| Draw thread runnable wait | 0.013 / 0.048 ms | — |
| Render-server wall span | 11.13 / 16.23 ms | 11.21 / 15.25 ms |
| Viewport GPU timer | — | 10.29 / 11.60 ms |

The scheduler run had 26/120 frames above 16.67 ms; the timer run had 24/120. In the scheduler run, the draw thread's running-time median was 10.28 ms in the slow subset versus 8.60 ms in the faster subset, while its runnable-wait median was only 0.017 ms. In the timer run, viewport GPU times stayed near 10–11 ms across most frames, whereas the render-server wall span tracked the frame spikes. The viewport timers may describe work submitted on an earlier frame; their per-row correlation is not a causal attribution. The evidence points to CPU-side render submission or synchronization work for the remaining spikes, rather than ordinary game update or sustained GPU saturation.

The high-cost frames recur at fixed route positions across independent runs: frames 16, 45, 53, 72, 88 and 108 stand out repeatedly. Frame 88, near world X −24.0, took roughly 30–32 ms in three prior uninstrumented X3D runs and 29.56 ms in the viewport-timer run. Draws changed only from 9,956 to 9,985 between frames 87 and 88, while the viewport GPU timer stayed near 10 ms. Thus simply counting draw calls does not explain that transition. The exact scene/driver operation is still unproven.

The existing `--warm-route` option rendered 121 camera positions before a separate focused measurement, costing 1,602 ms upfront. It preserved the route checksums but did not remove the fixed frame-88 spike: that frame took 31.52 ms, and the 120-frame sample had 52 frames over 16.67 ms. One earlier warm-route attempt overlapped another graphical process and is excluded. This single clean diagnostic does not establish a general slowdown from warming; it rules out this particular route prepass as a complete fix for the recurring spikes. No game or engine default changed. Linux results do not establish Windows performance.

Private CSVs and logs: `~/.cache/harbortown-x3d-phase-amd/`, `~/.cache/harbortown-x3d-gpu-amd/`, and `~/.cache/harbortown-x3d-warm-amd/run2.log` with `frames2.csv`.
