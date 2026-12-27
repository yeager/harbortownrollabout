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
