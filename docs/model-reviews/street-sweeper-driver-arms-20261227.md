# Street-sweeper driver arm pose · 27 December 2026

The playable sweeper driver already faced forward and kept both palms on the steering rim, but the arm solver straightened both sleeves into nearly collinear segments. The [Elgin Pelican manufacturer brochure, cab photographs on page 3](https://www.vactor.com/hubfs/Elgin_August2020/Docs/PelicanBrochure.pdf#page=3) is an independent reference for the compact operator station and steering-wheel placement. This update changes only the game's original stylized driver pose, not the vehicle design.

`scripts/main.gd` applies a 0.15 m minimum elbow offset when fitting the playable street-sweeper arms. The fitted palm origin and steering-wheel grip stay fixed. All other vehicles keep the previous zero-minimum solver. The pre-existing local `scripts/street_sweeper.gd` V3 body-rounding trial is separate and remains uncommitted pending its guarded frame-cost comparison.

| View | Before | After |
| --- | --- | --- |
| Front daylight | ![Before, front](../verification/sweeper-arm-control-front-20261227.png) | ![After, front](../verification/sweeper-arm-candidate-front-20261227.png) |
| Side daylight | ![Before, side](../verification/sweeper-arm-control-side-20261227.png) | ![After, side](../verification/sweeper-arm-candidate-side-20261227.png) |

[Steered side view](../verification/sweeper-arm-candidate-turn-20261227.png) shows the arm following the wheel. The paired 1280×720 actual-city views came from isolated current-main `dc24862b` control/candidate archives using pinned AMD Godot NG and fresh absolute XDG profiles. Both archives carried the same preserved V3 body trial, so it does not explain the arm difference. The city background varies slightly with animation.

The pinned `tests/street_sweeper.gd` passed again in the active checkout after applying the three-line pose change. It checks forward direction, hand contact, wheel/hand steering in both directions, and the playable clearing job. A scratch ±0.4-rad wheel probe measured all four palm-to-rim distances at or below 0.000031 m. The head remains below the roof in front and side captures. The pose remains stylized; full character anatomy and native Windows frame cost are unverified.
