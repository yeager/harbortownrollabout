# Bakery rendering investigation

A local 120-frame drive used the pinned Godot NG on Linux, AMD Radeon Renoir, X11 and Compatibility rendering at 960 x 600. VSync was disabled. The performance preset, evening rain, 11 traffic vehicles and no radio were used.

The recorded median frame time was 39.42 ms, p95 67.23 ms and maximum 151.78 ms. Game-update CPU wall time had a median of 7.95 ms and p95 of 9.24 ms. Median rendering counts were 6,103 draw calls and 973,054 primitives. This is a local reference measurement without a matched before/after optimization. It does not characterize Windows or RTX 4060 performance.

A separate draw-group investigation stopped at frame 30 near (-32.05, -0.02, 2.48). Its initial baseline was 5,819 draw calls. Temporarily hiding groups reduced calls by the following amounts:

| Group | Draw-call reduction |
| --- | ---: |
| Imported geometry | 1,322 |
| Parked vehicles | 1,022 |
| People | 866 |
| Traffic | 635 |
| World BoxMesh objects | 564 |

These group measurements are not additive or direct frame-time savings. The diagnostic exited with status 1 because its restoration consistency check did not fully pass. Primitive counts changed during the sequence, including around animated geometry. Repeat with frozen animation and stable counters before using these results to approve a geometry change.

The earlier Xvfb attempt selected llvmpipe and was deliberately stopped. The normal desktop X11 display selected the Radeon hardware successfully. Future local hardware measurements should check the reported adapter before proceeding.

## Stable diagnostic follow-up

Both the original run and a particle-speed-freeze experiment failed specifically when toggling player/CPUParticles3D. The baseline had 971,160 primitives, while hiding and restoring that group left 971,032. Freezing particle simulation did not prevent the change.

The diagnostic now leaves CPUParticles3D emitters untouched instead of toggling their layers. This avoids destructive particle-state changes during the visibility experiment. CPU particle cost is consequently not isolated by this diagnostic.

A new hardware run completed with exit status 0 and matching before/restored counts throughout. Parked vehicles reduced draw calls from 5,819 to 4,797 and restored them to 5,819. All three samples retained the corresponding primitive counts on restoration. This validates the group diagnostic, without establishing a frame-time improvement or changing game rendering.

## Existing parked batching candidate

A further hardware diagnostic enabled --experimental-parked-batching. The startup report confirmed seven runtime parked batches. At the same frame-30 route point the diagnostic passed, but the baseline remained 5,819 draw calls and 971,160 primitives. The parked group still accounted for 1,022 calls and 69,590 primitives, matching the unbatched run.

The candidate therefore showed no draw-call improvement at this measured viewpoint. Loading seven batches alone is insufficient evidence of benefit. Keep the experiment optional and investigate the actual visible models before extending or enabling it by default.

## Per-vehicle attribution

The --parked-detail draw diagnostic passed at the same route point. Four parked models accounted for the measured 1,022 parked draw calls: ladder truck 536, taxi 351, fire engine 125 and Audo Sport Kvattro 10. The other inspected parked models had zero draw-call contribution at this viewpoint.

The unchanged count needs an explanation beyond the presence of runtime batches. Prioritize the visible ladder truck and taxi for representation experiments, preserving their geometry and checking the resulting images and frame times.


## Earlier transition experiment

Inspection confirmed that the seven existing candidates include the ladder truck and fire engine. Their merged geometry normally activates at 50 m, returning to original geometry at 45 m. The original viewpoint did not benefit from that transition distance.

A temporary measurement-copy change used 20 m and 18 m instead, with the same route point and optional batching enabled. The diagnostic passed. Total calls fell from 5,819 to 5,429, a reduction of 390 (6.7 percent). Ladder-truck calls fell from 536 to 181 and fire-engine calls from 125 to 90. Taxi calls stayed at 351.

Total primitives increased from 971,160 to 985,266. The experiment therefore does not establish a frame-time improvement. Matched image comparison and timing runs are required before changing the game default. The temporary transition change was reverted after measurement.

## First paired timing run

Two 120-frame hardware runs enabled the same seven optional batches, comparing the original 50/45 m transition with temporary 20/18 m thresholds.

| Metric | Normal transition | Earlier transition |
| --- | ---: | ---: |
| Median frame time | 40.20 ms | 39.18 ms |
| p95 frame time | 63.78 ms | 54.49 ms |
| Maximum frame time | 197.62 ms | 198.74 ms |
| Median game update | 7.90 ms | 7.79 ms |
| Median draw calls | 6,423 | 5,689 |
| Median primitives | 976,959 | 988,571 |

Player-path and traffic-trajectory checksums matched across these runs. The median time difference was about 2.5 percent, while primitive count increased. A single sequential pair does not establish a reliable improvement. Repeat in alternating order and compare images before adopting the threshold change. The measurement-copy thresholds were restored after the pair.

## Reverse-order timing pair

