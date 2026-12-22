# Police-station shadow subgroups and far gate — AMD Linux, 2026-12-22

Exact game main `dfd0f007` was archived and imported with pinned Godot NG build2 `26443087b`. The active dirty checkout was untouched. A cache-only Bakery frame-500 probe used 960×600 X11/OpenGL Compatibility, Safe render thread, fixed 60 Hz simulation, Performance preset, 130 m view, adaptive graphics off and fresh absolute XDG paths. Shadow-only draws under `Polisstationen` were distributed: PoliceVehicleYard 157 (1,065 geometry instances), imported station model 149 (148), cycle parking sign 42 (43), reception door kick plates 20, drain 14, four bicycle hoop groups 13 each, intercom 11 and planters 7 each. Each measured subgroup restored its original draw and primitive counters. The broad diagnostic exited 1 only after these measurements because an empty later subgroup had no child zero for its print statement.

An isolated candidate retained all visible yard geometry and normal near shadows, but suppressed only currently active `PoliceVehicleYard` casters when the camera exceeded 60 m from the station, restoring them below 55 m. The first prototype re-enabled shadows already disabled by the runtime and was discarded. In the corrected prototype, the far segment saved 158 draws; a held far camera saved 157 draws and 9,400 shadow primitives. Held before/off/restored scene images were byte-identical. Matched route captures at frames 500, 520, 530, 540, 550, 560, 580 and 599 were byte-identical between control and candidate in both daylight and dry-night settings (16 pairs). Near-yard frames 50 and 150 were also byte-identical in both settings (four pairs). Focus and player/traffic route checksums matched; all runs exited zero.

Warm shader-cache A/B/B/A, 600-frame Safe-thread Bakery route (same route/CPU/profile setup):

| Run | Whole-route frame median, ms | Final 70-frame median, ms | Final 70-frame draw median |
| --- | ---: | ---: | ---: |
| A1 control | 18.347 | 16.251 | 8,748.5 |
| B1 gate | 18.050 | 16.361 | 8,590.5 |
| B2 gate | 18.273 | 16.099 | 8,590.5 |
| A2 control | 18.252 | 16.410 | 8,748.5 |

Whole-route paired candidate deltas were −0.297 and +0.021 ms; far-segment deltas were +0.110 and −0.311 ms. Endpoint PNGs were byte-identical. The paired results do not establish an FPS improvement, and the gate affects only the far end of this route. **Reject the candidate**; no product patch, engine pin change or Windows FPS claim. The actual product Separate-thread mode was not timed here.

Private evidence: `/home/yeager/.cache/police-shadow-subgroups/run.log`, `/home/yeager/.cache/police-shadow-subgroups/image.log`, and `/home/yeager/.cache/police-shadow-abba/` (`fixed-run.sh`, `fixed-A1`/`B1`/`B2`/`A2`, `graphics-*`, `near-*`).
