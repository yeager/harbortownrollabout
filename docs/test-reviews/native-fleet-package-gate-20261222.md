# Native fleet and child-driving package gate — 2026-12-22

GitHub Actions run [51006001430](https://github.com/yeager/harbortownrollabout/actions/runs/51006001430) completed successfully for exact game `d8a19fda7f84f31c357359e80aeb65288415b896`, with the locked Godot NG build2.

The export preflight includes the newly registered `low_speed_steering_release`, `contact_yield_probe`, `fleet_home_registry` and `fleet_rollback_home_probe` scenarios alongside the existing gameplay matrix. Export and all four native package jobs passed: Ubuntu Linux, Windows 2022, Intel macOS and Apple Silicon macOS. The release job was skipped; no release was published.

This verifies the committed package workflow and its included scenarios. It does not prove full-fleet circulation, Windows/macOS FPS, arbitrary parking-layout safety, or uncommitted local changes. The newer circulation traffic-slot prototype remains unpublished.

## Swept-sill follow-up

Run [51022302430](https://github.com/yeager/harbortownrollabout/actions/runs/51022302430) also completed successfully for exact game `60874594c10532c379d8c32a4a3fbf2fed99f93d`, including the Trionn swept sill. Gameplay, tablet layouts, exports, graphical Linux startup, Ubuntu/Fedora packaged startup, Windows installation/startup and performance-log path, and both native macOS package jobs passed. The release job was skipped. This gate predates the subsequent running-gear model candidate and does not cover that candidate or establish platform FPS.
