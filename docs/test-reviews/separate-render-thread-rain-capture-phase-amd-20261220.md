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

The submitted-frame marker follow-up appears below. It distinguishes scene-frame lag from GPU particle-state differences, although it does not expose the particle renderer's internal simulation step. None of these captures measure FPS or validate Windows/macOS. Raw logs and PNGs are under this cache directory's `safe/` and `separate/`.

## Every-second-post-draw repeat

A second pair used fresh profiles and the same frame-45 freeze, but saved only after hold callbacks 1, 3, 5, 7 and 9. Both runs exited 0 and counted 76 completed draws before freeze, 86 after. The safe `Engine.get_frames_drawn()` values at saved captures were 81/83/85/87/89; separate mode reported 82/84/86/88/90. All five cross-mode PNG comparisons differed in the same **5,050 rain-streak pixels**, including the pre-freeze live PNG. The per-channel image delta from each run's own live PNG was **byte-identical across modes at every saved capture** (zero delta-difference pixels at all five). The successive within-mode differences were 635/612/640/684 pixels in both modes. An amplified difference image (`static-diff-amplified.png`) shows the 5,050 pre-freeze pixels are **rain streaks**, not static scene pixels. Thus the second pair started frame 45 with different rain-particle positions despite matching seed, completed-draw counter and engine-drawn counter. Freezing retained that baseline difference while subsequent incremental visual changes matched at every-second-draw sampling. The first pair's alternating stale PNGs demonstrate a readback scheduling artifact; the second pair separately confirms a real initial rain-phase mismatch at this route frame. These results do not prove live-rain parity or identify why phase differed before frame 45. Logs and PNGs: `safe2/`, `separate2/`.

## Submitted-frame marker on live rain

A third safe/separate pair kept the rain running through all 120 bakery frames. A cache-only 12×12 CanvasLayer marker at the upper left encoded the route frame as red channel `frame + 64` before scene submission. Both accepted X11 runs retained focus 120/120 and exited 0. Eight stills were read after the benchmark's completed-draw check. The marker decoded to the same submitted scene frame in both modes at every still; logs also showed the same callback and `Engine.get_frames_drawn()` counters for each matched still.

| Route frame | Encoded red channel, both modes | Changed pixels, safe/separate |
| ---: | ---: | ---: |
| 15 | 79 | 2,061 |
| 30 | 94 | 3,648 |
| 45 | 109 | 5,060 |
| 60 | 124 | 19,552 |
| 75 | 139 | 2,317 |
| 90 | 154 | 2,924 |
| 105 | 169 | 2,765 |
| 120 | 184 | 2,342 |

Equal visible scene-frame markers rule out a simple one-submitted-frame PNG lag as the explanation for these live-rain differences. The fixed-seed GPU particle state diverges under safe versus separate scheduling even while the scene frame, route and reported draw counters match. The earlier first-pair alternating stale PNGs remain a separate readback artifact, and frame 60 retains the previously observed larger non-rain transient. This marker test does not identify whether the GPU particle simulation advanced a different number of internal steps or saw different elapsed time; timestamp/step instrumentation in the particle renderer would be required. The experimental mode remains unapproved for the game. Images and logs: `safe3/`, `separate3/`.

## Particle-step controls

Two separate cache-only variants retained the same fixed seed and visible frame marker. Setting `GPUParticles3D.fixed_fps=60` alone did **not** align rain: the eight live stills at route frames 15–120 differed by 2,006 / 3,625 / 4,488 / 19,586 / 2,438 / 3,088 / 2,684 / 2,430 pixels. The marker IDs matched across modes. This change is not a solution.

Setting `GPUParticles3D.fract_delta=false` alone aligned seven of eight safe/separate stills **pixel for pixel**; frame 60 retained exactly 16,851 changed pixels, matching the prior non-rain station/sidewalk transient. An independent second fresh-profile pair reproduced the same eight pixel counts and matching marker IDs. This strongly isolates fractional GPU particle delta under separate render scheduling as the cause of the rain-only phase mismatch in this 120-frame route. It does not resolve the frame-60 transient, prove all weather states, or establish visual smoothness and performance cost. Raw captures: `fps60/safe4`, `fps60/separate4`, `fract_off/safe4`, `fract_off/separate4`, `fract_off/safe5`, `fract_off/separate5`.

