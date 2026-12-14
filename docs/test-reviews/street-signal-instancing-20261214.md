# OpenGL street-signal detail instancing — 2026-12-14

Godot NG 4.8 stable1, OpenGL Compatibility, local Radeon Renoir. The street-signal scene has 2,914 visible mesh nodes before the change. Repeated opaque box finishes are shared, then the existing static-detail helper groups matching meshes within each parent. This preserves independent masts, topple movement, lit lenses, walking figures and warning lamps. The OpenGL default now groups 1,928 source parts into 642 MultiMesh groups; `--no-signal-instancing` retains the old path for diagnosis. Forward+ and Mobile are unchanged.

Two ordinary driving comparisons used separate fresh user profiles, a 960 × 600 window, 75% 3D scale, 130 m view, 24 m sun-shadow range, 11 moving traffic actors and 22 building occluders. All samples were focused and route/traffic checksums matched within each pair.

| Route | Original → grouped median | Original → grouped p95 | Original → grouped median draw calls |
| --- | ---: | ---: | ---: |
| Construction site, dry day, 120 frames | 55.46 → 51.93 ms | 62.76 → 58.09 ms | 15,589 → 15,447 |
| Bakery, dry night, 60 frames | 64.51 → 62.55 ms | 81.02 → 76.81 ms | 17,404 → 17,112 |

These independent runs consistently saved draw calls, but their frame-time differences include host variation and are not Windows RTX 4060 results. The day final images differ by 29 of 576,000 pixels. The night pair differs by 6,918 pixels, mainly foliage; both images were inspected and retained the signal lights and surroundings. A stronger paired same-process comparison and Windows driving measurement remain useful.

With instancing on, `tests/tram_signals.gd`, `tests/road_damage_resume.gd` and `tests/junction_queue.gd` passed in headless OpenGL. The normal default path reported 1,928 → 642 source/group counts; the diagnostic opt-out reported 0 grouped parts and 2,914 visible meshes. Raw images and frame CSV are in `~/.cache/harbortown-tests/goal-perf-20261214/`.
