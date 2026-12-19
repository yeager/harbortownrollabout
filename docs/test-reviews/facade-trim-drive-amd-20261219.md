# Fixed facade trim during driving — AMD workstation, 2026-12-19

The earlier frozen bakery image probe grouped fixed trim on the police station, clinic, fire station and library, reducing draw calls with a small image difference. A new measurement-only `--drive-facade-trim` switch applies the same grouping before a moving bakery route. No normal game setting was changed.

Four local X11 runs used pinned Godot NG `a1e61e917`, OpenGL Compatibility, 960 × 600, fixed 60 Hz simulation, dry night, 100 m view, the Performance preset and a common locally seeded shader cache. Order was control / grouped / grouped / control. All 480 measured frames had focus. Both pairs had identical per-frame player positions, traffic and tram checksums, graphics settings, and byte-identical final images within each setting.

| Run | Median frame | P95 frame | Median draws | Median primitives |
| --- | ---: | ---: | ---: | ---: |
| Control 1 | 26.95 ms | 29.68 ms | 9,025 | 1,243,765 |
| Grouped 1 | 27.74 ms | 31.49 ms | 8,904 | 1,246,027 |
| Grouped 2 | 27.06 ms | 29.35 ms | 8,904 | 1,246,027 |
| Control 2 | 27.71 ms | 30.00 ms | 9,025 | 1,243,765 |

Grouping saved a median 121 draws in every run pair and increased primitives. The paired median frame saving was −1.076 ms in the first pair and +0.773 ms in the reversed pair. Only 41/120 and 77/120 frames were faster, respectively. All four runs exceeded 16.67 ms on every frame; no stable frame-rate improvement is established. The grouped final image differed from the controls at 650 RGB pixels, 56 by more than ten channel levels. Both control images were byte-identical, as were both grouped images. The grouped final frame was visually inspected and the vehicle/buildings remained intact, but the pixel differences are another reason to leave normal rendering unchanged.

Private CSVs, logs and images are in `~/.cache/harbortown-facade-drive`. The game worktree's pre-existing changes remain intact. These Linux results do not verify Windows RTX performance.
