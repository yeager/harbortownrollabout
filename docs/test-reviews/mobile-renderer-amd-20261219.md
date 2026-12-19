# Vulkan Mobile on the current AMD workstation — 2026-12-19

The earlier Mobile renderer checks used the former Radeon Renoir workstation. This follow-up compared Godot NG's actual Vulkan Forward Mobile renderer on the current Ryzen 9 9950X3D / RADV RAPHAEL_MENDOCINO graphics with the OpenGL Compatibility default. The pinned a1e61e917 engine ran the ordinary bakery drive in control–candidate–candidate–control order. Settings were fixed 60 Hz simulation, 960 × 600, Performance preset, 100 m view, 75% 3D scale, dry night, warm route and fresh preferences. All 120 frames in each run had focus; player, traffic and tram checksums matched; no runtime warning or error was logged.

| Renderer | Median frame | P95 frame | Median draw calls | Median primitives |
| --- | ---: | ---: | ---: | ---: |
| Compatibility 1 | 27.985 ms | 32.902 ms | 9112.5 | 1,250,279 |
| Mobile 1 | 31.223 ms | 34.245 ms | 13,690 | 1,738,494 |
| Mobile 2 | 30.163 ms | 34.483 ms | 13,690 | 1,738,494 |
| Compatibility 2 | 26.344 ms | 30.714 ms | 9112.5 | 1,250,279 |

Mobile was 3.238 and 3.819 ms slower than its adjacent controls. The control drift was 1.641 ms, below both slowdowns. Renderer counters have different scopes, so the extra recorded draws and primitives cannot by themselves identify the cause. The two Mobile endpoint images were byte-identical. The Compatibility images differed by six HUD pixels; cross-renderer comparison changed about 523,000 pixels through lighting, shadows and tone. The Mobile image was inspected and shows the vehicle, street, buildings, people and HUD intact. This result rules out Mobile as a present FPS default for this route on this Linux workstation; it does not establish Windows performance or cover every scene.

Raw logs, CSVs and images: `~/.cache/harbortown-tests/mobile-amd-20261219/`. No game or engine setting changed.
