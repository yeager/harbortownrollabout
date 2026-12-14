# Traffic body merge on two driving routes — 2026-12-14

Godot NG 4.8 stable1, OpenGL Compatibility, local Radeon Renoir. All runs used dry daylight, 960 × 600, 75% 3D scale, 130 m view, 24 m sun-shadow range, 22 building occluders, no adaptive graphics, and 120/120 focused frames. The existing benchmark-only `--batch-traffic --traffic-lod` candidate merges fixed opaque bodywork while leaving 36 rotating wheels, occupants and four moving cyclist pedals separate. No game model or default changed.

| Route / run | Frame median / p95 ms | Draw-call median | Primitive median |
| --- | ---: | ---: | ---: |
| Station baseline | 48.57 / 54.40 | 13,871 | 1,550,638 |
| Station merged | 48.86 / 55.57 | 13,860 | 1,550,638 |
| Bakery baseline | 57.89 / 72.66 | 14,718 | 3,373,117 |
| Bakery merged | 49.26 / 55.70 | 14,510 | 3,367,005 |
| Bakery baseline repeat | 51.83 / 60.60 | 14,718 | 3,373,117 |

Each route preserved its player-path and traffic-trajectory checksums between variants; all 11 traffic actors moved. The station candidate saved only 11 calls and did not improve frame time. At the bakery, the candidate saved 208 calls and 6,112 primitives; its median was 8.63 ms below the first baseline but only 2.57 ms below the baseline repeat. The repeat recorded an unexplained 30.96-second host stall, making its tail statistics unusable. The process-to-process timing spread prevents a reliable FPS claim from these runs. The candidate's final station image was inspected and shows a normal road scene, but it does not establish close-up material or night-light fidelity for all traffic models.

A separate station experiment that suppressed distant traffic shadows did not change median draw calls or primitives with the sun-shadow range already at 24 m. Its median worsened to 53.83 ms versus 48.57 ms in the independent baseline; the extra per-frame toggle work and host variation both remain possible. This is not a suitable default change.

Next, validate the traffic merge in a same-process paired bakery view and compare representative vehicle images, animation, lights and night materials before considering activation. Windows RTX 4060 performance remains unmeasured. The station baseline CSV is in `~/.cache/harbortown-tests/goal-perf-20261214/player-cost/`; the new candidate, shadow and bakery CSVs are in `~/.cache/harbortown-tests/goal-perf-20261214/traffic-cabin/`. Each run had fresh user data.
