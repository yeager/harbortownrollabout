# Commuter cyclist animation and draw checks

## Fixed fitting experiment

At 2e40e1a4 the Station drive ran on AMD Linux, Godot NG 26443087b, Compatibility, 960 × 600, fixed 60 Hz simulation, safe render thread. Used the Station frame harness for 180 dry midnight driving samples, performance settings, adaptive graphics off, 130 m range, 24 m shadows, 75% scale, fixed traffic paint and no radio. Both fresh profiles passed the 30 s preflight and 40 s PID guard on CPUs 6–7 and 22–23. The trial grouped 59 fixed fittings into six surfaces per traffic cyclist, keeping lights, legs and wheels independent.

| Version | Mean draws | FPS | p95 ms | p99 ms |
| --- | ---: | ---: | ---: | ---: |
| Existing | 6,898.88 | 50.10 | 29.47 | 34.23 |
| Grouped | 6,840.42 | 49.76 | 31.26 | 35.33 |

Player path 4016279594, traffic trajectory 3530437085, all sampled player positions and settings, focus and final images matched. Per-frame primitive counts varied. The reverse order failed host pressure gates and is excluded. No repeatable gain established. Keep the existing separate fittings.

## Pedal update

The constructor still sets the pose immediately. At zero travel the previous pose remains valid. During motion both feet share a crank offset with opposite signs. The unchanged mesh heights are read when building each leg.

Compared the existing and candidate scripts in the same pinned headless process on separate instances of the actual bicycle. All ten local transforms matched exactly for 1,800 updates per run, including zero travel and both directions. The private fixture used zero on steps where the step modulo seven was below three, otherwise 0.063 times the sine of 0.07 times the step. Two independent profiles timed 12,000 calls per block in ABBA BAAB order. Values are median block times divided by call count in microseconds.

| Run | Stopped before | Stopped after | Moving before | Moving after |
| --- | ---: | ---: | ---: | ---: |
| 1 | 2.942 | 0.061 | 2.941 | 2.468 |
| 2 | 3.297 | 0.068 | 3.351 | 2.763 |

At 0.042 m per call the reduction was 16.1% and 17.5%. These are isolated CPU timings without the render benchmark guard. They do not measure gameplay FPS or Windows performance. The traffic indicator regression checks both cyclists at rest and after forward and reverse quarter turns, including shoe contact and segment lengths. All 16 traffic vehicles passed.

Separate launches had different lighting. For a controlled graphical comparison, held the city and camera still and rendered the candidate pose followed by the original script's transforms on the same actor. Both riders matched pixel for pixel in the side view at rest and the front quarter view after 0.6625 m of travel, four pairs at 1280 × 720.
