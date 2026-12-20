# Centered driving keyboard guide — AMD Linux, 2026-12-20

The opening driving guide now shows 12 actions in four columns of outlined keycaps and labels. Its panel width is computed from column widths plus padding, then centered in the visible UI viewport. At smaller virtual widths it switches to three or two columns. The original text guide remains for controller and specialized vehicle modes.

Checks on the pinned Godot NG a1e61e917: `tools/check_localizations.sh` reported 1,093 translated strings in each of six languages; `tests/settings_localization.gd` and `tests/gamepad_controls.gd` passed. An X11/OpenGL gameplay capture showed all 12 cells within the centered panel in English, Swedish, Spanish and German. At virtual width 1,663, the panel measured 798 pixels wide (including 10-pixel left/right content margin); the previous footer background occupied nearly the full viewport. These Linux checks do not establish Windows or macOS visual behavior.
