# Workshop spotlight HZ occlusion timing trace (AMD Linux, 2026-12-20)

## Finding

The safe/separate frame-60 night-light mismatch begins in the hierarchical-Z (HZ) occlusion decision, before the GLES3 32-light cap. Both modes match the camera and target-light world position and pass layer, frustum, visibility-range and parent checks. In a corrected single-evaluation diagnostic, the raw HZ decision for the workshop entrance spotlight (38, 3.825, -37.57) differs at route frame 60. Safe reports it visible and sets a nine-drawn-frame jitter grace timer; separate reports it occluded. At frame 61 both raw HZ decisions say occluded, but the safe grace timer keeps the light visible. The previously traced first-32 cap then drops the nearby gate light only in safe mode. This is attribution, not yet a safe synchronization fix.

## Runs and source guard

An isolated `e3d2808d90` source copy under this cache received bounded diagnostic logging in `servers/rendering/renderer_scene_cull.cpp`; the rejected GLES3 ranking candidate was restored to clean source. The accepted diagnostic identifies the light by world position (numeric RIDs differ across process runs), calls `HZBuffer::diagnostic_raw_occluded` without state mutation, and calls the normal `is_occluded` exactly once for the target in the actual cull branch. A prior diagnostic evaluated `OCCLUSION_CULLED` twice and is provisional; its stills happen to match the corrected run byte for byte, but its timeout measurement is not relied on.

The isolated frame-60 fixture ran 120-frame rainy bakery drives in safe and separate rendering, OpenGL Compatibility, 960x600, 100m view, 75% scale, fixed 60Hz, adaptive graphics off, hidden airborne rain, fresh absolute XDG data/config/cache paths, CPU affinity 0-15. Both corrected runs exited 0 and kept 120/120 focus. Their stills at route frames 59, 60, 61 and 120 matched the earlier diagnostic byte for byte within each thread mode.

| Route frame / camera x | Mode | Raw HZ occluded | Final cull occluded | HZ/Engine drawn frame | Timeout before → after |
| --- | --- | ---: | ---: | ---: | ---: |
| 59 / -38.53167 | safe | 1 | 1 | 93 | 0 → 0 |
| 59 / -38.53167 | separate | 1 | 1 | 94 | 0 → 0 |
| 60 / -38.39284 | safe | 0 | 0 | 94 | 0 → 103 |
| 60 / -38.39284 | separate | 1 | 1 | 95 | 0 → 0 |
| 61 / -38.25397 | safe | 1 | 0 | 95 | 103 → 103 |
| 61 / -38.25397 | separate | 1 | 1 | 96 | 0 → 0 |

An earlier position-matched broad cull trace compared 263 unique light positions at each of these three cameras. It found no predicate difference at frame 59, exactly the workshop difference at frame 60, and workshop plus one irrelevant far light (frustum false in both modes) at frame 61. That broad trace evaluated the occlusion macro twice, so use it only as supporting localization, not for timer semantics.

`HZBuffer::is_occluded` in `renderer_scene_occlusion_cull.h` uses raw `_is_occluded`; with jitter enabled, a raw visible result sets `occlusion_timeout = occlusion_frame + 9`. `HZBuffer::update_mips` records `Engine::get_frames_drawn()` as `occlusion_frame`. At the same game-route pose, separate's HZ/Engine drawn-frame number is one ahead of safe's. The raycast occlusion implementation chooses one of nine subpixel ray jitters with `Engine::get_frames_drawn() % 9` (`modules/raycast/raycast_occlusion_cull.cpp::_get_jitter`). Thus the same route pose uses phase 4 in safe and phase 5 in separate at frame 60. This is a concrete plausible cause of the raw HZ disagreement, although the trace does not prove which depth sample changed. A previous-HZ snapshot option may need extra storage or raycast work; simply switching the jitter clock to process frames could change existing safe-thread images. A general fix preserving safe images requires phase-alignment and broad graphical/timed validation; no product patch is justified yet.

Evidence: `hz-safe/run.log`, `hz-separate/run.log`, their route stills and CSVs, `build-hz-trace.log`, and cache-only source under `engine/`. No active game/engine files, engine pin, Git history or defaults were changed. Linux data do not establish Windows behavior.

## Engine clock follow-up

Two further isolated safe/separate pairs added bounded `Engine::get_process_frames()` and then `Engine::get_physics_frames()` logging without altering culling. Both pairs exited 0 with three target lines per mode. At matched route frames 59/60/61, safe process/drawn were 93/94/95 and separate 94/95/96. Physics frames were safe 94/95/96 and separate 95/96/97. All three global Engine counters therefore retain the same one-frame thread-mode offset at these route poses. Replacing the jitter clock with process or physics frames cannot align phases in this fixture; no such candidate was implemented or tested for FPS. A future general approach would have to pass a stable scene/camera snapshot identifier into `RaycastOcclusionCull::buffer_update` and then verify safe-thread image preservation and timing. Evidence: `process-{safe,separate}/run.log`, `physics-{safe,separate}/run.log`, `build-hz-process.log`, `build-hz-physics.log`.
