# Amphibious rescue vehicle workplace verification

The generic eight-wheel rescue vehicle starts on a raised training apron. Drive down the ramp, recover the floating marker with E or controller A, and return to the apron to complete the mission. F exits on dry land. Recovery returns the player to the apron if used in the basin.

## Verification

- The pinned Godot NG driven test crossed the ramp, reached the marker, returned in reverse, awarded points once, and restored the carrying and completed states.
- The model uses eight independently rotating wheels and a turning handlebar with fitted driver grips. Water propulsion is represented by wheel motion and a two-strip wake.
- AMD OpenGL in-game captures showed the vehicle on the apron and afloat in the basin. The menu thumbnail is cropped from the in-game view.
- Workplace selection, fresh-process resume for both player profiles, and all six translated catalogs are checked.
- The training basin is local to this activity. Free traversal of the city canal is outside this implementation. City frame cost and Windows performance remain unmeasured.
