# Junction route reachability cache pilot — AMD Linux, 26 December 2026

This is a scratch-only optimization study based on local `main` commit `14d8635f`. It does not change the active game. The candidate patch and full logs are in `/home/yeager/.cache/ht-traffic-turn-broadphase-20261226/`.

`street_signals.gd::junction_queue_gap` repeatedly samples up to 55 one-metre steps for a route/junction pair. A conservative cached test walks the route's baked line segments once for each junction box and skips the queue scan only if none can cross that box. The pinned Godot NG source confirms default `Curve3D::sample_baked` linearly interpolates those baked points. The scratch implementation invalidates cached flags on `route.changed`; this property was tested by editing a route.

On an instrumented 130-frame drive, queue route steps fell from 336,315 to 192,160, a 42.9% reduction; 2,621 globally unreachable route/junction checks were skipped. These are operation counts, not frame-time results. Existing `junction_queue`, turn-pose and 480-step traffic-network checks passed. A 2,048-case differential comparison across 16 real routes and five obstacle boxes produced identical finite results and blocker digests. A pinned AMD OpenGL Compatibility drive retained 120/120 identical non-timing CSV rows and a byte-identical endpoint PNG. Its candidate frame was visually inspected.

The host was saturated by unrelated CPU work during both graphical runs. Timed medians are invalid for an FPS conclusion. A first patch retained obsolete `Curve3D` routes through dictionary keys. A revised scratch patch, `junction-route-cache-weak.patch`, stores flags as route metadata and connects invalidation through a `WeakRef`. A pinned test released 100 temporary cached routes, and curve-edit invalidation plus the same 2,048-case differential comparison passed. The revised candidate then matched 120/120 graphical route-state rows and the same byte-identical endpoint PNG (`2dadafc0…087d878c`); traffic trajectory checksum remained `279538972`. Its metadata owner ID prevents a false cached answer if two `StreetSignals` instances share a curve, at the cost of recomputation. A quiet-host CCD guard rejected at second 1 with 1.5199 unrelated cores against a 0.25-core threshold. The candidate remains out of `main` pending guarded A/B/B/A timing, broader traffic routes, startup and memory checks, and native Windows verification. A separate turn-pose AABB prefilter rejected only 288 additional pairs on the real route and was abandoned.

## Authoritative-main recheck, 27 December 2026

Two fresh isolated archives of the authoritative `/home/yeager/Dokument/ChatGPT/Harbortown Rollabout/source` checkout at `2bc5c802` received control and weak-cache instrumentation. Pinned Godot NG with fresh absolute XDG profiles passed the 2,048-case differential hash, route-edit invalidation, 100 temporary-route releases, `junction_queue` and `traffic_network_contacts` tests. The seeded 130-frame drive retained the same 16 road vehicles, four tram cars, 5.69709777832031 m player displacement and matching road/tram traces. Queue-loop steps again fell from 336,315 to 192,160 (−42.9%). Sixteen cached routes held 496 bytes of flags across 31 boxes; metadata/signal overhead was not measured. This confirms the operation reduction and tested behavior on current source, not a rendered FPS gain.

The quiet CCD gate rejected at second 12 with 0.49 unrelated cores against the 0.25-core limit; no timed graphical run launched. The candidate still needs guarded cold/warm A/B/B/A, exact graphical route and image parity on this current archive, wider traffic, startup and peak-memory checks, then native Windows verification. Logs and patch: `/home/yeager/.cache/ht-junction-authoritative-20261227/RESULT.md`. The active game and engine remain unchanged.

