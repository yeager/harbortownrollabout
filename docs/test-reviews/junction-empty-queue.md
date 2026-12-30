# Empty junction queues

The deadlock check now scans for a reversing vehicle directly. When the blocker map is empty it resets nonzero waits and returns before following chains. A visible reversing vehicle still suspends the wait updates. The junction queue scenario interrupts a two-way cycle for one tick and checks both timers restart from zero. Junction route steps and bumper release also passed.

Linux Godot NG 26443087b, seed 74, 16 traffic vehicles. An instrumented headless drive at 60 simulation steps per second counted 1,026 empty blocker maps and 184 single entries. On that same fleet, timing the original and revised functions in ABBA BAAB order for 10,000 calls per block gave the following median block means in microseconds. The synthetic chains end in a free vehicle.

| Blocked vehicles | Original | Revised |
| ---: | ---: | ---: |
| 0 | 4.443 | 2.122 |
| 1 | 4.477 | 3.910 |
| 5 | 6.291 | 5.700 |

Separate uninstrumented Compatibility runs under llvmpipe matched over 1,210 steps with the accelerator held. SHA-256 of player transform and speed, traffic and tram vehicle transforms, speeds, distances, yielding, reversing and wait states, camera and pedestrian transforms was `ceeed9521fa891e3d60286f7a6d7f18acf682d57f91286bb4a695a997cc5840c` in both runs. The six PNGs from steps 40, 180, 360, 600, 900 and 1209 were byte identical. The per-call CPU saving does not establish a whole-game FPS gain or Windows performance.
