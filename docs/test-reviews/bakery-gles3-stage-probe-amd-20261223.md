# Bakery GLES3 profile probe (private, AMD Linux)

The pinned product binary (`26443087b`) ran the established 600-frame Bakery route from the private historical game archive with `--gpu-profile`, separate rendering, fixed 60 Hz simulation, 960 × 600 OpenGL Compatibility, Performance settings and 100 m view. The clean repeat exited 0 on AMD Radeon (Mesa radeonsi). Its frame CSV and console log are `/home/yeager/.cache/ht-stage-20261223/ht-stage-frames2.csv` and `/home/yeager/.cache/ht-stage-20261223/ht-stage-run2.log`. The first run (`ht-stage-frames.csv`/`ht-stage-run.log`) overlapped a separate GPU job and is not comparison evidence. No canonical engine or game file changed.

Frames 207–211 reproduced the hitch at 124.177, 125.332, 122.025, 118.225 and 118.291 ms. Game update time over those frames was 4.77–5.41 ms. Frames 180–190 had a 21.514 ms median, while frames 220–230 had a 22.641 ms median; both control windows also contain isolated slower frames. Route frame markers place frame 182 at Unix time 1797997632.219, frame 208 at 1797997633.160 and frame 216 at 1797997633.817.

The profile block before frame 182 reports averaged opaque/shadow times of 16.19/3.08 ms. The next profile block after frame 216 reports 17.02/3.12 ms. These values do not identify the hitching pass. In `RenderingServerDefault::_draw`, each named task is averaged across a roughly one-second bucket, whereas `GPU PROFILE (total Xms)` is the last sampled frame's cumulative GPU timestamp. Comparing that total directly with named task averages would be invalid. The 1.6-second gap between route markers and absence of an intermediate profile summary suggest that the rendering thread or presentation was delayed, but the aggregated data cannot separate GL calls, GPU execution, swap, and driver waits.

The private diagnostic copy at `/home/yeager/.cache/hb-hitch-shader-engine` has an uncompiled environment-gated `HB_STAGE_TRACE` source edit in `servers/rendering/rendering_server_default.cpp`. An incremental SCons dry run selected only that C++ file. A safe binary backup to `/tmp` failed after a partial 93 MB copy due permission/quota, so no rebuild was attempted; the original diagnostic binary remains intact. Root free space was about 1.1 GB. Do not treat this private source as a tested engine build.

Next capture path: run an editor debugger profiler session, which calls `RenderingServerDefault::set_frame_profiling_enabled(true)` and reads `get_frame_profile()` through `servers/debugger/servers_debugger.cpp`, then save per-frame profiles for the route frames. If debugger automation is impractical, rebuild the private probe only after a verified storage plan. A per-frame trace must align engine frame indices with route frame markers and include CPU and GPU stage timestamps around frames 180–190, 207–211 and 220–230. No FPS improvement or engine pin change follows from this probe.

## Police patrol boat subtree isolation

A private `--hide-police-boat` switch in the historical route harness hid the entire patrol-boat node after `_start_game()` and before frame capture. It deliberately changes the image, so this is a causality diagnostic, not visual acceptance. Three sequential clean GPU-window runs used fresh absolute XDG profiles and the same pinned product binary/options: baseline A1, boat-hidden B, baseline A2. All exited 0 with matching player path checksum `3378601536`, traffic position checksum `1522419590 / 4171852641` and traffic trajectory checksum `1327399636`.

| Run | Frame 207–211 times (ms) | Five-frame median | Whole-route median |
| --- | --- | ---: | ---: |
| A1 | 124.177, 125.332, 122.025, 118.225, 118.291 | 122.025 | 22.738 |
| B, entire patrol boat hidden | 118.388, 117.488, 118.988, 116.444, 116.381 | 117.488 | 23.486 |
| A2 | 115.745, 118.875, 118.179, 118.129, 117.220 | 118.129 | 23.163 |

B removes roughly 100 draws around the hitch, but the 116–119 ms plateau persists and A2 matches B within run drift. The police patrol boat subtree is therefore not the sole cause; this test does not establish a performance improvement. Logs and CSVs are `/home/yeager/.cache/ht-stage-20261223/ht-stage-{run2,frames2,boat-hidden,baseline4}.*` with the exact filenames in the commands above. No product file changed.
