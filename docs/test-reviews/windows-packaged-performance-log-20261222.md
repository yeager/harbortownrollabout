# Installed Windows performance-log path — native package check, 2026-12-22

[Non-release workflow run 50934277669](https://github.com/yeager/harbortownrollabout/actions/runs/50934277669) on exact game `c3f34594` passed export and Windows, Linux, Apple Silicon macOS and Intel macOS package jobs. The `release` job was skipped; no release was created.

The Windows job installed the generated package, started its game executable with `--capture-performance` and isolated `APPDATA`/`LOCALAPPDATA`, and found the waiting CSV at `D:\a\_temp\harbortown-capture-4c334e5ce73f4297990ab8c3edbbbe37\godot\app_userdata\Axels Utryckning\performance-capture.csv`. Its expected waiting line and `frame_ms,render_cpu_ms,` header, game log existence, and absence of `SCRIPT ERROR:` passed. On a normal Windows account, the corresponding Godot user-data directory is under `%APPDATA%\Godot\app_userdata\Axels Utryckning\`.

Two earlier non-release runs proved CSV creation but had false-negative workflow assertions: run 50921479341 required a menu marker only emitted by `--check-startup`, and run 50928672826 treated runner WASAPI fallback `ERROR:` messages as script errors. The final check tests the actual capture path and only rejects `SCRIPT ERROR:` in the capture log.

This confirms that a packaged Windows game creates the waiting performance log at menu startup. It does not test the Settings button, a completed 30-second gameplay capture, Windows RTX frame rates, or the later combine model changes on `main`.
