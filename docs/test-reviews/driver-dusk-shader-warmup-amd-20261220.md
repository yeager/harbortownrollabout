# Driver dusk shader first-use warmup on AMD · 20 December 2026

A real fresh-profile splash on the pinned Godot NG `a1e61e917` Linux editor was followed by the existing focused 120-frame bakery route in dry sunset, X11/OpenGL Compatibility, safe render thread, fixed 60 Hz simulation, Performance preset, 100 m view and 75% 3D scale. On clean game main `e74a4461`, route frame 18 at X/Z (−33.657, 2.393) took 120.530 ms and wrote 4,513,792 draw-thread block bytes. A shader-cache-only reuse in a fresh profile removed all draw-thread writes, but the same frame still took 41.676 ms. The latter is a remaining transition cost, not a steady frame-rate result.

A fresh splash cache manifest and syscall trace identified three new `SceneShaderGLES3` files written together on frame 18: `2e5a0b1f836d437a29a72f8811435dc7f6371c1a.cache` (1,632,507 bytes), `fed809743fb73d5c0bc29fa3af46be832f004255.cache` (1,425,807 bytes) and `4b98385a58906e9ac9a792b9a98deb852c82c77a.cache` (1,425,503 bytes). The trace was used for attribution, not timing. Cache-only geometry hides ruled out the police station, other large buildings, parked and moving traffic, and the ambulance body. Hiding the seated driver's subtree removed all three files. Narrow finish probes identified the driver's jacket `BackReflector` and surfaces 0 and 1 of the source trainer mesh. The 94 visible driver surfaces and 44 material instances did not change between route frames 17 and 18; the new light specialization appeared as the vehicle moved. Full probe details and logs: `~/.cache/harbortown-normal-start-perf-e74a4461/attribution.md`.

The game now puts three small boxes using those **live material instances** in the existing offscreen dusk/overlapping-light viewport during the splash. It checks that the expected driver, reflector and trainer parts exist and skips unavailable materials. Headless rendering and other game scenes are unaffected. The graphical `tests/equipment_warmup.gd` passed from an exact staged-tree archive, with all prior equipment samples and no remaining warmup viewports.

A new exact staged-tree archive of game main `957a210f` plus only this source change was compared with clean `957a210f` using fresh XDG profiles. Each profile ran the real splash, then the same 120-frame focused bakery route. Both runs exited 0 with matching player path and traffic checksums, and their final 960×600 PNG files were **byte-identical**. The image was visually inspected with the vehicle, road, buildings, lights and HUD intact.

| Current-main route | Frame 18 | Draw-thread writes at frame 18 | Writes in all 120 frames |
| --- | ---: | ---: | ---: |
| Control | 115.675 ms | 4,513,792 B | 4,513,792 B |
| Three-finish warmup | 46.054 ms | 0 B | 0 B |

Two earlier fresh candidate profiles on `e74a4461` also prebuilt all three cache files and removed route writes; frame 18 took 41.956 and 43.479 ms. One final PNG was byte-identical to control; the other differed in nine HUD pixels, with no changed 3D scene pixel. A single control/candidate/control startup bracket measured 19.02/19.25/18.88 seconds, too little evidence to isolate precise startup cost. The measured improvement is a **first-use stutter** on this Linux route. The remaining 41–46 ms transition, other weather/lighting routes, steady FPS and Windows performance remain unverified. No engine pin or graphics default changed.

Local staged-tree evidence: `~/.cache/harbortown-driver-warmup-staged-957a210f/` and `~/.cache/harbortown-driver-warmup-compare-957a210f/`.
