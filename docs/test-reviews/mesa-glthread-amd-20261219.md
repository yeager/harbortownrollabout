# Mesa threaded OpenGL on the AMD workstation — 2026-12-19

The pinned Godot NG `a1e61e917` editor was run on the local Ryzen 9 9950X3D / Radeon `radeonsi` X11 workstation with `mesa_glthread=false`, `mesa_glthread=true` or no override. Mesa's threaded OpenGL command queue is separate from Godot's render-thread mode; Godot stayed in `--render-thread safe`. The existing bakery and station drives used OpenGL Compatibility, 960 × 600, 60 Hz fixed simulation, evening rain, Performance preset, 100 m view, 75% 3D scale, adaptive graphics off and no radio. Each run used fresh user data and a shared shader cache. Raw logs, CSVs and PNGs are under `~/.cache/harbortown-mesa-glthread-amd/`.

| Route and run order | Mesa queue | Median frame | P95 frame | Focus |
| --- | --- | ---: | ---: | ---: |
| Bakery 1 | off | 29.09 ms | 43.31 ms | 120/120 |
| Bakery 2 | on | 26.34 ms | 30.93 ms | 120/120 |
| Bakery 3 | on | 25.29 ms | 29.86 ms | **0/120; excluded** |
| Bakery 4 | off | 28.89 ms | 33.69 ms | 120/120 |
| Bakery 5 | on | 26.81 ms | 32.93 ms | 120/120 |
| Bakery 6 | off | 29.13 ms | 33.63 ms | 120/120 |
| Bakery 7 | on | 27.56 ms | 32.98 ms | 120/120 |
| Station 8 | off | 24.16 ms | 26.10 ms | 120/120 |
| Station 9 | on | 23.18 ms | 25.75 ms | 120/120 |
| Station 10 | on | 24.09 ms | 26.95 ms | 120/120 |
| Station 11 | off | 24.18 ms | 27.45 ms | 120/120 |
| Bakery 12 | unset | 26.80 ms | 31.44 ms | 120/120 |
| Bakery 13 | unset | 26.30 ms | 29.84 ms | 120/120 |

In chronological adjacent pairs, `true` saved 2.73, 2.21 and 1.74 ms against explicit `false` in the median of paired bakery frame differences; 103, 99 and 95 of 120 paired frames were faster. The two station pairs saved 1.09 and 0.09 ms, with 102 and 65 of 120 paired frames faster. Bakery `false` controls varied only 0.24 ms in their run medians. Station's second pair is marginal. Crucially, the two runs with the variable **unset** measured 26.80 and 26.30 ms, in the same range as explicit `true`, with the same final-image hash. On this workstation the normal Mesa state already behaves like the faster setting. Forcing `true` is therefore not a new game improvement, while forcing `false` is a regression. The comparison does not establish a universal driver default.

Within every pair, player positions and traffic/tram checksums matched; each corresponding frame had the same draw-call and primitive counts. Bakery medians were 9,058.5 draws and 1,279,899.5 primitives, station medians 7,186.5 draws and 629,900 primitives. The final images of bakery runs 2, 4–7 and 12–13 were byte-identical; run 1 had a transient HUD message. All four station final images were byte-identical. Both endpoint views were inspected. Graphical `sandcat_drive`, `sandcat_yard_exit` and the 300-frame `render_thread_atlas` scenario passed with explicit `true`, exit 0 and no error or warning lines.

An opt-in launcher was drafted but removed after the unset-state control showed no new gain. No project default, engine pin, asset or export package changed. The queue is a Mesa/Linux feature; no Windows, macOS or RTX 4060 gain is claimed. [Mesa threaded OpenGL background](https://www.phoronix.com/news/Intel-i965-mesa_glthread).
