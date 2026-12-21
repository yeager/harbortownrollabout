# Depot food-prop shader warmup — rejected isolated prototype

Exact game main was archived on the AMD yeager workstation and imported with pinned Godot NG build 2. A separate instrumented copy of that revision mapped first-use key `35d0e8fda4d8ab34e500fb219fa5e8bbf2d47770` to five textured food/ice-cream PlaneMesh props under `scripts/shop_street.gd`. The candidate sampled the live Margherita pizza finish in the existing yard and street warmup views. An instrumented fresh run moved about 74 ms of that key's link-status work before route frame 1, but another 8.8 ms variant remained at route frame 10. The instrumented timing is shader-order evidence only.

Four fresh absolute XDG profiles ran a pinned, uninstrumented 30-frame dry-night Depot A/B/B/A using the Performance preset, 100 m view, separate render thread, fixed 60 Hz simulation, and existing equipment warmup. A is exact main; B is the candidate. All 120 frames were focused; every position, draw call, primitive count and effective scale/view/shadow/occlusion setting matched, and all endpoint PNGs were byte-identical (SHA-256 prefix `7f638e4299ce609e`).

| Run | Frame 10 | p99 frame | Frames >100 ms |
| --- | ---: | ---: | ---: |
| A1 | 64.38 ms | 64.38 ms | 0 |
| B1 | 62.26 ms | 62.26 ms | 0 |
| B2 | 63.42 ms | 63.42 ms | 0 |
| A2 | 65.47 ms | 65.47 ms | 0 |

The ~2 ms frame-10 change is small relative to the warmup work and does not establish a meaningful product improvement. The separate fire-engine lens prototype also failed to move its key. Neither prototype was promoted. Raw logs and images are in `trace1` and `compare/{a1,b1,b2,a2}` in this cache directory. Linux evidence does not establish Windows performance.
