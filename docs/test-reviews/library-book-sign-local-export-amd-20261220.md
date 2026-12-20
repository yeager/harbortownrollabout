# Library book sign: exact-main local export check

Game commit `15f06a55` was archived into a clean project under `/home/yeager/.cache/harbortown-library-15f06a55/project`. The active working tree's 331 pre-existing status entries were left in place.

Pinned Godot NG `a1e61e917` imported the archive. `tests/street_addresses.gd` and `tests/building_occlusion.gd` passed, covering wall contact, address clearance and occluder bounds. The Linux release preset exported locally on the AMD workstation. Its executable started through X11/OpenGL and reached the main menu and speedometer readiness messages.

SHA-256:

- Linux executable: `ec55948e254bec1f41a0644c8d070c8fda3521af67b67439a0abd69244cb0010`
- PCK: `b3e21e6364178604496353a21d3835b2b6a9acf1d8175459c51ab5ba2b113b2c`

Day, night and both sidewalk approaches were inspected separately. This verifies the local Linux build and appearance; it does not measure Windows performance or publish a release.
