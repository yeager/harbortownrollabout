# Godot NG sky-fix pin candidate, AMD Linux, 2026-12-20

The game remains locked to Godot NG `a1e61e917`. A cache-only comparison used exact committed game main `457cfd99` and Godot NG main `bb1eea463c`, which contains the verified GLES3 sky dirty-list lifetime fix. The active engine and game trees, pin, exports and release were not changed. The local bb1-content editor had a stale `e3d2808d9` version string because its generated build metadata predated the commit; its GLES3 source object and binary were rebuilt after the fixed source. An independent editor built from a clean `git archive` of bb1 had binary SHA-256 `ffeb590c2670365da35cbcdadf85ad4b636cc899d75a371eed11a1c5374e8c40`; its source-file hash matched engine main. Archive builds lack Git metadata in the version string, so source identity rests on the archive and file hashes.

The exact game archive imported with the bb1-content editor and passed `weather_transition`. A fully warm dry-night Station A/B/B/A compared pinned A to bb1-content B at X11/OpenGL Compatibility, 960×600, fixed 60 Hz simulation, Performance preset, 100 m view, 0.75 scale, no adaptive graphics or radio, CPU 0–15, 120 sampled frames and fresh absolute XDG profiles. All four runs exited zero, retained focus 120/120, matched trajectory checksum `1298381367`, had 7,042 median draws and 615,870 median primitives, and produced the same endpoint PNG SHA-256 `40c005c6550184bd1af527af3cf2905c5bc219c87b03cc23f817733a60001bed`. Their 58-file Godot and 1,063-file Mesa shader-cache manifests were byte-identical across runs.

| Run | Median frame time |
|---|---:|
| A1 pinned | 23.9415 ms |
| B1 bb1 content | 24.5340 ms |
| B2 bb1 content | 25.0595 ms |
| A2 pinned | 24.3165 ms |

Paired B−A medians were +0.5925 and +0.7430 ms. One additional run with the clean bb1 archive editor passed `weather_transition` and the same 120/120 focused Station route, trajectory, draw/primitives and byte-identical endpoint; its median was 24.9465 ms and cache manifests matched. The comparison finds **no FPS gain and a possible small AMD regression**, not proof of a universal slowdown. It does not replace the earlier direct sky leak trace or validate Windows/macOS. The sky fix has a functional benefit, but a product pin change would require matching cross-platform editor/templates and native checks. No pin change is justified on performance evidence alone.

Evidence: `/home/yeager/.cache/engine-pin-compare/` contains the exact game/engine archives, `run.py`, build/import/weather logs, A/B/B/A and exact-run logs, CSVs, images and cache seed.
