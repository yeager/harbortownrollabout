# GLES3 precipitation frame identity investigation (isolated, 2026-12-20)

Source: Godot NG bb1eea463c; game 17cd8870. This is a source architecture investigation, not a tested engine change. Active trees were not edited.

## Existing sequence

`Main::iteration()` passes `scaled_step` to `RenderingServer::draw()` (`main/main.cpp:5139-5143`). `RenderingServerDefault::draw()` queues `_draw` when threaded (`servers/rendering/rendering_server_default.cpp:446-455`), then `_draw` calls `begin_frame(frame_step)` before `update_particles()` (`:77-104`). `RasterizerGLES3::begin_frame()` increments its frame counter and stores `delta=frame_step` (`drivers/gles3/rasterizer_gles3.cpp:102-105`). GLES3 particles add this `delta * speed_scale` to each emitter's `frame_remainder` and process as many 1/fixed_fps steps as fit (`drivers/gles3/storage/particles_storage.cpp:1163-1182`). The game rain emitter uses fixed 30 Hz, and game pause sets particle speed_scale=0. `_particles_process()` advances transform feedback and phase, sets per-step shader time from renderer total time, and increments a private emitter frame counter (`:526-565`). It also uses current transforms and collision instances.

## Required implementation contract

1. Define a monotonically increasing **scene simulation epoch/tick**, assigned on the game thread at a defined scene update boundary. Carry its exact elapsed simulation time, not just an integer frame number, because variable frame timing and pause matter.
2. Stamp the weather emitter's activation and all rain parameter changes (emitting, amount_ratio, wind, position, collision/shelter transforms) with that identity. Submit those changes and the draw command in a single ordered render queue transaction. The renderer must consume exactly the state associated with the submitted scene tick.
3. For each fixed-rate emitter, calculate the target process step count as `floor((scene_sim_time - activation_time) * fixed_fps)` from a canonical activation epoch, with a precise pause policy. This removes dependence on the number of render-thread callbacks. Advance only the difference from the previous target tick. Set shader time from the corresponding canonical tick, not renderer wall time.
4. Align initial transform-feedback state and random seed at activation. A midstream ID cannot retroactively reconcile already-diverged transform-feedback buffers. Replaying all prior ticks with historical transforms, wind and collisions is expensive; the practical integration point is an activation boundary before particles become visible. Preserve the existing emitter state during a transition, or crossfade old/new buffers, if changing clocks live; do not call `restart()` on visible rain.
5. Account for dropped/merged draws, long stalls, and the current 0.1s clamp explicitly. `scene_tick` may advance without a presented frame, and the renderer must not run a fixed update twice for the same tick.

## Test gate before adoption

Use the existing AMD focused route and still comparator: 120/120 focus, identical traffic checksum, eight safe/separate stills at the same submitted scene IDs, `weather_transition`, no runtime errors; compare rain pixels, particle process counts/remainders, visual start/stop, pause/resume, wind, and shelter/collision behavior. Run fixed 60 Hz and variable delta. Linux evidence cannot establish Windows performance. No GPU test was attempted here because there is no candidate implementation.

## Why a narrow patch is insufficient

The documented safe/separate difference begins at the first positive emitter update. A one-time zero delta or remainder reset still depends on queue timing. `restart()` at benchmark frame zero aligned the existing fixture, but ordinary gameplay already has visible rain and would pop. Changing only GLES3's `frame_remainder` to a global frame number leaves stale transform-feedback buffers, divergent per-emitter step counter, renderer TIME, and changing collider/transform state. Implementing this contract crosses Main, RenderingServer, GLES3 storage, GPUParticles3D/game weather and requires a new stable test fixture. It is not safe to claim a verified performance improvement from a source-only prototype.
