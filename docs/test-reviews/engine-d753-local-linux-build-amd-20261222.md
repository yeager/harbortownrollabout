# Local Linux build check for Godot NG d7537b39

Game source: isolated archive of `7ace6fc7389bec719990d756bafb03e8b5660806` under `/home/yeager/.cache/hb-engine-d753-game`. Engine source: isolated `git archive d7537b39fd8497b0233f0debc92144e1e58b4beb` under `/home/yeager/.cache/hb-engine-d753-build`. The active dirty game and clean engine repositories were untouched. The installed `godot-4.8` and game pin remain build2 `26443087bfe952f18f84f3a1973f9c3bd2ad66eb`.

## Build

All three binaries were built locally with `platform=linuxbsd arch=x86_64 ngx_sdk_path=/home/yeager/.cache/godot-ng-dlss-sdk accesskit=no debug_symbols=no lto=none disable_path_overrides=no -j16`, changing only `target=editor`, `template_release` or `template_debug`. Build logs are `/home/yeager/.cache/hb-engine-d753-{editor,release,debug}.log`; all SCons invocations exited zero. All report `4.8.stable.custom_build` because this source archive was not given the Harbortown distribution version environment. Their SHA-256 values are:

| Target | SHA-256 |
| --- | --- |
| editor | `86ebfdfc10d1c0febc0dafa7e6ef70bf7a4b07f2f1681b5571c612eb0c16ded8` |
| template_release | `8eaa243c642c9e322001b6bc9cfc3f07935f2043c1fa9bd5a903efecda564af2` |
| template_debug | `77a6bc4fb813e5a0e5d8716443d0007dac84481ac88378122aec4865946dd1d8` |

## Game checks

The candidate editor imported the clean game with exit zero. Using fresh absolute XDG data, config and cache roots per run, its headless `weather_transition`, `vehicle_gallery_drive`, `harvest_delivery`, `boat_wakes` and `traffic_network_contacts` scenarios all exited zero without `ERROR:`, `SCRIPT ERROR:`, assertion or fatal messages. Candidate release and debug templates each passed `weather_transition` headless. Logs are `/home/yeager/.cache/hb-engine-d753-*.log`.

A separate 1280 × 720 headless Weston GL kiosk with Xwayland ran `tools/review_menu_gallery.gd` through the candidate editor's X11/OpenGL Compatibility renderer. It exited zero and saved `/home/yeager/.cache/hb-engine-d753-graphics/menu.png`; the Swedish menu, thumbnails and controls were visually inspected. The graphical run log is `/home/yeager/.cache/hb-engine-d753-graphics/game.log`.

## Limits and pin path

These are local Linux diagnostic binaries. They do not prove a new FPS gain, Windows/macOS behavior, ABI portability or a full distribution. They cannot replace the locked build2 packages: the installed engine checker expects the exact source SHA and a Harbortown version identity. A future build3 requires a distinct `4.8.stable_harbortown3` version in `misc/harbortown/package_engine.py`, `BUILD_NAME=harbortown` and `GODOT_VERSION_STATUS=stable_harbortown3` during all native builds, matching editor and Linux/Windows/macOS templates and checksums, and an updated `tools/godot_engine.json` only after those packages and platform checks pass. No active binary, installer, pin, tag or release was changed here.
