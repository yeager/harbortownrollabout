# Non-release Godot NG build3 native and game smoke — 2026-12-22

Engine source `549a22becb` was built by [native workflow run 50920468230](https://github.com/yeager/godot-ng/actions/runs/50920468230). All seven Linux, Windows, and macOS editor/template jobs and the package job passed. The tagged prerelease publication step was skipped; no tag or release was created.

The private package at `/home/yeager/.cache/hb-engine-run-50920468230/packages/` has `engine-build.json` SHA256 `f064470a5b5113c5216d1bddf750b1db48ecf199a83eb4d011d9c4c122049865`, identifying source `549a22becb` and `4.8.stable_harbortown3`. `SHA256SUMS -c` and manifest asset size/hash verification passed. An isolated `--asset-dir` install reports `4.8.stable_harbortown3.harbortown.549a22bec` locally.

Against isolated exact game main `650d8c02`, the packaged candidate passed a fresh-XDG import; `vehicle_gallery_drive`, `venue`, `harvest_delivery`, `weather_transition`, `graphics_quality`, `boat_wakes`, and `articulated_dumper_playable`; a graphical 1280×720 AMD Linux menu review; and Linux release export. The exported executable reports the expected build3 identity. Import, scenario, and export logs have no `ERROR`, `SCRIPT ERROR`, or `FATAL` lines. The graphical menu used the expected ALSA dummy-audio fallback.

Local evidence: `/home/yeager/.cache/hb-engine-run-50920468230/smoke/`, including `menu/menu.png`. The game pin in `tools/godot_engine.json` remains build2; no Windows/macOS gameplay or FPS claim follows from these checks. A release must be separately authorized before a distributable game pin can use build3.
