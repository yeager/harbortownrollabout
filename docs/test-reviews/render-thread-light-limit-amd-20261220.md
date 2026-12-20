# Frame-60 GLES3 light-limit and render-thread diagnosis, AMD, 2026-12-20

All edits were cache-only. The active game and Godot NG source remained untouched. Rain trace: committed game `76e3682d` cache fixture with deterministic weather seed, frozen foliage TIME, and `GPUParticles3D.fract_delta=false`; local engine source build `e3d2808d90`, not the product pin. Pinned-engine comparisons: isolated game main `d78d76fe`, Godot NG `a1e61e917`. All routes used X11, OpenGL Compatibility, X3D cores 0–15, fixed 60 Hz simulation, 960×600, 100 m view, 75% scale, 120 focused frames and fresh XDG profiles. Linux results do not prove Windows performance.

## Frame-60 cause

At default GLES3 global `max_renderable_lights=32`, safe and separate rendering differed in 19,546 pixels on frame 60, including 16,910 in the left station crop x10–311, y231–385. The same crop differed in 17,269 pixels at frame 61. All 456 Light3D paths, camera position/basis and darkness matched at frames 59–61. Only four far warehouse forklift light positions differed by 5–6 mm and four remote inactive blue lights by energy 0.013; local streetlights, scooter beam and ambulance lights had equal values. This rules out a local game light-property change as the direct cause.

Hiding the scooter headlight changed seven source-image pixels and left the safe/separate mismatch exactly unchanged. Hiding either of the two nearest streetlamps individually increased the mismatch (left crop ~20.8k). Hiding all `game.street_lights` each frame reduced the left mismatch from 16,910 to 64 and total mismatch to 2,707; this is diagnostic only and removes nighttime lighting. At (190,310), safe 32-light RGB was (44,55,69); separate and both no-streetlights captures were (84,93,102). A positive streetlight making the safe image darker is consistent with the global light limit displacing another relevant light, rather than simple direct illumination.

The GLES3 source default for `rendering/limits/opengl/max_renderable_lights` is 32. In `drivers/gles3/rasterizer_scene_gles3.cpp`, spot and omni lights are truncated at this count before accepted lights are depth-sorted. In `servers/rendering/renderer_scene_cull.cpp`, each mesh iterates its `geom->lights` HashSet and applies the per-type total cap before scoring by distance/(energy×range) and selecting the per-mesh top lights. Input order can therefore affect the survivors at 32; a tie-break after truncation alone is insufficient. Actual frame-60 selected light IDs were not instrumented.

A cache-only `project.godot` override raised the global cap to 64, keeping the per-object limit 32. All ten checked safe/separate stills at route frames 15, 30, 45, 59, 60, 61, 75, 90, 105 and 120 matched byte for byte; cap32 had 2.2–4.8k rain differences at ordinary stills and 19.5/20.2k at 60/61. Both cap64 runs exited 0 with 120/120 focus. This removes the transient in this route when combined with the cache fixture's `fract_delta=false`. It does not validate all weather or platforms.

## Pinned-engine cap32 versus cap64

The unmodified pinned editor ran dry-night bakery ABBA, A=32 and B=64, in order A1/B1/B2/A2. Four runs exited 0, retained focus 120/120, and matched every route position, draw count and primitive count (median 9,582 draws, 1,293,599 primitives). A images matched byte for byte; B images differed only in eight one-value HUD pixels, with identical 3D content. A/B 3D end images differed in 6,628 lighting pixels.

| Run | Median frame ms | P95 ms | 120-frame sum ms |
| --- | ---: | ---: | ---: |
| A1 cap32 | 28.0995 | 29.621 | 3384.588 |
| B1 cap64 | 28.5375 | 29.800 | 3405.188 |
| B2 cap64 | 28.6175 | 30.626 | 3449.429 |
| A2 cap32 | 28.6815 | 30.524 | 3461.797 |

Paired median changes A−B are −0.438 and +0.064 ms, opposite signs. Cap64 alone has no robust FPS gain here.

Pinned safe-thread frozen-view checks used four cameras (townhouses, square, waterfront, depot), occlusion off/on/restored, at both day and night for both capacities. All processes exited 0 and matched draw counts within each view. All eight daylight off/on images were byte-identical across capacities. At night, cap64 changed illumination versus cap32: off-image differing RGB pixels were 93,005 townhouses, 49,704 square, 43 waterfront and 2,648 depot; on-image counts were 93,008 / 49,800 / 12 / 2,762. The broad but subtle ground/inside-gate changes were visually inspected in townhouses; this is a graphics choice requiring wider acceptance.

## Current-engine cap64 render-thread comparison

Current locally built e3d editor ran the same committed `d78d76fe` snapshot with cap64 on the dry-night bakery route, A=safe, B=separate, order A1/B1/B2/A2. All four exited 0, retained focus 120/120, had identical per-frame route positions and median 1,293,599 primitives. Safe median draws 9,582; separate 9,592.5, reflecting reported-counter scheduling. Final 3D images were pixel-identical across all runs; safe/separate PNGs differed only in six HUD pixels at x393, y580–586. The two A PNGs matched, as did the two B PNGs.

| Run | Median frame ms | P95 ms | 120-frame sum ms |
| --- | ---: | ---: | ---: |
| A1 safe | 28.6025 | 31.588 | 3459.992 |
| B1 separate | 21.788 | 25.160 | 2922.551 |
| B2 separate | 22.5515 | 28.468 | 3026.745 |
| A2 safe | 29.0770 | 30.985 | 3484.302 |

Paired median savings were 6.8145 and 6.5255 ms on this local dry route. This supports a Linux performance gain for the combination, not Windows performance or full weather parity. Separate mode remains experimental. A complete matching editor/templates build for Linux exists, but feature-complete Windows/macOS artifacts from the same revision and native platform checks do not. Local MinGW/Wine diagnostics in `godot-ng/misc/harbortown/LOCAL_WINDOWS_CROSS_BUILD.md` do not satisfy them. No engine pin, game default or release was changed.

## Next implementation candidate

At cap32, a stable selection could rank all visible lights by relevance before truncation, with a deterministic RID tie-break. Both the global GLES3 list and per-mesh HashSet path need coverage; changing sort order after either cap is insufficient. Instrument the actual light IDs selected for the frame-60 sidewalk mesh in safe/separate mode, then prototype bounded top-N selection, compare CPU cost and image parity across rainy and dry routes and many light-heavy views. The cap64 option also needs broader night-image acceptance and Windows/RTX testing before it could become a default. No untested source patch was applied.

Private evidence: `~/.cache/harbortown-frame60-lighttrace/{safe,separate,scooter-*,left-*,right-*,street-*,cap64-*}/` and `~/.cache/harbortown-cap64-pinned/{a1,b1,b2,a2,thread-*,frozen-*}/`.
