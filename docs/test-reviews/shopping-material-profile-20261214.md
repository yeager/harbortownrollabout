# Shopping centre finish-sharing check — 2026-12-14

The mall's private box finishes were compared with the existing `--experimental-shopping-materials` cache in the pinned Godot NG 4.8 stable1 OpenGL Compatibility renderer on local Radeon Renoir. The candidate reduced 1,427 box details from separately owned finishes to 36 shared finishes. `tools/warehouse_material_profile.gd` alternated private and pooled material bindings twice in each of four fixed views, with 60 measured focused frames per stage. The game scene was running, but gameplay was held during each stage. All day/night exterior/interior image pairs were pixel-identical.

The draw-call counts were unchanged: 3,845 day exterior, 3,664 night exterior, 2,162 day interior and 1,717 night interior. The two private/pooled CPU and GPU timings crossed between repeats. This does not support enabling material sharing as a standalone frame-rate change. Its prior use as a prerequisite for native instancing remains experimental; the earlier instancing profile also lacked a stable timing win.

The mall's brick and glass facade is consistent with the independently checked [Sickla Galleria architectural reference](https://www.al.se/press/nyheter/2026/nya-butiksetableringar-starker-sicklas-utbud/). The optimization probe changed no forms, materials or normal gameplay. Raw log, samples and images: `~/.cache/harbortown-tests/goal-perf-20261214/shopping-materials/`.

Next performance work should reduce geometry submissions while preserving culling and material appearance, and must be measured in normal city driving. Windows RTX 4060 performance remains unverified.
