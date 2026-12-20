# Dirty-instance substages, isolated AMD diagnostic, 2026-12-20

Pinned Godot NG a1e61e917 cache archive only. Its `RendererSceneCull::_update_dirty_instance` and `_update_instance` were instrumented with nanosecond clocks every sixteenth dirty instance; one aggregate line was printed per scene update. Active game/engine sources were not edited. The game used the existing isolated committed-main archive. The 180-frame fixed dry-night normal-city route ran at 960×600 OpenGL Compatibility, 130m view, 0.75 scale, 24m sun shadows, no adaptive graphics, CPU affinity 0–15, and fresh absolute XDG paths. Exit 0, 180/180 focused, traffic trajectory checksum 2612399225. Instrumented frame median was 29.033ms versus the earlier uninstrumented 26.846ms; draw/primitives medians 8996/783458 versus 8999/764237. These are **not** a valid FPS A/B, and the draw difference warrants no visual parity claim.

There were 226 root scene-update aggregate lines between route start/end (multiple updates occur during some measured frames). Median 559 sampled dirty instances per update, extrapolating to approximately 8,944, consistent with the earlier 8,950 count. Median sampled-substage sums, multiplied by 16, were:

| Substage | Approximate ms/update | Scope/limit |
|---|---:|---|
| `PairInstances::pair` | 6.124 | BVH pair queries plus existing pair destruction/reconstruction and callbacks |
| BVH indexer update | 2.957 | indexer insertion/update and scenario bounds write |
| geometry branch | 2.126 | shadow dirty, lightmap capture, geometry `set_transform`, motion-vector reset |
| quantization | 0.655 | motion AABB merge/quantization |
| local AABB lookup | 0.633 | mesh/other base AABB retrieval and margin |
| transformed bounds | 0.191 | AABB transform and early checks |
| light/early branch | 0.232 | light transform/shadow dirty or other pre-bounds work |

These extrapolations overstate the prior ~10ms whole dirty loop because clocks, emitted lines, code-layout changes, and sample bias perturb execution; use **rank/order only**, not summed absolute time or an FPS gain estimate. Pairing is the strongest measured substage, followed by BVH updates. This agrees with earlier GDB stack attribution and the 2026-12-19 pair-retention probe. However, the existing pair-record reuse experiment passed visual lifecycle checks but its uninstrumented A/B/B/A drive had no reliable FPS improvement (`docs/test-reviews/pair-retention-amd-20261219.md`; handover `snapshots/engine-harbortown-engine/workfiles/misc/harbortown/instance_pair_reuse/README.md`). The exact unchanged-bounds bypass was also rejected (`docs/test-reviews/pairing-bounds-amd-20261219.md`). No new safe product change is justified, and neither candidate was repeated.

Evidence: `build-substage.log`, `night-substage.log`, `night-substage.csv` and cache-only instrumented source in this directory. This is AMD Linux attribution only; it does not establish Windows performance.
