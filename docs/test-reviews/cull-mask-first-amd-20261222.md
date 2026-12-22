# Cull pair mask-first probe — AMD Linux, 2026-12-22

Source: isolated copy of Godot NG `549a22becb2378d25635121b7223907e72d05ad7`. Both Linux dev editor builds used SCons `platform=linuxbsd target=editor dev_build=yes -j24`; both contain the same atomic diagnostic counters. Control SHA256: `f719ae671bf9c89955f91d7367ab46dd154429bb79778357f79f1d71434ed445`. Candidate SHA256: `8b54c05c50b0907188f1b9de17cca20d6bfff9bd51b2495833d05a6b00306356`. The only candidate behavior change moves the `pair_mask` type check before `transformed_aabb.intersects` in `PairInstances::operator()`.

Route: archived Station fixture `/home/yeager/.cache/thread-main-037/game/tools/station_draw_reliability_cache.gd`, X11/OpenGL Compatibility, Safe render thread, 960×600, dry-night display approach, 120 frames, Performance settings, no radio, CPU 0–15. Each A/B/B/A run used fresh absolute XDG data/config/cache paths. Commands and logs are under `/home/yeager/.cache/hb-pair-counter/`; the ABBA script is `run-abba.sh`.

The callback counted about 21.49 million candidate pairs per run. About 963,430 (4.48%) failed the type mask, and about 960,320 of those had already passed AABB. Thus mask-first could skip an AABB check for about 4.48% of callbacks; this count alone does not establish a frame-time benefit.

| Run | Control/candidate | Median frame ms | Median render-server span ms |
| --- | --- | ---: | ---: |
| A1 | control | 60.1100 | 40.1480 |
| B1 | candidate | 61.4430 | 40.5605 |
| B2 | candidate | 60.0035 | 39.4965 |
| A2 | control | 59.0940 | 39.3635 |

Candidate minus paired control was **+1.333 ms** in A1/B1 and **+0.910 ms** in B2/A2. All four runs exited zero, retained focus 120/120, and matched player path checksum `4007757258` and traffic trajectory checksum `3535524723`. Endpoint images differed from A1 by 5,709 and 5,378 pixels for B1/B2, but the control repeat A2 differed by 4,806 pixels, so the route has baseline image variation. Draw-call medians were 4,642.5–4,643.0.

**Decision:** reject the mask-first candidate. The comparable runs show no FPS improvement, and no active engine or game files were changed. These are AMD Linux measurements, not Windows performance evidence.
