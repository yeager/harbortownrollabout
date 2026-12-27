# Traffic dipped beams on bridges and outside the camera

The shared dipped beam for ordinary road traffic and the two bus beams used to stay on the level traffic actor while the visible body followed the bridge. They also remained in the scene when the body was culled. A model child cancels the initial scale and yaw, then follows bridge pitch, vertical correction and visibility. The actor remains live for driving, collision and audio. The dipped range is 21 m, inside the existing 35 m visibility allowance. The longer high beams and the separate warning spill remain unchanged.

## Slope check

With the eastbound A-tractor at z = 2.35 m, compare the same light under the actor and under the body. Apply the game's two-axle support at x = 58, 88 and 32 m. Read the emitter origin relative to the body. The previous heights were −0.091, 1.210 and 0.700 m. With the new mount all three were within 0.01 mm of 0.700 m. On level ground all pixels matched. The first level camera was behind a tree, so the comparison below uses an unobstructed angle.

![Actor on the left and model mount on the right, ascending, descending and level](../verification/traffic-dipped-beams-20261227.jpg)

## Night visibility comparison

Godot NG 26443087b on Linux with Mesa llvmpipe Compatibility, eight workers, 960 × 760, no frame cap. Seed 74, midnight, 75 m far plane. Look along (9, −1, −1) from each camera. Freeze normal game processing, apply the camera visibility pass, and step the culled actors 4 cm east per frame for 48 frames after six warm frames. Compare only the hidden headlight mounts, alternating original and updated parenting. Both conditions reset actors between blocks. The first process uses ABBA, the repeat BAAB.

| Camera | Hidden mounts | First mean ms, old → new | Repeat mean ms, old → new |
| --- | ---: | ---: | ---: |
| (−42, 2, 2) | 6 of 13 | 73.67 → 72.90 | 74.70 → 76.03 |
| (−410, 2, −88) | 13 of 13 | 28.32 → 27.33 | 30.15 → 30.19 |

The final images matched for each hidden-light comparison in both processes. Draw and primitive counts matched within pairs but varied between processes at the first camera. The initial timing advantage did not repeat. Keep the change for beam alignment and consistent visibility. No demonstrated FPS gain or Windows result.

Traffic camera range, emergency traffic, hospital handoff and graphics quality scenarios passed. The camera check explicitly points the test vehicle along the ramp and tests hidden, rear-only and frozen dashboard views at night.
