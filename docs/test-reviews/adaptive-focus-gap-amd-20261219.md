# Adaptive graphics: focus gap between frames

Tested against committed `0ac722cc` in an isolated project copy with only the two source and test hunks in this change. The pinned Godot NG engine ran `tests/graphics_quality.gd` and `tests/adaptive_pacing.gd` headlessly with fresh XDG state; both exited 0. Logs: `~/.cache/focus-head-graphics.log` and `~/.cache/focus-head-adaptive-pacing.log`.

The regression emits `focus_exited` and `focus_entered` between frame samples, then checks that the two-second focus gap does not count as sustained rendering load. A negative control without the focus signal failed at that assertion. The scene's `_ready()` ran during the test, covering the new signal connection. App pause and resume use the same adaptive interruption helper.

This is a sampling correctness fix. It does not establish an FPS improvement, and no Windows performance claim follows from the Linux tests. A separate three-frame standalone startup probe ended during audio preload and is excluded from verification.