A later uninstrumented graphical follow-up on the same authoritative `2bc5c802` scratch pair passed 120/120 matching non-timing rows, including positions, draws, primitives and settings. Traffic trajectory checksum `279538972` and the full endpoint PNG SHA-256 `2dadafc08755e48233c5808da40db6558420f3d065ad6842e420d05b087d878c` matched exactly; the candidate view was inspected. Both X11 runs retained focus and had no script errors. Single-run city-ready observations were 9,902.99/9,727.80 ms and allocator peaks 3,159,727,060/3,159,778,511 bytes (control/candidate); these do not prove a startup or memory gain. The subsequent quiet-host gate rejected at second 2 (0.7399 unrelated CCD cores, 2.66% memory full pressure avg10), so no timed A/B/B/A was run. Current-main graphical parity is now established for this route, while comparable FPS, broader traffic, sustained memory and native Windows acceptance remain open. Full evidence is in the same private `RESULT.md`.

## Exact-main falsification — 27 December 2026

Fresh isolated control and weak-cache archives of authoritative `96d3c5c9` exposed a traffic-safety false negative. `junction_queue_gap` samples the route modulo its baked length, so an open curve can jump from its final point to its first point across a junction. The weak cache checked only baked segments and incorrectly skipped that junction. Five targeted wrap offsets returned finite 0.375–3.375 m gaps and a blocker on control, but `INF` and no blocker on the candidate. A scratch last-to-first segment check restored those five results, yet did not make the cache safe.

Moving a synthetic junction box onto an already cached route without editing the curve changed control from `INF` to a 9.0 m gap with a blocker; the corrected candidate stayed at `INF`. Current boxes are built at startup, so this is a graph-mutation risk for future road changes, not a measured live-city failure. Alternating two `StreetSignals` owners on one route emitted ten duplicate `changed`-connection engine errors over 12 queries. The earlier 2,048-case differential and fixed graphical route did not include wrap, box mutation or shared ownership. Single-owner edit/lifetime checks and existing junction, tram-yield and 480-step traffic tests still passed on the closure candidate, demonstrating their limits. The weak cache and closure-only fix are **rejected**; no new FPS or graphics comparison was run after these correctness failures. Future work needs route-wrap semantics, box invalidation/resize and shared-signal ownership before renewed parity or timing gates. [Exact scripts and outputs](/home/yeager/.cache/ht-junction-falsify-96d3-20261227/RESULT.md). The active gameplay source remains unchanged.

## Corrected isolated current-main candidate — 27 December 2026

Fresh control and candidate archives of authoritative `dc24862b` main use pinned Godot NG build `26443087b`, with the candidate changing only `scripts/street_signals.gd`. The new private cache keeps weak route references per `StreetSignals` owner and a stable `route.changed` connection per owner/route. Each cached flag stores the junction AABB it checked, so a moved or resized box is recalculated. To cover the runtime's one-metre sampling chords and modulo wrap, the conservative reach test checks baked segments and the last-to-first connection against a zone expanded by 1.001 m; an uncached actor-to-first-sample check covers a vehicle starting off its route. This is a new candidate, not an acceptance of the rejected weak-cache patch.

Pinned targeted probes matched all five wrap gaps/blockers and the moved/resized-box `INF` → 9.0 m blocker transition. Twelve alternating shared-owner queries held exactly two signal connections without errors, and freeing the owners removed both. Route edits invalidated cached flags; 200 temporary curves were released and stale entries pruned. A deterministic 6,400-query differential across route edits, box churn, two owners and off-route starts returned 3,063 finite control outcomes and **zero mismatches**. An instrumented candidate-only `traffic_network_contacts` run recorded 7,766 conservative skips; that counter was removed after capture. These are correctness and operation-count observations, not frame-time evidence.

Both exact-main archives passed pinned `junction_queue`, `tram_road_yield`, `traffic_network_contacts` and `profile_resume` scenarios. Their junction, network and resume logs matched byte for byte; the tram logs differed only in a diagnostic update duration. A 120-frame, fixed-traffic-paint actual-city Bakery drive exited 0 on both sides with 120/120 focused frames, equal traffic start/finish `2531002943/2700554295` and trajectory `279538972` checksums, and identical every non-timing CSV column. The endpoint PNGs matched byte for byte (SHA-256 `26b27deb6e1ad0277760f88e7e0affcb6616d05d06cad643359f897a34f23932`); the candidate view was inspected. Both logs contained the same engine `Parameter "monitors" is null` exit message without a script failure.

