# Combine arm updates

Baseline 54789f0b. The controls and operator share the cab transform. Refit the arms after steering wheel or lever rotation changes. Boarding, profile selection and restoration still fit both arms unconditionally.

On Linux Godot NG 26443087b headless, compare original and revised advance calls on the same combine. Reset the pose, speed and controls before each 480-step block at 60 Hz. Exclude the first 30 steps. Test idle, full throttle and full throttle with steering cycling through 0.6, −0.6 and zero every 80 steps. The first ABBA BAAB run included harvesting, which changes persistent crop state. Repeat in BAAB ABBA order with delivery completed to exclude cutting costs. A is original. Median block means in microseconds for the repeat follow.

| Input | Original | Revised |
|---|---:|---:|
| Idle | 8.29 | 4.95 |
| Straight | 8.85 | 5.48 |
| Turning | 8.96 | 6.26 |

This saves about 3 microseconds per combine update. Overall FPS and Windows performance remain unmeasured. Combine transforms matched every step. World-space hand origins differed by at most 0.188 mm from repeated fitting. [Retained poses left and forced refits right](../verification/combine-steady-controls.jpg) show idle, forward and both steering directions in Compatibility on llvmpipe. Harvest delivery and restore lifecycle passed, including profile changes and grip checks after acceleration, braking and reversing.
