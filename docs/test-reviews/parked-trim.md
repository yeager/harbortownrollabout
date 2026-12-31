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
