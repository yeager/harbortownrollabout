# School street rendering

Two boxes inside Sjöstadsskolan hide geometry behind the masonry. The lower
box spans the recessed wings and the upper box stops before their roofs.
Both use the existing camera guard. The school mesh and its rating are unchanged.

Run tests/building_occlusion.gd and tests/solid_core_occluder.gd headless.
The former checks the dimensions against tools/build_school.py and casts
rays against the imported school from both sides at the window bays.

## Camera comparison

Godot NG 26443087b on Linux, Compatibility, llvmpipe with eight workers,
960 × 760 captures. Start vehicle index 2, freeze the city in daylight,
hide UI and use a 55 degree camera with a 95 m far plane. In school local
coordinates move from (-12, 3, -17) to (12, 3, -17) in half-metre steps,
aiming at (0.4 × x, 2.4, 0). Toggle only the two school boxes, wait 24 frames
at the start of each pass and measure the wait for frame_post_draw at each
position. Save every sixth frame after timing. Run 0 used off/on/on/off
and run 1 used on/off/off/on.

[Frame samples](../verification/school-occlusion.csv) cover 196 frames per state.
Mean draws fell from 1,404 to 671 and primitives from 500,502 to 408,759.
All 36 paired RGB comparisons matched exactly across the [nine views](../verification/school-occlusion.jpg).
Seven separate static views including night and rear angles also matched.

| Run | Off FPS | On FPS | Off median ms | On median ms |
| --- | ---: | ---: | ---: | ---: |
| 0 | 4.69 | 9.86 | 124.8 | 100.5 |
| 1 | 7.37 | 7.53 | 102.7 | 105.4 |

FPS uses the reciprocal of mean measured frame time. The first pass of
run 0 averaged 319 ms under variable host load. The reversed run had a
slightly worse median with culling. Draw savings repeated reliably, but
the timing spread precludes a stable gameplay FPS estimate. Hardware
rendering and Windows remain unmeasured.
