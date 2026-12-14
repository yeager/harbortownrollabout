# Night renderer follow-up — 2026-12-14

The pinned Godot NG build `a1e61e917` ran the same 120-frame night driving route in the current game on the local Radeon Renoir. Both runs used a fresh `XDG_DATA_HOME`, a 960×600 focused X11 window, V-Sync off, 75% 3D scale, 130 m camera range, no MSAA, no adaptive graphics, and 12 m directional shadows. The route and traffic trajectory checksums matched (`3032991912` and `1298381367`). These are single runs, not a Windows RTX 4060 result.

| Renderer | Frame median / p95 | GPU median | Draw calls / primitives (median) | Setup time |
| --- | ---: | ---: | ---: | ---: |
| Compatibility / OpenGL | 55.88 / 63.49 ms | 27.02 ms | 12,681 / 1,567,132 | 23.67 s |
| Forward+ / Vulkan | 65.85 / 74.86 ms | 28.41 ms | 17,497 / 2,293,997 | 36.60 s |

The rendering paths did **not** have feature parity: Compatibility enabled 22 building occluders and disabled streetlamp shadows, while Forward+ used no building occluders and enabled streetlamp shadows. Their saved images differ across the scene, as expected from these settings. This run therefore does not isolate the renderer itself. It does show that switching the project's default to Forward+ would not be a justified quick fix for the reported Windows lag. `project.godot` still selects Compatibility on all desktop platforms. The next decisive evidence is a 30-second performance capture from the affected RTX 4060 machine, including the scene and graphics settings.

Local logs, CSVs and images are under `~/.cache/harbortown-tests/renderer-comparison-night/`. No game or engine code changed. No release was made.
