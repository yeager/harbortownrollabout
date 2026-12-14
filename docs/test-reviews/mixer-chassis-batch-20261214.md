# Concrete-mixer chassis batch trial — 2026-12-14

The two construction-site mixers accounted for 1,468 draw calls in the held close-pump view. An opt-in local prototype reused `ParkedVehicleBatch` to combine opaque fixed geometry from the imported tipper chassis while excluding the six wheel pivots, removed tip bed and ram, indicator, beacon, headlight and reversing lenses. In the actual scene 204 source meshes per mixer were eligible. The drum, chute, wheels, lights, occupants and source node names remained separate. `tests/construction_site.gd` passed with a fresh user-data directory.

A four-block A/B/B/A test in the pinned Godot NG OpenGL renderer on the local Radeon compared the same frozen scene with sources versus merged meshes. It collected 640/640 focused frames. The close-pump view fell from 24,386 to 23,996 draw calls, but primitives rose from 2,453,528 to 2,454,526. Its two normal frame medians were 37.614 and 35.806 ms; merged medians were 34.620 and 33.329 ms. Both fixed-view image pairs were pixel-identical. The overview view had identical draw calls, primitives and images in both modes because the mixers were already culled there.

The benchmark gained a correct `--construction-site` route on the road lane beside the tramway. A first attempt at 37.35 m put the vehicle on the tram lane and failed the travel assertion; the corrected `tram.SOUTH + tram.LANE_OFFSET` route passed. The two 120-frame runs below used identical player path checksum `2706820328`, traffic trajectory checksum `1298381367`, 11 moving traffic actors, 960 × 600, 75% 3D scale, 130 m view and 24 m sun shadow range. No frame lost focus. This is actual game driving, but it covers only a short 16.2 m stretch near the site and uses independent processes.

| Route | Median frame | p95 frame | Median draw calls | Median primitives | Median game update |
| --- | ---: | ---: | ---: | ---: | ---: |
| Normal | 45.56 ms | 51.97 ms | 15,589 | 1,818,836 | 8.70 ms |
| Merged chassis | 50.28 ms | 59.16 ms | 15,298 | 1,843,646 | 9.60 ms |

The candidate saves about 291 calls on this route, but it submits about 24,810 more primitives and its frame-time distribution is worse. The independent runs cannot establish the exact cost of the merge, yet they do not justify enabling it. The final screenshots differed by 35 pixels in changing radio UI; vehicle/world appearance was visually inspected. The prototype was removed from `vehicles/concrete_mixer.gd` after testing. No game asset, production renderer path or graphics default changed. The new benchmark route remains for future comparisons.

Raw logs, CSVs and images: `~/.cache/harbortown-tests/goal-perf-20261214/mixer-batch-held2/` and `mixer-drive-{a2,b2}/`. Windows RTX 4060 performance remains unverified.
