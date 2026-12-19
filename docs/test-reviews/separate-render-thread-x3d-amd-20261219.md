# Separate render thread on X3D — local engine diagnostic, 2026-12-19

The locally built Godot NG editor `2101d3dd7` includes the previously tested text-atlas synchronization fix. This is **not** the game's pinned `a1e61e917` editor or export-template package. On the local Ryzen 9 9950X3D, four X11/OpenGL Compatibility runs per route compared the same engine binary in safe and separate render-thread modes in ABBA order. They used the 96 MiB L3 cluster, fresh XDG profiles, fixed 60 Hz simulation, Performance preset, 100 m view, 75% 3D scale, adaptive graphics off, no radio, and 120 focused frames per run. Player, traffic and tram checksums matched within each route; all 11 traffic actors moved. No runtime errors occurred. The separate mode prints Godot's experimental-feature warning, so these are diagnostics rather than clean project gates.

| Route | Mode | Median A1 / B1 | Median B2 / A2 | P95 A1 / B1 | P95 B2 / A2 | Over 16.67 ms, both runs |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Bakery, evening rain | Safe | 16.04 ms | 16.05 ms | 20.74 ms | 20.20 ms | 32/120, 32/120 |
| Bakery, evening rain | Separate | 12.00 ms | 11.97 ms | 16.83 ms | 16.68 ms | 7/120, 7/120 |
| Station, dry night | Safe | 13.30 ms | 14.49 ms | 15.74 ms | 19.08 ms | 6/120, 17/120 |
| Station, dry night | Separate | 9.09 ms | 11.13 ms | 10.61 ms | 16.41 ms | 2/120, 4/120 |

The bakery improvement repeated closely across both pairs. The station also improved in both pairs, though its absolute times varied more. These are local Linux results on one CPU/GPU and do not establish Windows performance. The station end PNG was byte-identical across all four runs. Bakery PNGs matched within each mode but differed across modes by 2,796 pixels, visually involving dynamic rain and other moving details; the separate thread reports slightly different draw and primitive counters at the endpoint. This needs a synchronized capture check before claiming pixel-equivalent rendering for that weather route. Both screenshots were visually intact.

Keep the game's pinned engine and safe render-thread default. Before adoption, build a complete matched editor and export-template set from one exact fork revision, verify the atlas test and graphical gameplay on all target platforms, and resolve the experimental-warning policy. No release was made. Private logs, CSVs and PNGs: `~/.cache/harbortown-separate-x3d-amd/` and `~/.cache/harbortown-separate-x3d-station-amd/`.

## Full local Linux build from engine `490fb26fa`

The engine was rebuilt locally with the pinned NVIDIA SDK, Vulkan enabled, `accesskit=no`, `debug_symbols=no`, `lto=none` and path overrides enabled. The editor and both Linux templates report `4.8.stable.custom_build.490fb26fa`; the matching SDK runtime, license and provenance were staged beside the binaries. The release and debug templates each passed `weather_transition` headlessly and the graphical 300-step atlas test in separate mode (463 and 471 drawn frames). The editor passed the atlas test in safe and separate modes (300 and 465 frames). Separate mode emitted only its explicit experimental warning. These are local Linux builds, not a complete cross-platform template package.

An initial ABBA bakery comparison overlapped an unrelated system compilation during its second pair and is excluded from the FPS conclusion. Repeating after that process exited, with fresh profiles and the same X3D conditions, gave:

| Run | Safe 1 | Separate 1 | Separate 2 | Safe 2 |
| --- | ---: | ---: | ---: | ---: |
| Median frame | 16.44 ms | 12.47 ms | 11.69 ms | 16.54 ms |
| P95 frame | 21.22 ms | 16.91 ms | 16.45 ms | 20.79 ms |
| Over 16.67 ms | 50/120 | 7/120 | 5/120 | 54/120 |

All 480 frames retained focus and route/traffic/tram checksums matched. The two safe PNGs were byte-identical. One separate PNG matched those; the other matched the earlier separate-mode PNG, differing in moving rain/details, so end-capture synchronization remains to be checked. The repeated local speedup justifies finishing platform packaging and verification, but it does not change the pinned engine, game default or any Windows claim. Build and template logs: `~/.cache/harbortown-full-linux-*490*`; clean ABBA data: `~/.cache/harbortown-full-linux-editor-490-perf-clean/`.

## Warm shader-cache control

To remove first-use GLES shader compilation from the comparison, only the Godot shader-cache directory from a completed `490fb26fa` bakery route was copied into four otherwise fresh XDG profiles. The full local editor then ran the same 120-frame ABBA bakery drive with draw-thread I/O counters. All 480 frames retained focus, route checksums matched, and draw-thread block writes were zero in every run.

| Measure | Safe 1 | Separate 1 | Separate 2 | Safe 2 |
| --- | ---: | ---: | ---: | ---: |
| Median frame | 16.40 ms | 12.37 ms | 11.95 ms | 16.54 ms |
| P95 frame | 18.34 ms | 15.35 ms | 13.64 ms | 21.10 ms |
| Over 16.67 ms | 44/120 | 4/120 | 1/120 | 55/120 |
| Frame 88 | 23.03 ms | 13.02 ms | 11.78 ms | 22.62 ms |

The two safe final PNGs matched byte for byte. One separate PNG matched them; the other showed the previously observed dynamic-rain endpoint difference. Thus the frame-time gain remains after shader warmup, while capture timing still needs a synchronized check. This does not yet prove stable 60 FPS across the full city or any Windows result. Private data: `~/.cache/harbortown-full-linux-editor-490-perf-warm/`.
