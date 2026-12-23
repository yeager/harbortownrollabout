# Road grader integration · 23 December 2026

The road grader is a place-bound activity rather than another road-fleet index. Selecting its gallery card puts the player directly in the machine at a graded worksite east of the farm. The rectangular work strip covers world X −548 to −518 and Z 76 to 88 at ground height −0.20 m. A live pinned-engine bound probe found no building collisions in the expanded turning envelope. The grader's collision hull includes its front winter plow.

The central moldboard grades soil on the western half and sand on the eastern half. In snowy winter weather, the front plow clears a separate snow mask. Q toggles the blade. Progress requires the blade lowered and forward movement; the actual cutting-edge endpoints are transformed through the moving model each substep. The front plow remains visible but raised outside snowy winter weather. Both ground types must reach 90% coverage to complete the earth job; the separate snow job needs 90% of the full strip. Each job awards 25 points once. A compact texture mask shows worked ground without creating hundreds of separate draw objects.

The checkpoint stores both coverage masks, job completion, machine pose, blade height, view and driving state. Saved road IDs and existing workplace IDs remain unchanged. The activity restores directly to the grader, and exiting places the character outside the machine hull. Existing local diesel and plow recordings provide engine and blade-contact feedback. No new audio file was added.

## Verification

- Pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b`: `tests/road_grader_coverage.gd` passed soil/sand separation, snow separation, bounded strokes and packed checkpoint round trip.
- `tests/road_grader_job.gd` passed direct selection, raised-blade no-progress, lowered earth and winter passes, plow height, hull contact extent and save/resume. The expanded envelope found zero nearby recorded building bounds in the built scene.
- `tests/road_grader_completion.gd` passed full transformed-blade passes over both ground types and snow, one reward per season, and no duplicate reward after restore. The winter sweep reached 91.67% in two fresh runs.
- `tests/workplace_selection.gd` passed all five site activities, including grader movement, pause, map and phone controls, resume, exit and profile change. Fresh process save/resume passed for Axel and Alma. `tests/vehicle_gallery_drive.gd` passed 77 road selections and the three extras; the new site card remained separate. All six language catalogs passed `tools/check_localizations.sh` with 1,236 messages each.

These are local Linux gameplay and headless checks. Graphical model review and measured frame cost are recorded separately in the model review; these results do not establish Windows performance.
