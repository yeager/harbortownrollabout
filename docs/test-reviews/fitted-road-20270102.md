# Fitted road vehicle rendering trials

Linux, integrated Radeon, Mesa Compatibility, 960 × 760 under Weston, X3D cores 8–15 and 24–31, Godot NG 28e967b39, game 5803df11. VSync was disabled. The simulation step was fixed at 60 Hz. These are elapsed render replay timings, not Windows results or sustained driving FPS.

## Parked alloy wheels

The experiment built native mesh LODs for four alloy designs. The benchmark kept three fitted cars (69, 72 and 85) and their twelve wheels in the same city. Each distance used two repetitions of ABBA BAAB, then a separate process with the order reversed. Each sample had 12 warm-up frames and 48 moving frames. Compare the median of eight block means per condition. A positive change takes longer.

| Distance | Triangles | Frame time | Reversed frame time |
|---|---:|---:|---:|
| 5 m | −3.18% | −2.99% | +1.93% |
| 10 m | −3.00% | +3.59% | +0.43% |
| 20 m | −2.23% | +10.67% | −4.25% |
| 36 m | −2.38% | −1.82% | +2.41% |

Draw counts did not change. Cold LOD generation took 4.39–22.03 ms. At 5 m, 728 pixels changed and 142 had a channel difference above 16. Keep the full-detail wheels. Reconsider only with offline generation and evidence of a triangle bottleneck.

## Shorter exterior shader

A scratch copy of the stainless coupe material removed unused livery and specialist vehicle branches at compile time. The city was paused, seed 74, and only the active mesh material changed. The camera looked at the coupe from four fixed offsets. Each block moved it about 1.04 m and turned it about 8°. Use the wheel trial order above, with 12 warm-up frames before a 48-frame sample, then repeat with 96 frames and half the step size.

| Camera offset in metres | 48 frames | Reversed | 96 frames | Reversed |
|---|---:|---:|---:|---:|
| 1.7, 1.7, 6 | −5.43% | +2.98% | −12.71% | +0.67% |
| −3.5, 1.25, −5 | +6.35% | −2.01% | −0.63% | −0.23% |
| −2.6, 0.6, 1.8 | −3.38% | −11.91% | −3.23% | −1.89% |
| 0.34, 2.4, 8 | −3.38% | −2.60% | +0.15% | +2.85% |

The 96-frame close view gained 2.81% and 2.41% in GPU time. Draw counts matched. At most two pixels per captured pose had a channel difference above 16. The normal chase view slowed down in the longer trials and its GPU time changed direction. Keep the existing shared shader. Only revisit specialization with a confirmed fragment bottleneck.

## Pickup route

Compared Linux 26443087b (A) with 84f437b4b (B) on the integrated Radeon of the 9950X3D, Mesa 26.2.4, Compatibility at 960 × 760 under Weston. Used cores 8–15 and 24–31, VSync off, fixed 60 Hz simulation, adaptive resolution off, seed 74 and traffic colour offset zero. Game 7bb9b54e included the interim midsize fit with 56,096 triangles, before the final dashboard and pillar changes. Only the midsize body was enabled. Both pilots were excluded after one stalled on exit. Releasing the throttle and allowing extra frames before shutdown gave eight clean runs in BAAB ABBA order.

After 60 warm-up ticks, the pickup accelerated 36.453 m from the station. Each of six sections lasted 60 frames. Discarded three frames following each capture. Values are medians across four runs per engine, in milliseconds.

| Section | A frame | B frame | A p95 | B p95 | A GPU | B GPU |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 52.95 | 56.44 | 66.38 | 70.67 | 22.54 | 22.84 |
| 2 | 41.69 | 45.42 | 54.36 | 73.42 | 20.03 | 21.20 |
| 3 | 49.43 | 48.89 | 64.69 | 66.34 | 21.30 | 20.84 |
| 4 | 52.15 | 59.47 | 149.86 | 171.70 | 21.55 | 21.51 |
| 5 | 57.73 | 51.58 | 117.29 | 90.98 | 20.29 | 20.18 |
| 6 | 52.24 | 48.50 | 93.81 | 94.12 | 17.49 | 17.36 |

Seven poses per pair matched pixel for pixel in all four comparisons. Draw counts matched. B reported 1.01–2.08% more primitives. Three sections improved and three regressed. This does not establish a general frame-rate gain or predict Windows performance. The uniform and index probes also matched all 12 images, but two B index runs stalled after writing the last image. Keep the release pin unchanged.

## Grouped parked wheels

Rejected a MultiMesh trial on Linux Radeon Compatibility 84f437b4b. With 26 fitted parked cars, 16 sets of four matching wheels shared draws. The paused city camera moved 25 mm sideways and 38 mm forward per frame near bay 72. At each distance two ABBA BAAB cycles used 12 warm frames and 72 timed frames per block.

| Distance (m) | Frame time | GPU time | Draws | Primitives |
|---|---:|---:|---:|---:|
| 5 | +0.38% | +0.16% | −4.11% | +1.61% |
| 12 | −0.66% | −0.48% | −4.77% | −0.01% |
| 25 | −0.38% | −0.30% | −4.67% | +0.53% |
| 48 | −0.02% | +0.50% | −4.14% | +1.05% |

