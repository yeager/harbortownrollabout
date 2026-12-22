# Existing-car wheel PBR pilot — AMD Linux, 2026-12-22

This is a private material trial on road vehicles 66 and 73. The wider rendering standard still applies to all existing models. No pilot assets are in `main` and no default graphics setting changes here.

The baseline wheel shares one scalar cabin/running-gear material between rubber and alloy. The Astra 6.3, Bob and Blender trial gives the existing one-surface wheel a rubber/alloy UV split, one original tangent normal map and one packed roughness/metal map shared by both models. It preserves geometry, pivots, LODs, dirt and driving contracts. Source, authoring, reference links, four full-scene master/runtime QA reports, five gameplay scenarios and visual sheets are recorded in `/home/yeager/.cache/ht-wheel-pilot-192/handoff.md` and `/home/yeager/.cache/ht-fleet-materials-192/proposal.md`. The reports pass with zero errors; documented concealed-cap and export-seam warnings remain accepted. At close range the pilot improves the tyre and rim response, but moving spokes still show aliasing. A one-map control saved 87,408 compressed image bytes and visibly flattened tread and sidewall relief; it is not an accepted substitute.

The hardware comparison used pinned Godot NG build 2, isolated authenticated Xwayland on an AMD radeonsi direct-GL renderer, 960×600, fixed route and settings, serial warm-cache ABBA, 600 completed/focused draws per cell, identical geometry and gameplay traces, and exact repeated-variant images. The display is isolated and has no physical output, so these are AMD frame-cost measurements, not displayed FPS or Windows evidence. The first desktop-session attempts were correctly rejected for focus loss and are excluded. Raw accepted comparisons:

| Vehicle and view | Baseline p95 | Pilot p95 | Difference | Baseline p99 | Pilot p99 |
| --- | ---: | ---: | ---: | ---: | ---: |
| 66, 11 m held | 8.440 ms | 8.301 ms | −0.139 ms | 8.935 ms | 8.687 ms |
| 66, 11 m rolling | 8.861 ms | 8.794 ms | −0.067 ms | 9.575 ms | 9.631 ms |
| 66, 27 m held | 9.088 ms | 9.326 ms | +0.238 ms | 9.655 ms | 10.464 ms |
| 66, 27 m rolling | 9.026 ms | 9.096 ms | +0.070 ms | 9.487 ms | 9.536 ms |
| 73, 11 m held | 8.105 ms | 8.218 ms | +0.113 ms | 8.324 ms | 8.477 ms |
| 73, 11 m rolling | 8.509 ms | 8.527 ms | +0.018 ms | 8.732 ms | 8.760 ms |
| 73, 27 m held | 9.065 ms | 8.972 ms | −0.093 ms | 10.173 ms | 9.161 ms |
| 73, 27 m rolling | 8.808 ms | 12.504 ms | +3.696 ms | 9.090 ms | 16.398 ms |

The 73 rolling slowdown appears in one of two pilot repeats, across 74 frames; the other pilot repeat and both baselines remain below 12 ms. A held-out reverse-order BAAB run did not repeat that large burst, but its 27 m rolling median/p95/p99 were still +0.190/+0.209/+0.914 ms for the pilot. A held-out 66 BAAB run also passed all parity gates and found pilot p95 costs of +0.147/+0.355/+0.165/+0.208 ms across its four views. This confirms a small but broad cost despite the initial close-up tail improvement. The one large 73 burst remains unexplained. Keep the treatment private and optimize its texture/filtering or shading cost before repeating consecutive hardware motion review. These two examples do not establish whole-fleet material quality or frame-rate improvement. Raw hardware evidence: `/home/yeager/.cache/ht-wheel-performance-v2-80f14f5f/series/safe-66-noon-fmya3lla/`, `/home/yeager/.cache/ht-wheel-performance-v2-80f14f5f/series/safe-66-noon-jup3sngm/`, `/home/yeager/.cache/ht-wheel-performance-v2-80f14f5f/series/safe-73-noon-715k7xaw/` and `/home/yeager/.cache/ht-wheel-performance-v2-80f14f5f/series/safe-73-noon-mvslj05q/`.