The required 30-second X3D CCD preflight rejected at second 1 with 4.4097 unrelated cores against its 0.25-core limit. No frame-time comparison or FPS gain is established. Startup/peak-memory acceptance, broader route coverage and native Windows behavior remain open. The patch and full private evidence are in `/home/yeager/.cache/ht-junction-safe-city-dc24862b/RESULT.md`; no active gameplay source or engine pin changed.

## Edge geometry and memory follow-up on `2b1d7855`

The authoritative `street_signals.gd` source was unchanged at main `2b1d7855`. A pinned isolated 810-case edge matrix compared control and the same corrected candidate over empty, one-point, tiny, open and closed curves; negative and beyond-length route distances; off-route actor starts; and three boxes whose sizes changed between queries. It found 241 finite control outcomes and **zero result/blocker mismatches**. This broadens the tested cases but is not an exhaustive geometric proof.

Fresh `2b1d7855` control/candidate archives ran `traffic_network_contacts` in A/B/B/A order with separate absolute XDG profiles. All four headless runs exited 0 with byte-identical scenario logs and zero major page faults. Peak resident memory in KiB was control **1,634,380 / 1,631,592** and candidate **1,634,196 / 1,633,848**. The differences are within observed run scatter; no memory improvement or startup bound follows. A separate direct `--quit-after 120` startup probe was invalid for both sides because asynchronous preloads failed during compilation, even though both archives had completed editor imports and the scenario runs passed. Its RSS values are excluded. The candidate still needs a valid startup check, guarded frame-time comparison and native-platform acceptance. Private logs are under `/home/yeager/.cache/ht-junction-memory-2b1d7855/`; the edge matrix log is `/home/yeager/.cache/ht-junction-safe-2880/candidate/edge.log`. Active game and engine files remained unchanged.

## Valid headless menu startup on `993c6a53`

The earlier direct `--quit-after 120` probe interrupted the splash scene's background `CityLoad` worker before main-menu handoff. Its thread-destruction and preload errors occurred on both control and candidate, so neither its exit status nor its RSS is startup evidence. The game's documented `-- --check-startup` path waits for the menu, checks the speedometer needle and then self-quits.

Fresh control/candidate archives of authoritative `993c6a53` main were imported with pinned Godot NG build `26443087b`. Four subsequent headless `-- --check-startup` runs in A/B/B/A order used separate fresh absolute XDG profiles. **All four exited 0**, each printed exactly one `Harbortown main menu ready.` and `Harbortown speedometer needle ready.`, and none logged `ERROR:` or `SCRIPT ERROR:`. The complete logs were byte-identical (SHA-256 `b969cd757fe49d89a5a2469718d866d4e69ea7a26217ab4e3a0096f34640c194`). Peak resident memory in KiB was control **2,156,612 / 2,158,284** and candidate **2,155,676 / 2,156,024**, with zero major page faults. These values are within observed run scatter, not a memory benefit. Headless menu startup is verified for this exact source/engine pair; rendered startup, guarded FPS, broader route safety and native Windows behavior remain open. CPU contention excludes startup-time comparison. [Private commands and logs](/home/yeager/.cache/ht-junction-startup-993c6a53/RESULT.md). Active game source and engine pin remained unchanged.

## Live route differential and rendered startup on d443a3b1

The control used an archive of d443a3b1. The candidate replaced only scripts/street_signals.gd with the corrected isolated cache (SHA-256 `53f6aa16807f3987ee80fa1ad182c7dca3f0963e23d65600683d1400a734b933`). Both imported without errors on NG 26443087b. Use fresh absolute XDG data, config and cache paths for each run. Supply a trusted local candidate since Godot executes the script.

