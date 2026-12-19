# Rain-particle cost during AMD bakery driving — 2026-12-19

Two independent control–candidate–candidate–control series used the existing benchmark-only `--half-rain-particles` and `--hide-rain-particles` switches. Pinned Godot NG `a1e61e917` ran the ordinary bakery route on the AMD Radeon in X11 Compatibility, safe render thread, fixed 60 FPS simulation, evening rain, 100 m view, 0.75 3D scale, performance settings and adaptive graphics off. The candidate changed only the CPUParticles3D capacity or visibility after scene setup. Road wetness and weather simulation remained. Each of the eight runs recorded 120/120 focused frames; player positions, traffic and tram checksums, and reported graphics settings matched within each series. Data are under `~/.cache/harbortown-rain-{amd,hide-amd}/`.

| Half-capacity series | Median frame | p95 | Median draws | Median primitives |
| --- | ---: | ---: | ---: | ---: |
| Full 1 | 28.954 ms | 34.186 ms | 9,178 | 1,269,300 |
| Half 1 | 28.160 ms | 32.784 ms | 9,178 | 1,262,100 |
| Half 2 | 27.309 ms | 32.953 ms | 9,178 | 1,262,100 |
| Full 2 | 26.633 ms | 30.169 ms | 9,178 | 1,269,300 |

Halving capacity from 1,200 to 600 removed 7,200 median primitives without changing draw calls. It was 0.794 ms faster in the first adjacent pair and 0.676 ms slower in the second. The half-capacity end images matched each other; full-capacity images differed because particle positions vary across runs. Visual inspection showed a sparser rain effect.

| Visibility series | Median frame | p95 | Median draws | Median primitives |
| --- | ---: | ---: | ---: | ---: |
| Visible 1 | 26.556 ms | 31.213 ms | 9,178 | 1,269,300 |
| Hidden 1 | 26.137 ms | 30.045 ms | 9,177 | 1,254,900 |
| Hidden 2 | 26.447 ms | 30.258 ms | 9,177 | 1,254,900 |
| Visible 2 | 26.431 ms | 29.191 ms | 9,178 | 1,269,300 |

Hiding only the airborne particles removed one median draw and 14,400 median primitives. It was 0.419 ms faster in the first adjacent pair and 0.016 ms slower in the second. The final hidden view was inspected; the road/city remained while visible rain streaks were absent. Even this unacceptable visual change did not yield a repeatable frame-time gain. Keep the existing rain density and visibility; investigate larger scene and render-setup costs. These Linux results do not establish Windows RTX 4060 performance.
