# Wet road splash checks

In 716dc840, a moving wheel tested every same-height puddle in the grid cells along its path. Keep the 8 m grid and traversal order. Look up each cell once and reuse the low and high wheel coordinates to skip pools outside the path's bounding rectangle. The full ellipse test still handles corners and fast crossings. At maximum fill the normalized radius is sqrt(0.18), below half the texture width.

## Paired Linux runs

On local Godot NG 26443087b headless, pin CPUs 0–7 and 16–23. Start with seed 74 and traffic occupant seed 74. Set season and weather to 2, tick weather for 100 seconds and hold the accelerator for 1,210 steps at 60 Hz. In a temporary harness give both implementations the same city grid with 212 pools and full fill. Run drive and traffic for both using the same poses and listener after each step. Alternate which runs first in groups of four and exclude ten warmup steps.

| First implementation per step (A original, B bounded) | Median µs A / B | p95 µs A / B | Total ms A / B |
| --- | ---: | ---: | ---: |
| ABBA | 15 / 13 | 38 / 30 | 20.071 / 17.718 |
| BAAB | 15 / 14 | 23 / 21 | 17.509 / 16.157 |

Both drives covered 92.27 m. Each implementation produced five player and five traffic splash events per run. Player triggers, traffic cooldowns, source positions, levels and pitches matched frame by frame. Total splash CPU time fell 7.7–11.7%. The absolute saving is small and does not establish a rendered FPS gain.

A separate seed 78 sweep varied ellipse half-axes from 0.62 to 2.06 m, fill from 0.18 to 1 and both endpoints within 4 m per axis of the centre. All 18,000 trigger, level and pitch comparisons matched, including 3,357 hits. Yield between batches to let the audio mixer release test voices before shutdown.

The graphical street_puddles test passed on Xvfb with llvmpipe Compatibility. A passing vehicle partially obscured the wet road in the capture. The splash assertions cover both traffic groups, bicycle, scooter, player, pause and both walkers. The headless semitrailer test passed with independent hitch motion.
