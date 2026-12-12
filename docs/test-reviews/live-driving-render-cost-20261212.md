# Live driving render-cost investigation — 2026-12-12

Local diagnostics only; no production graphics default or runtime source was changed. Godot 4.8 RC 2 (`5ba7e0ac4`), Compatibility/OpenGL, AMD Radeon Renoir. This is not a Windows RTX 4060 result.

## Capture method

A cache-local harness uses the game's existing `--capture-performance` node during ordinary engine processing and normal throttle/brake input. It drives and reverses along a short straight road near x = −209 … −189.5, z = −42. It releases the brake once stopped before selecting reverse. Traffic, pedestrians, work sites, audio and UI keep updating. No crash-tow event occurred; a car behind the ambulance eventually limits reversing. This is a short street exercise, not a city-wide route.

Fresh isolated player data was used for each run. Fixed daylight and dry summer weather were selected. The harness requested 960 × 600, but the window manager settled to **960 × 563**: every accepted post-entry row in both main captures reports that actual size. VSync and frame cap were both off. The initial gameplay interval is retained separately and excluded by the existing capture summary. Capture duration remains 30 seconds; the outer harness has a 120-second watchdog to tolerate long entry stalls.

The local main-script SHA256 matched the release worktree: `5abdfe40a7d02e38e395f67d98dafc6bd6f5755f516a243a8e22a7548fdf5d77`. This checks that script, not every local asset.

## Observed captures

The second run activates the existing Performance button, including its adaptive graphics controller. This intentionally changes multiple quality settings. It is not a single-variable benchmark or a repeated ABBA comparison, and the live traffic trajectories are not identical between wall-time runs.

| Metric | Standard settings | Existing Performance preset + adaptive graphics |
| --- | ---: | ---: |
| Focused post-entry intervals | 287 / 287 | 431 / 431 |
| Intervals with position change > 1 mm | 267 / 286 adjacent pairs | 427 / 430 adjacent pairs |
| Median frame time | 98.534 ms | 61.547 ms |
| p95 frame time | 128.28 ms | 76.19 ms |
| p99 frame time | 213.44 ms | 147.70 ms |
| Maximum post-entry interval | 599.65 ms | 2224.12 ms |
| Entry interval, excluded | 9156.20 ms | 21998.23 ms |
| Main game callback median | 9.700 ms | 12.048 ms |
| Viewport render CPU median | 64.286 ms | 19.218 ms |
| Viewport render GPU median | 65.564 ms | 20.892 ms |
| Draw-call median | 25841 | 5891 |
| Primitive median | 2604442 | 421777 |
| 3D scale median | 1.00 | 0.55 |
| Sun shadow range | 45 m | 12 m |
| Mesh LOD threshold | 1 px | 4 px |
| Camera range median | 220 m | 130 m |
| Adaptive-change counter median | 0 | 4 |

Both final images were inspected. The preset visibly reduces detail and sharpness; the UI remains sharp. The preset capture includes scale reductions from 0.75 down to 0.50 and view-range reductions from 160 to 100 m. Timers overlap and refer to different engine stages; their medians must not be added or subtracted to assign all frame cost. These observations show expensive rendering and substantial quality tradeoffs. They do not prove acceptable performance, a stable gain percentage, or a fix for the reported Windows hardware. Long stalls remain even with the preset.

## Independent environment updates

A separate local probe wraps the five scripted child-frame callbacks and still calls their actual methods once per engine frame. The main game's normal callback and all actors remain active. Wrapping changes callback order, so its overall frame time is not accepted as an optimization result. Each callback collected 557 samples:

| Callback | Median ms | p95 ms | Maximum ms |
| --- | ---: | ---: | ---: |
| Field fountain | 0.013 | 0.021 | 0.043 |
| Construction site | 0.141 | 0.218 | 0.454 |
| Concrete plant | 0.143 | 0.232 | 0.318 |
| Warehouse | 0.258 | 0.441 | 0.743 |
| Komodo character | 0.005 | 0.009 | 0.061 |

The sum of these medians is about 0.56 ms; it is not a measured aggregate percentile. These callbacks do not explain the much larger observed frame times in this sample. Throttling their gameplay logic is therefore not the next supported optimization. Scene-transform propagation, rendering submission, shader/resource stalls and direct Windows measurements remain investigation targets.

## Rejected or limited attempts

- An initial 30-second trial accidentally used the accelerated day/night cycle and stopped after braking. It is retained as `live-driving-day-cycle-trial-20261212`, not used as the fixed-day comparison.
- A subsequent harness attempt hit its original 45-second watchdog during an extreme stall. Its log reported an entry interval of 14.681 s and a post-entry interval of 32.512 s. The watchdog was increased to 120 s; the game's 30-second capture budget was unchanged. This was a harness failure, not a passing performance test.
- The machine had a full swap area, substantial unrelated temporary-project data and concurrent desktop activity. Those unrelated files/processes were left untouched. No synchronized host-resource trace was captured, so no particular stall is attributed to memory pressure or another application.

## Local reproduction

Under `~/.cache/harbortown-tests/`:

- `live-driving-profile.gd`, `environment-update-probe.gd`.
- `live-driving-default-20261212/{performance-capture.csv,summary.json,final-view.png}` and `live-driving-default.log`.
- `live-driving-performance-20261212/{performance-capture.csv,summary.json,final-view.png}` and `live-driving-performance.log`.
- `live-driving-update-probe-20261212/{performance-capture.csv,environment-updates.json,final-view.png}` and `live-driving-update-probe.log`.
- `live-driving-day-cycle-trial-20261212/`, `live-driving-day-cycle-trial.log`, `live-driving-day-guard-failure.log` retain the limited attempts.

Use the isolated scenario launcher with graphics, `-- --capture-performance --output-dir=/absolute/cache/path`. Add `--diagnostic-performance-preset` for the existing preset, and `--profile-environment-updates` only for callback instrumentation. Summarize the copied CSV with `python3 tools/summarize_frame_capture.py PATH --limit 8`. The harness and raw samples remain local; they are not shipped as a game feature.
