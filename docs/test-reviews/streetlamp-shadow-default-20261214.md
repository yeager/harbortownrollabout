# Compatibility streetlamp shadow default — 2026-12-14

New OpenGL Compatibility profiles now start with **Streetlamp shadows** off on all desktop systems. Previously this was the default only on Windows and Steam Deck. Existing saved choices and the Graphics switch retain control. The streetlamps, their visible lenses and their road illumination remain active; cast shadows change visibly.

## Evidence

Local Radeon Renoir, pinned Godot NG 4.8, 960 × 600 OpenGL Compatibility. A held rainy night fuel-station view alternated original shadows On / Off / Off / On in one process. It had 137 streetlamp shadow casters, 60 settling frames and 80 focused samples per block. The game callback and time scale were held during measurement. All 320 frames remained focused.

| State | Median frame | Median draw calls | Median primitives | Median viewport GPU |
| --- | ---: | ---: | ---: | ---: |
| Shadows On | 37.169 ms | 21,112 | 1,642,980 | 34.597 ms |
| Shadows Off | 24.797 ms | 15,170 | 1,324,670 | 21.667 ms |

The four block medians were 38.032, 24.899, 24.593 and 36.740 ms. Captured On/Off images were inspected: the scene retains street lighting, but the shadowed surfaces change. This is a deliberate quality tradeoff for the default, with the original appearance available through the switch.

A separate 60-frame dry-night drive used the same route checksum (`1468417323`) in both variants. On had a 73.393 ms median and Off had an 84.683 ms median despite fewer draw calls (19,250 → 15,686) and lower measured viewport GPU time (42.447 → 37.233 ms). The Off run also had a higher game-update median (9.481 → 12.639 ms) and a 1.04-second outlier. Independent starts under changing local load cannot establish a driving FPS gain. The held pair provides stronger evidence of renderer cost, but Windows RTX 4060 and long ordinary drives still need direct testing.

`tests/graphics_quality.gd` passed with fresh user data in both headless and graphical Compatibility sessions. It checks the new default, each streetlamp's shadow state, user switching, saved choice and the performance preset. Raw scripts, images, CSVs and logs stay under `~/.cache/harbortown-tests/goal-perf-20261214/{lamp-shadow-held,night-timers,night-no-lamp-shadows}/`.
