# Hidden emergency vehicle geometry

The local bodies replace the complete exterior on the response SUV and both helicopters. A zero layer mask leaves geometry registered for changes to parent transforms. Disable transform notifications on the permanently displaced geometry while retaining nodes for lamp and translation state. The visible shells, moving rotors, landing gear and road tyres stay live. The cockpit path for driveable vehicles still restores transforms separately.

## Reproduction

Base ba161d58 with the local replacement folder enabled, Godot NG 26443087b on Linux, AMD Raphael integrated graphics, OpenGL Compatibility, 960 × 760 under private Weston and Xwayland. Fresh profile per launch, seed 74, adaptive resolution off, fixed step 1/60 s and VSync off. Freeze the city after startup and hide the UI. Exercise both flight paths with the regular patrol update and move the response model by (0.01, 0, −0.045) m per frame with a 0.004 rad yaw increment. This measures a controlled section of the renderer and scene updates. Ordinary traffic AI, physics and player controls do not run.

In the private probe, tag only the replaced geometry with notifications initially enabled. Toggle that set between original (A) and disabled (B). Reset both aircraft attitudes, rotor bases, patrol angle (0.1) and hospital flight time (39 s) for each block. Use 24 warm frames then time 240 process frames with viewport 3D disabled or 80 rendered frames through frame_post_draw. Track each aircraft from (8, 3, 7) m relative to a target 1.65 m above the origin. Track the SUV from (4, 1.3, 4) relative to a target 1.15 m above its origin. Far plane 35 m.

Run C uses ABBA BAAB BAAB ABBA. Run D swaps A and B and reverses the order of the four views. [Per-block timings](hidden-emergency-geometry.csv) use −1 for drawing disabled, 0 for medical, 1 for police flight and 2 for the SUV. Retired 1 is B. The runs have different hidden geometry counts and must be compared within each launch.

## Results

Mean frame times in milliseconds. Each pair compares adjacent blocks of the same view. The medical helicopter had 344 displaced parts, the patrol helicopter 248 and the moving SUV 225 in C and 198 in D. The station display stays stationary and is excluded from these totals.

| View | C original | C revised | D original | D revised | Faster pairs |
|---|---:|---:|---:|---:|---:|
| Drawing disabled | 1.126 | 0.664 | 3.725 | 2.781 | 14/16 |
| Hospital flight | 8.880 | 7.873 | 15.154 | 13.336 | 15/16 |
| Patrol flight | 8.129 | 5.974 | 12.246 | 10.406 | 14/16 |
| Response SUV | 14.980 | 14.472 | 18.052 | 16.477 | 12/16 |

All six paired 960 × 760 RGB captures at the end of warmup matched pixel for pixel. An exploratory run without rotor resets showed different blade positions and was excluded. The short pilot with 48 rendered frames had mixed results in individual views. The longer runs show a repeatable reduction in update work. The variation between launches is large. These measurements do not establish citywide FPS, exported game performance or Windows performance.
