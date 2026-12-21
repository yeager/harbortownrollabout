# Parked-vehicle junction trace (AMD Linux, 2026-12-21)

## Scope and build

- Isolated `git archive` of game main `198f3d60`; active project files were untouched.
- Pinned Godot NG build 2: `4.8.stable_harbortown2.harbortown.26443087b`, source `26443087bfe952f18f84f3a1973f9c3bd2ad66eb`.
- Fresh isolated XDG data, config, and cache directories. Headless editor import and four headless game runs exited successfully without Godot errors.
- Target: the junction near the concentrated drivable-vehicle parking lot, approximately x=-46..-9, z=12..31.

## Instrumentation and runs

Temporary instrumentation in the isolated `scripts/main.gd` sampled traffic near x=-80..25, z=-10..65 every 120 frames. It recorded actor position and speed, total clearance, junction queue gap, matching parked queue blocker, parked-only clearance, matching parked vehicle ID and AABB. A diagnostic replay also recorded signal clearance, nearest moving-traffic gap, and player gap. The instrumentation did not change traffic decisions.

| Run | Frames | Near-area samples | Parked hits | Parked queue blockers | Stopped samples |
| --- | ---: | ---: | ---: | ---: | ---: |
| Initial traffic placement | 2,400 | 46 | 3 | 0 | 5 |
| Routes offset by 0.33 length | 1,200 | 20 | 1 | 0 | 0 |
| Routes offset by 0.66 length | 1,200 | 20 | 1 | 0 | 0 |
| Initial-placement diagnostic replay | 1,500 | 34 | 2 | 0 | 3 |

All seven sampled parked hits had positive clearance, approximately 9–21 m. No parked bound was identified as a junction queue blocker. The recurring stopped actor at approximately (16.07, -2.35) had total clearance equal to traffic-signal clearance (about 1.10 m); parked, queue, and player gaps were infinite. Another initial-run pause at approximately (2.35, -4.15) did not recur in the diagnostic replay; its original parked and queue clearances were infinite. Both pauses were outside the concentrated parking lot.

## Conclusion and limits

These runs did not reproduce parked cars blocking the reported junction. No game fix was made. Sampling every 120 frames can miss short stops, and route-phase offsets do not cover every gameplay state or player-driven parking arrangement. A saved game or screenshot showing the exact obstruction would enable a focused reproduction. These AMD Linux runs provide no Windows performance evidence.

## Artifacts

- Initial run: `/home/yeager/.cache/parking-obstruction-trace-198f/trace.log`
- Route phase 0.33: `/home/yeager/.cache/parking-obstruction-trace-198f/trace-phase33.log`
- Route phase 0.66: `/home/yeager/.cache/parking-obstruction-trace-198f/trace-phase66.log`
- Diagnostic replay: `/home/yeager/.cache/parking-obstruction-trace-198f/trace-stops-full.log`
- Isolated probe and instrumentation: `/home/yeager/.cache/parking-obstruction-trace-198f/game/tools/parking_trace.gd` and `scripts/main.gd`
