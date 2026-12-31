# Parked pickup and rally wheel hardware

The pickup and rally hosts each export separate mesh resources for identical rigid fasteners and spokes. Reusing the driving coupe's trim builder in the parking path would generate new levels of detail on the main thread. A detached trial took 7.4–10.7 ms per pickup and 12.1–18.0 ms per rally car for four wheels. Avoid that setup cost by sharing the native geometry under each wheel parent.

Only the two fitted exteriors opt into grouping by hardware family and vertex count. All other callers still group by mesh identity. The separate 343- and 344-vertex rally spokes must stay separate. The gallery checks exact triangle positions, normals within 0.001, a common untextured finish without vertex colours, distinct source membership and the original parent. Native texture coordinates differ. If either vehicle gains textured spokes, remove its opt-in before changing the materials. A detached graphical check also compared individual instance transforms because the headless renderer cannot read these back.

## City comparisons

Use the published vehicle directory and pinned Godot NG 26443087b. Load all 21 parking spaces before testing in the frozen city on Linux with llvmpipe Compatibility. Disable adaptive resolution, parked view limits and shadow limits. Seed 74, daylight, 960 × 760, vertical sync off, 48° field of view. Place one parked vehicle at road height at XZ (−130, 2.35), yaw −90°. Switch between the source meshes and their instances with all other geometry unchanged. A is separate, B is grouped.

| View | Pickup draws A → B | Rally draws A → B | Changed pixels, pickup / rally |
| --- | ---: | ---: | ---: |
| Front three-quarter | 4611 → 4515 | 4705 → 4569 | 1 / 0 |
| Rear three-quarter | 1473 → 1377 | 1580 → 1444 | 2 / 1 |
| First hub | 3204 → 3118 | 3315 → 3163 | 25 / 30 |
| Across the street | 3785 → 3689 | 3785 → 3649 | 1 / 0 |

All OpenCV differences were within two channel levels out of 255. Local camera offsets from the vehicle centre were (−5, 2, −7), (5, 1.5, 7) and (−11, 3, −15). Use 1.25 m outboard, 0.25 m above and 0.42 m forward of the hub for its close-up.

![Separate hardware, grouped hardware and absolute differences](../verification/parked-trim.jpg)

Four ten-frame blocks per state in the first view, after four settling frames per block, gave median block means of 217.72 → 228.04 ms for the pickup and 212.96 → 180.08 ms for the rally coupe. These timings varied widely with other local workloads. The comparison does not establish a general FPS improvement.

## Isolated wheels

Show just the four original tyre branches at their native transforms, with an observer at (5, 2, −7) looking at (0, 0.7, 0). The pickup grouped 56 parts into eight batches and the rally car grouped 79 into eleven. One rally spoke has no matching neighbour on its own wheel. Draw counts fell from 88 to 40 and 120 to 52 respectively. Six detached builds per vehicle without the verification loop took 0.27–0.67 ms each.

Alternate ABBA BAAB and reverse the order for the second vehicle. Swap the orders on the second run. Warm up for six frames and time 20 frames per block. The first pair used CPUs 4–7 and three llvmpipe workers with 32 blocks per vehicle. Repeat on CPU 6 without extra llvmpipe workers and 48 blocks per vehicle to check scheduling sensitivity.

| Run | Pickup ms/frame A → B | Rally ms/frame A → B |
| --- | ---: | ---: |
| Three workers | 7.714 → 7.157 | 5.007 → 5.252 |
| Three workers reversed | 13.571 → 12.757 | 4.983 → 5.519 |
| Single CPU | 26.545 → 26.610 | 20.020 → 18.554 |
| Single CPU reversed | 28.332 → 29.256 | 17.720 → 18.893 |

These are medians of block means. Results changed with scheduling and order. The verified benefit is fewer submissions. Recheck real driving on an idle Radeon before inferring an FPS gain. No Windows measurements were made.

The isolated vehicle gallery passed 44 driving choices and 21 background bays with the fitted fleet installed. The mixer hardware regression passed with the default mesh identity rule, 105 chassis parts per mixer in 31 groups and all six shared wheel assemblies rotating.

## Moving camera on Radeon

On Linux at 412c8701, use Godot NG 26443087b Compatibility on the Ryzen 9 9950X3D integrated Radeon at 960 × 760. Seed 74, daylight, adaptive resolution and VSync off, fixed 60 Hz simulation. Load the fitted fleet with all parking bays and shadows enabled, freeze the city and hide the HUD. Place one parked vehicle at a time at road height at XZ (−130, 2.35), yaw −90°. The first exploratory path missed the vehicles and was discarded.

Move the camera in vehicle space from (−4.3, 1.65, −10) to (−4.3, 1.65, 2) over 24 frames, looking along (0.7, −0.14, 1) with a 48° vertical field of view, near 0.1 and far 80. The path isolates rendering cost during a pass. It excludes driving physics, moving traffic and loading stalls.

Each vehicle has two untimed screenshot passes followed by 16 timed passes, each with five extra lead-in frames. Compare original parts (A) with instances (B), alternating ABABBABA twice for the pickup and the opposite order for the rally coupe. Reverse vehicle and treatment order on the second run. [Raw observations](parked-radeon.csv) use elapsed wall time between frame completion signals and renderer draw counts. The table shows medians of pass averages.

| Run | Vehicle | Draws A → B | ms/frame A → B |
| --- | --- | ---: | ---: |
| 1 | Pickup | 4977 → 4908 | 13.93 → 14.84 |
| 1 | Rally coupe | 5015 → 4923 | 11.86 → 12.22 |
| 2 | Rally coupe | 5015 → 4923 | 11.76 → 11.30 |
| 2 | Pickup | 4977 → 4908 | 14.55 → 13.94 |

Another GPU workload was present during the first startup. It was absent from process samples during both sets of measured passes. Both runs reduced draw counts, but the timing effect reversed. Keep the draw count result. A repeatable FPS gain during normal driving remains unverified.

[OpenCV differences](../verification/parked-radeon.jpg) mark changed pixels in magenta, dilated by a 7 × 7 kernel for visibility. Each run shows pickup then rally coupe at frames 3, 11 and 17. Ten of twelve pairs differ by at most 15 pixels each. The two pickup rear views differ by 242 of 729,600 pixels each, with a maximum channel difference of 174/255. The [enlarged rear hub](../verification/parked-radeon-hub.png) retains the spokes and hub in both versions. Check for shimmer in motion before expanding this technique.
