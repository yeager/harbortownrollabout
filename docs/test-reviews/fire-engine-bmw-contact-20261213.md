# Fire engine contact with parked BMWs and a street lamp — 2026-12-13

The user's reported visual pass-through has no identified location or captured state, so this is a targeted reproduction check rather than proof that the original event is fixed. The versioned game already includes a turning-traffic body guard and breakable street furniture; this pass did not alter collision physics.

A new scenario drives the player fire engine at 16 m/s directly toward each parked BWM model (Y5 N70i and M3 E33) on the west road. It asserts every frame that the fire-engine front stays outside the parked car's collision bounds and that it stops at contact. Both cars stopped with a closest measured gap of 0.020 m. The test resets the crash-tow state between the two independent high-speed impacts. It then drives the same fire engine at 6 m/s into an existing avenue street lamp and asserts that the lamp topples and its standing collision is removed. This passed with a fresh save profile in Godot NG 4.8 stable1; raw log: `~/.cache/harbortown-tests/goal-perf-20261213/fire-bmw-lamp.log`.

The test is included in the desktop package workflow's gameplay scenarios. It covers these straight-on placements and the existing lamp only. A turning pass, a different BMW location or a particular visual/collision mismatch can still require the original camera position and vehicle state to reproduce.
