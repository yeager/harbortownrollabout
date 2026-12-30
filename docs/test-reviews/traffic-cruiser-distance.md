# Classic cruiser traffic detail

The rear daylight view of Venue on 1f442089 still submitted geometry from the classic cruiser about 70 m away. The traffic copy now limits 24 upholstery pleats and one printed speedometer scale to 35 m with 5 m hysteresis. The importer already turns the 13 original tick meshes into that single scale. The seat backs, dashboard, wheels, lights and player vehicle keep their existing ranges.

Pinned Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers, 960 × 760. Pause the city, hold the camera behind Venue with a 56 m far plane, then isolate the assembled traffic actor with the same sun and a 39° vertical field of view. Switch only these 25 ranges in ABBA BAAB order. Each block settled for four frames, then moved the camera sideways 6 mm per frame for six frames and back for six frames. Times are medians of four block means per setting in milliseconds. [Paired crops](../verification/cruiser-range.jpg) show the original on the left. The last three pairs are enlarged.

| View | Original draws | Revised draws | Original ms | Revised ms | Changed RGB pixels |
| --- | ---: | ---: | ---: | ---: | ---: |
| Street day | 709 | 685 | 55.744 | 54.306 | 0 |
| Street night | 233 | 233 | 60.539 | 60.847 | 0 |
| Cruiser 7.5 m | 404 | 404 | 40.253 | 41.713 | 0 |
| Front 44 m | 404 | 355 | 34.396 | 33.434 | 0 |
| Side 44 m | 404 | 355 | 34.429 | 31.660 | 2 |
| Rear quarter 49 m | 214 | 189 | 31.275 | 30.503 | 0 |

Daytime street timings varied from 45 to 68 ms even in the original blocks. The draw reduction is consistent. These samples do not establish an overall FPS gain or Windows performance. The traffic camera range scenario passed, including rear camera restoration and checks on the imported cruiser trim and unaffected parts.
