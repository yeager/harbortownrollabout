# Junction bounds after straight travel

The [lane scan](traffic-lane-scan-20261227.md#projecting-junction-bounds-from-the-current-pose) already takes a fresh snapshot of every road vehicle before processing drivers. On d00e427a it projected each city vehicle again after placement. Within the same tick a vehicle keeps its dimensions. If its complete basis is unchanged, its first projected size and contribution to the maximum span still apply. Recenter from the actual new position, including lateral yield and changes in height. Any basis change still requires a full projection. The reverse escape path, obstacle order and clearance checks are unchanged.

## Measurements

Godot NG 26443087b on AMD Linux, isolated profiles. A seed 74 daytime drive at 60 fixed steps per second with held throttle and adaptive resolution off recorded 19,360 updates in 1,210 steps. Of these, 770 stayed still, 11,181 changed only position and 7,409 changed basis. The original and revised bounds and maximum spans matched exactly. A separate seed 228 check covered 65,536 randomized positions, slopes, scales and dimensions. Recomputing the minimum from the new origin matched all cases. Simply adding displacement to the previous minimum rounded differently in 3,149 of 32,768 translation cases.

The headless replay used CPUs 0–7 and 16–23. Each timed block replayed the recorded inputs five times, including unpacking and checking the results. Median milliseconds over eight blocks per version follow. The second launch inverted the order.

| First block | Original | Revised | Reduction |
| --- | ---: | ---: | ---: |
| Original | 152.943 | 134.273 | 12.2% |
| Revised | 155.259 | 142.082 | 8.5% |

Two night drives alternated complete traffic updates in ABBA BAAB order and its inverse. Each measured 600 steps per version after ten warm-up steps. Traffic medians were 2.261 → 2.255 ms and 2.427 → 2.371 ms. The 95th percentiles were 3.490 → 3.577 and 3.372 → 3.267 ms. Both drives matched player, traffic, walker and tram traces. Other local tests overlapped these measurements. The isolated saving is clearer than the effect on the entire phase. City FPS and Windows performance remain unverified.

The traffic projection, junction queue, reverse steering and turning body scenarios passed. The depot queue remained blocked while a rear obstacle was present and cleared after removal.

Separate before and after runs with the Linux Compatibility software renderer matched the 1,210-step daytime motion trace. All six 960 × 760 RGB captures at steps 125, 350, 600, 779, 930 and 1,209 matched pixel for pixel.
