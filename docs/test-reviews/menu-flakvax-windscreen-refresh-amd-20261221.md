# Flakväx menu image refresh — AMD Linux, 2026-12-21

The Volva Flakväx 460 (menu index 59) menu image used a rear-quarter view that concealed its revised windscreen. The town capture now uses a front-quarter camera at the established road location `(-10.0, -0.02, 2.35)`. The truck is grounded on pavement near the fire station, its driver remains below the cab roof, and its windscreen is visible. The surrounding setting differs from neighboring entries in the established 69-image gallery.

[Previous tile](../verification/flakvax-menu-before-20261221.png) · [Updated tile](../verification/flakvax-menu-after-20261221.png)

The capture was rendered locally on AMD with locked Godot NG `26443087b`, OpenGL compatibility, a 1874×901 Weston headless Xwayland display, and `MENU_CAPTURE_ONLY=59`. The capture script changes the camera offset only for index 59. Atlas rebuild used the original `final5-out` set for all other road entries and the original three extra-activity captures. A pixel comparison against the committed atlas found exactly one changed tile: index 59. Trionn 530 has no menu slot.

The isolated current-main checkout imported the updated atlas. `tests/menu_design.gd` passed for all seven locales; `tests/vehicle_gallery_drive.gd` passed the gallery and driving checks. This visual and functional review establishes Linux menu behavior only; it is not a Windows performance measurement.
