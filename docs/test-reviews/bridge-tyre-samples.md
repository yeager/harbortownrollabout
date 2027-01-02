# Bridge placement and tyre contact

Baseline 1f7779ec. Both bridges use a longitudinal height profile. During one vehicle update, consecutive wheels with exactly equal world X and radius have the same road height and tyre normal. The calculation still starts at each wheel's own centre and transforms the displacement through its own mount. No sample survives the call. The constant-height path requires both grade probes to be inside the flat deck. Pitch iteration stops only on exact equality. Contact and rest metadata are written on entry and cleared on exit.

## Paired CPU test

Linux AMD Ryzen 9 9950X3D, CPUs 0–7 and 16–23, Godot NG 26443087b, fixed 60 Hz headless scenario with fitted bodies. In a scratch copy keep the baseline function under a second name beside the candidate. Start the vacuum truck and pause the driving simulation. For the truck and the 15 traffic actors using this solver, record transforms at Z = −45.65 and 2.35 m. Sweep X from 44 to 104 m by 0.25 m at yaw −π/2 and −1.37 radians and reverse X for yaw π/2. Use the player wheelbase and 1.25 times each traffic item's length as in the game.

Before timing, apply each sequence to both functions. All 23,136 sampled model transforms, driver mount transforms, contact flags and sets of global wheel transforms matched in each launch. Each [timing block](bridge-tyre-samples.csv) applies 1,446 actor transforms and bridge placements, without reading back the poses. Run BAAB ABBA ABBA BAAB twice per vehicle, then swap A and B in a fresh launch. A is the baseline. Mean microseconds per placement follow.

| Run | All 16 A → B | Traffic only A → B | Truck A → B | Lower per-model median |
| --- | --- | --- | --- | --- |
| 1 | 8.381 → 7.979 | 7.313 → 6.945 | 24.404 → 23.489 | 15 of 16 |
| 2 | 10.238 → 9.694 | 8.929 → 8.412 | 29.881 → 28.921 | 12 of 16 |

The mean cost of the sampled placement work fell 4.8% and 5.3%. Earlier three-vehicle trials gave mixed results, especially on the truck. Actual traffic spends much of its time away from bridges. These timings do not establish an overall FPS improvement or Windows performance.

## Graphical check

[Bridge views](../verification/bridge-tyre-samples.jpg) show the north crossing in the first two rows and the south crossing below. At X = 54, 63, 71.5, 81, 96 and 104 m, reset the truck off the bridge before applying each solver. Use the two lane centres above, yaw −π/2, a 39° camera and offsets (−3.4, 2.4, 12.5) and (3.4, 3.8, −13.5) relative to a target 1.52 m above the vehicle origin. Wait nine frames. OpenCV compared 24 pairs at 960 × 760 under Radeon Compatibility. All RGB values matched. A tree obscured the north exit in one direction, so the sheet shows the other side there.

## Gameplay checks

On Linux 26443087b and 84f437b4b, vacuum_drain checked all eight wheels at 932 positions, including a return to the original wheel positions after each crossing. Maximum computed tyre gap was 0.00088 mm. The drain mission also passed. Everyday traffic recorded 16,000 contacts per build with a maximum gap of 0.00077 mm and no moving or parked overlap. On 26443087b the tuk-tuk passed both drivers' grip checks and 1,200 contacts. Traffic camera range passed.
