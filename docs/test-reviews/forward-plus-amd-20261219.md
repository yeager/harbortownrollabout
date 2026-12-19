# Forward+ on the current AMD workstation — 2026-12-19

The earlier renderer comparisons used the former Radeon Renoir workstation. This check measured Godot NG's Vulkan Forward+ renderer against the current OpenGL Compatibility default on the AMD Ryzen 9 9950X3D / Radeon graphics reported as RADV RAPHAEL_MENDOCINO. The pinned a1e61e917 engine ran the ordinary bakery and station driving routes in control–candidate–candidate–control order. Both used 960 × 600, fixed 60 Hz simulation, Performance preset, 100 m view, 75% 3D scale, dry night, warm route and fresh preferences. Every run had 120/120 focused samples, matching player path and traffic/tram checksums within its route, and no logged runtime warnings or errors.

| Route | Renderer | Median frame | P95 frame | Median draws | Median primitives |
| --- | --- | ---: | ---: | ---: | ---: |
| Bakery | Compatibility 1 | 27.369 ms | 32.693 ms | 9112.5 | 1,250,279 |
| Bakery | Forward+ 1 | 26.937 ms | 28.413 ms | 8604.5 | 1,248,563 |
| Bakery | Forward+ 2 | 25.330 ms | 27.015 ms | 8604.5 | 1,248,563 |
| Bakery | Compatibility 2 | 26.666 ms | 29.586 ms | 9112.5 | 1,250,279 |
| Station | Compatibility 1 | 24.107 ms | 26.423 ms | 7179 | 606,843 |
| Station | Forward+ 1 | 22.974 ms | 24.799 ms | 5844 | 606,668 |
| Station | Forward+ 2 | 21.590 ms | 23.053 ms | 5844 | 606,668 |
| Station | Compatibility 2 | 21.323 ms | 22.915 ms | 7179 | 606,843 |

Forward+ saved 0.432/1.336 ms against adjacent bakery controls, but the OpenGL controls drifted 0.704 ms. At the station it saved 1.133 ms against the first control and lost 0.267 ms against the last, while OpenGL drifted 2.784 ms. Renderer draw counters differ in meaning and should not be read as a direct geometry win. The two endpoint images within each renderer/route are byte-identical. Cross-renderer images differ in roughly 525,000 of 576,000 pixels on bakery and 528,000 on station; both pairs were visually inspected and show intact vehicles, buildings, pedestrians and HUD, with clear lighting, shadow and tone differences. These limited views do not establish visual parity through weather, interior or night transitions.

The mixed station result and large renderer-dependent visual changes do not justify changing the default. Keep Forward+ user-selectable. This Linux measurement does not establish Windows performance. Raw logs, CSVs and images are in `~/.cache/harbortown-tests/renderer-amd-20261219/` and `~/.cache/harbortown-tests/renderer-amd-station-20261219/`.
