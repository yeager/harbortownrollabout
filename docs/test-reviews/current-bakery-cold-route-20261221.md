# Current-main Bakery cold route checkpoint

Exact game main `bf6e2dc58bdec291aa2d60862a9a7aa607dd39e8` was archived into an isolated project and imported with pinned Godot NG build 2 (`26443087b`). The dirty active repo was untouched. Two graphical 600-frame AMD Linux bakery drives used fresh absolute XDG data/config/cache profiles, OpenGL Compatibility, separate render thread, fixed 60 Hz simulation, 960 × 600, evening rain, Performance preset, 100 m view, adaptive graphics/radio off and the existing equipment warmup. The second profile was newly created and empty at launch; Mesa wrote shader-cache files beneath that profile's `XDG_CACHE_HOME/mesa_shader_cache`. The first profile was freshly created before the editor import, but its cache emptiness immediately before the drive was not recorded.

| Measure | First | Second |
|---|---:|---:|
| Focused frames | 600/600 | 600/600 |
| Frame median | 23.04 ms | 23.24 ms |
| p95 / p99 | 26.09 / 42.89 ms | 26.33 / 43.49 ms |
| Maximum | 82.38 ms | 84.83 ms |
| Frames >33.33 ms | 18 | 19 |
| Frames >100 ms | 0 | 0 |
| Game-update median | 5.26 ms | 5.44 ms |

Every frame's position, draw calls, primitives, focus and effective graphics fields matched across runs. Traffic trajectory checksum `1327399636` and endpoint PNG SHA-256 `3142860b94c93a05d78430d86d32c05af9ec6b864d5b877d13119994f823d876` matched. Median draws/primitives in the first run were 9,970/2,075,283.

The [graphical endpoint](../verification/current-bakery-cold-route-20261221.png) was inspected. This checkpoint found no >100 ms shader stall to attribute on the current route. It does not prove that cold stalls are eliminated on every machine or run, nor does it establish Windows performance or a steady-FPS product gain. No product patch was attempted. Raw evidence: `run.log`, `run2.log`, `frames.csv`, `frames2.csv`, `end.png`, `end2.png` in this cache directory.
