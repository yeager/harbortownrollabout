# Scene-root render-pass attribution on AMD X3D

A clean `git archive` of pushed game main `d2456e97590ce1ae7d17b6c804e193731ec170fb` was imported in `~/.cache/harbortown-root-pass-d245/game` with the game's pinned Godot NG `a1e61e917` Linux editor. A cache-only change to `tools/station_frame_times.gd` (saved as `root-pass.patch`, SHA-256 `de4ab6bf69150c9604d018b4835af47cdfdfea30e7105eb23ee8ca78c6dc87bd`) held the bakery drive at route frame 150 (world X/Z −15.393/2.686) and frame 500 (33.205/2.855). X11/OpenGL Compatibility, safe render thread, Performance preset, 130 m view, 75% 3D scale, evening rain, fixed 60 Hz simulation, equipment warmup, no adaptive graphics, no radio and the X3D CPUs `0-7,16-23` matched the recent long-route setting. Both diagnostics exited 0 with focus retained and no runtime errors.

The probe grouped visible `GeometryInstance3D` nodes under each direct game child, selected the 40 roots with the most geometry nodes and excluded CPU particle emitters. For each root it held the scene, masked its geometry layers, waited for stable completed drawings, restored the layers and required the original counters to return. It repeated the sequence with shadow casting disabled while keeping visible geometry. Both 40-root runs restored all layer and shadow counters exactly. Godot's GLES3 `RENDER_INFO_TYPE_SHADOW` draw-call counter returned zero even while shadow primitives were nonzero, so shadow-only draw estimates below use the difference in the viewport's reported draw-call counter when only shadow casting was disabled. The ordinary mask delta includes both visible and shadow submissions. These independently measured net deltas are not additive and are not frame-time savings.

| Root (anonymous first child where needed) | Frame 150 total / shadow-only draws | Frame 500 total / shadow-only draws |
| --- | ---: | ---: |
| Active `EmergencyVehicle` | 995 / 483 | 995 / 483 |
| `MovingTraffic` A-tractor | 530 / 0 | 564 / 0 |
| `Polisstationen` | 532 / 532 | 537 / 537 |
| Street signals (`scripts/street_signals.gd`) | 451 / 107 | 422 / 212 |
| `Brandstationen` | 561 / 418 | 307 / 307 |
| Parked `LadderTruck` | 1,593 / 1,092 | 0 / 0 |
| Anonymous `brandbil` model | 957 / 957 | 0 / 0 |
| Anonymous `rally_coupe` model | 776 / 776 | 0 / 0 |
| Anonymous blue traffic SUV | 0 / 0 | 383 / 0 |

The held-view total counters were 13,327 draws, 1,088,336 visible primitives and 733,654 shadow primitives at frame 150; 8,889 draws, 1,312,472 visible primitives and 1,654,114 shadow primitives at frame 500. Only 13/40 and 7/40 selected roots had nonzero layer-mask draw deltas respectively. Large node counts alone were poor predictors: ShoppingCenter, Warehouse and ConstructionSite had zero draw delta in these two views. The police station's 532–537 draw contribution was entirely shadow-only by this method, despite no visible-primitive contribution. It is a useful candidate for a closer shadow proxy or shadow-footprint investigation, **not** evidence that its shadows may safely be removed. The active ambulance and traffic are also major contributors but must remain visible and functional.

The probe itself changes thousands of render instance masks/shadow flags and waits for repeated draws; its frame times are invalid as FPS measurements. Root selection by geometry-node count misses smaller but costly roots, and camera/occlusion/shadow interactions can change other submissions when a root is masked. The two fixed positions are not a route-wide cost integral. Earlier full parked-shadow removal and small-fitting trials had no repeatable FPS gain, so this report proposes no new default or speculative ABBA. Active game and engine worktrees were untouched; no Windows/RTX conclusion follows.

Private evidence: `~/.cache/harbortown-root-pass-d245/{import.log,check2.log,check3.log,root-pass.patch,f300b/run.log,f500b/run.log}`. The first unrefined frame-150 diagnostic and a duplicated frame-150 run stopped after noticing that this older profiler lacked a `--draw-frame` option; only `f300b` and `f500b` support the table above.
