# Shopping centre finish-sharing check — 2026-12-14

The mall's private box finishes were compared with the existing `--experimental-shopping-materials` cache in the pinned Godot NG 4.8 stable1 OpenGL Compatibility renderer on local Radeon Renoir. The candidate reduced 1,427 box details from separately owned finishes to 36 shared finishes. `tools/warehouse_material_profile.gd` alternated private and pooled material bindings twice in each of four fixed views, with 60 measured focused frames per stage. The game scene was running, but gameplay was held during each stage. All day/night exterior/interior image pairs were pixel-identical.

The draw-call counts were unchanged: 3,845 day exterior, 3,664 night exterior, 2,162 day interior and 1,717 night interior. The two private/pooled CPU and GPU timings crossed between repeats. This does not support enabling material sharing as a standalone frame-rate change. Its prior use as a prerequisite for native instancing remains experimental; the earlier instancing profile also lacked a stable timing win.

The mall's brick and glass facade is consistent with the independently checked [Sickla Galleria architectural reference](https://www.al.se/press/nyheter/2026/nya-butiksetableringar-starker-sicklas-utbud/). The optimization probe changed no forms, materials or normal gameplay. Raw log, samples and images: `~/.cache/harbortown-tests/goal-perf-20261214/shopping-materials/`.

Next performance work should reduce geometry submissions while preserving culling and material appearance, and must be measured in normal city driving. Windows RTX 4060 performance remains unverified.

## Native instance follow-up

An experimental, uncommitted call to `StaticMeshInstances.build(self)` was added after the mall factory, requiring the shared finishes above. `tests/shopping_center.gd` passed with the candidate: twelve parking spaces, both cafés and shops, walking through both automatic entrances, and closure. The normal shopping-centre avenue benchmark then compared default gameplay with the candidate at 960×600, dry daylight, 130 m view, 0.75 3D scale and 24 m sun shadows. Both runs had 120/120 focused frames and the same traffic trajectory checksum `1298381367`.

| Run | Median frame | p95 frame | Median draw calls | Median primitives |
| --- | ---: | ---: | ---: | ---: |
| Default | 37.07 ms | 59.52 ms | 6,918 | 711,647 |
| Shared finishes + native instances | 32.77 ms | 65.24 ms | 6,912 | 712,270 |

Only six draw calls were removed in the driving median and 623 more primitives were submitted. The lower candidate median does not establish an optimization: the p95 worsened and both independent runs had large outliers. The remaining repetitions were stopped once the negligible draw-call reduction was clear. The experimental call was removed; normal gameplay code remains unchanged. Raw logs and CSVs: `~/.cache/harbortown-tests/goal-perf-20261214/shopping-drive/`.
