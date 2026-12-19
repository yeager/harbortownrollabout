# Repeated GLES3 AABB/UV uploads — AMD, 2026-12-19

Godot NG's GLES3 scene loop uploads three uniform values for every surface's compression AABB and UV scale. For uncompressed surfaces the values are always the same. A local diagnostic engine retained the original uploads and counted 546,509 uncompressed triplets in the color pass, 13,438 in the transparent pass and 218,791 in the shadow pass during the warm-equipment 120-frame bakery run plus scene setup/teardown. Of those, 442,127, 6,820 and 190,024 respectively followed another uncompressed surface using the same shader binding. The total 638,971 redundant triplets represent at most 1,916,913 removable `glUniform` calls in that full process, not per measured frame.

A reversible local-engine candidate skipped only the three constant uploads when the preceding surface in the same render-list invocation was uncompressed and the shader/variant/specialization binding had not changed. Compressed surfaces and binding changes reset the condition. No gameplay geometry, materials or render settings changed. The editor was built locally from the same fork source and options as the control; the game remained pinned to `a1e61e917` and the engine source was restored and rebuilt clean after the experiment.

Two four-run series used baseline/candidate/candidate/baseline and the reverse order. Every run used the X3D 96 MiB L3 cluster, safe OpenGL Compatibility rendering, 960 × 600, fixed 60 Hz simulation, Performance preset, 130 m view, 75% 3D scale, evening rain, adaptive graphics off, no radio, existing equipment warmup and identical seeded shader caches. All 960 measured frames had focus and no draw-thread cache writes or runtime warnings/errors. Player, traffic and tram checksums matched; every run submitted 10,596 median draws and 1,570,217 median primitives. Both control and candidate final views were inspected with vehicle, street, buildings, lights and HUD intact; dynamic rain pixels differed between captures.

| Series | Control 1 | Candidate 1 | Candidate 2 | Control 2 |
| --- | ---: | ---: | ---: | ---: |
| Original order, median frame (ms) | 17.513 | 18.974 | 19.332 | 19.235 |
| Original order, median render setup CPU (ms) | 5.507 | 6.095 | 6.287 | 6.025 |
| Original order, p95 frame (ms) | 19.474 | 23.179 | 22.534 | 24.466 |
| Reverse order, median frame (ms) | 18.019 | 20.615 | 17.646 | 18.107 |
| Reverse order, median render setup CPU (ms) | 5.822 | 6.612 | 5.682 | 5.842 |
| Reverse order, p95 frame (ms) | 20.177 | 27.999 | 19.331 | 19.837 |

In the reverse series the candidates ran first and last; table columns group them by mode for reading. The original-order candidates were slower than nearby controls. In reverse order one candidate was much slower and one was 0.461 ms faster than the adjacent control. Control variation and candidate variation exceed a reliable gain. The candidate is not published or enabled. Linux results do not establish Windows performance.

Private patches, matching editor binaries, build logs, CSVs and PNGs: `~/.cache/harbortown-gles-uncompressed-uniforms/`. The isolated patches are `uncompressed-diagnostic.patch` and `uncompressed-candidate.patch`; `run_abba.sh` and `run_reverse.sh` reproduce the two series.
