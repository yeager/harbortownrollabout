# Holding the raised ladder during the café rescue

The basket is already level when the flip starts. Reapplying the same three assembly transforms on every update invalidated descendant transforms during the 1.9 second flip. The controller now checks the truck model's global transform and re-aims only when it changes. The spatula still starts each update at the basket and follows the original stroke. Raising and lowering still pose the full assembly.

## Linux checks

Compare 28e93b90 and the revision on Godot NG 26443087b. Instantiate the imported ladder truck twice with separate rescue controllers, empty helper nodes and simple spatula and pancake nodes. Raise both fully at STOP and call begin_flip. Set progress to i / 200 for i from 0 to 199 and advance with zero delta to sample poses without crossing sound triggers. Shift each model by 12 cm along X at 51 and 140 and yaw to 0.11 radians at 84. Global transforms of the ladder, turntable, basket, spatula and pancake matched exactly on all 200 samples.

For timing, hold the last truck pose. Each sample loops 1,200 times setting progress to (i modulo 114) / 114 and advancing with zero delta. Alternate ABBA and BAAB for 22 blocks and discard the first two. Mean microseconds per update include loop overhead.

| Headless measurement | Original | Revised |
|---|---:|---:|
| Controller only | 1.69 | 0.60 |
| Also force_update_transform on each movable part | 16.46 | 11.51 |
| Same forced updates, opposite starting order | 17.19 | 12.15 |

The revised controller took less time in every retained block. Forcing updates exercises propagation and adds overhead beyond the controller. These figures do not measure rendered FPS or Windows performance.

[Start, flight and landing](../verification/ladder-flip.jpg) come from the full game at STOP, yaw −π/2, seed 74 and daylight. Use the mission test camera, hide the HUD, disable automatic updates and capture after four rendered frames at each cumulative time of 0.15, 0.52, 0.97, 1.47 and 1.85 seconds. All five RGB pairs matched exactly at 960 × 760 under Compatibility on llvmpipe. The headless pancake_rescue scenario also passed the 12 cm displacement check, audio, pause, landing, stowing and replay.
