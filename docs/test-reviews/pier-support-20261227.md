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
