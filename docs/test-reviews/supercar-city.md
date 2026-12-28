# Supercar city rendering

The isolated [track supercar results](../model-reviews/north-fleet.md#track-supercar) suggested a possible slowdown after the body revision. Check the same car in the city before changing the mesh again. All runs here use pinned Godot NG 26443087b on Linux with Compatibility, Xvfb, Mesa llvmpipe, eight workers, affinity 0–7 and 16–23, fresh XDG paths and a common warm Mesa cache. Other host workloads varied. Compare within each run only.

## Geometry comparison

[Rear quarter and side views](../verification/supercar-city-comparison.jpg) show the original car from d59046bf on the left, the current 464d5a9b car in the middle and the experimental cabin batch on the right. With the city held at the menu photo site, three GLBs loaded through GLTFDocument alternated at the same vehicle transform. The original game model was hidden. The order was ABCCBA BCAACB at each camera, with three warmup frames and ten measured frames per block. Each cell covers 40 frames at 960 × 760. The p95 column uses the sample at zero-based index floor(0.95 × N).

| View | Export | Draw calls | Mean ms | p95 ms |
| --- | --- | ---: | ---: | ---: |
| Rear quarter | Original | 1838 | 59.83 | 66.68 |
| Rear quarter | Current | 1784 | 58.95 | 65.39 |
| Rear quarter | Cabin batch | 1730 | 60.88 | 69.70 |
| Side | Original | 2946 | 78.09 | 89.28 |
| Side | Current | 2906 | 74.02 | 80.83 |
| Side | Cabin batch | 2852 | 79.43 | 93.56 |

The isolated slowdown did not recur in these two city views. The sample is too short to establish a gameplay improvement. Keep the current export. Combining fixed cabin parts by finish took the current model from 88 to 61 meshes. Both the editable model and GLB passed mesh QA. The maximum nearest-vertex difference in either direction within each material was 0.026 mm. No pixel changed by more than five levels per RGB channel in either view. Despite that close match and 54 fewer draws, the batch was slower in both views and was discarded.

## Opaque shell order

An initial test loaded two copies of the current GLB into the held scene. Only the second copy used render priority −3 for the painted body shell. The two captures matched byte for byte per camera. Mean times changed from 100.96 to 101.44 ms and 100.61 to 116.11 ms respectively under variable load. Draw counts stayed at 1784 and 2906. This result gives no reason to adopt early shell ordering.

The second check uses the normal game vehicle, including the driver and workshop materials. The diagnostic changes only the shell's local material copy. Run each command with separate fresh XDG paths. The two cameras use six blocks per setting, each with four warmup frames and 16 measured frames. The site log contains the view index, priority setting (0 for default or 1 for early), draw count and wall times in milliseconds.

```sh
godot-4.8 --audio-driver Dummy --rendering-method gl_compatibility \
  --windowed --resolution 900x720 --script res://tools/supercar_city_profile.gd \
  -- --output-dir="$XDG_DATA_HOME/views"
```

| Active car view | Priority | Draw calls | Mean ms | p95 ms |
| --- | ---: | ---: | ---: | ---: |
| Rear quarter | 0 | 1848 | 59.61 | 78.07 |
| Rear quarter | −3 | 1848 | 57.32 | 63.77 |
| Side | 0 | 2969 | 74.23 | 84.03 |
| Side | −3 | 2969 | 75.18 | 86.52 |

Only two rear-quarter pixels and one side pixel changed at 960 × 760. The two views disagree on timing and the earlier raw GLB comparison also did not show a consistent benefit. Retain the default priority. This diagnostic only changes the shell in its own process.

## Live drive

The existing station benchmark advances traffic and the Supercar at fixed simulation steps. Use this command with the normal exported car and chase camera. The benchmark resizes the viewport to 960 × 600.

```sh
godot-4.8 --audio-driver Dummy --rendering-method gl_compatibility \
  --windowed --resolution 640x400 --script res://tools/station_frame_times.gd -- \
  --vehicle=45 --west-clinic --view-130 --no-adaptive-graphics --daylight \
  --no-radio --fixed-traffic-paint --drive --frames=150 --min-drive-progress=15 \
  --csv="$XDG_DATA_HOME/run.csv" --image="$XDG_DATA_HOME/view.png"
```

[150 frame samples](supercar-west-clinic.csv) and [final chase view](../verification/supercar-west-clinic.png). All 16 traffic vehicles moved, all 150 frames retained focus and the Supercar covered 26.369 m. Player checksum 4250739209 and traffic checksum 2178687816 provide anchors for the next comparison. Median draw count was 4,493 with 782,566 primitives.

This single baseline averaged 146.18 ms per frame (6.84 FPS), median 127.26 ms, p95 334.67 ms and maximum 564.15 ms. The measured game update had a 7.56 ms median and 9.27 ms p95. On the slowest frame, number 73, only 6.61 ms fell inside that update interval. Host CPU and I/O pressure were nonzero. These software results do not establish GPU or Windows speed.

## Draw thread timing

Repeat the command above with `--expect-trajectory=2178687816 --engine-times --draw-scheduler --update-scheduler`. Use fresh XDG paths per launch. Seed the first cache from the existing unrelated vehicle run and the second from the completed first drive. Both runs matched all 150 baseline X/Z positions, retained focus and produced byte-identical final PNGs. Draw and primitive counts varied slightly.

| Mesa cache seed | Mean ms | Median ms | p95 ms | Peak ms |
|---|---:|---:|---:|---:|
| [Other vehicle](supercar-sched45.csv) | 97.35 | 80.38 | 263.19 | 441.78 |
| [Same route](supercar-repeat45.csv) | 79.62 | 80.72 | 95.28 | 163.67 |

Frame 74 in the first run spent 434.31 ms inside the render server span. The draw callback thread ran for 405.91 ms, waited runnable for 0.014 ms and recorded no major faults. Game update took 4.87 ms. These intervals overlap. Linux counters exclude other software renderer workers and I/O pressure is host-wide. The peak points to draw work. One ordered pair cannot isolate shader caching from other host effects or establish a production speedup.

Run `python3 tools/summarize_frame_capture.py --require-focus --limit 3 docs/test-reviews/supercar-*.csv` to see focused counter coverage and the counters on each slow frame.

## Reverse order check

Repeat both instrumented drives in reverse order, copying the same two immutable seeds into fresh cache directories. The 21 MiB control already contains unrelated Mesa data. Both warm runs use the 39 MiB cache from the first control. Median here averages the two central samples. The original control table above now uses that convention too.

| Run | Mean ms | Median ms | p95 ms | Peak ms | Frames over 200 ms | Cache files modified |
|---|---:|---:|---:|---:|---:|---:|
| Control | 97.35 | 80.38 | 263.19 | 441.78 | 13 | 187 |
| Warm | 79.62 | 80.72 | 95.28 | 163.67 | 0 | 13 |
| [Warm repeat](supercar-warm-reverse.csv) | 78.25 | 79.01 | 91.72 | 159.90 | 0 | 13 |
| [Control repeat](supercar-control-reverse.csv) | 97.21 | 79.99 | 260.85 | 446.67 | 13 | 187 |

All four runs matched the original player and traffic checksums, every sampled position, focus and final PNG bytes. Count regular files under mesa_shader_cache excluding index with modification times between the two route clock readings, including warmup. File counts cannot identify individual shaders.

Twelve of the thirteen slow frames repeated at identical indices, including 42, 65 and 74. Reversing the order reproduced the lower p95 with route cache reuse while the median stayed within 2 ms. Compare first visits and repeat visits separately. This isolates an llvmpipe cache effect without changing the shipped game. GPU and Windows performance remain unmeasured.

## West approach shader warmup

The first-visit baseline above skips the splash. Adding `--warm-equipment` to the scheduler command runs the existing Compatibility warmup, so this is the control for changes to that pass. Keep the unrelated 21 MiB seed fixed and copy it to a new cache directory for each run.

### Attribution

A post-draw frustum query found museum aircraft materials on frames 42 and 65 and no new MeshInstance3D material on frame 74. That query cannot account for occlusion, instancing, shader variants or changes to previously visible resources. Hiding AviationMuseum in a disposable diagnostic without splash warmup left 13 intervals over 200 ms, including 399 ms at 42 and 465 ms at 65. Keep the museum visible.

For attribution only, the local build of pinned revision `26443087b` with a 20 ms opaque bind timer (binary SHA-256 `9ef5d93cfa3004535a67ec1c6b8f45534776474a8aab324c5371ab37a8f32c83`) logged geometry and material IDs between route markers. Map both RID local indices against the scene before driving. These are timed binds, not full draw durations.

| Marker | Geometry / material | Specialization | Bind ms | Match |
|---|---|---|---:|---|
| 19 | 23398 / 9708 | 26477179 | 116.02 | Snow training field progress overlay |
| 31 | 54138 / 18913 | 26477179 | 92.19 | Trailer side rail reflective film |
| 65 | 14238 / 20671 | 26477183 | 103.92 | Four tram benches share the seat mesh and timber |
| 73 | 19635 / 861 | 26477171 | 25.41 | West district ground |

The opaque timer did not establish the cause of the frame 42 spike or fully explain frames 73–74. The candidate samples the existing snow progress material under the yard omni light and the existing wooden seat outside the street spot beam. Both reuse splash viewports. No geometry, light or simulation changes persist after the splash.

### Product build checks

Use the pinned product binary for these four runs in order. A uses the original warmup from `63772253`, B adds the two samples. The second control loads the saved original warmup from a temporary copy of the benchmark. Each run retained focus and matched the baseline positions, traffic trajectory and final PNG bytes. The final view was also inspected visually.

| Run | Frame 19 ms | Frame 65 ms | Mean ms | p95 ms | Frames over 200 ms | Warmup through first post-draw s |
|---|---:|---:|---:|---:|---:|---:|
| [A1](west-warmup-a1.csv) | 294.16 | 442.20 | 94.75 | 232.40 | 10 | 21.32 |
| [B1](west-warmup-b1.csv) | 67.92 | 284.57 | 102.12 | 243.50 | 9 | 20.82 |
| [B2](west-warmup-b2.csv) | 67.17 | 253.88 | 92.01 | 227.98 | 9 | 21.02 |
| [A2](west-warmup-a2.csv) | 321.64 | 482.73 | 111.93 | 269.46 | 10 | 22.42 |

Frame 19 lost its large spike. Frame 65 still stalls despite a reduction of at least 157 ms. Other launches overlapped parts of the first pair and host load varied. Mean and p95 reversed direction between pairs. The warmup counter includes the entire first draw and excludes later splash work. These Linux software runs support a targeted first-use improvement only. They cannot establish sustained speed, total launch cost, GPU or Windows results.

The graphical `tests/equipment_warmup.gd` splash test passed with both live material identities in the expected lighting regions and zero warmup viewports remaining at the menu.

## Trailer reflective film

A uses the warmup from `3b6bddd1`. B adds one red side rail sample under the yard omni light outside the spotlight. Both trailer colours share the shader. The previous instrumented run identified that exact surface and light combination at marker 31. This change only affects the Compatibility splash.

Repeat the west approach scheduler command with `--warm-equipment` and the same unrelated 21 MiB Mesa seed in four fresh XDG profiles. Use the pinned product engine. The A benchmark loads an external copy of the original warmup. [Matched intervals](west-trailer-film.csv) include frame, draw thread, write and game update counters. The station comparison tool matched the route checksums, focus, positions and graphics settings for all 150 frames in both pairs. Every final PNG was byte-identical to the original drive.

| Order | Frame 31 ms | Frames 29–33 total ms | Route mean ms | Route p95 ms | Frames over 200 ms | Benchmark preparation through post-draw s |
|---|---:|---:|---:|---:|---:|---:|
| A1 | 258.67 | 667.36 | 86.90 | 221.56 | 9 | 20.47 |
| B1 | 95.06 | 509.50 | 88.67 | 214.75 | 8 | 25.36 |
| B2 | 93.63 | 510.71 | 88.12 | 218.29 | 8 | 21.61 |
| A2 | 252.04 | 666.87 | 88.43 | 221.09 | 9 | 22.65 |

On frame 31 the draw thread ran for 231–233 ms in A and 76–77 ms in B. Its recorded writes fell from 1,929,216 bytes to zero. Six identical relative Mesa cache paths were modified during both controls and before both candidate drives. Subtracting elapsed CSV intervals backwards from the route end timestamp places all six writes about 74–199 ms into frame 31 in A. File times are approximate. They do not measure shader compilation durations.

The improvement holds across the surrounding five frames. The frame 29 spike remains. Average route time and benchmark preparation costs moved in opposite directions between pairs. These Linux llvmpipe results establish a local reduction in first-visit stutter only.

Separate splash tests with `--capture-menu --log-city-startup` and the same cache seed ran B then A. B used the current splash and A used temporary copies pointing to the original warmup. The equipment interval was 30.51 s for B and 28.81 s for A, while handoff occurred at 59.91 s and 63.59 s respectively. One launch each cannot establish startup cost. Both released all warmup viewports. The two 1280 × 720 menu captures differed at zero RGB pixels. B sampled the trailer film exactly once under the omni light. The semitrailer test verified both live rail materials share that shader and passed the articulation, wheel, collision and recovery checks.

## West approach tree lighting

A disposable build of the pinned engine timed the GLES3 surface loop through draw submission, including work after shader binding. The same 150-frame west approach with equipment preparation logged calls longer than 12 ms. Mesh and material IDs matched the shared linden at marker 42 (43.69 ms bark and 163.87 ms foliage) and spruce at 49 (43.02 and 39.88 ms). Both used specialization 26477183 outside local lights. The previous yard sample covered 26477179. These are elapsed submission times, not GPU timings.

The same trace matched trailer enamel at 28, truck tire rubber at 29, instanced bench slats at 65, dock guides and west district ground at 74. Ground alone took 218.84 ms. No individual draw crossed the threshold at 73. These observations guide future tests and do not establish the entire cause of every spike.

A used the warmup from a1496706. B also shared the three live meshes with the street viewport outside its beam. Repeated the west approach scheduler command above with the pinned product engine, fresh profiles, the same Mesa seed and equipment preparation. [Per-frame counters](west-tree-lighting.csv) record all four runs.

| Run | Frame 42 ms | Frame 49 ms | Frames 40–51 ms | Mean ms | p95 ms | Preparation s |
|---|---:|---:|---:|---:|---:|---:|
| A1 | 324.21 | 206.10 | 1461.23 | 102.58 | 231.32 | 21.07 |
| B1 | 89.61 | 94.81 | 1122.84 | 116.78 | 148.59 | 22.23 |
| B2 | 87.81 | 164.52 | 1403.91 | 106.17 | 184.49 | 21.95 |
| A2 | 290.96 | 171.35 | 1277.93 | 96.05 | 221.64 | 21.08 |

The player and traffic checksums, positions, focus, graphics settings and final RGB images matched. Draw and primitive counts matched throughout frames 40–51. Elsewhere draw counts varied even between controls. At 42 draw-thread time fell from 270–302 ms to 65–67 ms and recorded writes fell from 1,273,856 bytes to zero. At 49 the spike relative to adjacent frames disappeared, though B2 slowed across 47–51. The wider interval was mixed. Both B runs had seven frames over 200 ms versus nine and eight. Both had worse route means and spent 0.87–1.16 s longer preparing. Retain for first-visit stutter on Linux llvmpipe. No evidence of higher sustained FPS or Windows gains.

The graphical equipment test found each of the three meshes exactly once in each lighting condition with live materials. All warmup viewports were released. The 1280 × 720 menu matched the earlier spruce splash capture pixel for pixel in RGB.

## West freight approach

A uses ba0da427. B samples a parked truck tire on the street and under the yard omni, the imported trailer body under the omni and the soil and dock guide finishes under both yard lights. The splash shares existing meshes and materials. The pinned 150-frame Linux llvmpipe scheduler runs used the preceding setup and independent profiles. [Frame data](west-freight.csv) includes draw thread execution, writes, geometry and update times.

| Run | Frame 11 ms | Frame 28 ms | Frame 29 ms | 27–31 ms | 73–74 ms | 72–76 ms | Mean ms | p95 ms | Preparation s |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| A1 | 244.63 | 240.95 | 224.55 | 700.84 | 452.48 | 692.72 | 86.26 | 117.12 | 25.79 |
| B1 | 75.25 | 81.95 | 76.03 | 424.00 | 168.10 | 423.61 | 92.42 | 107.82 | 22.94 |
| B2 | 108.46 | 69.84 | 70.81 | 377.42 | 170.52 | 417.28 | 89.00 | 111.04 | 22.91 |
| A2 | 286.62 | 309.15 | 288.67 | 888.50 | 473.77 | 726.46 | 108.83 | 216.19 | 21.77 |

In A1 the dock spike landed at 74 and in A2 at 73. Both had 1,912,832 bytes of draw-thread writes on the slow frame. B had none on either frame. Nine Mesa cache paths written during both A drives were present before both B drives. File timestamps cannot assign individual compile costs. Draws and primitives matched at 11 and 73–74. At 28–29 the draw count varied by up to two across the four runs. Camera settings, focus, positions, player and traffic checksums and final RGB frames matched.

Frames above 200 ms fell from seven and eight to three in each candidate. The remaining stalls occurred at 54, 65 and either 78 or 82. Route means and preparation costs changed in opposite directions between pairs. This supports reduced first-visit stutter only.

The graphical equipment test confirmed all five freight samples and zero remaining warmup viewports. The 1280 × 720 menu matched the prior tree lighting run exactly in RGB.

## Warehouse glazing and tram seating

With 3e9f5876 active, the same diagnostic engine timed 140.48 ms submitting the standby truck door glass at 54, 34.79 ms for the tram seat and 139.48 ms for instanced back slats at 65. At 78 the loading truck door glass took 181.01 ms under overlapping lights. Cab enamel and the mural took another 63.33 ms combined. The earlier freight and tree samples stayed below the 12 ms reporting threshold in this drive.

A uses 3e9f5876, B shares each truck's live glass mesh and finish with the appropriate yard light combination. The street viewport shares the seat mesh and backrest MultiMesh. Use the same pinned Linux llvmpipe west approach scheduler protocol and fresh profiles as above. The late spike moved to 89 in A1, so the comparison interval was widened to 75–95 before B1 finished. [All 150 intervals per run](west-glazing.csv) include draws and primitives.

| Run | Frame 54 ms | Frame 65 ms | Peak 75–95 ms | Total 75–95 ms | Mean ms | p95 ms | Preparation s |
|---|---:|---:|---:|---:|---:|---:|---:|
| A1 | 218.82 | 249.77 | 259.77 | 1997.10 | 81.48 | 111.02 | 22.93 |
| B1 | 88.91 | 86.61 | 114.19 | 1848.58 | 78.83 | 90.52 | 22.96 |
| B2 | 86.66 | 84.41 | 116.45 | 1893.38 | 83.91 | 103.25 | 22.10 |
| A2 | 226.37 | 254.31 | 259.67 | 1998.54 | 80.66 | 115.08 | 22.19 |

Both controls had three frames above 200 ms. B peaked at 122.16 and 124.70 ms. Eight Mesa paths written during both A routes were present before both B routes. Draw-thread writes at 54 and 65 fell from 1,187,840 and 1,069,056 bytes to zero with matching geometry counts. Draw counts elsewhere varied even between controls. Player and traffic checksums, positions, focus, graphics settings and final RGB frames matched. Mean times and preparation differences reversed with run order. All frames still exceeded 33.33 ms on this software renderer. This is a first-visit improvement only.

The graphical equipment test confirmed both live truck panes, their light positions, the shared bench seat and backrest and zero remaining warmup viewports. The 1280 × 720 menu matched the freight run pixel for pixel in RGB.
