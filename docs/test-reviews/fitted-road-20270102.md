# Fitted road vehicle rendering trials

Linux, integrated Radeon, Mesa Compatibility, 960 × 760 under Weston, X3D cores 8–15 and 24–31, Godot NG 28e967b39, game 5803df11. VSync was disabled. The simulation step was fixed at 60 Hz. These are elapsed render replay timings, not Windows results or sustained driving FPS.

## Parked alloy wheels

The experiment built native mesh LODs for four alloy designs. The benchmark kept three fitted cars (69, 72 and 85) and their twelve wheels in the same city. Each distance used two repetitions of ABBA BAAB, then a separate process with the order reversed. Each sample had 12 warm-up frames and 48 moving frames. Compare the median of eight block means per condition. A positive change takes longer.

| Distance | Triangles | Frame time | Reversed frame time |
|---|---:|---:|---:|
| 5 m | −3.18% | −2.99% | +1.93% |
| 10 m | −3.00% | +3.59% | +0.43% |
| 20 m | −2.23% | +10.67% | −4.25% |
| 36 m | −2.38% | −1.82% | +2.41% |

Draw counts did not change. Cold LOD generation took 4.39–22.03 ms. At 5 m, 728 pixels changed and 142 had a channel difference above 16. Keep the full-detail wheels. Reconsider only with offline generation and evidence of a triangle bottleneck.
