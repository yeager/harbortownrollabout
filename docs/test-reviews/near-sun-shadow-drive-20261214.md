# Shorter sun shadows during city driving — 2026-12-14

Godot NG 4.8 stable1, OpenGL Compatibility, local Radeon Renoir. Two independent 120-frame runs drove the same construction-site route in dry daylight with 960 × 600 output, 75% 3D scale, 130 m view, adaptive graphics off and no lamp shadows. The only intentional difference was the sun-shadow range: 24 m control versus 12 m candidate. Both runs retained window focus, all 11 moving traffic actors, player path checksum `2706820328` and traffic trajectory checksum `1298381367`.

| Measure | 24 m | 12 m |
| --- | ---: | ---: |
| Median frame | 55.46 ms | 55.36 ms |
| 95th percentile frame | 62.76 ms | 62.92 ms |
| Median game update | 10.87 ms | 10.82 ms |
| Median viewport GPU time | 30.13 ms | 26.21 ms |
| Median draw calls | 15,589 | 14,219 |
| Median primitives | 1,818,899 | 1,587,007 |

The final images differ in 34,681 of 576,000 pixels, mostly in the scene's shadows. Both were inspected. The reduced GPU and draw workload did not yield a reliable improvement in total frame time or its 95th percentile. A first candidate run stopped before producing measurements; it was discarded and repeated with a fresh user-data directory. These are independent local runs, not a paired same-process comparison or Windows RTX 4060 proof. Keep the existing sun-shadow defaults.

Raw CSV and final images are in the local cache under `~/.cache/harbortown-tests/goal-perf-20261214/sun-shadow-{control,near-retry}/`.
