# Exact-main AMD Linux render attribution and glow isolation

Game main `9c383f9b`; pinned Godot NG build 2 (`26443087b`). The source is an isolated `git archive HEAD`; active dirty worktree was untouched. X11 OpenGL Compatibility, separate render thread, fixed 60 Hz simulation, 960×600, dry-night Bakery 180-frame drive, Performance preset, 100 m view, radio off, equipment warmup. Each run used fresh absolute XDG data/config/cache. Four accepted runs were sequential A/B/B/A, where B sets `game.city_env.glow_enabled = false` in an isolated benchmark script after applying the Performance preset. Controls A1/A2 used exact committed benchmark source.

| Run | Frame median | Viewport render CPU | Viewport render GPU | Game update | Draws | Primitives |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| A1 glow on | 21.381 ms | 8.998 ms | 10.633 ms | 5.764 ms | 6,687 | 1,085,624 |
| B1 glow off | 20.248 ms | 8.608 ms | 10.133 ms | 5.348 ms | 6,687 | 1,085,624 |
| B2 glow off | 19.402 ms | 8.380 ms | 10.114 ms | 5.092 ms | 6,687 | 1,085,624 |
| A2 glow on | 20.728 ms | 8.963 ms | 10.493 ms | 5.412 ms | 6,687 | 1,085,624 |

All 720 sampled frames remained focused. All runs had the same player and traffic trajectory checksums and no scripted errors. Both A endpoint PNGs were byte-identical; both B endpoint PNGs were byte-identical. A/B endpoint images differ at 265,246 of 576,000 pixels, across the image. Visual inspection found subtler night glow/brightness with B and preserved silhouettes, text, and signal visibility at this route endpoint. This is a quality tradeoff, not image parity. The two A-minus-B adjacent differences in frame median are 1.133 and 1.326 ms. Viewport GPU medians differ by 0.500 and 0.379 ms; CPU medians by 0.390 and 0.583 ms. These overlapping timers cannot be added.

This is not a production patch. The day and rain probes below did not show a consistent benefit, and the altered glow needs broader lighting review before any future preset change. Evidence establishes only AMD Linux 960×600 route behavior, not Windows or macOS FPS. Raw logs, CSVs and PNGs are in `a`, `glow1`, `glow2`, `a2` subdirectories. Earlier traffic-shadow-radius diagnostic (`c`, `d`) produced no median draw change and was rejected.

## Daylight and rain visual probes

Two fresh-XDG 60-frame pairs used the same route/settings, selecting daylight or default rain. Day control versus glow-off endpoint: 241,408 pixels differ, maximum-channel MAE 0.647, p95 1, p99 10, max 76. Viewport GPU medians were 7.913 versus 8.235 ms (glow-off slower). Rain endpoint: 259,900 pixels differ, MAE 0.488, p95 1, p99 1, max 112; viewport GPU medians were 12.520 versus 12.271 ms. These single short pairs provide visual samples and do not establish a general performance benefit. Paths are `daylight-control`, `daylight-off`, `rain-control`, and `rain-off`.

The Performance button in `scripts/main.gd` applies view, shadows, detail, render scale, and related options but currently leaves the explicit glow choice unchanged. There are no separate low/medium buttons. Automatic glow removal could override a user's choice if implemented as a forced preset change. Given the day result, a production glow change is not justified yet.

## Captures

- [Night baseline](../verification/glow-night-control-20261221.png) and [night glow off](../verification/glow-night-off-20261221.png).
- [Day baseline](../verification/glow-day-control-20261221.png) and [day glow off](../verification/glow-day-off-20261221.png).
- [Rain baseline](../verification/glow-rain-control-20261221.png) and [rain glow off](../verification/glow-rain-off-20261221.png).
