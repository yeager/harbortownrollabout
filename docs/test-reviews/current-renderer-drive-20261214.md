# Current renderer drive comparison — 2026-12-14

Godot NG 4.8 stable1 `a1e61e917` on Radeon Renoir. Three fresh-profile normal-driving runs used the station fixture, 120/120 focused frames, dry daylight, 960 × 600, 75% 3D scale, 130 m view, 24 m sun shadows, no adaptive graphics, no V-Sync and safe render threading. All produced player path checksum `3032991912` and traffic trajectory checksum `1298381367`; all 11 traffic actors moved.

| Renderer/run | Median / p95 / max frame ms | Median calls / primitives | Median game update ms |
| --- | ---: | ---: | ---: |
| Compatibility A | 65.10 / 81.18 / 113.08 | 13,741 / 1,552,764 | 12.97 |
| Compatibility B | 51.84 / 60.77 / 193.42 | 13,741 / 1,552,764 | 10.10 |
| Forward+ A | 56.56 / 61.00 / 63.77 | 16,004 / 1,959,595 | 9.13 |

The OpenGL repeat used the same route checksum and median geometry but shifted by 13.26 ms, showing substantial host/run variation. Its 193.42 ms outlier had a 9.94 ms game callback, 23.67 ms viewport render CPU and 20.10 ms viewport render GPU snapshot, with no reported pipeline count (OpenGL does not expose those counters here); the unaccounted wall time is not attributed. Forward+ used actual RADV Vulkan and reported 300 surface and 163 specialization pipelines by frame 96, with no increment around that sample.

The methods have different render and occlusion paths: Compatibility enabled 22 building occluders, Forward+ reported none. This is not a controlled visual or performance equivalence test. It gives no reason to switch the default renderer, and neither method met the 30 FPS frame budget in these runs. Native Windows RTX 4060 capture remains needed. Raw CSVs: `~/.cache/harbortown-tests/render-thread-20261214/{safe-a,forward-a,vulkan-a}.csv` (the `forward-a` filename was a second Compatibility run).
