# Dax and Airstrim on clean committed main

An isolated `git archive` of committed game revision `7d97779c` was tested with pinned Godot NG `a1e61e917`. The archive and logs are under `~/.cache/dax-clean-head-7d97779c/`. Project assets were imported locally. Each scenario used `tools/run_godot_scenario.py` and a fresh XDG user-data directory.

The clean committed `scripts/main.gd` positions Airstrim at x = −452.7, z = 46.6. The active working tree positions it at x = −453.0, z = 46.6, amid unrelated local edits. The earlier −453.2 to −453.0 one-line change therefore cannot be applied verbatim to current committed main.

| Scenario | Clean committed main result |
| --- | --- |
| Headless `tests/dax_drive_through.gd` | Exit 0; full route, lighting, ordering and pickup passed. |
| Headless `tests/semitrailer.gd` | Exit 0; Airstrim reached both lanes, with trailer travel and resume checks passed. |
| Headless `tests/airstrim_camp.gd` | Exit 0; alignment, pose, reward and receipt passed. |
| Graphical X11/OpenGL `tests/dax_drive_through.gd` | Route and interaction checks passed, then exit 1 due to two GLES3 texture leak errors of 349,524 bytes each during shutdown. |

The opposite-lane obstacle previously seen in the dirty working tree did not reproduce in the clean archive. Changing the clean x position to −453.0 has no demonstrated gameplay benefit, so no position patch was made. The graphical shutdown leak is also present without that patch; it is a separate renderer/test lifecycle issue and does not show a route collision. No active game source or resource was changed in this investigation. These Linux results do not establish Windows behavior.
