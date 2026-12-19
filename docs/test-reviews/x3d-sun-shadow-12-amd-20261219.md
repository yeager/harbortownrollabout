# Shorter sun shadows after X3D affinity — AMD, 2026-12-19

The earlier 24 m versus 12 m Performance-preset sun-shadow comparison found no repeatable frame-time gain when Godot could run on all CPU clusters. The new local X3D launcher removes a large CPU bottleneck, so the existing benchmark options were compared again on the same bakery route. This is a new operating condition, not a change to the previous result. Pinned Godot NG `a1e61e917` used X11/OpenGL Compatibility, safe render thread, 960 × 600, fixed 60 Hz simulation, evening rain, 100 m view, 75% 3D scale, no adaptive graphics and no radio. Runs were ordered 24 m / 12 m / 12 m / 24 m using `--short-sun-shadows` and `--near-sun-shadows` through `tools/run_local_x3d.sh`.

| Run | Shadow range | Median frame | P95 frame | Median draws | Median primitives |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1 | 24 m | 16.20 ms | 20.53 ms | 9,058.5 | 1,279,899.5 |
| 2 | 12 m | 15.45 ms | 21.79 ms | 5,728 | 981,624 |
| 3 | 12 m | 14.79 ms | 19.57 ms | 5,728 | 981,624 |
| 4 | 24 m | 15.95 ms | 19.83 ms | 9,058.5 | 1,279,899.5 |

All 480 frames retained focus; all four runs exited 0 without error or warning lines. Player and traffic/tram checksums matched. The paired median control-minus-candidate differences were 0.61 and 1.11 ms, with 83/120 and 101/120 candidate frames faster. P95 improved in one pair and worsened in the other. The 12 m choice removed 3,330.5 median draws and 298,275.5 median primitives. Both controls and both candidates each produced matching final-image hashes. A reviewed control/candidate pair differed in 110,481 of 576,000 RGB pixels, across the scene, because the shorter range visibly changes lighting and shadows. This visual cost and the mixed tail times do not justify changing the Performance preset for a small further median gain. The 24 m default remains. Linux measurements do not establish Windows or macOS behavior.

Private logs, CSVs and images: `~/.cache/harbortown-x3d-shadow-amd/`. Prior unrestricted-CPU comparison: [Performance preset night shadows](performance-preset-night-shadows-amd-20261219.md). The X3D affinity validation is [here](x3d-cache-affinity-amd-20261219.md).

## Single shadow map at the full 24 m range

A separate cache-only profiler copy relaxed the existing `--single-shadow-map` limit to test one orthogonal sun-shadow map at the **same 24 m reach** as the normal two-split map. This differs from shortening the range to 12 m. Four X3D bakery drives used the pinned engine, identical seeded shader caches, equipment warmup, 120 focused frames each and control/candidate/candidate/control order. Player, traffic and tram paths matched, and the draw thread wrote no shader cache during the routes. No active source or default changed.

| Measure | Two splits 1 | Single map 1 | Single map 2 | Two splits 2 |
| --- | ---: | ---: | ---: | ---: |
| Median frame (ms) | 15.416 | 16.430 | 19.018 | 16.775 |
| P95 frame (ms) | 17.59 | 27.78 | 24.22 | 20.21 |
| Median draws | 9,065 | 9,063 | 9,063 | 9,065 |
| Median primitives | 1,272,299 | 1,272,215 | 1,272,215 | 1,272,299 |

The single-map variant was slower in both adjacent comparisons and saved only two median draws. Its two final images matched each other, but the control/candidate pairs changed 18,805 and 21,765 RGB pixels respectively; even the two controls differed by 3,078 pixels from dynamic rain. The quality change and slower frames reject this variant. The 24 m two-split default stays. Linux results do not prove Windows performance. Private CSVs, logs, images and diagnostic script: `~/.cache/harbortown-single-shadow-24/`.
