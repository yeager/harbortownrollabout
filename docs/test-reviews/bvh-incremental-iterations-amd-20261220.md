# Spatial indexer incremental passes on AMD X3D

Clean pushed game `main` `50fa8f82`, pinned Godot NG `a1e61e917`. Two isolated local archives differed only in `rendering/limits/spatial_indexer/update_iterations_per_frame`: engine default `10` or `0`. A headless script confirmed both effective settings. The active game and engine were unchanged.

Godot's `RendererSceneCull::update()` calls `DynamicBVH::optimize_incremental()` for geometry and volumes on every scenario. The default makes ten passes per indexer. Zero skips these optional passes; ordinary BVH insert and update remain. Skipping them might worsen spatial-index quality over longer play, so a clear timing gain would be needed before considering it.

An initial focused 120-frame bakery daylight pair at 960 × 600, 100 m view, 75% 3D scale, 24 m sun shadows, fixed 60 Hz simulation and X3D affinity measured 12.3375 ms default versus 12.122 ms zero. Both had identical draw and primitive counts and pixel-identical final images. One pair is inconclusive.

A warm 600-frame control/candidate/candidate/control series then used four fresh user profiles with copied renderer caches and the same X11/OpenGL Compatibility safe-thread settings. All runs retained focus for 600/600 images. All 600 route coordinates matched; median draws were 6,028.5 and median primitives 1,321,591 in every run. The four final PNGs were byte-identical.

| Run | Setting | Median frame | Paired median relative to adjacent candidate |
| --- | ---: | ---: | ---: |
| A1 | 10 | 17.513 ms | +4.811 ms vs B1 |
| B1 | 0 | 12.532 ms | — |
| B2 | 0 | 12.3125 ms | — |
| A2 | 10 | 11.894 ms | −0.426 ms vs B2 |

The default controls drifted by 5.619 ms and the second default run was faster than either candidate. The apparent first-pair gain is therefore not a verified effect of the setting. No project default or engine code was changed. The result is local Linux evidence only, not Windows performance.

Logs, CSV, PNG and isolated projects: `~/.cache/harbortown-bvh-iterations-50fa8f82/`.
