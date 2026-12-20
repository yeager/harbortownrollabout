# Cache-only completed-draw rain capture on AMD X3D

Clean pushed game main `76e3682d` was archived into `~/.cache/harbortown-rain-sync-current/game`; only cache copies of the benchmark fixture, `scripts/city_weather.gd` and `environment/foliage.gdshader` were changed. Godot NG editor built from exact local engine main `e3d2808d90` was used, not the game's pinned editor. Rain and snow emitters used fixed seed 1234567; two foliage wind `TIME` terms were frozen. The active game, engine, pin and defaults were untouched.

A cache-only route probe ran the same 120-frame evening-rain bakery configuration with X11/OpenGL Compatibility, X3D affinity and safe versus separate rendering. At route frame 45 it saved the live PNG, set rain `speed_scale=0`, stopped the game's process/physics callbacks and captured five further PNGs after successive `RenderingServer.frame_post_draw` signals. Both processes exited 0 with focus retained; separate mode emitted its existing experimental warning. The live frame-45 images were pixel-identical and each mode had counted 76 completed draws, with rain emitting and the same seed.

| Capture | Safe/separate changed pixels | Safe `Engine.get_frames_drawn()` | Separate `Engine.get_frames_drawn()` |
| --- | ---: | ---: | ---: |
| live at frame 45 | 0 | 80 | 80 |
| frozen hold 0 | 523 | 80 | 80 |
| hold 1 | 0 | 81 | 82 |
| hold 2 | 508 | 82 | 82 |
| hold 3 | 0 | 83 | 84 |
| hold 4 | 498 | 84 | 84 |

The `frame_post_draw` callback counter advanced from 77 through 81 in both modes. Within the separate mode, holds 1 and 2 were byte-identical; holds 3 and 4 were byte-identical. Safe-mode consecutive holds changed by 493–530 pixels. Safe and separate holds 1 and 3 matched pixel for pixel despite different reported engine-drawn counts. This repeated exact cross-mode convergence, interleaved with stale PNGs, identifies asynchronous readback/capture scheduling in the first frozen pair. It does not explain the earlier continuously moving rain differences or the separate frame-60 lighting transient. `GPUParticles3D.speed_scale=0` may still leave one queued particle update and the renderer can retain pending frames. Frame-post-draw signals, `Engine.get_frames_drawn()` and `Viewport.get_texture().get_image()` are not synchronized to the same displayed frame here.

A stronger follow-up would stamp an on-screen frame-ID marker during scene submission, then capture with the renderer's completed frame ID and compare only equal IDs. Do this in cache with safe and separate modes before changing game or engine code. None of these captures measure FPS or validate Windows/macOS. Raw logs and PNGs are under this cache directory's `safe/` and `separate/`.

## Every-second-post-draw repeat

A second pair used fresh profiles and the same frame-45 freeze, but saved only after hold callbacks 1, 3, 5, 7 and 9. Both runs exited 0 and counted 76 completed draws before freeze, 86 after. The safe `Engine.get_frames_drawn()` values at saved captures were 81/83/85/87/89; separate mode reported 82/84/86/88/90. All five cross-mode PNG comparisons differed in the same **5,050 baseline pixels**, including the pre-freeze live PNG. The per-channel image delta from each run's own live PNG was **byte-identical across modes at every saved capture** (zero delta-difference pixels at all five). The successive within-mode differences were 635/612/640/684 pixels in both modes. An amplified difference image (`static-diff-amplified.png`) shows the 5,050 pre-freeze pixels are **rain streaks**, not static scene pixels. Thus the second pair started frame 45 with different rain-particle positions despite matching seed, completed-draw counter and engine-drawn counter. Freezing retained that baseline difference while subsequent incremental visual changes matched at every-second-draw sampling. The first pair's alternating stale PNGs demonstrate a readback scheduling artifact; the second pair separately confirms a real initial rain-phase mismatch at this route frame. These results do not prove live-rain parity or identify why phase differed before frame 45. Logs and PNGs: `safe2/`, `separate2/`.
