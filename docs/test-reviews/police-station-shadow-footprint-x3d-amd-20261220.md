# Police-station shadow footprint on AMD X3D

This follow-up used a clean `git archive` of pushed game main `66be22b04b080affcc71fa764ddbdc97034cd452` at `~/.cache/harbortown-police-shadow-66be/game`, imported with the pinned Godot NG `a1e61e917` Linux editor. Only the cache copy of `tools/station_frame_times.gd` was instrumented. The active game and engine were not changed. All accepted X11/OpenGL Compatibility diagnostics exited 0. The bakery route used X3D CPUs `0-7,16-23`, safe render thread, 130 m view, 75% 3D scale and fixed evening rain or daylight settings. The held scene hid weather particles and paused time for pixel comparisons. These toggling probes **do not measure FPS**.

The building root is the imported `environment/polisstation.glb` plus runtime yard, entrance, rear-walk and cycle-parking details. The GLB contains 287 nodes, 286 meshes and 287 primitives. Its repeated small pieces include 42 each of raised window headers, dark reveals, granite sills and mullions. `scripts/station_windows.gd` already groups repeated window trim in `MultiMesh`; yard fence bars are also already instanced. Avoid repeating that batching work.

The cache-only subgroup probe selected 30 of 84 direct police-station children. It measured each child twice at held bakery frames 150 and 500: by masking its visible geometry, and by disabling only its shadow casting. Both operations were restored and original counters required to return. The selected children contributed approximately 480/485 of the parent root's 532/537 shadow-only draw delta. Largest measured groups were:

| Direct child | Frame 150 / 500 shadow-only draw delta | Eligible geometry nodes |
| --- | ---: | ---: |
| `PoliceVehicleYard` | 152 / 157 | 1,065 |
| Imported `Polisstation` | 149 / 149 | 148 |
| `Cycle parking sign` | 42 / 42 | 43 |
| `Reception door kick plates` | 20 / 20 | — |
| `Police entrance drain` | 14 / 14 | — |
| Each of four cycle-parking hoops | 13 / 13 | — |
| `Police entrance intercom` | 11 / 11 | — |

The remaining ~52 draws came from smaller children, including wall lamps and planters. Mask and shadow-off draw deltas matched for the selected groups at these views, so their measured submissions were shadow-only. These subgroup deltas need not be additive in general because visibility and occlusion can interact.

The second probe compared 960×600 stills after eight completed draws in four phases: baseline twice, station shadows off, and shadows restored. Visible primitive counts remained unchanged; baseline pairs and restored images were pixel-identical in every accepted case.

| Held view | Baseline → shadows-off draws | Shadow primitives removed | Changed pixels, baseline vs off |
| --- | ---: | ---: | ---: |
| Daylight, route frame 500 | 5,808 → 5,808 | 0 | 0 / 576,000 |
| Evening rain, frame 500 | 8,888 → 8,351 | 34,566 | 0 / 576,000 |
| Evening rain, frame 150 | 13,320 → 12,788 | 39,234 | **5,821 / 576,000** |

At frame 150, changed pixels lie in rectangle X 0–278, Y 159–531 around the left-side station/sidewalk shadow. Their mean absolute per-channel difference is ~0.045 and maximum channel difference is 46. This visible near-view change rejects globally disabling police-station shadows. The far evening view shows submission without a changed image for one forward camera position; it does not prove a safe distance cutoff for other cameras or times. At benchmark day phase 0.27, the sun elevation is approximately 7.75°, so a 9.4 m building can cast a ground shadow around 69 m long. A view-dependent gate would need conservative sun-direction, shadow-volume and all-camera handling, including rear/mirror views. No such safe minimal candidate follows from these probes. Prior small parked-fitting shadow removal reduced draws without repeatable FPS gain. **No ABBA or production change was made.**

Private evidence: `~/.cache/harbortown-police-shadow-66be/{import.log,check.log,check2.log,check3.log,f150b/run.log,f500/run.log,foot-day500,foot-evening500,foot-evening150}`. The initial `f150/run.log` stopped on a cache-script child-type error and is excluded. The footprint stills turn off rain particles only during capture, so they test stationary geometry and shadows, not full weather parity. Linux X3D results do not establish Windows performance.
