# Autonomous hospital flight

The existing 124-second route lands 17 seconds after the simulation starts. Both skids rest on the hospital helipad for 15 seconds. The medical helicopter stays outside the vehicle selector and boarding system.

The previous flight stopped vertically above the roof at both the start of final descent and the end of vertical climb. The new path matches vertical velocity across these two transitions while retaining zero vertical speed on the pad. The continuity test failed on the previous path.

Pinned Godot NG 26443087b passed the hospital helicopter scenario over three circuits. The seat action at both doors left the player on foot, and takeoff left the walker behind. The hospital handoff scenario also passed, including doctor car boarding and exit.

[Linux Compatibility captures](../verification/hospital-flight-cycle.jpg) show the game at flight times 42, 53, 65 and 69 seconds. The four sampled heights above the landing surface were 5.33, 0, 6.22 and 18.21 metres. The snapshots use a fixed heading and a camera following the aircraft. Continuous motion was checked separately in the scenario.

## Helicopter transforms during play

At db704f4f, the patrol helicopter set its position, oriented the aircraft with `look_at`, then banked it. The orientation step restored the previous scale. The scale gradually decreased as the basis was decomposed and rebuilt. The new flight update calculates the heading and bank from the route tangent and applies one rigid transform. The medical helicopter skips unchanged position and rotation writes while both rotors, lights and audio continue to run.

### Comparison

Pinned Linux Godot NG 26443087b, seed 74 and 60 Hz simulation. The first paired test called both aircraft together for one full cycle, alternating the previous and current code in ABBA BAAB order and then the reverse. It yielded to the scene tree every ten steps, so most samples had pending transform notifications. The median for both aircraft together fell from 24 to 16 µs and from 27 to 18 µs. These are batched update timings.

### Flight checks

Over 7,440 steps the maximum distance between the patrol scale vector and (1, 1, 1) fell from 0.000163702 to 0.000000304. Position matched exactly and the maximum axis deviation was below 0.0000004 radians. The medical transform, four local rotor transforms, both rotor audio levels and pitches, first medical beam strength and medical beacon emission matched at every step. Medical position stayed unchanged for 900 steps and rotation for 6,601.

[Eight Linux Compatibility captures](../verification/helicopter-transforms.jpg) show the revised models during the cycle. All four medical views matched the original RGB frames. The four patrol views differ slightly as the old model shrank. The largest mean absolute channel change was 0.020 on a 0–255 scale.

The scale regression check failed with the original patrol update. The revised hospital scenario passed three circuits with at least 15.66 m separation, ground contact, display and sound checks, pause and resume, and both doors remaining unavailable for boarding.

### Night drive

The headless city replay yielded after every tick, with mouse throttle, radio off, ten warm-up ticks and 600 samples per version per order. Both drives covered 128.81 m with matching traffic, pedestrian and rail traces. Times below are medians. A second reverse-order launch overlapped the hospital test, so it is listed separately.

| Order | Both helicopters µs | Movement ms | Whole update ms |
| --- | ---: | ---: | ---: |
| ABBA BAAB | 136 → 120 | 1.665 → 1.629 | 6.995 → 7.003 |
| BAAB ABBA | 141 → 125 | 1.715 → 1.695 | 7.111 → 7.092 |
| BAAB ABBA with concurrent test | 154 → 142 | 1.883 → 1.900 | 7.642 → 7.714 |

The two isolated launches saved 16 µs per helicopter update pair. Whole update results were mixed. No rendered city FPS or Windows improvement is established.
