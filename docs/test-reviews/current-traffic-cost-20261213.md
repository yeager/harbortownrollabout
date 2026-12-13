# Current traffic render-cost check — 2026-12-13

Godot NG 4.8 RC 2 / Compatibility / Radeon Renoir. All runs used fresh isolated player data. The current published game build was measured after the fire-engine source grouping and ambulance runtime trim grouping. This is local Linux evidence, not a Windows RTX 4060 result.

A current one-frame geometry inventory on the normal traffic set still lists the fire engine as the largest moving road model: 1,066 instances / 1,096 surfaces. The ambulance has 618 / 653, the A-tractor 541 / 562 and the blue traffic SUV 392 / 447. These counts include off-screen parts and are not draw calls. The earlier traffic inventory had 1,110 / 1,140 for the fire engine; the 44-surface change is consistent with the recent model grouping, but the scenes were not an isolated A/B comparison.

The current fixed dry-night city drive used 180 focused frames, 960 × 600, 0.75 3D scale, 130 m view, 24 m sun shadow range, 18 traffic lights and 11 moving actors. Route checksum: `2612399225`. It measured 55.21 ms median / 65.42 ms p95, 11,920 median draw calls, 1,538,839 median primitives and 9.30 ms median game update. All 180 frames exceeded the 30 FPS budget. A prior same-configuration run recorded 51.03 ms median / 55.48 ms p95; the new single run does not establish a performance improvement or regression.

Hiding player geometry in a separate diagnostic run kept the route checksum and settings, reducing median draw calls to 10,508 and primitives to 1,416,615. Its median frame time increased to 63.35 ms and game update to 10.97 ms. These independent runs are noisy; removing the player mesh is not a supported FPS solution. The prior visible-traffic isolation showed a measurable contribution from moving traffic, but broad traffic batching also increased primitives and frame time. The next candidate needs a controlled same-process comparison and preservation of culling, moving parts and materials. No graphics default or production model was changed in this check.

Raw logs and CSVs: `~/.cache/harbortown-tests/goal-perf-20261213/{traffic-inventory,current-night,current-no-player}.*`. The work list's general FPS and RTX 4060 items remain open.
