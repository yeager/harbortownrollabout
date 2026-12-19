# Stationary hidden driver poses — AMD workstation, 2026-12-19

The existing benchmark-only `--isolate-hidden-driver-poses` mode parks 74 unused leg-pose roots under a stationary hidden cache. It retains named placeholders but does not support vehicle switching. This differs from the previously measured `top_level` detachment. No game code or default changed in this trial.

Four accepted local X11 runs used pinned Godot NG `a1e61e917`, OpenGL Compatibility, 960 × 600, fixed 60 Hz simulation, dry night, 100 m view, the Performance preset and a common seeded shader cache. Control / isolated / isolated / control runs each captured 120 focused frames. A first reverse-order trial lost focus for 57 frames and was discarded, then rerun in a fresh profile. Both accepted pairs matched per-frame player positions, traffic and tram checksums, graphics settings, draws (9,025 median) and primitives (1,243,765 median).

| Run | Median frame | Median game update |
| --- | ---: | ---: |
| Control 1 | 26.661 ms | 4.824 ms |
| Isolated 1 | 26.485 ms | 4.610 ms |
| Isolated 2 | 27.486 ms | 4.692 ms |
| Control 2 | 27.119 ms | 4.846 ms |

Median paired frame saving was +0.412 ms in the first pair and −0.180 ms in the reversed pair; 70/120 and 54/120 frames were faster. The endpoint images differed by 6 and 354 pixels across the pairs despite identical geometry counts, so exact visual equivalence was not established. The comparison does not support a stable total-frame improvement or production activation. A future implementation would also need vehicle switching and pose restoration checks. Linux numbers do not establish Windows performance.

Private logs, CSVs and images: `~/.cache/harbortown-leg-isolate`.
