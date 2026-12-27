# City rendering checks, 2026-12-27

Godot NG 26443087b on Linux. All four graphics options start off. Imported material detail applies independently of these switches.

## Visual checks

- Compared the canal in Compatibility and Forward+ using software rendering. The tower, quay and vessels appear in the ripple-distorted reflection. One reflected camera covers both water surfaces. The view is capped at half resolution, 480 pixels wide and 20 updates per second. It skips the water layer and stops updating outside the viewing area. There is no custom underwater clipping plane, so submerged geometry can still appear.
- Depth fog blends distant surfaces towards blue and darkens at night. Forward+ volumetric scattering relies on sun shadows. Compared energy 3.2, 9 and 18 at two sun angles. Kept 3.2 to avoid washing out the waterfront. Scattering through the tree canopy was subtle. Distinct shafts depend on the sun angle and foliage shadows.
- Compared Alma and Axel with and without Forward+ far blur. The ambulance softened behind both faces. Focus follows the face rig's eye depth when the subject faces the camera. Rear views drop the blur.

## Surface coverage

The [Poly Haven metal plate](https://polyhaven.com/a/metal_plate) informed the variation in metal wear. The small tileable maps are generated locally by tools/build_surface_grain.gd. Existing authored maps take priority. Roughness and metallic variation use the model's base UVs, so surfaces without useful UVs can show uniform values.

A clean import and the active checkout both loaded 49 eligible scenes with 280 distinct mapped materials. Of these, 117 use the metallic channel and 163 use the fine grain finish. This audit covers the model finish importer only.

## Verification

Passed city_optics, graphics_quality, camera_height, water_exit, weather_transition, tablet_controls with the tablet flag and graphical equipment_warmup in Compatibility. All six translation catalogs passed. Graphical checks used llvmpipe and lavapipe with isolated user directories.

The pre-change warehouse test on e1ff6837 triggered an AMD graphics timeout and driver reset. Hardware tests stopped there. Software checks establish rendering behaviour only. Hardware frame times and Windows remain unverified.

## West bank reflection visibility, 2026-12-27

The previous combined bounds extended the southern basin's 7 m strip along 174 m of dry bank. Testing the two water boxes separately avoids unnecessary reflection draws. The vertical bounds now span the actual mesh from −1.11 to −0.99 m.

Compared 50a8a1f1 and the new check in the same frozen daytime scene on Godot NG 26443087b, Compatibility, Xvfb, Mesa llvmpipe, 640 × 400, vsync off. The camera looked from (54, 3, 0) towards (46, −3, 0). Planar reflections were on and the reflection timer advanced 50 ms per frame so every frame was eligible. After one warm-up block per variant, each block skipped three frames then timed twelve frame_post_draw intervals. A is the original and B the split bounds.

| Order | Block times in microseconds |
| --- | --- |
| ABBA | 2759117, 1659306, 1655636, 2630622 |
| BAAB | 1606444, 2684355, 2886219, 1650478 |

The median block average fell from 226.81 to 137.75 ms per frame (39.3%). Draw calls fell from 6,608 to 2,674. This is a fixed-view software rendering result. The option defaults off. No hardware, general driving or Windows gain is established.

Five paired PNGs matched byte for byte, including the open canal with reflected boats and architecture. The isolated timing pair also matched. The first shallow camera angle missed both water meshes at the southern site, so the regression test uses a steeper angle that intersects the basin extension. The headless city_optics test passed and verifies that the inland view skips viewport allocation while the southern view still updates it.

## Oblique canal views

At 9649e52e each frustum plane could admit a different end of the long water box. The revised check intersects the Z intervals admitted by all six planes. Each plane gets its most favourable X and Y across the entire water volume. Nearly flat Z slopes do not constrain the interval, and each cut includes a millimetre of slack in plane distance. This keeps the test conservative.

The headless city optics test retained 3,075 visible point samples across 648 views. The graphical comparison used the original and revised tests in the same scene on Godot NG 26443087b, 640 × 400 Xvfb, OpenGL Compatibility, llvmpipe with ten workers, CPUs 0–7 and 16–23, seed 74 and fixed traffic paint. Daylight, frozen simulation, 74° field of view, 130 m range, planar reflections enabled. Camera at (x, 6, 0), direction (1, −0.5, 0) rotated about Y. All six pairs matched pixel for pixel after nine draws per view. The extra pass stopped at (x, yaw°) = (45, 155), (93, 25), (54, 195) and (35, 205). Both implementations reflected the canal at (54, 0) and (93, 180).

Timed the first inland view at the normal 20 Hz reflection cadence using 1/60 s simulation steps. Warmed both modes, then ABBA BAAB with three settling draws and 15 measured update-to-post-draw intervals per block. No image readback during timing.

| Mode | Block durations in µs | Draws per block | Median block average |
| --- | --- | ---: | ---: |
| A original | 3113912, 3076624, 3076085, 3160366 | 293500 | 206.35 ms |
| B interval | 2493346, 2524451, 2388865, 2504774 | 183750 | 166.60 ms |

Frame time fell 19.3% in this held software-rendered view. The feature defaults off. No result for live driving, physical GPU or Windows.

## Westbound ambulance with a moving camera

Baseline 9649e52e and candidate 40787484. Same Linux software setup as the oblique views above. Fresh XDG directories per run. Separate capture passes warmed the Mesa cache for both variants. Each timed run received an independent copy of their combined Mesa cache. The test switched only the water visibility function. Normal chase camera smoothing, full traffic updates and vehicle simulation, daylight, radio off, UI hidden, 130 m range, planar reflections on.

Start the ambulance at x = 45 m and z = −2.35 m at road height, yaw π/2 and speed 7 m/s. Hold throttle, snap the chase camera at orbit −1.65 radians and settle 18 draws. Advance 108 steps of 1/60 s. Before each step i, set the camera orbit to `-1.65 + 1.15 * sin(PI * i / 107.0) - 0.95 * smoothstep(75.0, 107.0, i)`. Time from the start of the game update until post-draw with no screenshot readbacks. Count a requested reflection when the optics update ends with active reflection and its elapsed timer reset to zero.

Both capture drives ended at x = 30.35796 m. All 108 recorded positions matched. Every sixth frame and frames 100 through 107 gave 25 byte-identical PNG pairs. The new check suppressed the extra pass during steps 25–87. Both checks enabled reflections again at step 93. The additional city optics regression checks that turning back to a visible canal after 1 ms immediately requests a fresh image at the new camera position.

| Run | Mean ms | Median ms | p95 ms | Reflection requests | Total draws |
| --- | ---: | ---: | ---: | ---: | ---: |
| Original 1 | 265.97 | 229.52 | 535.11 | 32 | 1320248 |
| Revised 1 | 191.76 | 181.78 | 297.28 | 11 | 997846 |
| Revised 2 | 192.13 | 179.47 | 301.46 | 11 | 997846 |
| Original 2 | 224.18 | 185.32 | 401.75 | 32 | 1320248 |

Positions matched in all four runs. Exactly 21 frames in each pair submitted fewer draws and none submitted more. Mean time fell 27.9% and 14.3% in the adjacent pairs. Pooled throughput rose from 4.08 to 5.21 FPS, with substantial variability between controls. These measurements cover a short camera orbit with optional planar water enabled in software on Linux. No hardware GPU or Windows estimates follow.

The extended city optics test passed both headless and in Xvfb at 640 × 400, retaining 3,075 and 4,439 visible point samples respectively.

## Reflection camera building occlusion

Rejected on d8b537af. The reflection camera sits below water level. Its view differs from the reversing camera where independent occlusion proved useful. Tested only the reflection viewport's use_occlusion_culling flag, leaving main viewport settings intact. Linux Xvfb, Godot NG 26443087b, 960 × 600 Compatibility (actual window after startup), Mesa llvmpipe with ten workers on CPUs 0–7 and 16–23. Fresh XDG paths, fixed daytime simulation, seed 74 and planar water enabled.

For each pose, force an optics update with delta 0.05 before each draw. Run off, on, off with four draws per block. Compare the enabled and restored PNGs for both the 480 × 300 reflection and final frame. All twelve pairs matched exactly.

| Camera | Aim | Visible reflection draws off / on |
| --- | --- | --- |
| 61, 2.7, 66 | 88, 1, 87 | 2487 / 2487 |
| 80, 3, 0 | 33, 0, 0 | 12111 / 11257 |
| 57, 4, −35 | 99, 0, −15 | 4360 / 4360 |
| 72, 2, 48 | 30, 0, 72 | 4866 / 4866 |
| 52, 5, 92 | 96, 0, 86 | 3222 / 3222 |
| 72, 2, −52 | 15, 0, −50 | 11540 / 10568 |

Retimed the two affected views without readback using the capture run's Mesa cache. ABBA BAAB, A off, five settling frames and seven timed draws per block. These stress timings request a reflection every frame. Normal play caps requests at 20 Hz.

| Camera Z | Median block ms per frame off / on | Total frame draws off / on |
| --- | --- | --- |
| 0 | 257.57 / 250.85 | 882655 / 865688 |
| −52 | 190.13 / 196.66 | 719294 / 748970 |

At −52 m the water was visible and full frames slowed despite fewer visible reflection draws. At 0 m the bridge deck filled the foreground and hid the water. Keep the existing viewport setting. Investigate skipping the entire pass where an opaque bridge deck covers all sight lines to water. A camera under a bridge must still reflect the waterfront.

## Flat bridge decks

Compared against edca1532. Only the two flat asphalt boxes are eligible. The eye must be above the deck, inside its footprint inset by 15 cm and far enough away to keep the near plane clear. Project the inset onto the water surface from the eye. Suppress the reflection only if the projection contains the entire potentially visible strip on both water bodies. Boats below the deck, cameras on ramps and uncertain edge cases keep the existing frustum test.

Linux Xvfb with Godot NG 26443087b, OpenGL Compatibility on llvmpipe with ten workers, CPUs 0–7 and 16–23. The game resized the requested 640 × 400 window to 960 × 600. Measured PNG dimensions also correct the preceding occlusion review. Each run used fresh XDG paths. Hold the scene at daylight with seed 74 and planar water enabled. Aim the 58° camera along (−10, −2, 0). Use ABBA with six settling draws and 18 timed frames per block, a 1/60 s simulation step after an initial refresh and image readback outside timing. Block times include the main view.

| Eye | Original blocks ms | Revised blocks ms | Mean frame ms before / after |
| --- | --- | --- | --- |
| 72, 4.1, 0 | 4571.76, 3983.40 | 3295.21, 2833.31 | 237.64 / 170.24 |
| 72, 7.1, −48 | 2344.92, 2439.12 | 1946.32, 1919.64 | 132.89 / 107.39 |

Mean frame time fell 28.4% and 19.2% in these held views. This does not establish a moving drive, hardware or Windows gain. The option remains off by default.

Both timed views matched byte for byte. With separate reflection cameras a railing view at (72, 5, 4) differed by one pixel despite rendering reflections in both versions. Rechecked with one camera, toggling the deck list off, on and off for eight draws each. All six enabled and restored images matched, including both centres, two below-deck views, the railing and an oblique look towards the edge. The city optics test passed headless and graphically, including near-plane clipping, boats and deck edges.

## Moving across bridge edges

At 353a5295, use the same held city, camera FOV and Linux software renderer as the flat deck comparison. For each bridge, run two passes of 37 views following six settling draws. For step i let u = i/36 and c = cos(2πu). Start from the corresponding timed eye above, replace x with 74 − 5u, add 4.9c to z and look along (−10, −2, 7c).

The first pass forced a reflection each frame with no deck list. The second used the deck list at 60 simulation steps per second. Water was culled at steps 8–10 and 26–28 in the south and 8–10 and 25–29 in the north. All four exits refreshed immediately. Compare the 14 culled and 22 freshly reflected frames, excluding frames reusing an earlier reflection. Four first-pass comparisons differed by one to three pixels. A control run forcing reflections on both passes reproduced all four differences. Comparing second passes across runs matched all 36 PNGs byte for byte.

For a separate visibility check, alternate unshaded green and magenta on the actual water geometry. Count pixels where red and blue increase and green drops by more than 75 levels each. All 14 skipped views scored zero. The final exposed views scored 114,479 and 62,527 pixels.

The city optics regression now tests both decks through the live update function at 1 ms intervals, including a move below the deck or out to the railing. Headless and graphical tests passed. These checks cover moving cameras with simulation held and do not measure throughput.
