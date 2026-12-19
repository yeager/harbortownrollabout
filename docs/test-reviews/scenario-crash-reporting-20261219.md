# Wrapped crash reporting — 2026-12-19

A local asset-free Wayland probe called Window.grab_focus under Weston without an input seat. The pinned Godot NG runtime reported signal 11 and a C++/GDScript backtrace. Weston exited zero, so the existing scenario launcher incorrectly accepted the wrapped process. This report does not establish a fix for the engine crash.

The launcher now also rejects Godot’s line beginning `handle_crash: Program crashed with signal` followed by a signal number. Existing Godot error and AMDGPU context-loss checks are retained. Quoting that description inside an ordinary output line does not trigger a failure.

All 16 runner unit tests passed on the new Linux development workstation. The new cases cover a zero-exit wrapper, a fragmented report followed by a hanging wrapper with its stack trace retained, and normal text containing a crash description. Replaying the actual saved Wayland crash log through the revised launcher returned 1 even though its replay process exited zero. No real GPU crash was needed for replay.

This change improves the reliability of later performance and stability verification. It changes no game graphics setting, model, engine binary or package. Windows native package checks use separate tooling and are not covered by this POSIX launcher test.