## Repeat and timing cost of `fract_delta=false`

A second independent fresh-profile safe/separate marker pair with only `fract_delta=false` reproduced the first pair exactly: seven of eight live route stills were byte-identical across modes, and frame 60 differed in exactly 16,851 pixels. All encoded scene-frame IDs matched. This makes the parity result repeatable in the tested route; the frame-60 transient remains unresolved.

A separate no-still, safe-render-thread evening-rain bakery ABBA measured default `fract_delta=true` (A) against false (B) with 600 fixed-simulation frames per run, warm shader cache, fresh user data and X3D affinity. All 2,400 measured intervals retained focus. All per-frame route coordinates matched; median draw calls and primitives were unchanged at 9,943.5 and 2,081,081.5. Final images matched byte-for-byte within each mode but differed across particle settings, as expected.

| Run | Setting | Median frame | P95 frame |
| --- | --- | ---: | ---: |
| A1 | default true | 18.2165 ms | 25.134 ms |
| B1 | false | 18.5045 ms | 26.516 ms |
| B2 | false | 18.2550 ms | 25.570 ms |
| A2 | default true | 20.2355 ms | 27.404 ms |

Paired per-frame median savings A−B were −0.105 and +1.961 ms, opposite signs. The two A medians drifted by 2.019 ms. Therefore this test shows no reliable frame-time gain or cost. It also does not establish smooth animation: Godot's particle `fixed_fps` remains 30 by default, so disabling fractional delta could make rain advance in visible 30 Hz steps even when gameplay draws at 60 Hz. A directed consecutive-frame visual check, preferably also trying `fixed_fps=60` **together** with `fract_delta=false`, is needed before considering product use. Raw timing under `timing/a1`, `b1`, `b2`, `a2`.

## Combined step setting and consecutive-frame visual check

A cache-only `fixed_fps=60, fract_delta=false` pair did not preserve the seven-frame parity achieved by `fixed_fps=30, fract_delta=false`. Safe/separate changed pixels at route frames 15/30/45/60/75/90/105/120 were 1,995 / 3,795 / 4,456 / 19,603 / 2,433 / 2,953 / 2,876 / 2,377. Scene-frame marker IDs still matched. Raising particle fixed FPS is therefore not a parity remedy in this test. Raw captures: `fps60_no_fract/safe6`, `fps60_no_fract/separate6`.

For a directed animation check, safe-thread runs captured every route frame 30 through 60 at 60 fixed simulation FPS for both the default 30 Hz particle step (`fract_delta=true`) and `fract_delta=false`. Two matching controls rendered the same route with airborne rain particles hidden while retaining the weather simulation. All four X11 runs exited 0 with focus retained; frame markers advanced on every capture. Subtracting each hidden-rain RGB frame from its matching visible frame isolates the rain contribution plus any interaction with the rain layer. Across 30 consecutive frame pairs, the extracted contribution changed every frame in **both** variants. The per-pair count of changed pixels was 7,618–30,169 (median 10,048.5) for default and 7,699–31,354 (median 10,106) for `fract_delta=false`; neither had an identical adjacent extracted frame. For the sky crop x=600:960, y=0:180, every adjacent pair also changed (default 832–4,723 pixels; false 835–4,583). These data rule out a literal repeated whole-rain image on alternate frames in this moving-camera route. They do **not** establish equivalent perceptual smoothness: camera motion, particle interpolation/transform and composition can change screen pixels even if particle simulation advances at 30 Hz. No product setting change is justified by this diagnostic alone. Raw series: `smooth/default`, `smooth/fract_off`, `smooth/default_hidden`, `smooth/fract_off_hidden`.
