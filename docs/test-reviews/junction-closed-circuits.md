# Junction checks across the end of a circuit

Linux, Godot NG 26443087b, baseline 6acc26fc. On the fitted vacuum truck replay a temporary timer inside the city driver loop measured 0.314 ms median for junction queues, 0.302 ms for placement and 0.051 ms for the other moving vehicles. These are headless CPU costs across all drivers per update. Three of the first 25 queue calls were on 158–217 m circuits whose endpoints coincide but whose remaining distance was under 55 m.

## Route bound

On a closed circuit longer than the 55 m lookahead, the samples can wrap at most once. With exactly equal endpoint positions the join adds zero travel. Each baked edge contributes at most once to the length rounding error over the interval, even if the first and last samples lie on the same edge. Keep the existing 4096 m and 8192 point limits and the two metre margin. Apply modulo to the midpoint, skipped landing points, entry and exit samples. Include the actual car position and test its first chord. Open jumps, negative offsets, repeated laps and oversized routes still take the full scan. No persistent route or junction data is cached.

## Paired traffic timing

Seed 74 in tools/update_phase_profile.gd with --drive --samples=1200, fitted fleet enabled, fresh profiles, 60 Hz simulation, cores 8–15 and 24–31. A temporary dispatcher selected the original (A) or candidate (B) queue function once per step for all vehicles. The timer covered the whole traffic phase. Each row has 600 measurements per version after ten warmup steps.

| Search | First eight steps | Median ms A / B | p95 ms A / B | Total ms A / B |
| --- | --- | ---: | ---: | ---: |
| Two half-length search boxes | ABBA BAAB | 2.015 / 2.040 | 2.871 / 2.876 | 1163.294 / 1180.354 |
| Two half-length search boxes | BAAB ABBA | 2.121 / 2.144 | 3.170 / 3.301 | 1283.973 / 1307.012 |
| Closed circuit trial | ABBA BAAB | 2.102 / 2.019 | 2.976 / 2.766 | 1252.099 / 1196.357 |
| Closed circuit trial | BAAB ABBA | 2.060 / 1.981 | 2.463 / 2.383 | 1164.863 / 1109.385 |
| Final with negative offset guard | ABBA BAAB | 2.037 / 1.9425 | 2.598 / 2.518 | 1153.170 / 1098.011 |
| Final with negative offset guard | BAAB ABBA | 2.004 / 1.9335 | 2.471 / 2.387 | 1144.361 / 1091.679 |

Discarded the two-box trial. The final change reduced total traffic CPU time by 4.6–4.8%. All six drives agreed on the city and tram traces, 16 city drivers, four avenue cars and 129.235 m displacement.

## Rendered replay

Ran tools/fitted_truck_replay.gd in ABBA BAAB order on the Linux Radeon integrated GPU, Compatibility, private Wayland display, 960 × 760, same CPU affinity. Only the fitted vacuum truck and its portrait were enabled to avoid variation from background asset loading. Each run covered 29.97 m with six legs of 57 timed frames. All 28 paired RGB screenshots matched exactly. The third launch hit its 135 s timeout during shutdown after logging all six legs and saving seven valid images. Its timing samples are included.

Across the 24 legs per version, the median of leg medians rose from 39.55 to 40.10 ms (+1.37%). The median of leg p95 values fell from 53.96 to 53.09 ms. Two pairs got faster and two got slower. No consistent rendered FPS gain or Windows result follows from these runs.

## Behaviour

The expanded tests/junction_route_steps.gd passed against both old and new code. A separate seed 74 differential probe compared exact gaps and blocker arrays on 10,000 random closed polygons with 3–10 vertices, three junctions per query, displaced starts and alternating emergency priority. All matched on both 26443087b and 84f437b4b, including 9,431 finite gaps on each build. The pinned engine also passed junction_queue, junction_bumper_release and traffic_network_contacts, including 480 moving-route steps.

## Within-run graphical timing

Repeated the truck replay with the full fitted fleet and the same temporary dispatcher as the CPU test. Reversed the eight-step pattern in the second launch. The timer omitted three frames per leg after readback, leaving 171 measurements per version in each launch. The change reduced median traffic time by 3.8% and 5.7%. Overall frame time moved in opposite directions. Keep the CPU saving and treat graphics performance as unresolved.

| Order | Traffic median ms A / B | Script median ms A / B | Frame median ms A / B |
| --- | ---: | ---: | ---: |
| ABBA BAAB | 2.283 / 2.196 | 9.507 / 9.437 | 38.948 / 39.455 |
| BAAB ABBA | 2.297 / 2.166 | 9.019 / 8.817 | 37.032 / 35.970 |
