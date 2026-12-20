# Current-main render dirty-instance branch attribution, AMD X3D

An isolated clean game archive at main `2f50951a` and pinned Godot NG source `a1e61e917` ran the 120-frame bakery route under X11/OpenGL Compatibility, safe render thread, 960×600, 100 m view, 75% 3D scale and fixed simulation. Cache-only C++ instrumentation printed `RendererSceneCull::_update_dirty_instance` object IDs; a cache-only route script printed the corresponding `VisualInstance3D` IDs and paths and one marker per frame. Three runs exited 0; the first two covered startup and early frames, while the final run covered frames 9–120. The instrumented engine source was restored to the pinned original after collection. Active game and engine files and the motor pin were untouched.

From frames 10–119 (excluding setup and end-of-run cleanup), the renderer processed 913,203 dirty-instance calls. The SUV driver's subtree submitted exactly 84 per frame, even though the earlier global-transform audit saw 3,654 child globals change every frame. The hidden parked fire engine submitted zero in 106 of these 110 frames, four in each of three frames, and 910 distinct instances once in frame 35. Earlier startup tracing similarly saw 919 one-time calls across 919 instances. Thus its 887 per-frame global transform changes do not imply 887 repeated dirty-instance updates. The frame-35 burst and startup calls are isolated events; their trigger was not identified.

| Direct scene branch | Dirty calls, frames 10–119 | Mean per frame |
| --- | ---: | ---: |
| `lotten` | 87,890 | 799 |
| `EmergencyVehicle` | 77,220 | 702 |
| anonymous moving traffic ambulance `@Node3D@15197` | 71,538 | 650 |
| `MovingTraffic` | 59,840 | 544 |
| `Ambulance Helicopter Flight` | 50,930 | 463 |
| `ConcretePlant` | 44,305 | 403 |

A second isolated flag trace confirmed that every steady call under Lotten (87,890/87,890), EmergencyVehicle (77,220/77,220), anonymous ambulance traffic root (71,522/71,538, with 16 also requesting dependency refresh), and MovingTraffic (59,840/59,840) requested AABB updates. Lotten is the ferry: its position and rotation are updated by travel and waves each frame. EmergencyVehicle is the active ambulance with 491 of 522 changing model visuals visible in the earlier transform audit. `@Node3D@15197` contains an ambulance and `TrafficOccupants`; the same audit recorded 514 changing, 490 visible ambulance visuals and 58 occupant visuals. It is a moving traffic vehicle, not a static parked ambulance. These high counts are consistent with actual moving hierarchies.

These counts attribute where renderer work occurs, but the trace uses per-instance logging and cannot measure FPS. The driver and hidden fire engine are not justified optimization targets on the earlier global-transform counts alone. The largest steady branches include moving actors and production scenes; any candidate must identify redundant updates within those branches and preserve gameplay and near/far rendering before a comparable warm-cache ABBA. Linux data cannot establish Windows performance.

Private evidence: `~/.cache/harbortown-dirty-branch-probe/{run.log,run-late.log,run-full.log,branch-frames.csv}` and cache-only builds under `~/.cache/harbortown-godot-symbolized-a1e61e917/dirty-build*.log`.
