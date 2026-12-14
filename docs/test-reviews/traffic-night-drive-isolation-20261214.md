# Moving traffic cost during a night drive — 2026-12-14

Godot NG `a1e61e917` ran the same 120-frame night route three times on the local Radeon Renoir, in a focused 960×600 OpenGL Compatibility window. Every run used fresh user data, V-Sync off, 75% 3D scale, 130 m camera range, 12 m directional shadows, no MSAA and no adaptive graphics. The player path checksum (`3032991912`) and traffic trajectory checksum (`1298381367`) matched. The middle run hid only the 11 moving road traffic models; traffic simulation, collisions and their light nodes remained active. This is diagnostic and not a playable setting.

| State | Frame median / p95 | GPU median | Draw calls / primitives (median) | Game update median |
| --- | ---: | ---: | ---: | ---: |
| Models visible, first run | 50.97 / 56.27 ms | 28.59 ms | 12,681 / 1,567,132 | 8.47 ms |
| Models hidden | 45.21 / 51.50 ms | 21.31 ms | 12,257 / 1,549,823 | 8.59 ms |
| Models visible, repeat | 51.82 / 63.59 ms | 25.59 ms | 12,681 / 1,567,132 | 8.80 ms |

The hidden run saved about 6 ms against both surrounding visible runs and 424 draw calls, though these are separate executions and other load may drift. The physics monitor median in the first visible run was 0.113 ms; renderer setup was 14.844 ms. The result supports reducing moving traffic model submission and shading while keeping all traffic visible and unchanged in appearance. It does not support hiding the vehicles in the game or claim a Windows RTX 4060 gain. A quality-preserving candidate needs paired image comparisons, route checks and Windows profiling before activation.

Logs and CSVs remain in `~/.cache/harbortown-tests/{engine-times-night,engine-times-night-repeat,traffic-hidden-night}.*`. No game or engine code changed. No release was made.
