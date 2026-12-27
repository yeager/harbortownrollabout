# Road mud height rejection, 2026-12-27

On 16128ff5 the wash rollers already update only during an active wash. Instead, a scratch shader tested skipping both eight-corner noise evaluations on high vehicle fragments. The original splash term cannot exceed 1.32 in exact arithmetic. Since coverage subtracts 1.16, the candidate discarded fragments when `height * 0.55 > dirt * 1.5 + 0.161`, leaving 0.001 margin.

AMD Linux, pinned Godot NG 26443087b, Compatibility, 960×600, fixed 75% render scale, 130 m range, short sun shadows, dry midnight, stable traffic paint, fresh XDG paths. The Station drive was held at frame 90. The player ambulance had 62 eligible surfaces and a forced dirt level of 0.24. Ground height matched the vehicle origin. Each process warmed both shaders before four blocks, each with 20 settling and 90 timed frames.

Both 30-second preflight and 40-second runtime CPU and memory checks passed for both runs. Every measured frame retained focus. Each block ended with 6,978 draws and 533,746 primitives. All eight captures shared SHA-256 `fb439974e5a1cf85e3a6a8833decd9cdbad94c293b2179b288c9805988e5149f`.

| Order (A original, B early exit) | Block FPS in order |
| --- | --- |
| ABBA | 147.27 / 146.68 / 146.49 / 146.52 |
| BAAB | 136.30 / 134.78 / 135.08 / 132.29 |

Pooled throughput across 360 frames per shader was 140.66 FPS original and 140.16 FPS candidate. Original p95/p99 were 7.71/7.92 ms, candidate 7.76/9.65 ms. Neither order demonstrated improved throughput. Keep the original shader. This measures a held Linux view only. It does not characterize driving, heavy dirt, close inspection or Windows.
