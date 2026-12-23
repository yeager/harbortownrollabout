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

## Rejected GPU-query trace

The private diagnostic editor was rebuilt incrementally from the pinned build2 diagnostic source with an environment-gated frame profile print. Its original 1.1 GB binary was checksummed (`df9cdfde1fdf1a5e2fef8110dae9baa1744060254d8d34e4267c344953db48ed`) and moved intact to `/run/user/1000/ht-stage-godot-original-26443087b`; the new private binary is in the diagnostic build directory. Source and binary are not the product pin.

Enabling the GLES3 timestamp capture at process startup timed out before route frame 182. A second private route enabled it only at route frame 175 and exited at 235; that run exited zero and wrote `/home/yeager/.cache/ht-stage-20261223/ht-stage-bounded-run.log`. The route marker at 208 fell between engine profile indices 270 and 271. Index 270 showed a ~60 ms GPU and CPU interval from `Render Opaque Pass` to `Render Sky`, but surrounding frames did not reproduce the product's five-frame 118–125 ms plateau. By route frames 221–230, profiling itself produced 200–500 ms stage totals and large query readback gaps. Host swap was full and memory pressure elevated. These instrumented timings are not comparable to the product binary and do not establish the hitch owner.

A lower-intrusion next probe would record CPU marker timestamps while disabling GL timestamp queries/readback under a private environment flag, then compare the same exact route; it would attribute render-thread blocking, not GPU execution. Do not promote or pin this diagnostic binary.

## Rejected CPU-only marker attempt

The private diagnostic editor was rebuilt again with `drivers/gles3/storage/utilities.cpp` skipping both GL timestamp query insertion and readback only while `HB_STAGE_TRACE` is set. The previous GPU-query diagnostic binary is checksummed (`8ad24e6278d097251506d747c398f1c0ba65b2745e2d194cc2b1de9de4e76b2d`) and preserved at `/run/user/1000/ht-stage-godot-gpu-query-v1`. This second build succeeded; canonical engine/game and pin remain unchanged. The bounded route activated capture at frame 175 and exited zero at frame 235; log `/home/yeager/.cache/ht-stage-20261223/ht-stage-cpu-only.log`.

Route frame 182 aligns with frame-profile index 244, frame 208 with index 270, and frame 216 with index 278, a stable +62 index offset. Profile CPU `Internal End` medians were 45.78 ms for route frames 180–190, 46.83 ms for 207–211 and 67.27 ms for 220–230. The 207–211 window had only one prominent profile spike, at frame 208: 84.15 ms total with 42.91 ms from `Render Opaque Pass` to `Render Sky`. Later frames 221 and 224 reached 214 and 300 ms, respectively, mostly in the same interval. This pattern differs from the pinned product's repeatable five consecutive 118–125 ms stalls. The old diagnostic editor is a dev build with additional material/shader logging; host swap was full and memory pressure fluctuated. These CPU marker timings therefore do not attribute the product hitch or establish an FPS change. A lower-intrusion profiler tied to the exact product binary would be required before changing rendering code.


## Product-binary debugger capture attempt

The pinned product binary exposes `visual:profile_frame` through Godot's remote debugger. A private local client sends `["profiler:visual", [true]]` as a Godot Variant packet after route frame 175 and can decode frame IDs and cumulative CPU/GPU stage timestamps; it does not require an engine rebuild. The client, corrected wire format and last bounded route log are preserved under `/home/yeager/.cache/ht-visual-profiler-20261223/`. The first run used an incorrect outbound packet format and captured no frames. A corrected 240-frame retry began after a 30-second quiet-memory preflight, but host memory pressure surged and the run was stopped at route frame 182, before the 207–211 hitch. Its `visual.csv` is empty. This attempt supplies **no stage attribution or frame-time comparison**. Retry only when the host can keep the product route below a predeclared memory-pressure gate.

## Bounded visible-owner probe

A private diagnostic copy of `tools/station_frame_times.gd` under `/home/yeager/.cache/hb-hitch-diagnostic/game/` now records center-in-frustum mesh paths and active material names for anonymous top-level nodes and the clinic at route frames 207–208. The pinned product binary parsed the probe and completed a bounded Bakery route with the original 600-frame camera spacing, stopping at frame 212. The log is `/home/yeager/.cache/ht-bakery-owner-20261223/owner-600.log`. An earlier 220-frame run changed route spacing and is excluded from attribution.

On this run, the clinic (`Vårdcentralen`) remained at 315 center-visible meshes in both frames. The toy shop group lost four, a parked van group lost seven, the harbor workboat gained nine, and Lotten lost six. The anonymous root numbers differ from the earlier visibility report, so its `@Node3D@15518` and hospital deltas cannot safely be mapped to this run. The new path dump identifies the toy shop and van roots; the workboat and ferry are named directly. These are visibility counts, not GPU timings, and the bounded probe did not save a comparable per-frame CSV. No hitch cause or FPS improvement is established. The next isolation must use matched route, profile and image gates rather than a root ID alone.

## Memory-pressure benchmark guard

The next workboat isolation attempt was stopped during its first control run after Linux memory `full avg60` reached about 56%. The log is `/home/yeager/.cache/ht-bakery-owner-20261223/workboat-a-invalid-memory.log`; no B/A controls ran and its frame times are invalid. The host was concurrently running unrelated large compilation jobs. No workboat-causality conclusion follows.

`tools/benchmark_memory_guard.py` now rejects a benchmark before launch when Linux memory `full avg60` exceeds 2%, and aborts its own child process group after three consecutive one-second samples with `full avg10` above 5%. The thresholds are operational validity gates, not game quality settings. It does not stop unrelated host tasks. Local tests covered preflight rejection, successful child exit and pressure-triggered child-group termination; a live preflight rejected the currently pressured host at `full avg60=7.29%`. Use it around future local timing commands only after the host has quieted. A run that trips the gate supplies no performance comparison.
