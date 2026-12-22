# Crosswalk broadphase trial on exact game main 53c6ba6a

The active game checkout was not modified. `A` and `B` are separate `git archive 53c6ba6a` extracts. `B` differs only by `crosswalk-broadphase.patch`, which replaces `pedestrian_step_clear` with the active checkout's axis-aligned distance skips. Both were imported with pinned Godot NG build2 `26443087b` and fresh absolute XDG folders.

`tests/private_crosswalk_parity.gd` in B compares the candidate against the exact former algorithm for 16,000 randomized steps around the published street and tram crossings across eight signal phases. It passed. Both A and B passed `neighbour_crossing`, `tram_signals`, `pedestrian_parked_grid`, and `street_tram` headless. A microbenchmark of 10,000 mostly distant checks in reference/candidate/candidate/reference order measured 26.793/10.793/10.729/26.774 ms. It shows a per-call saving for that synthetic distribution, not FPS.

`run-abba.sh` measured the established 120-frame rainy Bakery drive with locked Godot NG build2, X11/OpenGL Compatibility, separate render thread, fixed 60 Hz simulation, Performance preset, 100 m view, 0.75 scale, 24 m sun shadow, no adaptive graphics, equipment warmup, radio off, CPU 0–7/16–23, and fresh XDG paths. `run-warm.py` repeated in B/A/A/B order with each variant's prior shader caches seeded into fresh profiles. All eight runs finished 120/120 focused. All non-time CSV columns matched frame by frame across all runs. All end images had SHA-256 `c22b30407791c5d514d697f02b9268ec25081b558865a70939eaf7ed5631bc08`.

| Run | Median frame ms | P95 ms | Median game update ms |
| --- | ---: | ---: | ---: |
| A1 | 12.3045 | 13.803 | 3.097 |
| B1 | 11.9290 | 13.656 | 3.0455 |
| B2 | 12.0475 | 13.706 | 3.029 |
| A2 | 12.2430 | 13.979 | 3.1495 |
| B3 warm | 12.1480 | 13.961 | 3.0515 |
| A3 warm | 11.8935 | 13.163 | 3.0165 |
| A4 warm | 12.2945 | 13.661 | 3.112 |
| B4 warm | 12.0305 | 13.310 | 3.0955 |

Matched frame median A−B: A1/B1 `+0.349` ms, A2/B2 `+0.082` ms, A3/B3 `−0.1445` ms, A4/B4 `+0.212` ms. The candidate is slower in one of four comparisons, and the frame-time shifts are larger than the estimated per-call saving. No reliable FPS gain is established; do not publish or merge the broadphase on performance grounds. These Linux AMD results do not prove Windows performance.

## Real route call volume

A temporary instrumented copy of B counted calls during the same 120-frame graphical Bakery drive, resetting counters at the start of sampled frames. It completed 120/120 focused frames with all non-time CSV columns and the end PNG matching the uninstrumented B route. The route made 2,299 `pedestrian_step_clear` calls (19.16/frame), skipped 31,238 distant crossing checks (260.3/frame), and reached 484 exact crossing checks (4.03/frame). The synthetic per-call saving of about 1.6 microseconds would be about 0.031 ms/frame at that call rate, much smaller than the mixed frame-time shifts above. The instrumentation was removed from B after measurement; both isolated projects again differ only by `crosswalk-broadphase.patch`. This count supports rejection for the measured route, while denser city crowds could have a different call rate.
