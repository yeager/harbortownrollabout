# Hidden mixer tipper nodes — AMD, 2026-12-19

The construction mixers share the imported tipper chassis. Their tip bed, ram and hinge meshes are hidden after building the mixer. A cache-only copy of `tools/station_frame_times.gd` freed those nodes after scene setup to test whether their remaining transform hierarchy costs time while the mixer moves. The active game code and imported model were not changed. The experiment removed 113 hidden mesh instances from each of the two mixers.

Four control–candidate–candidate–control runs used the pinned Godot NG a1e61e917 build, AMD OpenGL Compatibility, the construction-site driving route, fixed 60 Hz simulation, performance preset, 100 m view, 75% 3D scale, dry night, warm route and fresh preferences. All 120 sampled frames in each run had focus, identical first and last vehicle positions, and no engine errors or warnings.

| Run | Median frame | Median game update | Median draw calls | Median primitives |
| --- | ---: | ---: | ---: | ---: |
| Control 1 | 21.687 ms | 4.837 ms | 7648.5 | 718989 |
| Remove 1 | 21.623 ms | 4.773 ms | 7648.5 | 718989 |
| Remove 2 | 21.155 ms | 4.762 ms | 7648.5 | 718989 |
| Control 2 | 21.336 ms | 4.669 ms | 7648.5 | 718989 |

The first candidate is 0.064 ms faster than the preceding control; the second is 0.181 ms faster than the following control. Control drift across the series is 0.351 ms. Game update medians likewise do not show a consistent saving. All final images after the first control are byte-identical; the first control differs from each later image by the same five HUD pixels. The removal did not change median render work, and the timing differences are below run drift. Do not remove these nodes as an FPS change on this evidence. Linux measurements do not establish Windows performance.

Raw logs, CSVs, images and the cache-only benchmark copy are in `~/.cache/harbortown-tests/mixer-hidden-tip-runs/` and `~/.cache/harbortown-tests/mixer-hidden-tip-remove-20261219.gd`.
