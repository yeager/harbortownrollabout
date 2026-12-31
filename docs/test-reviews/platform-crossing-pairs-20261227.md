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

## Shared platform bounds

Baseline ec2e2cb2 on AMD Linux with Godot NG 26443087b. The seed 74 drive started with 109 street users. On average only two overlapped the box enclosing all four platform pairs over 180 steps. Build this box once with a millimetre of padding. Filter the live list by box intersection every step so long vehicles still count when their centres are outside. Each station still checks its own pair and exact lane boxes in the original order.

The temporary headless replay used the lane insertions above with 24 repetitions of each 180-list set per block on CPUs 0–7 and 16–23. The two implementations returned identical ordered lanes on all 720 lists. Median time in microseconds per 4,320 scans over ABBA BAAB follows.

| Inserted lanes | Previous | Shared bounds | Saved per scan (µs) |
| ---: | ---: | ---: | ---: |
| 0 | 41,852 | 11,274 | 7.08 |
| 1 | 43,002.5 | 12,634 | 7.03 |
| 2 | 41,529 | 13,757 | 6.43 |
| 8 | 31,146 | 18,985 | 2.82 |

A separate probe timed the whole tram advance during update_phase_profile with ten warmups and 1,200 measured driving steps, alternating the two crossing implementations within a run. Each received 600 steps. Reversing the order assigned each step to the other implementation. The 128.81 m player and traffic trace and the tram trace matched in both runs.

| Order | Total ms before → after | Median µs before → after | p95 µs before → after |
| --- | ---: | ---: | ---: |
| ABBA BAAB | 465.811 → 460.741 | 768 → 772.5 | 1,148 → 1,124 |
| BAAB ABBA | 502.786 → 495.785 | 826.5 → 815 | 1,201 → 1,198 |

Total tram CPU time fell 1.1–1.4%. Median results were mixed. Other local tests overlapped part of the second run. These figures do not establish an FPS improvement or Windows performance.

Both tram_signals and tram_road_yield passed. The signal suite now compares 16 lane-edge overlaps against direct intersection tests in addition to the 256 masks and four spanning obstacles. A 1,210-step daytime Compatibility replay on llvmpipe matched the original vehicle, camera and pedestrian trace and produced byte-identical 960 × 760 frames at steps 40, 180, 360, 600, 900 and 1,209.
