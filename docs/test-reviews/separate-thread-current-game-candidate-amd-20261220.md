# Current-game separate-render candidate, AMD Linux, 2026-12-20

An isolated `git archive` of exact game main `016e4bbb` set GLES3 global light cap 64, separate rendering, and rain `GPUParticles3D.fract_delta=false`. It ran on a locally built Godot NG editor containing source `bb1eea463c`; the binary's embedded abbreviated revision still reads `e3d2808d9` because the generated version header was stale, while its GLES3 object was rebuilt after the bb1 sky fix. Neither active tree, product lock/default nor release was changed.

Fresh-profile import, `weather_transition`, `tram_weather_shelter` and `container_jobs` passed. A graphical dry Station route completed 120/120 focused frames with trajectory checksum `1298381367`. A graphical six-stop `bus_route` and `weather_transition` passed under separate rendering. The rainy Bakery route passed 120/120 focus in both modes with checksum `3535524723`. Eight same-scene-frame safe/separate stills at frames 15/30/45/60/75/90/105/120 changed 1,384/1,288/0/0/0/0/0/21 RGB pixels. A later visible-versus-hidden-rain control found airborne rain contributions only at frames 15 and 30 (597 and 407 pixels) and none at frames 45–120. Thus the six late matches do **not** establish live-rain parity or animation quality. The early differences were scattered rain streaks; the frame-60 sidewalk/fence transient did not appear in this capture.

A separate fully warm rainy Bakery A/B/B/A used safe (A) and separate (B) with the same cap64/fract-off game copy, X11/OpenGL Compatibility, 960×600, fixed 60 Hz simulation, Performance preset, 100 m view, 0.75 scale, no adaptive graphics or radio, CPU 0–15 and fresh absolute XDG profiles. All runs exited zero, retained focus 120/120, matched trajectory checksum `3535524723`, and used byte-identical 80-file Godot and 1,512-file Mesa shader-cache manifests. Median draws/primitives were 10,328/1,461,459 in A and 10,329/1,460,477 in B; the slight counter difference reflects asynchronous sampling. A endpoints matched each other byte for byte, as did B endpoints; A/B endpoint differences were 22 pixels with maximum channel difference 2, confined to HUD.

| Run | Median frame time |
|---|---:|
| A1 safe | 29.6505 ms |
| B1 separate | 22.1895 ms |
| B2 separate | 22.1510 ms |
| A2 safe | 28.1815 ms |

Paired safe-minus-separate savings were **7.461 and 6.0305 ms** on this AMD Linux rainy route. This is a measured local FPS lead, not Windows/macOS evidence. Separate rendering is still marked experimental by Godot. A reproducible product pin requires matching native engine artifacts and checks; physical monitor presentation, broader weather/gameplay, and Windows RTX performance remain open. No default or pin is enabled by this experiment.

Evidence: `/home/yeager/.cache/separate-candidate-current/` contains the isolated project, test logs, X11 stills/diffs, A/B/B/A logs, CSVs, endpoint images and cache seeds.
