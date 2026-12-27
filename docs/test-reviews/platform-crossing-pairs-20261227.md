# Tram platform crossing checks on AMD Linux

Baseline acabcd83, pinned Godot NG 26443087b. Each platform has two fixed crossing boxes. Test the merged box once per street user, then check the original lane boxes on a hit. The broad phase includes a millimetre of padding to tolerate rounding. Only original box intersections count. Both lanes can be occupied by one obstacle and the result follows the original lane order.

## CPU replay

A temporary headless probe captured 180 street-user lists from the seed 74 ambulance drive (100 users at the start). No crossing was occupied during that drive. To test occupied cases, insert a copy of lane box (frame + i) modulo 8 at list index (3 × frame + 19 × i) modulo 100 for i from zero to the requested count exclusive. The original loop and paired loop returned identical ordered lanes on all 720 lists.

Each timing block scanned 12 repetitions of 180 lists. Median microseconds per block over ABBA BAAB, on CPUs 0–7 and 16–23, fresh XDG paths.

| Occupied lanes | Original | Paired | Reduction |
| ---: | ---: | ---: | ---: |
| 0 | 31622 | 19838.5 | 37.3% |
| 1 | 30026.5 | 20306.5 | 32.4% |
| 2 | 28498.5 | 19815.5 | 30.5% |
| 8 | 18165 | 15918.5 | 12.4% |

This saved about 5.5 µs per empty scan. No whole-frame or Windows speedup was measured.

## Behavior

The pinned tram_signals test passed all 256 occupancy masks in reverse insertion order, four spanning obstacles, the live Lindparken queue and the signal checks. The tram_road_yield test also passed. Replaying the Lindparken fixture with fixed traffic paint and 50 ms steps produced identical lead and following offsets and byte-identical 960 × 600 llvmpipe overhead images at steps 0, 80, 240 and 320. The pedestrian moved to the pavement after step 240 and both cars resumed.
