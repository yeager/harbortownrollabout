# Concrete plant transform equality guards — rejected

The pinned Godot NG build 2 marks `Node3D` transforms dirty when assigned the same value. An isolated game candidate guarded the concrete plant loader root position/yaw and arm/bucket X rotation assignments when their computed values matched the current values. Animation time, collision checks, conveyor, audio and all other poses remained unchanged. This is separate from the previously rejected 180 m visual-pose gate.

The locked engine passed `tests/concrete_plant.gd` with the candidate, including aggregate cycles and mixer delivery. The AMD Linux X11 OpenGL comparison used exact game `f905d2f1` archives for control A and candidate B, differing only in `environment/concrete_plant.gd`. Each variant had a fresh XDG profile and imported with the pinned editor. The rainy Bakery drive ran 120 fixed-60-FPS frames at 960×600, performance settings, 100 m view, 75% 3D scale, 24 m shadows, no adaptive graphics or radio, and CPU affinity 0–7,16–23. Four sequential warm-cache runs used A/B/B/A order.

| Run | Median frame time | p95 frame time |
| --- | ---: | ---: |
| A1 | 12.11 ms | 13.63 ms |
| B1 | 12.20 ms | 13.70 ms |
| B2 | 12.07 ms | 13.92 ms |
| A2 | 12.05 ms | 13.21 ms |

Both paired control-minus-candidate median differences were negative: −0.09 and −0.02 ms. All four runs retained focus for 120/120 frames; route, player and traffic checksums, draw/primitive counts, and endpoint PNG hashes matched. The candidate therefore failed the performance gate and was removed from the active checkout. No game code changed. Logs, CSVs, captures and the candidate patch are at `/tmp/hb-concrete-eq/`. These Linux results do not establish Windows performance.
