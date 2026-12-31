# Vehicle pose experiments on AMD Linux

Both trials used Godot NG 26443087b with seed 74 and the stock fleet. The game code was unchanged between 65c96a59 and a311d410. Both candidates stayed outside the game. These are headless CPU measurements.

## Deferred wheel travel

Accumulating travel while traffic models were hidden affected 2,731 of 13,830 wheel group advances in a 960-step drive. The route had no returns to visibility. Eight interleaved pairs averaged 16.97 µs per step for the original wheel work and 16.69 µs for the candidate. Timing varied more than the difference. Separate drives measured 2.001 and 2.205 ms median traffic time respectively. Revisit only with a route that exercises frequent visibility transitions and a larger share of hidden vehicles.

## Moored hull transforms

For seven boats, replace separate position and rotation writes with a single Transform3D built from Basis.from_euler and the updated position. In the night drive from tools/update_phase_profile.gd, warm up for ten ticks and alternate implementations inside the moorings phase for 1,200 ticks at 60 Hz. A is original. B is combined.

| Order | Median µs A / B | p95 µs A / B | Total ms A / B |
| --- | ---: | ---: | ---: |
| ABBA BAAB | 91 / 94 | 186 / 196 | 66.366 / 68.465 |
| BAAB ABBA | 139 / 134 | 304 / 336 | 95.126 / 97.976 |

Both drives covered 129.235 m and had identical tram traces. The extended motion digests including hulls, buoys, eyelets, splices and lines differed between orders. The cause was not isolated. Both totals increased, so stop before graphical testing. Future trials should check independent pose histories before interleaving transform setters.
