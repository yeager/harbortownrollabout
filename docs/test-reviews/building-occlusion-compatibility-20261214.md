# Building occlusion in desktop Compatibility (2026-12-14)

The existing 22 conservative building occluders are now enabled when **Hide objects behind buildings** is at Graphics default on desktop Compatibility. An explicit Off selection remains off. The performance preset enables the option in Compatibility as well as Forward+. Mobile defaults remain unchanged.

## Local Radeon Renoir, OpenGL Compatibility

All comparisons used 960 × 600, 75% 3D scale, 130 m view distance, and a 24 m sun shadow range. Each separate driving pair followed the same trajectory, verified by matching checksums. Times are milliseconds per frame.

| Scene | Occlusion | Median | 95th percentile | Median draw calls | Median primitives |
| --- | --- | ---: | ---: | ---: | ---: |
| Day drive, 120 frames | Off | 41.43 | 63.13 | 6,918 | 711,635 |
| Day drive, 120 frames | On | 34.00 | 49.05 | 4,785 | 625,454 |
| Night drive, 90 frames | Off | 80.81 | 106.46 | 22,649 | 2,614,045 |
| Night drive, 90 frames | On | 75.63 | 94.99 | 19,089 | 2,364,157 |
| Frozen fuel-station view, 320 paired frames | Off | 22.92 | — | 16,147 | 1,359,716 |
| Frozen fuel-station view, 320 paired frames | On | 21.40 | — | 14,624 | 1,191,786 |

The frozen view alternated Off/On/On/Off in one process. Its four block medians were 23.207, 21.853, 20.828, and 22.623 ms. The captured paired images were pixel-identical. The day-drive final world differed by six pixels outside a changing radio message. The night-drive comparison also showed a small difference in a distant moving area, with no obvious missing building during visual review. Separate starts have timing noise, so the exact day and night time differences are not guaranteed gains.

`tests/building_occlusion.gd` verified all 22 volumes lie inside solid building cores. `tests/graphics_quality.gd` passed in headless and graphical Compatibility runs with fresh user data, including default, preset, Off, reset, and persistence. The graphical run used the pinned Godot NG build.

This is a local Linux/Radeon result, not a Windows RTX 4060 measurement. Night median remains around 76 ms here, so playable frame rate in ordinary city driving is still open. Godot's [occlusion culling documentation](https://docs.godotengine.org/en/stable/tutorials/3d/occlusion_culling.html) notes that CPU occlusion has a cost and works best when substantial geometry is hidden. Keep the Graphics switch available for scene or hardware differences.