```sh
godot-4.8 --headless --script res://tools/compare_junction_routes.gd -- /absolute/path/to/candidate/scripts/street_signals.gd
```

With seed 74 the probe sampled 4,734 positions on 16 live curves at one-metre intervals offset by 0.375 m. Each approach tested the initial obstacle snapshot and six synthetic vehicles placed ahead as a group, with emergency clearance both off and on. Tram-side cars use straight approaches and contribute to the snapshot only. All 18,676 queries matched exact gaps and blocker arrays, including 5,894 finite gaps. A negative control enlarged the returned blocker by 0.1 m and exited 1 at 16.375 m despite equal gaps. This checks sampled initial routes, not every possible moving obstacle.

Both rendered launches used private Weston GL/Xwayland at 960 × 600 on AMD Linux with Compatibility and `-- --check-startup`. Both exited 0 after reporting the main menu and speedometer needle ready. Logs matched after removal of the temporary profile paths, including an XIM warning. Startup duration and FPS were not measured. Guarded frame cost and native Windows behavior remain open.

## Guarded Bakery approach on d443a3b1

Before changing contact recovery, compare the same archives in ABBA order. Use AMD Linux Compatibility, private Weston GL/Xwayland, 960 × 600, VSync off, fixed noon checked each update, seed 74 and identical shader cache seeds in separate profiles. CPUs 6–7 and 22–23 passed a fresh 30 s preflight, 8 s settling checks and 15 s PID guards. Warm up 120 rendered frames without advancing the main game update. Use the first 180 steps of the bakery_contact_release input sequence at 60 Hz with PhaseProbe enabled.

| Build | FPS | Mean traffic update ms | Frame p99 ms |
| --- | ---: | ---: | ---: |
| Original 1 | 43.30 | 1.751 | 42.056 |
| Cache 2 | 45.26 | 1.715 | 35.252 |
| Cache 3 | 44.35 | 1.726 | 36.943 |
| Original 4 | 47.03 | 1.641 | 38.335 |

All runs retained focus, matched hashes for traffic (2962478155), player positions (342077125) and camera transforms (293822554), and produced pixel-identical endpoints with 15,996 draws. Opening frames remain included. The original averaged 45.09 FPS and 1.696 ms of traffic work versus 44.80 FPS and 1.720 ms with caching. Keep the original algorithm. This route reaches the approach and stalls behind a yielding car. These measurements do not cover a full crossing or Windows.

## Bakery contact recovery

The apparent parked car was a live vehicle at the 2.8 m lateral limit. A separate headless trace recorded first contact at frame 93 and repeated bumper contacts even with infinite signal and queue clearances. Allow up to 3.2 m during contact recovery only, retaining the existing obstacle and pedestrian checks. The eight-second bakery_contact_release regression failed at x = −22.53 m before the change and passed at x = 2.93 m with a maximum offset of 3.1515 m. The AMD graphical run reached x = 4.88 m. Frames 180, 300 and 479 showed the car partly on the pavement, the ambulance passing and the ambulance crossing the junction. The approach slowdown still occurs. Contact yield, low-speed steering release, junction queue, traffic network contacts and tram road yield passed. No FPS claim for this gameplay change.

## Distance-bounded approach sampling

Baseline 8ca0b39b on AMD Linux with pinned Godot NG 26443087b. The rejected cache above stays out. A separate first trial excluded the querying vehicle by array index during both obstacle loops. With graphical work running concurrently, its median traffic time rose from 1.560 to 1.615 ms. Discarded that trial and kept obstacle order and self removal unchanged.

The new scan checks the first chord from the actual car position even when the car has moved sideways. After a miss, the larger horizontal axis gap to the current junction is a lower bound on travel to it. Linear Curve3D baked samples follow cumulative segment length. For routes shorter than 4096 m, each float32 accumulation rounds by at most 2⁻¹³ m. With at most 8192 points the sum is below one metre. Subtract two metres before rounding down to allow another metre for segment length, interpolation and boundary error at city coordinates. Advance only through that safe interval and sample its endpoint before testing the next original one-metre chord. Never skip after entry. Negative distances, possible wraps, longer routes and denser curves use the full one-metre scan. There are no retained route references or invalidation handlers.

