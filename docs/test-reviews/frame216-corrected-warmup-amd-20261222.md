# Rejected quay shader warmup after corrected light overlap — AMD Linux

Exact game main `33c2431e` was copied into isolated control and candidate directories. Candidate changed only `scripts/equipment_warmup.gd`. It sampled the live east `Kajmur` mesh under sun, omni and spot lights; `Restaurant timber terrace` and the live `Quay railing posts8` MultiMesh were sampled under sun and omni. Both temporary views rendered offscreen for three draw callbacks. Neither the active game nor engine was changed.

The corrected light overlap matches the GLES3 specialization bits: `26477171` leaves omni and spot enabled; `26477179` disables spot but uses omni. An isolated build2 diagnostic editor logged the exact live mesh/material combinations with those specializations near the route start, and the frame-216/221 target combinations did not compile again. The earlier sun/street-only candidate sampled the wrong specializations and was rejected before product timing. Diagnostic `diag2.log` is evidence for shader identity, not product FPS.

The product engine was pinned Godot NG build2 `26443087b`. A/B/B/A used four fresh absolute XDG profiles seeded only with the same variant's own shader caches after one 600-frame warmup per variant. Runs were sequential on AMD X3D cores 0–7/16–23, X11/OpenGL Compatibility, Separate thread, fixed 60 Hz simulation, 960×600, rainy Bakery drive, 75% scale, 100 m view, Performance settings, 24 m sun shadows, no adaptive graphics or radio, and VSync off. All six accepted runs exited zero, retained 600/600 focus, matched player checksum `3378601536` and traffic checksum `1327399636`. The four measured endpoint PNGs were byte-identical (SHA256 `dd3837041baa1612e7e09952af8fa4ef336f53912d3fe659a30b59d4ddedff94`). There was an existing X11 refresh-rate `monitors` diagnostic, but no script error or route rejection. The first two discarded starts passed `--fixed-fps=60` to the benchmark rather than `--fixed-fps 60` to the engine and failed the benchmark's completed-draw check at frame 1; they are excluded.

| Run | Frame median ms | P95 ms | Max ms | Frame 216 ms | Frame 221 ms | Warmup setup ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| A1 control | 12.0325 | 13.720 | 19.790 | 19.790 | 13.495 | 272.663 |
| B1 candidate | 12.5180 | 14.271 | 26.674 | 13.338 | 13.837 | 273.981 |
| B2 candidate | 12.3685 | 14.304 | 19.064 | 12.953 | 14.934 | 282.035 |
| A2 control | 12.3000 | 14.293 | 28.688 | 19.984 | 13.651 | 264.363 |

Candidate-minus-control median deltas were +0.4855 and +0.0685 ms/frame, and P95 was also higher in both pairs. Frame 216 improved by about 6–7 ms, but frame 221 did not improve. On the first cold 600-frame run, frame 216 fell from 65.196 ms (control) to 13.707 ms (candidate), and frame 221 from 49.949 to 32.550 ms; first-run warmup setup was 4,932 versus 5,018 ms. Both warm-cache controls already removed these large hitches. The candidate does not improve overall warm-route FPS and is rejected as a product default. Endpoint parity does not verify splash presentation, all viewpoints, Windows FPS or long-term stability.

Evidence and exact script: `run-abba.sh`, `abba3.log`, `AW3/`, `BW/`, `A1/`, `B1/`, `B2/`, `A2/`, `diag2.log` under this cache directory. No product change was published.
