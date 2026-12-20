# Skid-steer loader: exact-main local export check

Game commit `fb06cef0` was archived into a clean project under `/home/yeager/.cache/harbortown-skid-fb06cef0/project`. The active working tree's 331 pre-existing status entries were left in place.

The pinned Godot NG `a1e61e917` imported the archive and passed `construction_site`, `construction_site_open`, `mobile_crane`, and `concrete_plant` headless scenarios. The open-site check covers loader scale, ground contact, crane lift-zone separation, and walking clearance. Godot's Linux release preset exported locally on the AMD workstation. The executable started through X11/OpenGL and reached the main menu and speedometer readiness messages.

SHA-256:

- Linux executable: `ec55948e254bec1f41a0644c8d070c8fda3521af67b67439a0abd69244cb0010`
- PCK: `fe2392b39744242bdc6998ee0f6ead58bffdd9ea2eff89c845d7c7a5da1e4006`

Day, night, rear and wide-yard captures from the candidate project were inspected. The bucket and wheels contact the yard correctly. This verifies the local Linux build and appearance; it does not measure Windows performance or publish a release.
