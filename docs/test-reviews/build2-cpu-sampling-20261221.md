# Build 2 Bakery CPU sampling (AMD Linux)

The locked Godot NG source revision `26443087bfe952f18f84f3a1973f9c3bd2ad66eb` was rebuilt in an isolated cache with symbols for CPU attribution. This diagnostic editor differs from the pinned CI executable and is not an FPS comparison or Windows evidence. The active engine and game were not changed.

Two graphical 600-frame Bakery evening-rain drives used fresh absolute XDG profiles, 960 × 600 OpenGL Compatibility, separate render thread, fixed 60 Hz simulation, Performance preset and a 100 m view. Both had 600/600 focused frames, matching player and traffic checksums, and 9,975 median draws. Their frame medians were 23.28 and 23.58 ms under profiling. A separate unprofiled control matched the route and graphical endpoint, at 22.74 ms median.

| Sampled C++ stack or function | Run 1 | Run 2 |
| --- | ---: | ---: |
| `RendererSceneCull::update_dirty_instances`, cumulative | 22.0% | 21.8% |
| `RendererSceneCull::PairInstances::pair`, self | 10.2% | 10.7% |
| `DynamicBVH::update`, self | 4.4% | 4.1% |
| `RasterizerSceneGLES3::render_scene`, cumulative | 15.6% | 18.0% |
| `GDScriptFunction::call`, cumulative | 8.3% | 8.7% |

Cumulative stack shares overlap; they are not additive time savings. Syscall waits and coarse Mesa symbols limit attribution. Profiler signals interrupted X11 `select` during the sampled runs. The current build already has equal-transform and BVH endpoint fast paths, and earlier pair-retention and BVH-iteration experiments did not establish a gain. A type-mask-before-AABB pairing check is a possible distinct experiment, but rejected-type frequency and rendered A/B remain unmeasured. No product or pin change follows.

Raw logs, profiles, control screenshot and full method notes are in the local diagnostic cache at `/home/yeager/.cache/build2-cpu-hotspots-20261221/REVIEW.md`.