The new junction_route_steps scenario passed against both implementations, including a complete crossing in the last chord, displaced driver, moved box, edited route, long and dense routes and five open-curve wraps. An independent comparison used seed 14791 and 2048 queries on each of 16 city routes and 16 synthetic curves with varying height, tangents and bake intervals. It varied vehicle offset, reach, route distance including wrap, five obstacle boxes and the clear-entry flag. All 65,536 gaps and blocker arrays matched exactly, including 2576 finite gaps. junction_queue, traffic_network_contacts, bakery_contact_release, tram_road_yield, junction_bumper_release and traffic_turn_probe_cache passed.

For the headless comparison use update_phase_profile with a temporary subclass dispatching the same traffic loop to either the old or the revised signal query. Seed 74, time mode 1, radio off, throttle held, 60 Hz and CPUs 0–7 and 16–23. After ten settling steps alternate implementations across 1200 steps, 600 each. A is original. Both orders covered 128.81 m with matching traffic, pedestrian, player and rail traces.

| Order | Traffic median µs A / B | p95 µs A / B | Total ms A / B |
|---|---|---|---|
| ABBA BAAB | 1231 / 1144 | 1460 / 1334 | 755.642 / 699.890 |
| BAAB ABBA | 1211 / 1125 | 1411 / 1271 | 738.459 / 685.844 |

The independent [daylight drive](../verification/junction-route-steps.jpg) used separate profiles with the same warm cache, Compatibility llvmpipe, 960 × 760, seed 74 and traffic colour offset zero. Advance 900 steps with the UI hidden and render every 150th step after four draw frames. All six RGB pairs and the complete movement digest matched. This measures a roughly 7% reduction in traffic CPU time only. The following replay checks continuous rendering separately.

## Continuous rendering

Compare the queue query from 8ca0b39b with a2c750bc during the same fixed-step daylight drive. Use the settings above with eight llvmpipe workers, adaptive quality disabled, 560 simulation steps then 40 warmup draws. Time 320 consecutive frames per run in ten-frame blocks, repeating ABBA BAAB four times and reversing assignments on the second run. Each variant covers every frame once. Movement digests, paired draw counts and final RGB images matched.

Including stalls, baseline throughput was 5.918 FPS and revised throughput was 5.915 FPS. Median game update time went from 5.498 to 5.429 ms. Both runs stalled at frames 164, 169 and 219, with frame 219 taking 4.81 and 4.88 seconds under opposite assignments. The queue change shows no measurable FPS benefit here. Investigate these stalls separately. This Linux software test gives no Windows or hardware GPU result.

## First visit to the junction

[Replay tool](../../tools/junction_first_visit.gd) and [320 measured intervals per run](junction-first-visit.csv). Use the continuous rendering setup above with stock traffic code and fresh absolute XDG directories per run. Copy the chosen Mesa cache into the new cache directory before launching. The original seed was an unrelated vehicle run. No driver cache is shipped.

```sh
LIBGL_ALWAYS_SOFTWARE=1 LP_NUM_THREADS=8 taskset -c 0-7,16-23 \
  xvfb-run -a -s '-screen 0 960x760x24 -nolisten tcp' godot-4.8 \
  --fixed-fps 60 --audio-driver Dummy --rendering-method gl_compatibility \
  --resolution 900x720 --windowed --script res://tools/junction_first_visit.gd
```

Append `-- --warm-equipment` to schedule the Compatibility equipment pass. This isolates the pass and skips the rest of the splash. ROW reports zero-based frame, post-draw interval and game update in microseconds, draws and primitives. SPIKE logs position, camera, interval, Linux process write counters across draw and approximate Unix end time in seconds. Compare the END movement digest and RGB in `user://junction-end.png` before comparing timings.

