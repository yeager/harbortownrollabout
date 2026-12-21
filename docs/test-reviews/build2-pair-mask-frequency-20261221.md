# Build 2 pairing type-mask frequency (AMD Linux)

The symbolized diagnostic editor from the locked Godot NG source revision `26443087bfe952f18f84f3a1973f9c3bd2ad66eb` was instrumented in an isolated cache at `RendererSceneCull::PairInstances::operator()`. The active engine and game were not changed. This editor differs from the pinned CI executable, and its added counters make its frame times invalid for FPS comparison.

A clean archived game at main `5d7c57de` ran the graphical 120-frame Bakery evening-rain drive on AMD Linux, 960 × 600 OpenGL Compatibility, separate render thread, fixed 60 Hz simulation, Performance preset, 100 m view, radio and adaptive graphics off, with equipment warmup. Fresh absolute XDG profiles were used. The validated run exited zero, retained focus for 120/120 frames, and reported player checksum `2959828472` and traffic trajectory checksum `3535524723`. A first run was rejected only because its expectation used the checksum from the 600-frame route.

The counter snapshot immediately before the measured route and the last snapshot before the route ended cover 6,700,000 callback invocations:

| Counter | Route delta | Share of callbacks |
| --- | ---: | ---: |
| Self instance | 4,073 | 0.061% |
| AABB rejected | 1,357,626 | 20.26% |
| Type mask rejected after AABB | 24,577 | 0.367% |
| Type mask rejected regardless of AABB | 28,241 | 0.422% |

Moving the type-mask check before the transformed-AABB intersection would avoid at most 28,241 AABB tests while adding mask checks to almost all 6.7 million callbacks. These counts do not suggest a useful optimization. No reordered engine patch or rendered FPS A/B is justified by this route; retain the current source order. The earlier CPU sample ranking did not establish that the AABB comparison itself was a meaningful fraction of `PairInstances` cost.

Raw logs and isolated build evidence: `/home/yeager/.cache/pair-mask-count/all-mask/run.log`, `/home/yeager/.cache/pair-mask-count/all-mask-build.log`, and `/home/yeager/.cache/build2-cpu-hotspots-20261221/REVIEW.md`.
