# Performance capture in Graphics settings — 2026-12-14

The Graphics settings page now starts the existing 30-second performance capture with a button. It shows the CSV filename in the dialog and the full local save path as a tooltip and accessibility description. The button is disabled while recording and becomes available again afterward. The command-line capture uses the same start helper.

The first graphical check found that showing the absolute path in the dialog widened the page and introduced horizontal scrolling. The dialog now shows only `performance-capture.csv`, while retaining the complete path in the tooltip.

Verified with the pinned Godot NG editor and fresh `XDG_DATA_HOME`: `tests/performance_capture_settings.gd` passed button activation, focused gameplay rows, saved CSV, completion, and repeat recording. `tests/settings_localization.gd` passed all seven languages; `tests/graphics_quality.gd` and `tools/check_localizations.sh` passed. A 1280×800 live OpenGL settings capture was inspected after the layout change.

This change is on the development branch after v0.3.4. No Windows RTX 4060 capture has been received yet, and this UI change does not establish a frame-rate improvement.