The second pair ran earlier transition first and normal transition second. Earlier transition measured 41.45 ms median, 52.41 ms p95 and 333.29 ms maximum. Normal transition measured 40.88 ms median, 52.66 ms p95 and 77.90 ms maximum.

Across the normal/earlier/earlier/normal sequence, the average of run medians was 40.54 ms for normal and 40.315 ms for earlier transition, a difference of about 0.6 percent. This is smaller than the variation between runs. Reduced draw calls therefore did not establish a reliable frame-time improvement in this experiment. Keep the default thresholds and optional batching policy unchanged. No visual acceptance claim is made.

## Viewport timers and shadow isolation attempt

With --render-times enabled, the default 120-frame route measured 40.03 ms frame median, 12.81 ms viewport CPU median and 13.45 ms viewport GPU median (GPU p95 26.64 ms).

The first --no-sun-shadows comparison was confounded. The reported camera range changed from 100 to 130 m and 3D scale from 0.65 to 0.75. Its 41.31 ms frame median and 12.64 ms GPU median cannot isolate shadow cost. GPU p95 also rose to 112.41 ms. Do not interpret these numbers as a shadow speedup or slowdown. A further comparison needs explicitly matched view range, resolution scale and adaptive-graphics state.

## Fixed-setting shadow comparison

Both runs explicitly disabled adaptive graphics, used --view-100 and --scale-3d-75, and retained the same Radeon, route, evening rain, traffic and --render-times instrumentation. Final reports confirmed 100 m camera range and 0.75 scale. Player-path and traffic-trajectory checksums matched.

| Metric | 12 m sun shadows | No sun shadows |
| --- | ---: | ---: |
| Median frame time | 39.09 ms | 38.93 ms |
| p95 frame time | 52.99 ms | 53.14 ms |
| Viewport CPU median | 12.28 ms | 11.03 ms |
| Viewport GPU median | 12.22 ms | 10.75 ms |
| Viewport GPU p95 | 23.71 ms | 28.38 ms |

Removing sun shadows lowered viewport median timings in this pair but barely changed total median frame time and did not improve p95. This single comparison does not justify removing shadows. Investigate synchronization and remaining CPU/frame work before treating sun shadows as the main bottleneck. Game defaults remain unchanged.

## Engine and scheduler instrumentation

A further fixed-setting run enabled engine timers and draw/update scheduler sampling. Its median frame time was 43.17 ms; instrumentation differs from the earlier timings and may add overhead.

CSV medians were 28.687 ms for render-server span, 15.057 ms for render setup CPU, 24.866 ms of draw-interval CPU running time and 0.020 ms of draw runnable wait. Update running time was 7.912 ms with 0.000 ms median runnable wait. Viewport GPU median was 14.44 ms. These intervals overlap and must not be added.

The draw interval recorded a maximum of one major fault, 16,384 read bytes and 2,322,432 write bytes in an individual sample. Medians were zero for all three. No attribution of the writes to a particular subsystem is established by this measurement.

The evidence supports investigating CPU render submission and setup before assuming GPU shadow cost alone explains the frame time. It does not yet identify a specific engine defect or validate an optimization.

## Separate render-thread experiment

With the same fixed settings and engine/scheduler instrumentation, --render-thread separate confirmed a distinct rendering thread and completed the route. Median frame time was 33.58 ms, p95 46.60 ms and maximum 136.66 ms. Viewport GPU median was 17.38 ms and game-update median 8.71 ms.

A subsequent --render-thread safe control confirmed rendering on the main thread. Its median frame time was 40.92 ms, p95 53.95 ms and maximum 70.37 ms. The earlier instrumented main-thread control had measured 43.17 ms median.

The separate-thread result is about 18 percent lower in median frame time than the subsequent control. The worse maximum and GPU timings require further investigation. This is a promising local experiment, not evidence for changing all platforms or adopting it without image checks and repeated runs. No project or engine default was changed.

## Short-route image comparison

A 60-frame fixed-setting pair captured the final view for both thread modes. Safe mode measured 46.48 ms median and 59.77 ms p95. Separate mode measured 31.53 ms median and 37.38 ms p95. These runs differ in route sample count and instrumentation from the 120-frame pair and must not be pooled with it.

The final images were visually inspected. Vehicle, building, sign and HUD geometry appeared consistent, with different rain-particle positions. No missing geometry or opaque blue overlay was observed in these two frames. This limited check does not establish correctness across all scenes or platforms. The experimental thread mode remains opt-in.

## Warehouse thread-mode cross-check

A second scene used the warehouse frontage route with the same fixed 960 x 600 settings, 100 m view, 0.75 scale, 12 m sun shadows, evening rain, no radio and 60 sampled frames.

Safe mode measured 36.04 ms median, 54.12 ms p95 and 333.36 ms maximum. Separate mode measured 26.93 ms median, 32.59 ms p95 and 37.39 ms maximum. Player-path and traffic-trajectory checksums matched. The separate-mode median was about 25 percent lower in this pair.

