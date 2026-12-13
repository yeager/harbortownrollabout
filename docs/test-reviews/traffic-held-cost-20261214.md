# Held moving-traffic render cost — 2026-12-14

Godot NG 4.8 stable1, OpenGL Compatibility, local Radeon Renoir. A cache-local copy of the existing `render-root-cost-isolation.gd` diagnostic alternated the original view with the 15 moving traffic model roots hidden. Both `game.traffic_data` and `game.tram.road_cars` were included. Traffic simulation and lights remained; the game callback and time scale were held during sampling. Two fixed camera views used four A/B/B/A or B/A/A/B blocks, 60 settling frames and 80 samples per block. All 640 samples were focused. This is an attribution test, not a proposed appearance or a normal-driving benchmark.

| View | Original median frame | Traffic hidden | Original → hidden draw calls | Original → hidden primitives |
| --- | ---: | ---: | ---: | ---: |
| Fuel-station overview | 24.176 ms | 20.748 ms | 16,147 → 13,870 | 1,359,716 → 1,235,308 |
| Close pump | 36.169 ms | 33.734 ms | 24,386 → 24,003 | 2,453,528 → 2,437,868 |

The overview block medians were 25.203 / 20.713 / 20.801 / 22.106 ms; the second original block is faster than the first, so the pooled 3.428 ms difference includes some drift. The close-pump block medians were 33.492 / 35.919 / 36.303 / 34.222 ms. Moving traffic is visible and costly in the overview, but is a smaller share of the close view. This does not establish an RTX 4060 Windows result or a city-driving FPS gain. Existing broad traffic batching and distance LOD candidates failed the prior driving comparison and remain disabled.

Raw logs, paired CSV and screenshots are retained under `~/.cache/harbortown-tests/goal-perf-20261213/traffic-held/`. The next performance candidate should target the fixed city roots as well as traffic, preserve visibility/culling and be checked with a paired test plus normal driving.
