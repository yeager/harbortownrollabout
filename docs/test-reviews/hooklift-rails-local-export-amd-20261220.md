# Flakväx side guards: exact-main local export check

Game commit `7c66ec42` was archived into a clean project under `/home/yeager/.cache/harbortown-rails-7c66ec42/project`. The active working tree's 331 pre-existing status entries were left in place.

Pinned Godot NG `a1e61e917` imported the archive. `tools/check_hooklift_fit`, `tests/hooklift_drive`, `tests/hooklift_clearance`, and `tests/hooklift_delivery` passed. The delivery scenario deliberately provoked one settings-write failure and recovered, completing two deliveries with one payout each. The Linux release preset exported locally on the AMD workstation. Its executable started through X11/OpenGL and reached the main menu and speedometer readiness messages.

SHA-256:

- Linux executable: `ec55948e254bec1f41a0644c8d070c8fda3521af67b67439a0abd69244cb0010`
- PCK: `4585bc717362966f0314a6288153cfb3dfa49ff96a5a268f06984a56e2488f88`

The side-guard close and yard images were inspected separately. This verifies the local Linux build and appearance; it does not measure Windows performance or publish a release.
