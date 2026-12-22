# Vehicle marking cleanup: AMD frame-cost check — 23 December 2026

This private comparison used exact source archives `8ec65f04` (A) and `5629c222` (B) with fresh imports under pinned Godot NG build 2. B includes the 28 delivered vehicle GLB marking edits, matching source/atlas work, one convertible paint mapping fix and gallery assertions. The 960 × 600 OpenGL Compatibility depot route drove road ID 6, whose edited sport sedan was visible in the center of the endpoint. The fixture used identical daylight, Performance settings, no adaptive graphics or radio, and a private authenticated direct AMD GLX display. It measured 600 completed focused draws per run after a stable shared shader-cache seed. These are local Linux frame costs, not Windows performance or physically displayed FPS.

The initial A/B/B/A hardware run was rejected because randomized traffic paint made the same-state endpoint images differ. A private fixture-only correction fixed `traffic_colour_offset` to zero before scene creation in both variants. No production source changed. The rejected run remains in the private evidence cache. The corrected A/B/B/A and independent B/A/A/B runs both passed full unmasked same-variant RGB equality, the same accepted cross-order endpoints, route/graphics/focus parity, completed-draw count and unchanged shader-cache gates.

| Chronological order | A median / p95 | B median / p95 | B minus A median / p95 |
| --- | --- | --- | --- |
| A/B/B/A | 23.4445 / 26.223 ms | 22.252 / 25.123 ms | −1.1925 / −1.100 ms |
| B/A/A/B | 22.120 / 24.763 ms | 22.632 / 25.757 ms | +0.512 / +0.994 ms |

The signs reverse. The candidate saved only seven median draw calls while adding 11,920 median primitives on this route. Timing drift exceeds a defensible gain, so the cleanup is retained for its verified labeling/visual purpose without an FPS claim. This one visible vehicle cannot establish the aggregate cost of the other 27 edited GLBs. No rendering default or asset was changed in response to this measurement. Private run evidence: `/home/yeager/.cache/ht-badge-fps-8ec-vs-5629/series/safe-depot-s__v_ab6/` and `series/confirm-baab-7dyucua3/`.
