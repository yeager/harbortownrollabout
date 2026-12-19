# Game update phase baseline — AMD, 2026-12-19

The existing `--update-phases` probe was run on the ordinary bakery drive to distinguish game-script update costs from the much larger total frame time. This is a measurement of one route, not a control–candidate FPS comparison. The pinned Godot NG a1e61e917 build used AMD X11 OpenGL Compatibility, 60 Hz fixed simulation, Performance preset, 100 m view, 75% 3D scale, dry night, warm route and fresh preferences. All 120 sampled frames had focus; the log reported no errors or warnings.

| Measure | Median per frame |
| --- | ---: |
| Full frame wall time | 26.303 ms |
| Game update | 4.641 ms |
| Movement phase | 1.244 ms |
| Traffic phase | 1.198 ms |
| Pedestrians phase | 0.968 ms |
| Moorings phase | 0.244 ms |
| Draw calls | 9112.5 |
| Primitives | 1,250,279 |

The named phases are instrumented sections inside `main.gd::_process`, not a decomposition of all CPU or GPU work. Their median values must not be added and presented as a measured rendering cost because independent medians do not share one frame and render submission may overlap. The data show that a small script shortcut in one phase has limited opportunity to address the 26.3 ms frame median. The traffic and pedestrian paths already cache or share parked-car obstacle structures, so the next performance trial should target render work or a demonstrated expensive call inside a phase instead of assuming repeated parked-grid construction. No production code was changed. Linux measurements do not establish Windows performance.

Raw log and CSV: `~/.cache/harbortown-tests/update-phase-amd-20261219/`.
