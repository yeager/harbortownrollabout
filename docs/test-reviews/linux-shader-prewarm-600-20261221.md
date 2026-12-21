# Isolated shader prewarm promotion review — AMD Linux

Source: exact game main `387aa510` extracted to `/home/yeager/.cache/harbortown-prewarm-control-game/`; candidate is `/home/yeager/.cache/driver-roof-audit-387/game/`. Pinned **uninstrumented** Godot NG build2 `26443087b` (`godot-4.8`) ran all timing comparisons. The product candidate changes only `scripts/equipment_warmup.gd` and the matching expectations in `tests/equipment_warmup.gd`; an isolated timestamp-only line in `tools/station_frame_times.gd` is shared by control and candidate and was inactive in these runs. No active repository was edited during measurement.

The original offscreen `yard` viewport was freed on its first post-draw callback, when it reported zero visible draws and a black 16 × 16 texture. The candidate keeps the `yard` and separate spot-only `street` viewports until their second callback, using `UPDATE_ALWAYS` while they live. It samples the **live** mooring buoy shell and work-yard drain cast-iron materials in both lighting views. An isolated instrumented probe confirmed the buoy key `ed589495...` and drain key `d6b4ba82...`, including spot-only specialization `26477175`, move entirely before the measured route. Other materials are unaffected in the source.

The accepted timing set used four fresh absolute XDG data/config/cache profiles in A/B/B/A order, each verified empty before launch. A=control, B=candidate. All runs used the same X11/OpenGL Compatibility renderer, separate render thread, fixed 60 Hz simulation, 960 × 600, evening rain, Performance preset, 100 m view, 0.75 3D scale, 24 m sun shadows, equipment warmup, VSync off, and 600 focused bakery driving frames. Every frame's player position, draw calls, and primitives matched. Player checksum `3378601536` and traffic trajectory checksum `1327399636` matched. All four endpoint PNGs were byte-identical (SHA-256 `bf76088290e27b03459db20aaf7f3f56c0cf729563fa5797aedbcde8de0cbb16`); no script errors were logged.

| Fresh Mesa/Godot caches | A1 control | B1 candidate | B2 candidate | A2 control |
| --- | ---: | ---: | ---: | ---: |
| Median frame | 23.06 | 22.49 | 23.18 | 22.88 ms |
| p95 | 42.09 | 26.08 | 26.89 | 40.68 ms |
| p99 | 145.03 | 116.77 | 117.60 | 149.78 ms |
| Maximum | 251.06 | 261.73 | 257.30 | 265.13 ms |
| Frames over 33.33 ms | 51 | 21 | 24 | 53 |
| Frames over 100 ms | 20 | 7 | 7 | 20 |
| Frame 160, buoy | 224.41 | 24.58 | 23.28 | 239.80 ms |
| Frame 409, drain plus another shader | 232.15 | 116.77 | 117.60 | 222.01 ms |
| Frame 219, unidentified shaders | 251.06 | 261.73 | 257.30 | 265.13 ms |
| Equipment warmup setup | 5428 | 5272 | 5260 | 5238 ms |
| City-ready scene setup | 9330 | 9923 | 9157 | 9730 ms |

The reviewed graphical menu capture is [here](../verification/shader-prewarm-menu-20261221.png). The two matched pairs both remove the buoy first-use spike and reduce the drain frame, with 20→7 frames over 100 ms. Frame 219 remains a 250–265 ms spike, and the maximum did not improve. Median timing varies by less than 1 ms, so this is a stutter reduction, **not** evidence of higher steady FPS. The startup and equipment setup times overlap substantially across conditions; a normal splash wall-clock comparison was not measured.

A secondary A/B/B/A with the **same seeded Mesa cache** in four fresh profiles also matched all route positions, draws, and PNGs. Its control already had zero frames over 100 ms, so it is secondary for cold stalls. It still showed frame 160 at 47.16/47.95 ms in controls versus 22.61/24.46 ms in candidates and frame 409 at 44.44/43.16 versus 34.03/35.20 ms. Frame 219 stayed near 50 ms. This supports a narrower named-material first-use effect with driver cache present.

Verification: graphical `tests/equipment_warmup.gd` reached the menu and passed after updating its expected buoy light mask and drain sample count; the captured menu image was visually inspected with the vehicle tiles and controls intact, no script errors, and no warmup viewport left alive. `tests/vehicle_occupancy.gd` passed 132 road selections, but **this is one test, not the full project scenario suite**. The full required 132-scenario suite passed on the isolated candidate with pinned Godot NG build 2, fresh absolute XDG profiles per case, and the repository scenario runner (132/132, zero nonzero exits, zero script errors). A native Windows performance check has not been run, and Linux measurements do not establish Windows performance.

Promotion gate: the full scenario suite and graphical splash check passed; the isolated two-file candidate was reviewed. The remaining seven cold spikes and normal splash startup timing remain open. Windows performance remains unmeasured.

Evidence: fresh A/B/B/A profiles under `/home/yeager/.cache/harbortown-prewarm-fresh-abba-600/{a1,b1,b2,a2}/`; seeded-Mesa profiles under `/home/yeager/.cache/harbortown-prewarm-abba-600/{a1,b1,b2,a2}/`; graphical splash `/home/yeager/.cache/harbortown-prewarm-gates/splash2/`; occupancy `/home/yeager/.cache/harbortown-prewarm-gates/occupancy/`. The isolated candidate files are `scripts/equipment_warmup.gd` and `tests/equipment_warmup.gd` within `/home/yeager/.cache/driver-roof-audit-387/game/`.
