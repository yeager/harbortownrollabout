# Main camera traffic visibility

On ebbe2575 the main camera called a script helper for each traffic actor every frame. Inlining the early exit and using a typed Node3D for the actor keeps the same plane order and distance rule. Mirrors and pedestrians continue to use the helper. The range regression test compares both paths at ±5 cm from each plane threshold, starting hidden and visible.

## CPU probe

Linux AMD, Godot NG 26443087b headless, isolated XDG roots, CPUs 0–7 and 16–23. Seed 74, paused simulation, 16 traffic actors. For 720 half-degree camera turns restore the prior hidden set before evaluating the revised function and compare the resulting set to the old function. All comparisons agreed.

For each fresh process time eight blocks in ABBA BAAB order. A is the original method copied into the probe and B calls the edited game method. Each block turns the camera and refreshes visibility 6,000 times. Mean microseconds per turn including rotation and method dispatch follow.

| Run | Original | Revised |
| --- | ---: | ---: |
| 1 | 8.361 | 8.137 |
| 2 | 8.796 | 7.805 |
| 3 | 9.793 | 8.483 |

The mean fell by about 0.84 µs per refresh. Individual blocks were noisy. This measures a narrow CPU cost and establishes no whole-frame or Windows result. Explicitly unrolling six indexed plane reads was slower in the initial comparison. Changing only variable types produced little benefit.

## Graphics and tests

The initial full-distance capture stopped under memory pressure. A separate serial comparison used the first traffic pickup, four quarter-turn camera positions, a 38 m far plane, disabled sun shadows and three settling frames for each path. All four 960 × 760 RGB pairs matched exactly on Linux llvmpipe Compatibility. The [four views](../verification/traffic-plane-loop.jpg) show the pickup beside the fire station. Both traffic_camera_range and bucket_mirror_traffic passed headlessly.