At 5 m, 899 and 2189 pixels changed by over 16 channel levels at the start and end. The process stalled during shutdown after all 64 blocks and was stopped. No second launch or speed claim. Keep independent wheel detail and culling.

## Vacuum truck vertex reuse

The paired trials below use pinned Linux 26443087b with the fitted body detail extension from caf22fc4. The Radeon, resolution and CPU affinity match the start of this report. Use the original from 1ad6866b and the current tridem GLB. Keep an identical portrait alongside each body in separate directories. Preserve the player's settings by using fresh absolute XDG directories per launch.

First compare the two shells alternately at the same transform in the paused city. Each launch used 16 blocks at each distance, with 12 settling frames and 72 measured frames per block. The order was ABBA BAAB twice, then reversed in a new launch. A grouping trial with 69 instanced surfaces left dark stripes on the hose and supports, also visible in independent launches. Reject it. Index and vertex reuse alone preserved all pixels in the eight paired views in each launch. Each percentage compares the medians of eight block means per condition.

| Start distance and angle | Frame time | Reversed order | GPU time | Reversed GPU |
|---|---:|---:|---:|---:|
| 12 m front | −23.60% | −20.17% | −23.24% | −20.31% |
| 13 m rear | −8.16% | −1.61% | −14.97% | −12.16% |
| 16 m side | −0.16% | +0.09% | −3.24% | −2.56% |
| 6 m hose | −1.17% | −3.97% | −11.09% | −12.49% |

The second comparison used eight separate launches in ABBA BAAB order. Only the vacuum truck was fitted. The fixed input covered 29.97 m in six simulated seconds from the yard. The 28 paired frames were pixel identical, with the same draw and primitive totals. Each leg retains 57 frames after excluding three following the screenshot. The table takes the median of 24 leg statistics per version.

| Metric (ms) | Original | Reused | Change | First four | Last four |
|---|---:|---:|---:|---:|---:|
| Median elapsed frame | 40.78 | 40.06 | −1.78% | −3.99% | +0.97% |
| 95th percentile frame | 54.29 | 52.71 | −2.90% | −1.84% | −2.75% |
| Median viewport GPU | 13.31 | 12.01 | −9.75% | −14.34% | −6.89% |

Viewport GPU time improved across both groups. Frame pacing varied, especially on the last leg. The test does not establish a general FPS improvement, Windows performance or the cost of the full fitted fleet.

## Small convertible mesh trial

The paired vacuum truck result did not carry over to card 15. The candidate kept all 56,855 triangles and saved 360,036 bytes. The simulated 16-entry FIFO vertex count fell from 84,859 to 50,496. The glass, maps and bounding box stayed the same. All 22 static captures matched, including the thumbnail sizes. With the car moving, 15–22 pixels differed by more than 16 channel levels per capture. The difference repeated across all four pairs.

Eight pinned Linux launches used the same six-second protocol with the convertible selected, before changing the plate. The car travelled 9.91 m from its own start. Median elapsed time increased from 43.04 to 44.47 ms and p95 from 57.91 to 59.29 ms. Median GPU time fell from 17.46 to 16.86 ms. The two sets of four disagreed on frame time (+9.60% and −8.11%). Keep the original mesh layout and limit changes to the duplicate registration.

## Compact triangle indices

Starting from 9771367f, run `python3 tools/compact_vehicle_indices.py NEW_DIRECTORY vehicle_bodies/*.glb`. Only 23 of the 56 files benefited. Their total size fell from 271,427,188 to 265,995,168 bytes. This saves 5,432,020 bytes in the source assets. Export compression and frame time are separate measurements.

The tool changes the index encoding without reordering triangles or joining vertices. It keeps 32 bits when an index reaches 65,535 because the [glTF primitive rules](https://github.com/KhronosGroup/glTF/blob/main/specification/2.0/Specification.adoc#meshes) reserve the maximum value. A shared-view fixture checked 65,534 and 65,535 together and verified four-byte alignment. Running the tool on the compact fleet produced no further files.

An independent conversion checked each decoded index in order, compared every other buffer view byte for byte and compared the JSON after accounting for offsets, lengths and integer types. Both conversions produced identical files. Khronos validation reported zero errors and the same 20 warnings as before, all about generated tangent space.

On pinned Linux Godot NG 26443087b, load each pair with GLTFDocument in the fitted body directory. Compare every surface array and node transform. Render each isolated shell at 960 × 760 on Radeon Compatibility with a 38° vertical field of view, looking at the bounds centre from 1.31 bounding diagonals. Use directions (−0.8, 0.47, −1), (1, 0.36, 0.95) and (1, 0.14, 0). All 69 pairs matched pixel for pixel. These views isolate the GLB and omit the host wheels.

Run vehicle_gallery_drive with local bodies on cards 0, 2, 3, 6, 7, 8, 9, 12 and 15, then 18, 24, 26, 27, 53, 72, 81, 82 and 84. The pinned engine drove 17 and 16 choices including every changed body and both uses of the shared SUV. Both runs prepared 26 parked vehicles. The 106-file catalog and fitted_body_detail checks passed on 26443087b and 84f437b4b. Visual ratings remain unchanged.
