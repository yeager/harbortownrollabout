# Full-length tram scenarios on exact main ba686ee4

An isolated `git archive ba686ee4` under `/home/yeager/.cache/tram-full-main` imported with the installed pinned Godot NG a1e61e917. Fresh absolute XDG data, config and cache paths were used. The active 331-entry game worktree and engine were untouched.

The following headless scenarios each exited 0: `tests/tram_full_length_start.gd`, `tests/tram_passenger.gd`, `tests/street_tram.gd`, and `tests/tram_meetings.gd`. Logs are `/home/yeager/.cache/tram-full-{start,passenger,street,meetings}.log`; import log is `tram-full-import.log`. The tests cover starting the long consist, passenger boarding, road interaction and meeting clearance. Their passes do not prove full interactive play or the separate release-candidate source tree. No committed-main failure was reproduced, so no fix or graphical change was made.
