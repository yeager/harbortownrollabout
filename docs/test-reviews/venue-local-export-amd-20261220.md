# Venue salon: exact-main local export check

Game commit `eaa1a699` was archived into a clean project under `/home/yeager/.cache/harbortown-venue-eaa1a699/project`. The active working tree's 331 pre-existing status entries were left in place.

Pinned Godot NG `a1e61e917` imported the archive. `tests/venue.gd`, `tests/city_infill_access.gd`, `tests/street_addresses.gd` and `tests/building_occlusion.gd` passed. The Venue scenario checks the vertical sign, transparent corner glazing, blonde stylist, two stations, solid facade and stairs, and 64 exterior approach points. The infill scenario confirmed 38 existing destinations retain two metres of clearance. The Linux release preset exported locally on the AMD workstation. Its executable started through X11/OpenGL and reached the main menu and speedometer readiness messages.

SHA-256:

- Linux executable: `ec55948e254bec1f41a0644c8d070c8fda3521af67b67439a0abd69244cb0010`
- PCK: `82499af1f70292bc0f5b0f570e11dcf45288eb60b73598dd76eafb286676a54c`

Day, night and stylist close-up images were inspected separately. The user-supplied reference photograph is not packaged. The salon is currently viewed from outside; its door and stair are solid and no haircut interaction is available. This verifies the local Linux build and appearance; it does not measure Windows performance or publish a release.
