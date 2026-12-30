# Telescopic handler model

The generic model uses the [540-140 technical drawing](https://www.nixonhire.co.uk/static/cms/catalogue/files/jcb-540-140-telehandler-specification-sheet.pdf#page=1) for the cab and boom arrangement, wheelbase and proportions. No manufacturer branding appears on the model.

The chassis has four steerable wheel pivots, treaded tires, a glazed cab, entry steps, a rear engine cover, a telescoping boom and a fork carriage. The engine cover is generated with Bob 1.2 from `tools/telehandler_hood.pipe`. Rebuild it with `bob eval --strict tools/telehandler_hood.pipe --out vehicles/telehandler_hood.glb`.

The pinned Godot NG test checks the imported cover and the steering, lift and extension rig. Three AMD OpenGL views were reviewed in the city scene. [Preview](../verification/telehandler-model-20261224.png).

The model is now a selectable workplace activity. Four-wheel steering, operator grips, hydraulic linkage motion and the telescoping fork carriage follow the controls. The pallet follows the forks when collected and can be placed in the marked bay. The pallet dimensions and board arrangement follow the [EPAL reference](https://www.epal-pallets.org/eu-en/load-carriers/epal-euro-pallet), without branded markings.

The pinned Godot NG tests cover boarding, steering, lift, extension, pickup, delivery, one-time rewards and save restoration. A driven route reaches the bay without teleportation. Workplace selection and a fresh-process resume also pass. The [AMD OpenGL yard view](../verification/telehandler-yard-20261226.png) was reviewed alongside the in-game thumbnail. Full-scene FPS, Windows performance and 99/100 likeness remain unverified.

## Arched wheel guards — 2026-12-27

The [official JCB 540-140 imagery](https://www.jcb.com/en-GB/products/machines/telescopic-handlers/540-140/) shows wheel arches following the tyre outline. The generic game's four guards were long, nearly flat slabs. `tools/telehandler_fender.pipe` now defines one Bob 1.3.1 pressed arch mesh shared by all four guard positions. The existing enamel, wheel pivots, steering animation, frame and collision bounds remain unchanged. This improves the generic silhouette without adding branding or claiming exact 540-140 dimensions.

Bob strict evaluation passed: one watertight genus-zero surface, 68 triangles. The four previous rounded panels had 156 triangles each, so the shared shape removes 352 instanced triangles in total. The first arch profile had possible full-steer tread contact in a conservative sweep. The final profile is 45 mm higher. Sampling a 0.59 m tread radius across the full tyre width gives at least 35 mm clearance at both ±0.5 rad steering limits and 48 mm straight ahead. Both steering limits were also visually checked in the city; the wheel travel and original control poses are unchanged.

Pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` imported the final GLB and passed `tests/telehandler_model.gd`, `tests/telehandler_job.gd`, `tests/telehandler_route.gd` and `tests/workplace_selection.gd`. Matched AMD OpenGL Compatibility actual-city views show the arched wheel coverage from both sides in daylight and at night: [right control](../verification/telehandler-fender-control-right-day.png) · [right candidate](../verification/telehandler-fender-candidate-right-day.png) · [left control](../verification/telehandler-fender-control-left-day.png) · [left candidate](../verification/telehandler-fender-candidate-left-day.png) · [night control](../verification/telehandler-fender-control-right-night.png) · [night candidate](../verification/telehandler-fender-candidate-right-night.png) · [steer right](../verification/telehandler-fender-candidate-front-turn-day.png) · [steer left](../verification/telehandler-fender-candidate-front-turn-opposite-day.png).

With scene processing paused for count parity, control and candidate draw counts matched in all six paired views: right day 2,159, left day 11,666, both turned views 1,146 and 1,144, right night 1,667, left night 10,614. Submitted primitives decreased by 1,056 in each day view and 704 in each night view, reflecting three or two render passes. These are geometry counts, not a measured frame-time improvement. Moving gameplay FPS, native Windows/macOS graphics and full 99/100 model quality remain open.

## Boom and engine housing

The original inner arm started 1.14 m beyond the outer arm at full extension. The new sleeve and slider share the job's local travel axis, retaining 34 cm of overlap at 1.5 m of reach. The carriage pin follows the existing fork pivot. Two braced cheeks now support the main pivot. No fork, pallet, driving or save coordinates changed.

The [540-140 class photograph](https://www.morrisleslie.com/product/2022-jcb-540-140-telehandler-2/) and technical drawing above guide the offset boom, dark sliding member and yellow body. The intake layout, rounded counterweight, static tail and indicator lenses, tow pin and service latch are generic details. The existing Bob cover receives projected UVs, tangents and mapped enamel. The wheel nuts use six flats. Cylinders on the same rigid assembly share a finish with per-vertex tints while each steering joint remains independent.

[Original on the left and revision on the right](../verification/telehandler-rear.jpg) · [Raised pallet at maximum reach](../verification/telehandler-load.jpg). Detail rises from 60 to 65 and materials from 50 to 55. The cab interior, simplified hoses and uniformly clean steel limit the provisional rating to 55/100.

Pinned Godot NG 26443087b on Linux passed telehandler model, job, route, relocation, workplace selection and both forestry model and job scenarios. Both model tests now use the game's audio shutdown path after direct scene teardown reported leaked resources. The model check covers the hood maps and tangent data, two supports and 16 slider positions. Actual yard capture used the pickup socket, transfer and lift controls at lift 0.4 and reach 1.5. The separate route test drove to the pallet and delivered it.

Compatibility llvmpipe with shadows, 960 × 760, original d72c5ae2 versus revision, isolated ABBA runs with 10 warmup and 48 measured moving-camera frames per view per run. Each variant contributed 96 samples per view. Visible MeshInstance3D geometry dropped from 11,740 to 10,180 triangles excluding unchanged MultiMesh treads. Combining box colours as well as cylinders slowed the close views, so only the cylinder colours share a batch across tints.

| View | Final frame draws before → after | Mean ms before → after | p95 ms before → after |
| --- | --- | --- | --- |
| Rear quarter | 173 → 151 | 12.76 → 13.58 | 15.30 → 15.30 |
| Rear | 116 → 101 | 11.20 → 11.25 | 12.72 → 12.75 |
| Engine side | 70 → 60 | 15.25 → 16.35 | 17.82 → 18.93 |
| Full reach | 133 → 117 | 6.75 → 7.05 | 7.50 → 8.09 |

This visual fix costs frame time in the isolated software renderer. Full-scene FPS and native Windows results remain open.

## Suspended operator seat

The [mechanical suspension reference](https://tornadoparts.com/products/jcb-telehandler-seat-fits-various-models-gray-cloth-mechanical-suspension) informed the raised base, folded boot and contoured cloth pads. The support closes a 200 mm floor gap. The backrest moved forward 65 mm from the first fitting while the cushion height and controls stayed fixed.

[Seat comparison, original left](../verification/telehandler-seat.jpg) and [occupied seat](../verification/telehandler-driver.jpg). Model, job, relocation and driven route tests passed. Plain dashboard and frame materials still limit the rating.

The six pads use two segments per rounded edge, a weave texture, fine-grain normal and roughness maps and generated tangents. Other panels retain three segments. The model grew from 6,974 to 7,586 triangles, saving 384 against the first revision. Carrier cab lighting also passed.

Linux software GL, 32 frames per variant per view. Draw counts stayed at 68, 49, 45 and 96. Mean milliseconds for quarter, side, fabric and extended views changed from 25.18 to 27.14, 33.64 to 36.45, 31.39 to 37.68 and 17.07 to 16.94. Close views cost more.

The first fabric trial took 266.26 ms at frame 50. Preparing the steering spider yielded 210.37 ms. Preparing both spider and cushion with lighter geometry still took 239.43 ms. Removed both samples. Matching the engine cover material features yielded 147.22 ms before tangent generation.

The final 150-frame clinic-east drive matched the original player and traffic checksums, sampled positions, settings and final RGB image. Frame 50 changed from 125.74 to 97.81 ms, mean from 92.53 to 85.52 and p95 from 105.17 to 103.81. One completed pair cannot establish a sustained improvement. An interrupted drive without results was excluded.

## Dashboard and steering rim

The [536-95 cab photograph](https://www.agropool.ch/de/jcb-teleskoplader-536-95-agri-xtra/a448056/) informed the dark console around the steering column. The rounded housing, central pedestal and paired demister outlets are a generic interpretation. [Original left, revision right](../verification/telehandler-dash.jpg).

The pedestal closes the gap to the floor. The telehandler rim retains its 140 and 180 mm inner and outer radii and eight cross-section segments. Reducing the circumference from 32 to 24 divisions saves 128 triangles, covering the 108 added by the housing, pedestal and eight upward-facing slats. Total visible geometry fell from 7,586 to 7,566 triangles. The forestry machine retains 32 divisions.

Pinned Godot NG passed telehandler model, job, driven delivery, forestry harvester model and workplace selection checks including spoke penetration and steering poses. The plain console still lacks instruments. The rating remains 55.

Isolated Linux software GL repeat, 32 timed frames per variant per view in alternating blocks. Quarter, side, driver and extended means in ms changed from 22.32 to 22.22, 33.01 to 32.56, 30.95 to 31.27 and 19.13 to 19.40. Draw counts remained 68, 54 and 96 in exterior views. The driver view rose from 160 to 161. No sustained FPS gain established.

## Forged forks and pallet fit

[In-game views, previous left and revised right](../verification/telehandler-blades.jpg). The [pallet fork photograph](https://www.landwirt.com/detail/jcb-palettengabel-6440350) informed the dark carriage, raised heels and worn bearing faces. The game keeps its own spacing and reach. Both blades share a closed mesh with tapered undersides, clipped toes and a brighter metal contact strip. The frame uprights now use the same dark finish as the rails.

Previously the vertical heels projected 165 mm into the pallet footprint while the blade tops sat 2 mm below the deck. Move the attached pallet centre 210 mm forward along the forks. The rear deck edge now clears the curved heel by 15 mm. The level bearing face runs from 195 to 1,170 mm ahead of the carriage and supports all five deck boards. The last 40 mm of each toe slope down. The load remains within the original blade reach.

The four yard views used lift 0.4 and extension 1.2 with the pallet hidden for the third pair. The job scenario tests ten support points, closed edges and clearance from the deck after pickup and after restoring the loaded checkpoint. Model, relocation and driven route tests passed on pinned Godot NG 26443087b. The route ended 0.278 m from the delivery target.

Raise detail from 65 to 70 and materials from 55 to 60. The worn face is still a uniform tint, the hoses remain simplified and the pallet wood lacks grain. Overall 60/100.

The isolated model grew from 7,566 to 7,638 visible triangles. Linux llvmpipe Compatibility with directional shadows, moving camera, BAAB ABBA, four warmup frames and twelve timed frames per block. The three fork views and raised full machine took 20.94 → 20.75, 17.73 → 15.23, 24.44 → 21.58 and 20.93 → 20.32 median ms/frame. Draws changed from 65/26/75/148 to 65/26/75/147. This single comparison checks for obvious regressions and does not establish a general FPS improvement.

## Woven pad rendering trials

At `470128e8` the six pads already share one opaque draw. I compared the complete machine with each trial on Linux Radeon integrated graphics, Godot NG `26443087b`, Compatibility, 960 × 760, VSync off, directional shadows on. For each of the four views I alternated baseline and trial in ABBA BAAB order. Each block repeated the same camera movement with 12 settling frames and 32 measured frames. The table gives median block time in milliseconds for the fabric close-up and the number of differing RGB pixels in the final frame of that view.

| Trial | Baseline | Trial | Changed pixels |
| --- | ---: | ---: | ---: |
| Position-only shadows on all fixed batches | 3.246 | 3.227 | 1,023 |
| Shadows retaining positions and normals | 4.532 | 4.661 | 0 |
| Normal XY and roughness B shared by both standard samplers | 3.215 | 3.226 | 0 |
| Single grain lookup with default spatial lighting | 3.868 | 3.640 | 26,965 |
| Single grain lookup with explicit Burley diffuse and Schlick GGX | 3.217 | 3.223 | 0 |

The shadow trials reduced upholstery vertices from 810 to 288 and 292 respectively in the shadow pass. Both kept 7,638 visible machine triangles. The trials matching the close-up also matched the quarter, side and extended views exactly. The final shader yielded median times of 2.110 → 2.091, 3.454 → 3.469 and 1.126 → 1.125 ms in those three views. No visually equivalent trial demonstrated a fabric speedup. Keep the existing material and driver fit. Revisit if a GPU profile identifies a different bottleneck. These isolated results do not measure city driving or Windows performance.
