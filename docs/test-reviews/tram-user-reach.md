# Tram collision checks on the city drive

On main at 6aa90b9c, tram updates took 271 ms over the first 360 ticks of the seed 74 driving profile. Player driving took 196 ms. Earlier measurements of the road-car sweep covered a separate check. This change targets the two trains.

Each train now builds one box around the lead position for each positive step. A 1 cm margin keeps touching faces and rounding at city coordinates inside the preliminary box. Only candidates then need the original expansion and point test. Both train lengths retain their own reach and sampled nose geometry. No changes to stopping distances, street user order or update frequency.

An earlier trial calculated the nose first on steps up to 25 cm. This raised the median combined collision check time from 24 to 43 microseconds per tick. It required articulated poses even with no nearby users and was discarded.

## Driving comparison

Pinned Linux Godot NG 26443087b, fresh isolated profiles, night driving at fixed 60 Hz with mouse throttle, radio disabled and ten warm-up ticks. Each launch alternated 600 original and 600 revised ticks in eight-tick blocks. The combined check column measures both trains together. All entries are medians.

| Order | Collision checks µs | Movement ms | Whole update ms |
| --- | ---: | ---: | ---: |
| ABBA BAAB | 18 → 16 | 1.781 → 1.830 | 7.493 → 7.514 |
| BAAB ABBA | 18 → 15 | 1.769 → 1.785 | 7.409 → 7.436 |

Both runs covered 128.81 m with matching traffic, pedestrian and rail traces. Checks took less time, but the wider medians increased slightly. These headless measurements establish no city FPS gain or Windows result. The temporary profiling script replaced the tram script at startup and left three objects at shutdown. The final paired check freed the original unattached chime before instrumenting the tram.

## Matched inputs

A separate replay ran both versions eight times at each identical train pose with the same users, alternating which version ran first. All 1,818 step results matched exactly. Among 1,652 positive requests the new check was faster in 1,650 paired batches. The median time per call fell from 9.875 to 5.875 µs when the original ran first and from 6.00 to 3.75 µs in reverse order. Zero steps exit immediately in both versions.

The new `tests/tram_user_reach.gd` compared candidate arrays against the original expression for 1,308 inputs including duplicates, both sides of each axis, zero extents, exact boundaries and just-outside cases. `tests/street_tram.gd` verified the 683.5 m line, opposing traffic, four stops, boarding, alighting and pedestrian protection. `tests/tram_full_length_start.gd` passed both trains, doors, lights and seven-language displays.

Two separate daytime replays on Linux llvmpipe produced identical RGB frames at steps 125, 350, 600, 779, 930 and 1209. The 1,210-tick trace of player pose, speed, camera, traffic and walker transforms matched. [Drive views](../verification/tram-user-reach.jpg) show the player route. Train checks were performed in the scenarios above.
