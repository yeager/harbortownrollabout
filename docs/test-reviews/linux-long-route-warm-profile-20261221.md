# 600-frame bakery route: cold and warm runs

Source files: `/home/yeager/.cache/harbortown-separate-long-600/{run.log,frames.csv,end.png}` and `/home/yeager/.cache/harbortown-separate-long-600-warm/{run.log,frames.csv,end.png}`. Both logs report pinned Godot NG build2 `26443087b`, AMD Ryzen 9 9950X3D/Mesa OpenGL 4.6 compatibility, and a separate rendering thread. The tests ran on Linux; they say nothing direct about Windows performance.

The 600-frame ambulance path is identical frame by frame: world positions, draw calls, and primitive counts match. Route and traffic checksums match, as do the SHA-256 hashes of the final screenshots (`4cb86101d896d070362f6d42d57dc39565e1d55e76d25d43579984b98c405a98`). Both runs used X11, 960 × 600, VSync off, focused window, evening rain, 100 m camera range, 24 m sun shadows, 0.75 3D scale, 11 moving traffic vehicles, 18 traffic lights, enabled building occlusion, and disabled adaptive graphics. Each finished at `(40.27648, 2.879671)`.

| Measure | First run | Later warm run |
| --- | ---: | ---: |
| Median frame | 22.66 ms | 22.13 ms |
| Mean frame | 27.87 ms | 22.26 ms |
| p95 / p99 | 40.73 / 144.47 ms | 25.23 / 28.78 ms |
| Maximum | 252.89 ms | 36.71 ms |
| Frames over 33.33 ms | 53 / 600 | 1 / 600 |
| Frames over 50 / 100 ms | 28 / 20 | 0 / 0 |
| Game update median / p95 | 5.25 / 6.57 ms | 5.20 / 6.34 ms |
| Equipment warmup setup | 5135 ms | 264 ms |

First-run peaks include frames 219 (252.9 ms), 160 (222.1 ms), and 409 (219.6 ms). Those same route frames are 31.8, 31.6, and 30.1 ms in the later run. The matching content and CPU update times point to renderer or driver stalls rather than a different gameplay route, but the logs do not identify their precise cause. Neither run meets a steady 60 FPS target: 596 and 594 frames exceed 16.67 ms respectively. The warm median is about 45 FPS.

Cache interpretation is limited. The two runs used separate profile directories, and the saved files do not establish the precise pre-run Mesa/Godot cache contents or record shader compilation, program retrieval, or cache write timing at each spike. A separate attempted repeat in the first profile (`run-warm.log`) was rejected because saved preferences or graphics settings were present; it is not a valid third sample. Sequential thermal/system state could also differ. Thus the later run demonstrates much better frame-time consistency under matched scene settings, but does not prove that shader caching alone caused it.

Next investigation: repeat the same route with fresh and deliberately seeded profiles, preserving identical game settings and pinned engine, while logging per-frame shader program compile/retrieve and cache file write time. Pair the spike frames with renderer thread timing and repeat each condition to separate first-use shader stalls from OS/driver variance. Keep Linux and native Windows results separate.
