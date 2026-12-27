# Combine reel rendering diagnostics

AMD Linux, Compatibility, game 7f8c3b95 in an isolated copy. The requested 960 × 600 window produced 960 × 563 captures. A 90-step cab drive led into a paused camera sweep. Horizontal offsets were 3, 6, 12, 24, 48 and 96 m at 0°, 55° and 80° from the front. Height above reel centre was 27% of horizontal distance. The far views extend beyond the playable area and test culling only.

For each camera, set the reel to 0 then 0.42 radians. Render the original pivot, a substitute with the same transform, neither, then the original again. Wait four draws per state. Discard comparisons where original and restored draw or primitive counts differ. Some first poses were still settling. The table uses the second pose. Pixel counts compare substitute against restored original with an absolute difference above 10 in any RGB channel.

The pinned engine 26443087b undercounts instanced LOD geometry. Six visible tines reported the same primitive total as one. The independent [fork regression and correction](https://github.com/yeager/godot-ng/commit/586d12fa51) preserve the game lock. Use pinned runs for gameplay and timing. The table uses a local diagnostic build of that fork change solely for attribution. Values are within-process differences from each original.

| Offset and azimuth | 15 groups of 6 tines, draws / primitives / pixels | Two full-width groups, draws / primitives / pixels |
|---|---:|---:|
| 3 m, 0° | −150 / 0 / 0 | −187 / +9650 / 0 |
| 3 m, 55° | −189 / +2550 / 6 | −243 / +32478 / 254 |
| 3 m, 80° | −205 / +3108 / 54 | −259 / +27822 / 171 |
| 6 m, 0° | −225 / 0 / 0 | −282 / +12960 / 140 |
| 12 m, 0° | −150 / 0 / 0 | −188 / 0 / 0 |
| 24 m, 55° | −150 / +192 / 0 | −188 / +1632 / 16 |

The first substitute groups tines by local X in centimetres, retaining each local transform and leaving the bars separate. All 90 source position, normal and index buffers match. The source has nine UV variants and an untextured graphite finish. Check imported mesh and material equivalence before sharing, particularly after future texture changes. The second substitute runs the mixer hardware helper on a duplicate pivot, grouping 96 parts into two batches. Its wider bounds substantially increase close-range geometry cost.

Prioritize lateral groups for a moving cab and external-view comparison against unchanged main and the earlier 18-chunk model. Keep all candidates isolated until guarded timing, visual checks and restore tests pass. No FPS or Windows conclusion follows from these counters.
