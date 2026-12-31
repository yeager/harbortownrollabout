# Walking support at the waterfront

The static pier grid starts at X = 54.79 m in the current city. Derive that limit from all sections when indexing. Preserve the linear fallback if the section count changes. Check the moving ramp first, independently of the static grid. Bound its actual endpoints every time the gate opens or the boat moves. The margin covers half the ramp width, 6 cm of end overlap and 1 cm of slack. The original plane and docking checks still decide support inside this rectangle.

A separate trial rejected points east of every tram platform. The tilted platform fallback made the limit infinite, so the trial could not skip work. Removed it.

## Moving route

Use Linux Godot NG 26443087b on CPUs 0–7 and 16–23 with fresh XDG paths. Run tools/update_phase_profile.gd headless with --drive --samples=1200 and append each walker_data actor transform to the drive state before hashing. The ce4e6f8d baseline covered 128.81 m with 16 traffic actors and four tram road cars. Compare the entire drive and rail traces.

For paired CPU measurements, alternate normal bounds with a western limit of negative infinity and a ramp rectangle covering the whole city immediately before each control step. The mooring update restores the true ramp rectangle after pedestrians on every step. This measures the work skipped inside the checks. Both sides pay for the guards. Each group covers 600 samples after ten warmup steps.

| Run | Median µs control / bounded | p95 µs control / bounded | Total ms control / bounded |
| --- | ---: | ---: | ---: |
| Preliminary with inactive tram guard | 822 / 786 | 1433 / 1395 | 562.814 / 538.371 |
| Final with reversed order | 723 / 690 | 780 / 764 | 438.272 / 418.388 |

The pedestrian phase used 4.3–4.5% less total CPU time in these paired runs. Both reproduced the baseline player, walker and traffic trace starting with 42772aaedf41 and rail trace starting with 62344670c7e0. Separate process medians varied substantially with host load. These measurements do not establish rendered FPS or Windows performance.

The first added assertion compared a double height against the rounded Y component of a Vector3. The final test compares both height functions directly at the same X/Z points on each open ramp. Headless approaches, gate hold, retraction, moving denial and hull clearance passed.

The same scenario passed on Xvfb with llvmpipe Compatibility. Inspected both open gates from the jetty at 960 × 760. The ferry_bridge_camera_height test passed with the pier at −0.28 m and the road at 2.98 m.

## Ground-level tram platform checks

At 4de64e41, the all-height eastern limit had failed because of tilted stops. For the specific world Y = 0 query used by walkers, project each footprint corner along station-local up onto that plane. The maximum projected X plus 1 cm is −181.99 m. Points farther east cannot reach a platform at this height. Other heights still use the full test. A near-horizontal local up vector disables the shortcut.

Use the same 1,200-step moving route above. Set ground_platform_east to infinity for control frames and restore the computed value for candidate frames. Alternate in groups of four with opposite orders on the two runs. Keep the pier checks enabled throughout.

| Measured frame order (A control, B candidate) | Median µs A / B | p95 µs A / B | Total ms A / B |
| --- | ---: | ---: | ---: |
| ABBA | 691 / 678 | 726 / 715 | 415.753 / 406.985 |
| BAAB | 693 / 682 | 783 / 803 | 418.549 / 415.194 |

Both runs reproduced the player, pedestrian, traffic and tram traces above. Median pedestrian time fell 11–13 µs. The second p95 rose 20 µs. No consistent tail improvement or measured driving FPS gain.

The street_tram test checks 16 points 2 mm inside the four platform corners and passed along with tram_meetings. A temporary grid probe compared the two limits at 31 × 283 points around each station at Y = 0, 0.29 and −1 m. All 105,276 results agreed, including missing surfaces.

In the first Xvfb Compatibility pass, seven pixels near a distant signal differed at one stop and a train obscured part of another view. Repeat with scene processing disabled and a closer camera. Recompute the walker height at each stop for control, candidate and restored control. All four 960 × 760 triplets matched exactly in RGB using llvmpipe.

## Ground checks between the two rows of stops

At f460efe5, the stroller moved on every one of 650 driving steps. Keep all six height probes and the full wheel fit. Instead, use the four corners already projected onto world Y = 0 for each platform. The most central Z coordinate in each row, padded inward by 1 cm, bounds a strip that no projected platform can reach. If the rows overlap or any projection is unsafe, the strip is empty. Queries above and below Y = 0 keep the full tilted-platform check.

On Linux Godot NG 26443087b, seed 74, start driving with mouse throttle and record the points passed from _foot_height to platform_height over 650 process steps at 60 Hz. The eastern limit left 3,900 of 16,948 points to search. The strip excluded another 2,600. Replay the same trace against the previous method and the revised method with the same station nodes and ramp heights. Discard four warm-up replays per order and measure 24 replays per method per order.

| Order (A previous, B revised) | Median µs per trace A / B | p95 µs A / B | Total ms A / B |
| --- | ---: | ---: | ---: |
| BAAB | 2598 / 2264 | 3027 / 3289 | 63.699 / 58.938 |
| ABBA | 2552 / 2113 | 3673 / 3577 | 67.490 / 57.453 |

The median saving amounts to roughly 0.5–0.7 µs per driving step for these queries. Tail latency varied. This isolated CPU measurement cannot establish an FPS improvement or predict Windows performance.

All 105,276 comparisons against the previous method agreed, including missing surfaces. Sample a 31 × 283 grid at 10 cm intervals around the local centre of each stop, then set world Y to 0, 0.29 and −1 m.

[Six game views](../verification/platform-support.jpg) show the four stops and two points within the strip. Freeze simulation and recompute the actor height with the strip disabled, enabled and disabled again. OpenCV found identical RGB pixels in each 960 × 760 triplet under Compatibility on llvmpipe. Two extra triplets from the opposite side cleared a foreground pole and tram, also with exact matches. The sheet uses the clearer angles. These static poses check ground height only.

The street_tram, tram_meetings and pedestrian_aid_wheels scenarios passed. The moving stroller reported 0.000 m maximum contact error at the crossing and dropped kerb at the test's printed precision.
