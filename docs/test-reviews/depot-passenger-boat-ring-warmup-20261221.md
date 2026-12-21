# Depot passenger-boat lifebuoy shader warmup

Exact game main `6e03ecb5` was archived twice on the AMD yeager workstation. The installed pinned Godot NG build 2 (`26443087b`) ran all product comparisons; a separately instrumented copy of that revision supplied shader/RID attribution. The active dirty worktree was untouched.

The fresh-cache dry-night Depot route without existing equipment warmup had seven frames over 100 ms. Enabling the already-shipped warmup reduced that count to two without changing any of the 120 positions, draw/primitive counters, effective settings, focus states or final PNG. The remaining frame 108 linked shader key `7b3251540d89659c078083b72b69ce66e5289215`. Isolated engine material and mesh RID logging mapped this key to the live passenger boat's `Lifebuoy -1` and `Lifebuoy 1` mesh nodes. The candidate samples the first ring's active material in the existing yard and street warmup views; it adds no world geometry, viewport or light. An instrumented fresh run moved 83.7 ms of link-status work before route frame 1, leaving 5.6 ms at frame 108. These instrumented timings are key-order evidence, not product frame timings.

Four fresh absolute XDG profiles ran a matched, uninstrumented 120-frame A/B/B/A on exact main with `--warm-equipment`, OpenGL Compatibility, separate render thread, fixed 60 Hz simulation, 960×600, dry night, Performance preset, 100 m view, radio/adaptive graphics off. A is current main and B is the candidate. All 480 frames retained focus; every player position, draw call, primitive count and effective scale/view/shadow/occlusion setting matched, and all final PNGs were byte-identical (SHA-256 prefix `daa0805daf7b3ac8`).

| Run | Frame 108 | Frames >100 ms | p99 frame | Median frame |
| --- | ---: | ---: | ---: | ---: |
| A1 | 125.56 ms | 2 | 105.20 ms | 24.92 ms |
| B1 | 38.23 ms | 0 | 76.83 ms | 22.99 ms |
| B2 | 34.94 ms | 0 | 75.88 ms | 22.63 ms |
| A2 | 113.02 ms | 1 | 98.62 ms | 22.37 ms |

Frame 10 stayed near 97–105 ms across all runs and is a separate first-use/startup issue. The A1–A2 median drift is too large to claim a steady-FPS gain; the supported gain is removal of the identified frame-108 stutter. A graphical warmup test confirmed the live boat-ring material identity appears in both light views and that warmup views are released; the [menu capture](../verification/depot-boat-ring-warmup-menu-20261221.png) was inspected. Linux evidence does not establish Windows performance.

## Remaining near-start frame 10

An isolated exact-main `c01da664` follow-up kept the existing equipment warmup and traced the separate frame-10 stall on pinned Godot NG build 2. Three first-use GLES link-status query groups took about 19.8, 10.0 and 9.2 ms. Engine material/mesh RID mapping and live scene-tree enumeration associated the largest shader key `21c5ed5eed9ce911f0578cf4bc50c41e5236f1a3` with six fire-engine rear indicator, reversing and tail-lamp meshes. Key `35d0e8fda4d8ab34e500fb219fa5e8bbf2d47770` mapped to five food/ice-cream prop meshes. The third key `dfd41136975de07f913983863f24c47398e72d06` had eight material/mesh RIDs without an identified live scene-tree owner in this trace.

Two isolated prototypes sampled the fire-engine tail-lamp finish in existing splash light views. A material-only sample left about 20.1 ms of the `21c5…` link-status work at route frame 10; sampling the exact live tail-lamp mesh and material left 19.9 ms. Neither moved the key before measured frames. These probes are rejected without product timing or code changes. Frame 10 also includes other shader and non-shader work, so it remains unresolved. Raw diagnostic evidence is under `/home/yeager/.cache/depot-start-20261221/{trace,candidate-trace,mesh-trace}`. Linux evidence does not establish Windows performance.
