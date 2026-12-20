# Concrete plant distant visual gating — rejected

The Station dirty-instance trace attributed about 403–557 renderer submissions per frame to `ConcretePlant` at x=-495, z=59. An isolated candidate in `game/environment/concrete_plant.gd` skipped conveyor load poses and loader mesh transforms while camera and player were farther than 180 m. Loader cycle time and conveyor travel still advanced; returning near the site resumed the current phase. The far path silenced site motor, reverse warning, pump, and impact audio. Walking player visibility was included in the distance gate. No active project files were changed.

## Validation

The pinned Godot NG build imported the isolated tree. `tests/concrete_plant.gd` and `tests/mixer_hardware_instances.gd` passed. Each Station benchmark used the same 120-frame dry-night drive, X11 OpenGL, 960×600, fixed 60 FPS, CPU affinity 0–15, performance settings, 130 m view, 75% 3D scale, near sun shadows, warmed equipment, no radio, and adaptive graphics disabled. Every run had 120/120 focused frames, route checksum 1298381367, median 6399 draws and 586055 primitives, and a byte-identical endpoint PNG. Each profile started with an identical warm seed of 87 Godot shader files and 1648 Mesa cache files; cache manifests remained identical across the eight runs.

## Frame times

| ABBA order | Variant | Median frame time (ms) |
| --- | --- | ---: |
| 1 | Control | 29.013 |
| 2 | Candidate | 27.954 |
| 3 | Candidate | 26.556 |
| 4 | Control | 26.994 |

Paired control-minus-candidate differences: +1.059 and +0.438 ms. The two control results drifted by 2.019 ms.

| Reverse BAAB order | Variant | Median frame time (ms) |
| --- | --- | ---: |
| 1 | Candidate | 25.06 |
| 2 | Control | 26.26 |
| 3 | Control | 25.69 |
| 4 | Candidate | 26.90 |

Paired control-minus-candidate differences: +1.20 and −1.21 ms. The final pair reverses the apparent benefit.

## Decision

Reject this candidate: the paired results do not reproduce a performance improvement beyond run drift. Do not copy the candidate into the active project. CSVs, logs, images, isolated source, and warm cache seeds are retained in this directory for inspection. These Linux measurements make no Windows performance claim.
