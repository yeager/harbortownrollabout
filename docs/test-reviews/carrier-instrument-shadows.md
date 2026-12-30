# Carrier instrument shadows

In the upper generator view, disabling the sun's shadows reduced 402 draws to 95. With a temporary two-metre far plane those numbers fell to 129 and 26 respectively. The cab behind the generator contributed even when hidden from sight. This explains the heavy view, but does not establish why the earlier vent timings differed. The game retains its normal camera range.

The marking, vacuum, timber, pump and bucket trucks retain cockpit trim shadows. The two inset displays, two gauge needles and their two hubs receive light without casting separate shadows. The housing and dial geometry remain. Small shadows under other lighting angles may differ.

[Before left and after right](../verification/carrier-instrument-shadows.jpg). All four raw RGB pairs were identical in both runs. Godot NG 26443087b on Linux Compatibility, 900 × 720, eight llvmpipe workers. Toggle only the six shadow flags on one marking truck. Move the camera 36 mm and back over twelve frames after four settling frames per block. Repeat in reverse camera and variant order. Values are mean milliseconds over 48 frames per variant per view.

| View | Draws | ABBA BAAB | BAAB ABBA |
| --- | --- | --- | --- |
| Upper generator | 402 → 385 | 57.66 → 56.69 | 54.07 → 55.16 |
| Gauges | 129 → 124 | 34.64 → 33.56 | 35.64 → 35.83 |
| Radio | 90 → 89 | 32.19 → 30.72 | 34.92 → 29.03 |
| Cab | 385 → 368 | 41.41 → 36.67 | 45.85 → 46.14 |

Both runs reduced average frame time across views. Only the radio improved consistently in isolation. No city or Windows FPS claim. Assembly restoration, native group LOD reuse, bucket fixed parts and road marking gameplay passed.
