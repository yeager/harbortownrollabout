# Driving geometry cost split — 2026-12-14

Godot NG 4.8 stable1, OpenGL Compatibility, local Radeon Renoir. Four independent 120-frame normal-drive captures used the same dry-daylight station route, 960 × 600 window, 75% 3D scale, 130 m camera range, 24 m sun-shadow range, 22 building occluders and disabled adaptive graphics. Each capture had 120/120 focused frames, the same player path checksum `3032991912`, the same traffic trajectory checksum `1298381367`, and all 11 traffic actors moved. No production graphics or geometry setting changed.

| Rendered geometry | Median frame ms | p95 frame ms | Median draw calls | Median primitives |
| --- | ---: | ---: | ---: | ---: |
| Normal | 48.57 | 54.40 | 13,871 | 1,550,638 |
| Player vehicle hidden | 46.07 | 58.23 | 12,639 | 1,321,690 |
| Moving traffic models hidden | 40.35 | 45.76 | 13,439 | 1,536,638 |
| Parked vehicle models hidden | 43.10 | 49.61 | 9,113 | 1,224,206 |

The player vehicle contributes about 1,232 draw calls on this route, while parked models contribute about 4,758. Traffic model removal changes only about 432 draw calls here but shows the largest median frame difference; rendering and scene-update costs cannot be inferred from call count alone. These are separate processes, not interleaved or randomized comparisons, and host load may differ. The parked-hidden capture has two frames over 100 ms including an unexplained 21.19-second outlier; its p99/max are not useful for a smoothness claim. The other three captures have no frame over 100 ms. The current numbers identify where to test a real quality-preserving change; hiding models is only diagnostic and is not acceptable player behavior.

Earlier Steam Deck work tested a whole-vehicle parked visibility limit and exposed a wheel that stayed after its body vanished before switching the limit to the whole vehicle. A future desktop candidate must retain that correction, preserve close-up materials, wheels, shadows and collisions, check visible transitions and verify normal driving on Windows RTX 4060. This local result alone does not establish a safe desktop default or a stable FPS gain.

Raw CSVs are under `~/.cache/harbortown-tests/goal-perf-20261214/player-cost/`. Each run used a fresh scenario user directory; no saved game was modified.

## Existing whole-vehicle 80 m limit

The benchmark now accepts `--game-parking-view` to enable the real in-game parked-vehicle limit without applying the full performance preset. A fifth 120-frame drive used the identical path and traffic checksums, retained focus throughout and exited successfully. It recorded 47.40 ms median frame time, 59.01 ms p95, 9,412 median draw calls and 1,235,113 median primitives. Against the normal capture above, that is 4,459 fewer median calls but only 1.17 ms lower median frame time; p95 is 4.61 ms worse. One 177.08 ms frame occurred. The saved final image was inspected and shows the normal road, ambulance and buildings; it does not show enough parked cars to validate a distant transition.

This separate-process single pair does not demonstrate a stable benefit, and no desktop default was changed. The limit remains selectable in Graphics and active in Steam Deck mode. Reproducing the comparison no longer requires switching unrelated graphics settings.
