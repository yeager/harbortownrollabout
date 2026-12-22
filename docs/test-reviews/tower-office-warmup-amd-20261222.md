# Tower-office shader warmup — AMD Linux

The rainy Bakery hitch identified in [the owner trace](frame512-tower-bind-amd-20261222.md) is reduced by sampling the exact live back-wall and glazing meshes before the first view. Two one-instance MultiMeshes retain the live meshes, materials, instancing options and shadow settings in the existing offscreen omni-only warmup region. The city geometry and lighting are unchanged.

## Mechanism and cold control

An isolated pinned-build2 diagnostic records both target variant-1/specialization-26477179 binds at startup scene frame 2 instead of route scene frame 580. Startup binds take 14.863/13.417 ms; total launch overhead was not isolated. The focused diagnostic pair has identical trajectories, draw/primitive counts and decoded endpoint RGB pixels. CSV frame 512 falls from 51.350 to 18.032 ms. The timers include driver binding/linking work and do not isolate compile-only time.

Product Godot NG build2 `26443087b` repeats the cold-cache result on exact game `816776cef7161597f4ed8dc64d963e4bbf396c61`: frame 512 is 50.336 ms control versus 17.346 ms candidate. The following warm-cache ABBA uses fresh absolute XDG profiles seeded only with that variant’s own shader caches.

| Run | Median ms | P95 ms | Frame 512 ms |
| --- | ---: | ---: | ---: |
| A1 control | 17.235 | 20.847 | 19.876 |
| B1 candidate | 17.313 | 19.498 | 16.926 |
| B2 candidate | 17.491 | 19.753 | 16.967 |
| A2 control | 17.718 | 20.265 | 19.156 |

All four measured runs retain 600/600 focused samples, player checksum 3378601536, traffic trajectory 1327399636, matching draw/primitive sequences and zero differing endpoint RGB pixels. Paired frame-512 reductions are 2.950/2.189 ms; paired P95 reductions are 1.349/0.512 ms. Whole-route median changes are smaller than control drift, so no general steady FPS gain is established.

## Conditions and functional checks

Sequential AMD X3D cores 0–7/16–23, X11 OpenGL Compatibility, Safe render thread, fixed 60 Hz simulation, 960×600, 75% 3D scale, 100 m view, 24 m sun shadows, rainy Bakery drive, no adaptive graphics or radio, and equipment warmup. Locale is explicitly English in both variants. An existing X11 refresh-rate `monitors` diagnostic appears; no script error or completed-draw/focus rejection occurred in accepted runs. Preliminary wrong-locale/unfocused pairs and a start with an incomplete import were excluded.

The graphical `equipment_warmup` scenario now verifies that both live tower meshes are sampled with the correct instancing/shadow properties and that all warmup viewports are released. Its observer supports samples that inherit their mesh material instead of assuming every sample has an override. The test passes, and its normal 1280×720 menu image was reviewed. A deferred explicit window size avoids the custom SceneTree’s initial 64×64 viewport during capture.

Evidence is retained under `/home/yeager/.cache/hb-frame513-evidence/tower-candidate/` (`control-XNqAyz`, `run-bAexn9`) and `/home/yeager/.cache/hb-tower-main-evidence/` (`control-1QdzDM`, `candidate-MOt7DA`, ABBA markers/summary and menu logs). This establishes a targeted Linux hitch improvement; Windows/macOS FPS and broader renderer behavior remain unverified.
