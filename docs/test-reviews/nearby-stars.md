# Collectible stars in the driving view

In the classic sports car at b3533099, the first pickup on Main Street projected over a traffic signal and a large part of the windscreen. The label now scales down near the camera so the font's em square covers at most 7% of the main perspective view height. The glyph is smaller than that square. Scale returns to one at distance. The camera, star position, translucent colours, 2 m pickup radius and score are unchanged. The reverse camera shares the world label and does not have a separate size calculation.

## Visual checks

[Day and night comparisons](../verification/nearby-stars.jpg) show original and limited sizes. Use Linux Godot NG 26443087b, Compatibility, llvmpipe with seven workers, 960 × 760, published vehicle directory, seed 74 and road ID 46. Freeze gameplay with the HUD hidden. In the actual driving view, render the full-size label, the limited label, a hidden reference and the full-size label again. Then move the marker along a clear windscreen sightline in camera space at (0.09d, 0.13d, −d). Keep the camera and projection fixed. Measure the largest connected region where any RGB channel differs by more than ten levels from the hidden reference using OpenCV.

The visible part at the starting position fell from 298 × 192 to 37 × 23 pixels by day and from 299 × 193 to 37 × 23 at night. The roof edge partly occludes this marker. The offset test measured 45 × 43 pixels at depths of 1, 2, 4 and 8 m. Original and revised PNGs matched byte for byte at 12 and 25 m. All eight restored frames matched their original RGB pixels.

## Collection and cost

The active label snapshot is replaced only on creation, collection or profile rebuild. It remains valid for the duration of a sweep even if a single pass removes multiple stars. Reject markers further from the start than the segment length plus the pickup radius and a millimetre of rounding margin. Keep the original segment test for all other points.

A seeded headless comparison exercised 200,000 points near stationary and moving segments up to 800 m long. The early test rejected 42,564 and retained all 75,087 hits. Run tests/star_save_restart.gd twice with isolated XDG directories, passing -- --read-back on the second run. Both phases passed, including profile changes, the final wallet, two stars in a single pass, 2 m versus 2.01 m, and scale recovery at 38°, 58° and 82°. tests/job_call.gd also passed after moving the first star.

An isolated headless replay moved the camera and tested a 1,200-step path from X −10 at Z 6 in 0.12 m increments with all eight labels present and no pickups. Each order used three warm-up and 40 measured passes per method. Times are medians in microseconds per pass.

| Order | Original pickup only | Original pickup with sizing | Revised pickup with sizing |
| --- | ---: | ---: | ---: |
| Forward | 1638 | 3383.5 | 2173.5 |
| Reversed | 1768 | 3162.5 | 2182 |

The pickup changes offset some of the sizing cost. The combined median still rose by 0.35–0.45 µs per step compared with the original. This is a visibility change. The comparison does not establish a gameplay FPS gain or Windows performance.
