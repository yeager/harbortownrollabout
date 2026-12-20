# Entrance-light distance cull — AMD Linux, 2026-12-20

This isolated test followed the [GLES3 light-selection trace](gles3-light-selection-heap-amd-20261220.md). The active game and pinned Godot NG engine were unchanged. Test files are under `~/.cache/far-light-cull/`.

At frame 60 of the rainy Bakery drive, a root `SpotLight3D` at `(38, 3.825, -37.57)` was about 86 m from the camera, had a 6 m range, and belonged to `entrance_lights`. It occupied one of 32 GLES3 spotlight slots while a police-yard gate light about 19 m away was omitted. Hiding only the distant light reduced the safe-versus-separate image difference from 19,553 to 2,700 pixels at frame 60 and from 20,163 to 2,948 at frame 61. The separate renderer's frame-60 image changed in only seven pixels. Thus the remote light displaced relevant nearby lighting in the safe mode.

A cache-only game prototype hid `entrance_lights` beyond 80 m and restored them inside 70 m. At frame 60, visible Light3D nodes fell from 265 to 198. The images changed by about 30,000–34,000 pixels, including 16,000–17,000 pixels around the gate. This is a material night-lighting change and requires scene review before it could be shipped for visual correctness.

The pinned `a1e61e917` Godot NG build ran a warm-cache A/B/B/A comparison: 120 focused frames per run on the same Bakery night drive, isolated profiles seeded with shader/Mesa caches, and matching route checksums. Baseline frame-time medians were 28.24 and 28.90 ms; culled medians were 28.52 and 30.85 ms. Game-update medians were 5.02/5.17 ms baseline and 5.00/5.39 ms culled. Median draw calls (9,528.5) and primitives (1,324,780) were identical. The cull did not improve FPS in this Linux route, so it was not integrated. This does not measure Windows performance.
