# Street-tree card distance on AMD — 2026-12-19

The existing benchmark-only `--short-tree-detail` switch moves 101 street trees' distant card transition to 24 m. This was measured on the ordinary station route because earlier held and moving tree trials did not establish a frame-rate gain. The pinned Godot NG `a1e61e917` ran on the local Radeon with X11 Compatibility, safe render thread, fixed 60 FPS simulation, dry night, 100 m view, 0.75 3D scale, performance settings and adaptive graphics off. Four independent 120-frame runs used control–candidate–candidate–control order. Every sample retained focus; player positions, traffic and tram checksums, and reported graphics settings matched. Raw logs, CSVs and final images are under `~/.cache/harbortown-tree-amd/`.

| Run | Median frame | p95 | Median draws | Median primitives |
| --- | ---: | ---: | ---: | ---: |
| Control 1 | 21.676 ms | 24.218 ms | 7,182 | 578,550 |
| 24 m cards 1 | 22.216 ms | 24.747 ms | 7,178 | 524,788 |
| 24 m cards 2 | 21.970 ms | 23.947 ms | 7,178 | 524,788 |
| Control 2 | 21.252 ms | 24.030 ms | 7,182 | 578,550 |

The candidate submitted 53,762 fewer median primitives and four fewer median draws, but took 0.540 and 0.719 ms longer in the adjacent median comparisons. The two control end images were pixel-identical. Each candidate end image differed from its control in seven pixels at `(393,579)–(393,586)` in the 960 × 600 frame; no broad disappearance was visible in the reviewed scene. These local Linux timings do not support changing the game's tree distance, and they say nothing about Windows RTX 4060 performance. The switch remains in the measurement tool only.
