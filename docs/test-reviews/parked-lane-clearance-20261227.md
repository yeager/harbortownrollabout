# Parked obstacles in moving traffic

The live traffic loop previously projected all parked centers for every actor every tick. It now reuses a list of possible obstacles for each actor. A changed ordered snapshot clears the lists, including changes to grounded containers or deployed support legs.

The strip includes one extra metre. For a center c, the absolute change in its lateral projection is bounded by the change in projected vehicle origin plus the length of c times the change in the right axis. The radius term also covers changes to the projected obstacle extent. The test includes current vehicle width. Once this allowance is exhausted, a sharp turn uses the full set and a stable heading rebuilds the strip. The original gap calculation still runs on candidates in their original order.

## Linux checks on pinned Godot NG 26443087b

- Baseline a8be20ab. Separate fresh XDG paths per launch. Seed 74, 16 live traffic actors and 76 obstacles. Advance each route by 0.12 m using _place_traffic and record transforms, lengths and widths for 3,000 steps. Replay these inputs with infinite incoming clearance. Compare all 48,000 returned gaps exactly per block. Include prepare or refresh once per step and actor ID lookup in the cached path.
- Standalone ABBA BAAB block times in microseconds were 168086, 72826, 71720, 165460, 70968, 165934, 165915, 72911. The median fell from 165924.5 to 72273 µs, saving 31.2 µs per 16-actor step (56.4% of this calculation). This does not establish a city FPS or Windows gain.
- In two seeded 300-step daytime ambulance drives at 60 Hz, the player transform and all traffic transforms, distances and speeds matched byte for byte. The 640 × 400 Compatibility endpoint PNGs matched on llvmpipe. Only the endpoint was rendered.
- tests/parked_clearance_cost.gd matched the independent full projection across 19,200 additional queries. The container_traffic, traffic_turn_body and everyday_traffic scenarios passed.

## Whole traffic phase and pedestrian projections

The headless update_phase_profile drive used 600 measured steps and ten warm-up steps per run. Traffic medians for the original, cached, cached and original versions were 1.695, 1.782, 1.660 and 1.770 ms. This did not demonstrate a consistent overall traffic gain.

A separate change rejects pedestrians outside the projected lane before computing forward distance. Replaying 9,600 queries with 22 visible people gave baseline times of 17311, 17125, 17208 and 16794 µs versus 10347, 10201, 10510 and 9912 µs. Alternating both calculations on each live query gave 21721 versus 13613 µs for 9,760 calls with zero differences.

Traffic phase medians for candidate, baseline, baseline and candidate were 1.803, 1.852, 1.884 and 2.216 ms. Unrelated movement also rose from 1.244 to 1.680 ms. All eight drives had identical player, road and tram traces. No overall FPS claim follows from these results.

The 300-step daytime Compatibility trace and final PNG matched the previous version byte for byte. The traffic_projection test passed 24,576 additional pedestrian scans against individual footprint projections. The pedestrian_crosswalk_broadphase and junction_queue tests passed.
