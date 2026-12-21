# Linux separate render thread default: isolated verification

Source: exact game `main` commit `d91768445e4bb4ff6b81ce973f6f5efce7bf991f`, extracted with `git archive` to `/home/yeager/.cache/separate-linux-default-gate/game`. Engine: pinned Godot NG build 2, `26443087bfe952f18f84f3a1973f9c3bd2ad66eb` (`4.8.stable_harbortown2.harbortown.26443087b`). The active game repository was not edited.

Candidate `project.godot` adds under `[rendering]`:

```ini
driver/threads/thread_model=1
driver/threads/thread_model.linux=2
```

This selects Safe as the base and Separate on Linux. A no-CLI-override engine probe reported `feature_linux=true base=1 override=2` and emitted the engine's separate-thread startup warning. The existing project already uses `.linux` and `.windows` feature overrides for MSAA. The pinned engine's `ProjectSettings` code resolves feature overrides for this setting.

Verification used fresh absolute XDG data, config, and cache directories. The pinned editor import exited 0. The complete package-workflow gameplay scenario list passed **132/132**, including `weather_transition`, `harvest_delivery`, and `settings_localization`. The suite used its documented scenario flags and three concurrent workers. A scan of all 132 scenario logs found no `SCRIPT ERROR:`, `ERROR:`, `Segmentation fault`, or `FATAL:` entries.

Evidence:

- Import: `/home/yeager/.cache/separate-linux-default-gate/import.log`
- Feature probe: `/home/yeager/.cache/separate-linux-default-gate/thread_probe.log`
- Suite summary: `/home/yeager/.cache/separate-linux-default-gate/full_gate.log`
- Scenario logs: `/home/yeager/.cache/separate-linux-default-gate/results/`

This gate establishes Linux behavior and scenario compatibility. It does not measure Windows or macOS frame rate, verify their native rendering behavior, or replace graphical review and comparable Linux frame-time runs. The separate render thread remains marked experimental by the engine.

A separate 600-frame graphical rainy Station drive on the active AMD Linux host used this same pinned editor and the candidate project without a render-thread CLI flag. It exited zero, reported `separate true`, kept the window focused for 600/600 recorded frames, and logged no `ERROR:` or `SCRIPT ERROR:`. The final [bridge-approach view](../verification/linux-separate-long-rain-20261221.png) shows the ambulance, road and rain rendered normally. Its fresh-profile median/p95 were 22.660/40.726 ms over a longer route ending at (40.276, 2.880); this is a stability/graphics check, not an A/B performance claim. The log and CSV are in `/home/yeager/.cache/harbortown-separate-long-600/`.
