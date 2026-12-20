# Current-main cap64 render-thread check (2026-12-20)

Exact committed game main `c90a0308` was archived into this isolated cache. Only `project.godot` in the archive was changed to set `rendering/limits/opengl/max_renderable_lights=64`. The locally built Godot NG editor from engine `e3d2808d90` (SHA-256 `6c47537da838a5b90192ffe4cef111ae1d23f9dbea2b84052a931316ee82c033`) imported it. Active game/engine trees and product pin were untouched.

Dry-night bakery drive, 120 frames, X11 OpenGL Compatibility, 960x600, Performance preset, 100 m view, 75% 3D scale, no adaptive graphics or radio, CPU 0-15. An initial warmup lost focus and was excluded. An initial global-cache ABBA passed but used shared Mesa cache and is secondary evidence. A subsequent isolated-Mesa attempt used an incomplete seed and was excluded. The accepted fresh-profile sequence p1/q1/q2b/p2 used the same complete Mesa and Godot shader-cache seeds without a competing build. An attempted q2 between q1 and q2b failed the completed-draw check at frame 1; q2b is a fresh-profile retry. All four accepted runs exited zero, retained focus 120/120, matched each player world X/Z position and traffic trajectory checksum `1298381367`. A=safe, B=separate.

| Run | Frame median ms | P95 ms | 120-frame sum ms |
| --- | ---: | ---: | ---: |
| A1 safe | 25.4425 | 27.205 | 3030.85 |
| B1 separate | 19.0255 | 20.717 | 2298.48 |
| B2 separate retry | 19.4385 | 21.554 | 2353.35 |
| A2 safe | 24.901 | 26.771 | 3001.45 |

Paired median savings were 6.417 and 5.4625 ms on this Linux AMD route. The seeded Godot shader-cache manifest was 57 files and SHA-256 `a47f742f3f31be38201471e963497f933cf9046059427214ebbfd5d95d740357`; the complete Mesa seed was 7,037 files and SHA-256 `e72614e68ee71a988c08390f8cca5ca535adc70b366fca298`. Both manifests were byte-identical after every accepted run. Final images changed 27 pixels between safe runs, 19 between separate runs, and 60 in A1/B1 cross-mode, largely tiny upper-right and edge pixels. The [safe](images/render-thread-cap64-safe-current-main-20261220.png) and [separate](images/render-thread-cap64-separate-current-main-20261220.png) endpoints were visually inspected with the road, ambulance, buildings, lights and HUD intact. Accepted evidence: `p1/`, `q1/`, `q2b/`, and `p2/` each contain `frames.csv`, `end.png`, and `run.log`. Rejected logs: `warm/`, `m1/`, `n1/`, `n2/`, `q2/`. This dry route captures only the endpoint; no live-rain parity test was done here.

Separate mode still emits Godot's experimental warning. The failed q2 run and an earlier isolated-cache B2 that missed a completed draw at frame 66 are additional reliability concerns. This is Linux-only FPS evidence; it does not validate live rain, Windows/macOS, hardware RTX frame rate, or an engine pin/default change. It strengthens the case for addressing light-selection/rain parity and draw reliability before enabling the separate thread.
