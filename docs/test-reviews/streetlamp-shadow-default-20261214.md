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

A follow-up used the normal driving path for 120 focused frames per variant, with fresh user data and the same route and traffic checksum (`1298381367`). Both runs used dry night, 75% 3D scale, 130 m view, 24 m sun shadow range, no MSAA and no adaptive changes. The benchmark now has an explicit `--lamp-shadows` control so the previous default can be measured after the production default changed.

| Drive | Median frame | 95th percentile | Median draw calls | Median viewport GPU | Median game update |
| --- | ---: | ---: | ---: | ---: | ---: |
| Shadows On | 76.244 ms | 93.00 ms | 21,367 | 44.378 ms | 9.254 ms |
| Shadows Off | 67.332 ms | 84.64 ms | 15,710 | 30.597 ms | 10.069 ms |

The final images were visually inspected: vehicle, road, buildings and illuminated street remain in both; the radio message and cast-shadow appearance differ. Independent-process timing remains noisy, but this longer route agrees with the paired held result on reduced render cost. It does not show playable frame rate or establish a Windows RTX 4060 gain. Raw drive logs, images and CSVs: `~/.cache/harbortown-tests/goal-perf-20261214/lamp-driving-long/`.

`tests/graphics_quality.gd` passed with fresh user data in both headless and graphical Compatibility sessions. It checks the new default, each streetlamp's shadow state, user switching, saved choice and the performance preset. Earlier raw scripts, images, CSVs and logs stay under `~/.cache/harbortown-tests/goal-perf-20261214/{lamp-shadow-held,night-timers,night-no-lamp-shadows}/`.
