# Current-main 600-frame rainy Bakery baseline — AMD Linux

Exact game main `33c2431e` was extracted with `git archive` into `/home/yeager/.cache/hb-main-33c-600/game`. The installed, locked Godot NG build 2 `26443087bfe952f18f84f3a1973f9c3bd2ad66eb` imported it. Import and drive used separate fresh absolute XDG data/config/cache roots; the active checkout was untouched.

The graphical drive used AMD Ryzen 9 9950X3D CPU affinity `0-7,16-23`, X11/OpenGL Compatibility, Separate render thread, fixed 60 Hz simulation, 960 × 600, evening rain, Performance preset, 100 m view, 75% 3D scale, 24 m sun shadow range, no adaptive graphics or radio, equipment warmup, and VSync off. Command:

```sh
XDG_DATA_HOME="$base/run/data" XDG_CONFIG_HOME="$base/run/config" XDG_CACHE_HOME="$base/run/cache" taskset -c 0-7,16-23 godot-4.8 --path "$base/game" --display-driver x11 --rendering-method gl_compatibility --render-thread separate --fixed-fps 60 --script res://tools/station_frame_times.gd -- --bakery --drive --frames=600 --performance-settings --view-100 --scale-3d-75 --short-sun-shadows --no-adaptive-graphics --warm-equipment --no-radio --require-focus --csv="$base/run/frames.csv" --image="$base/run/end.png"
```

`base=/home/yeager/.cache/hb-main-33c-600`. The run exited zero with 600/600 focused frames. Player path checksum `3378601536`, traffic trajectory checksum `1327399636`, and endpoint `(40.27648, 2.879671)` matched the established route. Endpoint PNG SHA-256: `39c8fad5b3bbb4d0e109e383ded1554473c4acda84fe1505fee97f4b4cf1ab81`.

| Measure | Result |
| --- | ---: |
| Frame median / p95 / p99 | 13.403 / 31.344 / 39.117 ms |
| Frame maximum | 64.646 ms |
| Frames over 16.67 / 33.33 ms | 113 / 19 of 600 |
| Game-update median / p95 | 3.2545 / 4.424 ms |
| Draw calls / primitives median | 9,970.5 / 2,075,283 |

Large repeated-position frames were 182 (59.743 ms), 208 (61.451), 216 (64.646), 221 (51.400), and 513 (48.233). Their game-update time remained about 3–4 ms. This points to renderer or driver stalls rather than a game-update spike, but this run alone does not identify their precise cause. The earlier frame-208 shader diagnostic implicated the police patrol boat; its offscreen prewarm failed to lower total frame time.

The earlier 600-frame build-2 Bakery [cold/warm profile](linux-long-route-warm-profile-20261221.md) measured 22.66/22.13 ms medians on an older game revision. Its CPU affinity and exact cache state were not established here, so the 13.403 ms current measurement is **not** evidence of a product FPS gain relative to it. This Linux run says nothing direct about Windows RTX 4060 performance. Raw `run.log`, `frames.csv`, `end.png`, and import log are in the cache directory above.