For the subset experiment, collect only files under `mesa_shader_cache/*/*` with modification times inside the three control intervals, ending at their SPIKE timestamps. Preserve relative paths when adding those files to a fresh copy of the unrelated seed. The 15, 14 and 97 files respectively total 2,261,067 bytes. The same 126 paths appeared around those frames in both earlier traffic runs, allowing 150 ms for the final screenshot when reconstructing those clocks. File timestamps indicate association, not compilation duration.

| Seed and setup | 164 ms | 169 ms | 219 ms | Median ms | p95 ms |
|---|---:|---:|---:|---:|---:|
| Unrelated | 980.44 | 927.48 | 4663.03 | 143.26 | 165.02 |
| Unrelated plus 126 files | 270.30 | 428.27 | 1647.90 | 185.74 | 301.87 |
| Previous traffic run | 185.61 | 313.87 | 1133.90 | 144.54 | 162.63 |
| Unrelated plus equipment pass | 668.43 | 881.96 | 3733.64 | 212.15 | 264.69 |

The first three measurements used the development version of the replay without the equipment pass. The previous traffic seed ran first, followed by unrelated, subset and equipment. All four movement digests and final RGB images matched. Host load varied substantially. The equipment run also differed slightly in draw counts and primitives. Compare isolated stalls only.

The equipment first draw took 39.82 s on this renderer. Of the 126 paths, 36 already existed before the measured drive, 77 appeared during the three stalls and 13 were absent. Even with the equipment pass, frame 219 spent just 5.67 ms in the game update and 3.73 s overall. The subset result points to substantial first-use rendering work, with additional delays even on repeat visits. Next identify the materials and lighting variants associated with the remaining 71 writes at frame 219. Cache copying is only a local diagnostic. No production performance improvement is claimed.

## Daylight emergency traffic

