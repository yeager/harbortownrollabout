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