Final images were visually inspected and showed consistent road, vehicle, warehouse and HUD geometry, with differing rain particles. Both runs completed successfully. This strengthens the local case for separate rendering but does not establish cross-platform stability or prove that the safe-mode stall is caused by thread mode. The game default remains unchanged.

## Gameplay scenario checks and shutdown errors

Native graphical runs of road_vehicle_exit, tram_passenger and warehouse_loading with separate rendering reached their gameplay success messages. All three nevertheless failed the strict launcher because shutdown reported two leaked OpenGL textures of 349,524 bytes each.

A new native safe-thread road_vehicle_exit control reproduced the same two texture sizes and errors after its gameplay checks passed. This does not isolate the problem to separate rendering. The complete graphical scenarios remain failed until the resource cleanup issue is resolved. Do not describe the gameplay success messages alone as clean test passes.

## Road-exit scenario lifecycle follow-up

The existing OpenGL exit review suggested that scene resources created and freed before their first rendered frame can produce this shutdown symptom. The road_vehicle_exit scenario now waits one process frame and explicitly renders once before its scripted checks when using a graphical display. Headless checks skip this step.

With that test-lifecycle change, fresh native Radeon runs passed the strict launcher in both safe and separate rendering modes without the two texture-leak errors. This resolves the road-exit reproduction, not the underlying engine cause or the other two scenarios.

## Tram and warehouse lifecycle follow-up

Adding the same initial graphical render to tram_passenger produced clean strict-launcher exits in both safe and separate modes on Radeon.

The equivalent change did not eliminate warehouse_loading's two texture errors in either mode, despite completed gameplay checks. That unsuccessful warehouse test change was removed. The warehouse shutdown reproduction remains open and requires investigation of resources created later during the scenario.

A separate warehouse experiment rendered one frame after all gameplay assertions and before _finish_quit. The safe-thread graphical run still reported both 349,524-byte texture leaks. The unsuccessful final-render change was removed. Neither an initial-only nor final-only forced draw resolves this scenario; further investigation should isolate intermediate resource changes.

## Warehouse scenario bisection

Temporary graphical test copies rendered an initial frame and exited at two earlier points. The first exited before the day/night dock-light checks and completed with no texture errors. The second exited before the manual reverse-warning listener checks, after the early automatic loading-cycle checks, and reproduced both texture errors.

This narrows the symptom to the intervening test section, before later manual pallet jobs. The next isolation targets are repeated day/night lighting changes and the automatic loading-cycle checks. The temporary copies remain local diagnostic fixtures; no gameplay code or production scenario behavior was changed.


## Intermediate warehouse lighting states

Rendering immediately after each explicit daylight update, without advancing a simulation frame, eliminated the two texture leak messages in a native safe-thread run. Full loading and delivery assertions passed. The separate-thread run also reached both success messages without texture leak reports, but its log ended with an AMDGPU context-lost diagnostic. That run does not establish stable separate-thread operation. The default remains safe rendering. The guarded change also passed the full headless warehouse scenario through the strict launcher.


## Driver-error reporting

The strict scenario launcher now rejects the observed line beginning with `amdgpu:` and reporting `context is lost.`, including output split across reads and a process that exits zero after gameplay success. Replaying the saved warehouse log through the launcher returns 1. All 13 runner unit tests pass, including successful output, Godot errors, driver information that is not an error, timeouts and owned-process cleanup. This improves verification reliability; it does not fix or attribute the GPU context loss. The experimental-rendering README now records the observed instability.


## Taxi batching diagnostic

A cache-only copy of the current route profiler applied the existing opaque-geometry merger to the parked taxi alone. It combined 249 source mesh instances into 20 material surfaces. No source model, game default or released package changed.

Both native Radeon safe-rendering runs completed 120 bakery driving samples with matching player path and traffic checksums. Every CSV route position, graphics setting and darkness sample matched. Median draw calls fell from 6,003 to 5,808 while median primitives increased from 1,269,556 to 1,278,010. The median of per-frame paired draw-call differences was only 44.5 calls, distinct from the 195-call difference between each run’s overall median. The paired median primitive increase was 11,774. These statistics should not be conflated. The comparison used 960 × 600, 100 m view, 0.75 scale, 12 m sun shadows, evening rain, 11 traffic vehicles and no radio.

Both runs reported all 120 samples unfocused. Their measured medians of 41.54 and 38.39 ms therefore do not support a reliable performance improvement. Both exceeded the 30 FPS budget in every measured sample. Final screenshots were inspected and showed consistent road, building, ambulance and HUD geometry with different rain particles, but do not provide a close taxi geometry review. Raw profiles remain local at `~/.cache/ax40.LkSAjc` and `~/.cache/ax40.9Ix54j`. A focused repeat and taxi-specific visual and interaction checks are required before considering any production change.