The [opaque bind timer](supercar-city.md#attribution) on the pinned revision caught three binds over 20 ms during the first 223 measured frames with the equipment pass. Marker 164 logged the stone sidewalk ground finish (24.06 ms). Marker 219 logged the SUV driver's face (20.61 ms) and deciduous street tree bark (20.95 ms). All three used specialization 26477171 with both omni and spot lighting. These samples cover only a small fraction of the delay.

A separate light trace found a 42 m emergency spotlight switching on at (-46.96, 0.68, 2.35) at marker 219, behind the camera at (-25.90, 6.73, 2.35). The city fill at (0, 10, 0) stayed on. The pulse changed the illumination of surfaces far ahead. On the revised route all three monitored intervals had zero change in process write bytes during the capture run. The intervention isolates the light trigger without assigning each individual Mesa write to a material.

Responding traffic retains flashing lenses in daylight and projects high beams above the same darkness threshold as traffic headlights. The setting applies on spawn and when crossing the threshold. It also applies on other renderers, which were not measured here. Player high beams, civilian flashes and warning banks are unchanged. No extra splash pass was added.

[Four responding vehicles](../verification/response-lenses.jpg), left to right, show the normal and pulsing phases by day and then by night. The headless emergency_traffic and auxiliary_high_beams tests passed, including a day–night–day transition during a pulse. [Chase views](../verification/junction-response.jpg) at 219 and 224 show the control on the left. The faint daylight spill disappears. At 219, 23,630 of 729,600 pixels changed by more than four levels in any channel. Frames 164, 169, 218, 231 and the final image matched exactly. All movement traces matched.

[Frame intervals](junction-response.csv) use the pinned product engine, the same unrelated cache seed and the equipment command above. The capture pair reads images after frames 164, 169, 218, 219, 220, 224, 229 and 231. The second comparison uses the original equipment control above and a fresh run without intermediate captures.

| Run | 164 ms | 169 ms | 219 ms | 217–222 total ms | Median ms | p95 ms | Route FPS |
|---|---:|---:|---:|---:|---:|---:|---:|
| Capture before | 673.20 | 898.49 | 4117.37 | 5021.35 | 166.51 | 212.84 | 5.31 |
| Capture after | 156.85 | 149.97 | 151.17 | 911.08 | 157.27 | 200.59 | 6.16 |
| Before | 668.43 | 881.96 | 3733.64 | 4551.40 | 212.15 | 264.69 | 4.59 |
| After | 166.33 | 165.81 | 146.05 | 881.01 | 156.16 | 191.35 | 6.27 |

In both comparisons all three spikes fell below 170 ms. Host load varied, particularly for the earlier control. The route means include stalls and cannot establish sustained speed. The equipment first draw took 30.85 and 33.25 s for the capture pair and 39.82 and 32.82 s without captures. No startup improvement is established. Frame 272 still took 383 and 454 ms in the two revised runs. These are Linux llvmpipe results only.

## First detailed linden

The tree at (8.6, −0.215, 11.8) replaces its billboard with a detailed mesh at frame 272. The range test uses the billboard as visibility parent. A simple frustum test on each branch missed the transition. The renderer submitted 103,820 more primitives despite 49 fewer calls there.

The prior opaque bind timer found no bind above 20 ms. An isolated diagnostic built from the pinned source timed GLES3 submission from the shader check through the draw call across all passes (binary SHA-256 `96b88d910566baaab0e7944d9ee9220cf976b712d3824c01116f7a98f93f6c20`). Mesh 18500 and materials 1777 and 1778 matched 36 instances of the same linden. These are CPU submission intervals, not GPU timings.

| Pass | Surface | Specialization | Time ms |
|---|---|---:|---:|
| Shadow | Foliage | 65631 | 42.97 |
| Colour | Bark | 26477179 | 44.88 |
| Colour | Foliage | 26477179 | 160.70 |

The 248.54 ms sum accounts for most of the excess in a 377.03 ms frame. The candidate shares the tree mesh and all four live surface materials with a small sample under the existing yard omni light outside the spotlight. The actual tree keeps its wind, shadows and distance settings.

Use the equipment replay above and capture frames 270–274, 288 and 289 immediately after recording the draw time. Store images in memory until the route finishes. The following interval includes readback. A is d50b6fd3 and B includes the sample. The reverse control loads a separate copy of the original warmup. Each run uses the pinned product editor and an independent copy of the same cache seed.

[Intervals](junction-linden.csv) and [views at 271, 272, 273 and 289](../verification/junction-linden.jpg).

| Run | 272 ms | 270–274 total ms | 289 ms | Mean ms | Median ms | p95 ms | Equipment first draw s |
|---|---:|---:|---:|---:|---:|---:|---:|
| A1 | 384.01 | 887.34 | 251.13 | 151.75 | 149.28 | 179.81 | 31.57 |
| B1 | 159.38 | 794.71 | 315.14 | 168.05 | 164.08 | 202.38 | 31.48 |
| B2 | 253.53 | 1165.45 | 406.85 | 194.72 | 182.26 | 259.22 | 34.87 |
| A2 | 497.66 | 1257.44 | 298.53 | 213.54 | 210.15 | 252.68 | 39.02 |

The five-frame window fell by about 92 ms in each pair. With varying host load, subtracting the median of 270, 271, 273 and 274 from frame 272 gives 259.58 and 310.11 ms of excess in A and 1.51 and 24.29 ms in B. Both controls wrote the same five Mesa paths at 272. Both candidates created one of those paths before the drive and never created the other four. This does not establish a one-to-one transfer of cache entries. Frame 289 was slower in both candidates and needs a separate trace. Route mean changes reversed and p95 rose in both pairs. This only establishes a localized first-visit improvement on Linux llvmpipe. No sustained FPS, hardware GPU, Windows or startup gain is established.

All 320 draw and primitive counts, movement digests, seven intermediate RGB images and final RGB images matched across the four runs. The graphical equipment_warmup test with --capture-menu and --log-city-startup verified exactly one linden sample with the live materials, a detached visibility hierarchy and no remaining warmup viewports. The menu handoff took 68.87 s in this single launch.

## First detailed spruce

The slower frame at 289 also occurs without the linden sample. To check the cause, extend the isolated draw timer above to 295 frames. The diagnostic runs overlapped on separate CPU sets and serve only to identify the work. Both found the same spruce at (11.2, −0.215, 8.6), using mesh 7052 for the trunk and 7056 for the crown. The movement traces matched.

| Submission | Without linden sample ms | With linden sample ms |
|---|---:|---:|
| Crown shadow, specialization 65631 | 27.15 | 27.69 |
| Trunk colour, 26477179 | 47.26 | 45.99 |
| Crown colour, 26477179 | 47.25 | 45.51 |

The linden and spruce share bark and foliage shaders but have different vertex data. The pinned editor reports format 34896613407 for the linden and 34896613399 for the spruce, a difference of the vertex colour bit. The same three Mesa cache paths were written around frame 289 in all four prior linden runs. The evidence supports a separate spruce transition.

The Compatibility warmup now shares the first spruce trunk and crown alongside the first linden, each with its live overrides. It skips the distance cards and cone mesh. No street geometry changes. A loads the original 8576029b warmup, B uses both species. Repeat the pinned editor equipment replay in B A A B order, capturing 271–273, 287–291 and the final view. The extra time column subtracts the median of 287, 288, 290 and 291 from frame 289. The five-frame total includes the surrounding readbacks.

[Raw intervals](junction-spruce.csv) and [views at 272, 288, 289 and 291](../verification/junction-spruce.jpg).

| Run | 272 ms | 289 ms | 287–291 total ms | Extra time ms | Mean ms | Median ms | p95 ms | Equipment first draw s |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| B1 | 129.96 | 134.06 | 675.01 | −1.05 | 149.52 | 149.74 | 175.89 | 33.44 |
| A1 | 135.11 | 243.33 | 798.49 | 106.13 | 157.63 | 157.12 | 192.97 | 32.22 |
| A2 | 124.90 | 257.09 | 817.95 | 116.79 | 159.40 | 159.26 | 187.77 | 31.44 |
| B2 | 159.98 | 206.00 | 958.92 | 14.42 | 199.50 | 198.17 | 240.55 | 33.59 |

All three matching Mesa entries appeared before driving in B and during the approach in A. The local spike shrank in both comparisons. The five-frame total and route averages changed in opposite directions between pairs. All 320 frames matched in draws and primitives and the movement digest and nine RGB captures were identical across all runs. This supports a first-use stutter reduction only on Linux llvmpipe.

The first equipment draw took 1.22 and 2.15 s longer in B. In a separate graphical splash run the menu handoff was 77.77 s versus 68.87 s in the earlier linden run. Load varied and a single launch per version cannot isolate the cause. The graphical equipment_warmup test verified one sample each of the linden, spruce trunk and crown with all live materials. No warmup viewports remained and the 1280 × 720 menu image matched exactly. Keep startup cost open for a smaller vertex-format sample trial.

## Compact tree samples

In a screening pair on 19d39493, four 12-triangle boxes used the live materials and matched the two packed vertex formats. The same Linux software route ran first with boxes and then with live meshes. First equipment draw took 31.88 versus 31.01 seconds. Frame 272 took 147.78 versus 174.21 ms and frame 289 took 135.50 versus 180.36 ms. Route medians also shifted from 146.74 to 151.62 ms. All nine RGB checks, the movement digest and 320 draw and primitive counts matched.

Keep the live samples. The smaller substitute did not demonstrate a startup saving in this pair. Order and load may account for the differences. No speed claim follows from one pair. Profile shader compilation separately before changing the geometry again.
