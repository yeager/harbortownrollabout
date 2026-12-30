# Reusing the accepted traffic position

Baseline c4cc5ec5, Linux, Godot NG 26443087b. The [earlier turn search](traffic-turn-shared-list-20261226.md) reused the proposed endpoint inside collision tests. Placement still sampled the same position and 12 cm heading preview again after the search.

The driver now samples the route before testing a move. The proposed distance must match the final travel exactly to share those two samples. A shorter move after a turn check or a crossing dumper gets a new pose. The two samples never survive the current driver update. Surface height, lateral offset, bridge alignment and steering still run after the distance decision.

## Checks

The turning-body test compares actual transforms with fresh placement while blocked, after release and on both sides of the route seam. The heading preview wraps before the vehicle centre does. The frozen search matched in all 7,200 cases including 628 blocked movements. The 480-step network test, curved dumper crossings and reverse steering also passed.

[Six daytime views](../verification/traffic-accepted-distance.jpg) were captured at steps 125, 350, 600, 779, 930 and 1209 in separate baseline and revised Compatibility runs under Xvfb with eight llvmpipe workers. Seed 74, colour offset zero, held throttle, 60 fixed steps per simulated second. The camera, player, pedestrian and traffic transform trace matched over all 1,210 steps. All six 960 × 760 RGB pairs were identical.

## Traffic CPU time

For a paired check, a temporary script contained both versions of the traffic update, turn search and placement methods. The existing phase probe measured traffic while driving with 16 city vehicles and four avenue vehicles. After 10 warmup ticks, alternate versions each tick in an ABBA BAAB pattern and invert the selection in the second process. This gives each version 600 measured ticks per run and the same 1,200 frames across the pair. Both orders covered 128.81 m with matching traffic and tram traces.

| Conditions | Original total ms | Revised total ms |
| --- | ---: | ---: |
| Concurrent checks, first order | 1718.17 | 1672.43 |
| Concurrent checks, inverted | 1504.75 | 1477.69 |
| Alone, first order | 1456.15 | 1463.75 |
| Alone, inverted | 1402.60 | 1384.43 |

The two runs without other game tests total 2,858.75 ms before and 2,848.18 ms after. The change is smaller than the variation between runs. This does not establish a repeatable overall traffic speedup, rendered FPS improvement or Windows performance.

## Turn search and placement

A separate headless benchmark isolated the changed operations. For each of the 16 city drivers, take 63 evenly spaced distances starting at zero and one 9 cm before the seam. Request 13.3 cm of travel except every fifth sample starting at zero, which stays still. Restore each sampled starting transform before the query, keep the other drivers live, hide the player and pass empty support and parked lists. Include resetting each pose and collecting its result in both timings.

Each block repeated the 1,024 poses five times. Each process discarded two warmup blocks, then timed eight blocks per version with order inverted in the second process. All blocks had 70 shortened moves. The last four repetitions of each block produced identical distance and transform traces. Median block times fell from 63.88 to 58.04 ms and from 63.66 to 57.76 ms, reductions of 9.1% and 9.3%. These figures apply only to this repeated search and placement workload.
