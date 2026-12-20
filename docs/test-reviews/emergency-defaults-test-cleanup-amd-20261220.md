# Emergency defaults scenario cleanup — AMD Linux, 2026-12-20

The full exact-main scenario gate exposed a teardown error in `tests/emergency_defaults.gd`: every gameplay assertion passed, but direct `queue_free()` and `SceneTree.quit()` left the menu `theme/en.mp3` stream and playback alive. The scenario wrapper therefore returned failure even though the scenario printed its success line. A fresh standalone reproduction with `--verbose` identified the leaked MP3 resource.

The test now calls the game's `_finish_quit(false)` cleanup, which stops music and other audio before the audio server exits. On an isolated exact game archive with only this test change, locked Godot NG `a1e61e917` and a fresh absolute XDG profile, `tools/run_godot_scenario.py` returned zero without warnings or errors. This is a test cleanup change, not a gameplay or FPS change. The full 132-scenario gate is still running separately.

Logs: `/home/yeager/.cache/full-main-gate-1750/scenarios/emergency_defaults/result.log`, `/home/yeager/.cache/full-main-gate-1750/emergency-verbose/run.log`, and `/home/yeager/.cache/current-main-profile/emergency-fixed/run.log`.
