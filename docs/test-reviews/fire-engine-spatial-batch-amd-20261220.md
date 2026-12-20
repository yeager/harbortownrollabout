# Five-zone fire-engine traffic batch: rejected structural/visual gate

Exact game main `61d216dd` was archived into separate control and candidate projects. Only cache-local `tools/station_frame_times.gd` copies were changed. Both fixtures held a follow camera on the live `brandbil` actor; the candidate batched only its eligible rigid opaque meshes into five model-local 2 m z-cells, preserving each source material and leaving named/moving branches. Pinned Godot NG `a1e61e917` imported both projects without script errors. Eight sequential X11 OpenGL Compatibility 30-frame captures used fixed 60 Hz simulation, Performance preset, 130 m view, 75% scale, CPU 0–15, no adaptive graphics or radio. All retained focus 30/30, exited zero and matched traffic trajectory checksum `2032451610`.

| View | Control draws/primitives | Five-zone draws/primitives | Changed endpoint pixels |
| --- | ---: | ---: | ---: |
| Near day | 11,100 / 961,550 | 10,200 / 1,111,853 | 28,285 |
| Near night | 11,302 / 980,637 | 10,247 / 1,124,839 | 28,505 |
| Far day | 8,929 / 677,572 | 8,097 / 803,776 | 1,188 |
| Far night | 9,351 / 733,433 | 8,409 / 856,487 | 1,180 |

Near difference bounds extend from truck/road to sky (x246–941, y5–551), indicating more than tiny material-edge variation; 917/1,076 pixels differ by at least 32 channel levels. Far differences remain around truck and adjacent detail. The model silhouette and major parts remain intact. Draw savings of 832–1,055 per frame are offset by 123,054–150,303 extra drawn primitives; spatial partitioning did not restore graphical parity. Reject this prototype before a warm A/B/B/A. The earlier unpartitioned batch remains only an experimental structural lead without a verified FPS gain. No active product files or settings were edited.

Evidence: `near-day-*`, `near-night-*`, `far-day-*`, `far-night-*` subdirectories contain logs, CSVs and endpoint PNGs; `control/` and `candidate/` contain the cache-only fixture scripts.
