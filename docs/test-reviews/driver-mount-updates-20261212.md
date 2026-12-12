# Driver mount transform updates — 2026-12-12

The bridge alignment path now assigns the driver mount basis and height only when exactly different. Position, pitch and all model/wheel alignment calculations are preserved; no approximate comparison is introduced.

A cache-only fixture exercised 72 poses: both bridge roads and an ordinary road, three headings and eight longitudinal positions. Every resulting Transform3D matched the pre-change baseline exactly. Ten unchanged placements per pose produced 1,440 local transform notifications before and 160 after. Remaining notifications are retained rather than suppressing exact differences. An externally displaced mount returned to the expected height.

The fixture used Godot 4.8 RC 2 and fresh user data. Its initial version leaked detached nodes allocated by the main script; orphan cleanup corrected the fixture and both baseline and candidate then exited cleanly. Evidence: `~/.cache/harbortown-tests/driver-mount-write-probe.gd` and `driver-mount-baseline.bin`.

The existing `water_exit.gd --bridge-contact-only` scenario passed for road vehicles with tyres, both bridges and both headings. `git diff --check` passed. No geometry, appearance or graphics setting changed. This measures avoided notifications, not a city-wide FPS improvement or a Windows RTX fix.
