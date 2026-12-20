# Medical helicopter fixed detail batch, isolated AMD trial

Clean game `main` `c9a7e08d`, pinned Godot NG `a1e61e917`. The candidate and control were built in separate local caches; active product files, engine and pin were unchanged.

The GLB contains 325 nodes, 317 meshes and 14 materials. Excluding descendants of `MainRotor` and `TailRotor`, 123 one-surface `Composite and rubber` and 112 one-surface `Rotor metal` meshes are fixed. A cache-only builder combined their 34,400 + 23,068 triangles into a 1.9 MB two-surface resource. The runtime trial hid the 235 original visual layers, retaining named nodes, rotor branches, pilot, lamps, beacon, lighting and collision. The pinned `hospital_helicopter.gd` scenario passed.

Matched 120-frame helicopter-following daylight A/B captures used X11/OpenGL Compatibility safe thread, 960 × 600, 100 m view and 75% 3D scale. The helicopter stayed in view. The end images differed in 2,355 of 576,000 pixels, entirely inside its bounding box `(367,251)`–`(565,367)`. Both inspected images retain its silhouette and detail. End-frame draw calls fell from 1,457 to 991, while primitives rose from 161,178 to 266,462.

Warm 600-frame A/B/B/A used the same route, focused throughout, pinned X3D CPUs `0-7,16-23`, fixed 60 Hz simulation, Performance preset, no adaptive graphics, 24 m sun shadow and no radio. The shader cache stabilized at 99 files and stayed unchanged. Player positions and graphics settings matched across all runs.

| Run | Median frame | P95 frame | Median game update | Median draws | Median primitives |
| --- | ---: | ---: | ---: | ---: | ---: |
| A1 original | 8.768 ms | 10.253 ms | 2.7705 ms | 1,529 | 164,530 |
| B1 batch | 8.6545 ms | 10.327 ms | 2.7685 ms | 1,063 | 269,814 |
| B2 batch | 8.367 ms | 9.497 ms | 2.691 ms | 1,063 | 269,814 |
| A2 original | 8.5855 ms | 9.387 ms | 2.7045 ms | 1,529 | 164,530 |

Paired per-frame median savings were 0.1705 and 0.1835 ms. The two original medians drifted by 0.1825 ms, as much as the apparent gain. Original end images match exactly across A1/A2, as do candidate end images across B1/B2; A/B differs in 2,210 pixels, again confined to the helicopter. The 466 fewer draws come with about 105,000 more rendered primitives because of the larger culling box. This is insufficient to adopt the candidate as a verified FPS improvement. No production change was made. Linux measurements do not establish Windows performance.

Private reproducible candidate, scripts, logs, CSV and images: `~/.cache/harbortown-medical-heli-batch/` (`project/`, `base/`, `short/`, `abba/`).
