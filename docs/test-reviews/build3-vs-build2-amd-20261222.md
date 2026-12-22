# Packaged build3 versus pinned build2 — AMD Linux, 2026-12-22

Exact clean game `c3f34594` was archived under `/home/yeager/.cache/build3-abba-c3/game` and imported with pinned build2. Engines: installed pinned `4.8.stable_harbortown2.harbortown.26443087b` and privately packaged build3 `4.8.stable_harbortown3.harbortown.549a22bec` from native workflow 50920468230. Neither the active dirty checkout nor `tools/godot_engine.json` was changed.

The established 120-frame rainy Bakery drive used `tools/station_frame_times.gd`, X11/OpenGL Compatibility, Separate render thread, fixed 60 simulation, 960×600, 75% scale, 100 m view, Performance settings, no adaptive graphics, no radio, CPU 0–7 and 16–23, and fresh absolute XDG data/config/cache paths per run. The second BAAB set seeded each fresh XDG profile with its engine's previous shader caches. Commands, logs, images and CSVs are in `/home/yeager/.cache/build3-abba-c3/` (`run-separate.sh`, `run-warm.py`).

| Set | Control build2 frame median (ms) | Build3 frame median (ms) | Paired build3 saving (ms) |
| --- | ---: | ---: | ---: |
| Cold A1/B1 | 11.978 | 11.799 | 0.179 |
| Cold B2/A2 | 12.4915 | 11.859 | 0.6325 |
| Warm B1/A1 | 11.843 | 11.7865 | 0.0565 |
| Warm A2/B2 | 12.022 | 11.7345 | 0.2875 |

All eight Separate runs exited zero, retained focus 120/120, matched player checksum `2959828472` and traffic checksum `3535524723`, and produced byte-identical endpoint PNGs (SHA256 prefix `59de09fb23cf`). A separate Safe-thread ABBA completed with matching endpoint images and route checksums, but frame medians were all capped near 16.664 ms, so it cannot resolve a speed difference.

The build3 candidate was slightly faster in these four paired AMD Linux samples, but the gains are small relative to run variation. This is a local performance observation, not Windows or macOS FPS proof. Build2 remains the locked game engine; no release or pin change follows from this test.
