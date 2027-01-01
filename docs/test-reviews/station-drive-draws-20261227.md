# Station drive draw attribution

Game 9dbc868e, local Godot NG 26443087b, Linux Xvfb 960 × 600, Compatibility on Mesa llvmpipe with ten workers. Use a fresh absolute XDG data, cache and config directory per launch. Run sequentially. Concurrent runs timed out under memory pressure and were discarded.

```sh
godot-4.8 --rendering-method gl_compatibility --resolution 640x400 --windowed --script res://tools/start_draw_inventory.gd -- --drive-steps=360 --day
```

Omit --day for midnight. Omit --drive-steps to stay at the start. The game resized the window to 960 × 600. After 60 initial steps both drives held throttle for 360 steps at 60 Hz. Both reached (−54.34659, −0.02, 2.35) with the camera at (−66.84659, 6.73, 2.35). The simulation then paused. The normal chase view shows the police station on the left and parked vehicles on the right.

The pinned GLES3 rasterizer increments the visible draw counter for shadow draws too. Its shadow draw counter stayed zero. The two primitive counters are separate. See drivers/gles3/rasterizer_scene_gles3.cpp at the pinned revision. For each of the ten largest frustum candidate groups and the player, hide geometry by clearing its layers and then restore them. Accept only exact restoration of the global draw and primitive counts and both root primitive counters. Twenty additional settling frames eliminated early counter drift in the daytime run.

All 11 groups restored exactly in both completed runs. The whole frame used 22,124 daytime and 15,196 midnight draws. Root visible primitives held at 1,880,245. Shadow primitives fell from 577,172 to 88,114.

| Group | Day draws | Night draws | Visible primitives both | Day shadow primitives | Night shadow primitives |
| --- | ---: | ---: | ---: | ---: | ---: |
| Police station | 2361 | 1183 | 95075 | 95015 | 0 |
| Parked rally coupe | 1550 | 778 | 32515 | 32515 | 0 |
| Parked city bus | 1481 | 743 | 36178 | 36206 | 0 |
| Pedestrians | 1030 | 872 | 90267 | 14662 | 0 |
| Procedural MeshInstance3D group | 989 | 957 | 50704 | 920 | 0 |
| Player | 955 | 859 | 72296 | 69646 | 64034 |
| Shop street | 721 | 577 | 120326 | 12600 | 0 |
| Traffic | 648 | 609 | 102746 | 9212 | 0 |
| Procedural Node3D group | 387 | 283 | 52140 | 11068 | 0 |
| Parked ladder truck | 47 | 47 | 2880 | 0 | 0 |
| Parked fire engine | 2 | 2 | 1792 | 0 | 0 |

Counts are net changes when removing each group. They are neither independent timing measurements nor an FPS estimate. The parked bus and rally coupe retain 1,521 draws without shadow primitives at midnight. Inspect repeated opaque parts on those two vehicles before choosing a candidate. Preserve windows, moving parts and independent culling. The [earlier whole-model study](parked-additional-held-20261212.md) showed mixed timings and image differences.

## Parked trim trial

After 360 driving steps, hide the HUD and freeze the simulation. Compare the driving camera and five additional views in daylight and at night. In each view render original, grouped and restored geometry. The temporary probe used parked_vehicle_batch.build in local space separately for 48 bumper intake pieces, 24 rear panel ribs, 20 floor mat ribs and 20 defroster vanes on the parked rally coupe.

The driving view fell from 21,997 to 21,781 draws by day and 15,151 to 15,043 at night with identical pixels and primitive counts. Across the ten other captures eight changed by 4–69 pixels, with a maximum channel difference of 53. One daylight view added 5,848 primitives. All twelve restored frames matched their originals exactly. Reject this combination before moving-camera timing. No FPS gain established.

The bus inspection found only nine matching anti-slip ribs in the largest identical mesh, material and parent group. Leave animated door parts independent. Revisit only with evidence of a larger safe group or a way to retain individual visibility.

## Police station and estate taxi

Baseline 370893dc. On the station approach the police minibus alone accounted for 837 daytime and 422 midnight draws when hidden and restored. Draw totals restored, but some restored images differed slightly. Test an occluder inside the existing masonry instead of removing vehicle detail. The facade in tools/build_civic.py is 13 × 8.56 × 9 m with a recessed reception entrance. A 12.6 × 8.16 × 7.54 m box centered at local Z −0.53 leaves 20 cm at the recess and outer faces. The building_occlusion test checks the delivered mesh triangles, brick shader and camera guard. With building occlusion active, pass `--police-occluder` after the argument separator for this experiment. Leave it off by default.

All eight held comparisons (approach, entrance, side and rear at day and midnight) matched in RGB. Draw counts had not always settled after eight frames. Replaying a moving camera over a frozen city gave lower medians in both orders, but changed a few pixels. With live traffic, three of ten positions had repeatable changes of six, five and one pixels. A camera ray through (670.5,194.5) on sample 12 intersected the estate taxi cabin at (−27,−0.024,15) across the road. Its two glass surfaces shared a sorting centre and priority.

Reuse the patrol glazing importer on vehicles/taxi.glb. This gives the rear privacy glass an independent centre without changing authored tint or geometry. Both GLB source and imported runtime meshes have 1,410 body, 96 front glass and 144 rear glass indices. Shadow counts match, with front and rear glass alpha 0.39 and 0.85 respectively. Visual reference for the black estate taxi and glazing is the [Taxi Stockholm press photograph](https://www.taxistockholm.se/en/press/). No photograph was incorporated into the game.

### Matched approach with independent taxi glazing

On AMD Linux with Godot NG 26443087b, use Compatibility, Xvfb 960 × 600, ten llvmpipe workers and CPUs 0–7 and 16–23. Use separate XDG directories seeded with the same warmed Mesa cache. Start the default ambulance at seed 74 and traffic colour offset 0. Advance 60 fixed steps, enable daytime and throttle, advance another 300 steps. Hide the UI, disable automatic scene processing and settle for 24 rendered frames. Measure 30 samples of six manual simulation steps at 1/60 s followed by one frame_post_draw. Capture every third frame outside the timer. The paired drives had identical player positions, ending at (−37.67987,−0.02,2.35). All ten RGB images per run matched across all four processes.

| Run | Median ms/sample | Mean ms/sample | Mean draws |
| --- | ---: | ---: | ---: |
| Control 1 | 270.43 | 293.42 | 21614 |
| Police 1 | 274.14 | 301.83 | 20557 |
| Police 2 | 309.39 | 330.93 | 20557 |
| Control 2 | 285.08 | 311.95 | 21614 |

The blocker reduced mean draws by 4.9%, but both pairs took longer. These samples include six simulation steps each and do not establish normal gameplay FPS. Keep the rendering experiment opt-in pending hardware evidence. The taxi sorting fix is independent and enabled by default.

After making the flag opt-in, a final two-process smoke check confirmed 37 and 38 blockers, matching positions and ten identical screenshot pairs. That pair favored the blocker (217.59 to 205.48 ms median), reinforcing the timing variability. The default and police-only building checks, solid core guard, imported glazing and five-fare taxi dispatch tests passed.

## Bicycle parking sign

On 6de6547d a temporary SurfaceTool probe combined 40 white tubes on the police cycle parking sign. At the 360-step driving view the original and grouped images matched in daylight and at night. All six closer comparisons changed between 1 and 67 pixels, with a peak channel difference of 137. The two nearest restored images also differed from baseline. The four other close views restored exactly and still showed changes when grouped. Reject the merge. No timing claim.

## City bus reflector and intake rows

Baseline 85114e16. Use five short MultiMesh rows for 18 front reflector prisms, 22 rear reflector prisms and 11 front intake supports on each city bus. Keep the same box dimensions, finishes, mount transforms and shadow settings. Each row moves with its own parent. Doors, wheels, glass and seats remain independent.

Use Godot NG 26443087b on Linux with Xvfb at 960 × 760 and OpenGL Compatibility on llvmpipe with eight workers. Seed 74, set traffic colour offset to zero, run 60 initial steps and 360 throttle steps at 60 Hz. Hide the UI and stop processing. Use the held driving camera at 130 m range and five close cameras at 13 m range aimed at the individual mounts in daylight and at night.

The initial probe grouped the actual original nodes. All 12 RGB comparisons and their restored controls matched exactly. Discard its driving timings and counts because the scene was still settling. For the production check reconstruct individual parts from the new local transforms on the parked bus. Warm the driving view for 20 frames. Alternate individual and grouped parts in ABBA BAAB order. Let three frames settle and measure eight frame intervals per block.

| Held view | Draws individual / grouped | Median ms individual / grouped |
| --- | ---: | ---: |
| Day | 15,741 / 15,669 | 144.63 / 149.83 |
| Night | 9,720 / 9,694 | 120.87 / 121.47 |

The final grouped views matched all 12 original captures from the first process exactly in RGB. The 12 reconstructed controls and their restorations also matched within the second process. The held timings do not demonstrate a speedup.

For the moving comparison, copy the warmed Mesa shader cache to another fresh profile and pin CPUs 0–7 and 16–23. After the same lead-in, use 32 positions by day and continue for 32 more by night. Warm each lighting state for 24 frames. Advance the simulation three steps per position, alternate which variant draws first in ABBA order, allow one settling frame and measure three rendered intervals per variant without advancing gameplay. Capture every eighth pair.

| Moving view | Mean draws individual / grouped | Mean ms individual / grouped | Median paired change in ms |
| --- | ---: | ---: | ---: |
| Day | 15,207 / 15,145 | 133.85 / 134.14 | −0.67 |
| Night | 6,232 / 6,226 | 98.31 / 98.24 | +0.69 |

All 64 paired positions and eight RGB pairs matched. The route moved from X = −53.93 m to −27.68 m. The two lighting periods cover different road segments. Compare variants within each period only. Reject the change. Fewer submissions did not produce a consistent frame time benefit. Reconsider only with hardware evidence of a submission bottleneck.

A temporary 12 mm spacing assertion failed in headless mode. The pinned dummy renderer returns identity from _multimesh_instance_get_transform in servers/rendering/dummy/storage/mesh_storage.h. An isolated two-instance test confirmed a zero translation after writing 12 mm. Check instance spacing with a graphical renderer.

The graphical bus route passed the temporary spacing checks, then failed the traffic headlight count. The original bus without grouping reproduced the count failure headlessly. The test still searched direct children of the actor after the dipped beams moved to the model's Traffic headlights mount. Search that mount and retain the count, lens alignment and daylight checks. With the original bus geometry the corrected headless route passed all six stops and three paid journeys.

## Police yard display vehicles

On 011ff7f2, a temporary probe called build_immutable_display on the three fixed police yard vehicles after setup. The patrol car grouped 193 parts into 12 surfaces, the SUV 25 into 5 and the minibus 309 into 13. Preparation took 94 ms combined in this run. This excludes the playable fleet.

Godot NG 26443087b on Linux Compatibility, Xvfb 960 × 760, eight llvmpipe workers, isolated XDG paths and a warm shader cache. Seed 74, zero traffic colour offset, 60 idle and 360 throttle steps at 60 Hz. Set camera far to 130 m. After 24 warm frames per lighting mode, advance three simulation steps per position. Alternate original and grouped layers in ABBA order with one settling frame and three timed frames per variant. The ambulance advanced from X −53.93 to −41.01 m across two successive segments.

| Segment | Mean draws original / grouped | Mean ms original / grouped | Faster grouped |
| --- | --- | --- | --- |
| Day | 14704.50 / 14690.00 | 127.13 / 127.34 | 7 of 16 |
| Night | 6699.81 / 6704.00 | 100.01 / 99.71 | 9 of 16 |

Eight paired RGB captures at every fourth position matched exactly. The yard is largely hidden behind the fence and building from this approach. Reject grouping for this route given the preparation cost and inconsistent timing. Revisit only with evidence from a more exposed view or a cheaper prebuilt mesh.

## Rally coupe cabin distance test

On 825c9a51, a temporary 12 m visibility range on 146 cabin meshes targeted subpixel trim. This included 65 dial ticks, four numerals, 50 mat and pedal details, five radio keys, six gear diagram parts and 16 seams. The earlier floor mat test combined meshes. This experiment kept their individual culling and skipped distant submissions.

Godot NG 26443087b under Linux Compatibility with Xvfb at 960 × 760 and eight llvmpipe workers. Seed 74, 60 idle updates and 360 throttle updates at 60 Hz. The camera far plane was 130 m. Hold each city pose, alternate unlimited and limited ranges in ABBA BAAB order. Settle three frames and time seven per block. Each time is the median of four blocks. These views used the original spoiler.

| View | Draws before → limited | ms before → limited | Changed RGB pixels |
|---|---:|---:|---:|
| Day chase | 13757 → 13465 | 326.29 → 344.83 | 1 |
| Beside the coupe | 5106 → 5106 | 263.76 → 261.20 | 0 |
| Across the lane | 11681 → 11389 | 291.58 → 311.93 | 0 |
| Above the bus | 10212 → 9920 | 282.41 → 274.46 | 0 |
| Night chase | 8414 → 8268 | 325.08 → 340.48 | 1 |
| Night parking | 5759 → 5613 | 247.85 → 272.50 | 0 |

[Six sampled views](../verification/rally-cabin-distance.jpg) include the nearby bus obstructing the fourth camera. The two chase pairs differed at pixel (768, 274). Four of the five distant medians increased. Other tests ran during part of this noisy comparison. No consistent city frame time benefit was established. Keep full cabin detail. Reconsider with a cheaper approach or evidence from a hardware renderer.

A follow-up isolated the imported car with the lowered spoiler in both variants. Each camera used eight 22-frame blocks per variant, four settling frames and reversed order halfway through. At the four distant poses the median times changed from 65.17 to 61.17, 59.35 to 59.43, 71.15 to 66.76 and 77.40 to 70.76 ms. The high rear view changed ten pixels. This does not resolve the city result.

## Rally coupe gauge marks

The previous distance experiment suppressed cabin details. On 51951a23, keep every mark at every distance and use one MultiMesh for each of the two lengths. The 26 main dial marks are 6 mm long and the 39 smaller marks are 3.9 mm long. The game retains the authored transforms, separate needles and numerals. [Period instrument reference](https://www.heiler-tachodesign.de/Speedometer-Discs-for-Audi-Sport-Quattro-with-Battery-Gauge-and-symbols-Version-2-300-km-h-8000-RPM-19841986). No artwork or scale was replaced. An import-time experiment lost the marks after headless import. Building both groups during vehicle assembly fixed that failure.

![Original and grouped dial marks on the Radeon close-up test](../verification/rally-gauge-marks.jpg)

On Godot NG 26443087b, run [the graphical regression](../../tests/rally_gauge_marks.gd) in Compatibility with an isolated user profile. The test pairs each instance with a source transform, bounds and material. At 960 × 760 on Linux llvmpipe the speedometer close-up matched exactly. The wider instrument and auxiliary views changed six and eleven edge pixels respectively in both daylight at rest and low light at 100 km/h. The pointer turned 105 degrees. The workshop test checked parked and player finishes, independent needle colour and paint restoration. Closed vehicle surfaces and the picture-menu driving test also passed.

### Paired driving captures

Linux AMD Radeon integrated graphics on Ryzen 9 9950X3D, Mesa 26.2.4, Compatibility, private Xwayland, 960 × 760, scale 1, adaptive resolution off. Seed 74, daylight, select road ID 27, start at x = −55, hold throttle at 60 Hz. Record two 48-step segments ending at steps 90 and 250. Replay the same camera, wheel and actor transforms with the original 65 marks or the two groups visible. Refresh the camera guard per frame. Discard 16 frames per block and measure 32 focused frames. Alternate ABBA BAAB and reverse the order on a separate launch. Each row gives the mean draw count and median block time for four blocks per version.

| Order | End step | Draws before → after | Frame ms before → after |
| --- | ---: | ---: | ---: |
| ABBA BAAB | 90 | 10066.1 → 9932.9 | 25.052 → 23.173 |
| ABBA BAAB | 250 | 10336.7 → 10213.8 | 25.923 → 26.723 |
| BAAB ABBA | 90 | 10058.9 → 9940.1 | 23.354 → 23.576 |
| BAAB ABBA | 250 | 10339.8 → 10210.7 | 28.605 → 27.149 |

Both runs matched the motion digest. RGB comparisons at frames 16, 32 and 47 of each segment changed 0, 0, 1 and 2, 0, 0 pixels in each run. Draw counts fell consistently. Timing varied by run and position, so no general FPS or Windows improvement is established.

## Rally coupe bumper intakes

Starting from 4020d0d4, keep the three openings independently visible. Unlike the earlier combined bumper and cabin experiment, only instance matching bars within each opening. The 12 horizontal and 36 vertical bars now use six groups. The [graphical regression](../../tests/rally_gauge_marks.gd) checks placement, bounds, materials, shadows, geometry and lower detail indices. The [follow-up audit](#rally-trim-audit) measured a maximum normal vector difference of 0.000824. The picture-menu drive and paint workshop passed.

![Original and grouped intake bars on Radeon](../verification/rally-bumper-intakes.jpg)

In isolated 960 × 760 Radeon tests with 12 settling and 32 measured frames per block, the three front comparisons changed 4, 19 and 10 pixels by at most one colour level. The front quarter changed 35 pixels by at most 11 levels and the rear matched exactly. Median frame times in ms were 3.782 → 3.766, 3.751 → 3.671, 2.701 → 2.655, 1.672 → 1.648 and 0.940 → 0.898.

Repeat the paired driving protocol above with both dial groups enabled throughout and toggle only the intake bars.

| Order | End step | Draws before → after | Frame ms before → after |
| --- | ---: | ---: | ---: |
| ABBA BAAB | 90 | 9940.1 → 9848.9 | 24.169 → 23.355 |
| ABBA BAAB | 250 | 10210.7 → 10129.8 | 26.407 → 25.411 |
| BAAB ABBA | 90 | 9932.9 → 9856.1 | 12.402 → 12.736 |
| BAAB ABBA | 250 | 10213.8 → 10126.7 | 22.874 → 23.551 |

The motion digests matched. Each launch had five identical sample pairs and one pair differing at two pixels at step 250, frame 16. The draw reduction held in both orders. The timing reversed, so these Linux runs establish no consistent city FPS gain. Windows remains unmeasured.

## Parked city bus wheel fasteners

Baseline 9c5374cb. The [rolling hubs](../model-reviews/early-fleet.md#city-bus-wheel-fasteners) already instance ten nuts per wheel. The parked shell has no moving wheel pivots. It can share one group across its forty identical mounts while the player and moving models keep independent wheels.

Godot NG 26443087b on Linux, AMD Raphael Compatibility, 960 × 760 under Weston and Xwayland. Seed 74, zero traffic colour offset, 60 initial steps and 360 throttle steps at 60 Hz. Compare the original nodes (A) with the group (B) on the same parked shell. At each held view, warm 25 frames, alternate ABBA BAAB and its inverse, settle six frames and measure 32 per block. Camera range 30 m, field of view 57°, aim at local (0, 1.58, 0) from offsets (±6, 2.7, −9.6).

| View | Draws A / B | Mean ms A / B |
| --- | --- | --- |
| Day −X | 5082 / 5004 | 16.687 / 16.648 |
| Day +X | 3961 / 3883 | 16.633 / 16.637 |
| Night −X | 3893 / 3815 | 16.699 / 16.649 |
| Night +X | 2938 / 2880 | 16.686 / 16.725 |

All four RGB pairs matched. Draw counts repeated across all eight blocks per variant. Timings clustered near 60 Hz, with other tests overlapping some blocks. Use these results for draw attribution only.

For the chase camera, advance three simulation steps per pair. Alternate the first variant in ABBA order and reverse on a second launch. At each of 32 positions per period settle one frame and measure three per variant. Mean daytime frame times changed from 16.399 to 15.790 ms and 20.104 to 19.670 ms. Night changed from 14.387 to 14.364 ms and 13.814 to 14.073 ms. The bus leaves the view and other draw counts fluctuate. All 16 sampled RGB pairs matched. No consistent city FPS gain established.

The first close capture lost Xwayland and was discarded. All 12 repeat comparisons and restored controls matched. Nearby parked vehicles obscured one hub and one side. Repeated all four hub close-ups and both side views in both light periods on an isolated camera layer. All 12 isolated RGB comparisons and restored controls matched. The sidewalls remain flat in shade. Keep the existing visual rating.

Headless bus_route, fleet_parking and parked_vehicle_batch passed. The graphical fastener portion of bus_route verified every instance transform, material, source mount and bounds on the parked shell and four rolling hubs.

## Exposed yard view at c6bd39f8

The earlier approach hid vehicles behind the building. A new side view tested exposed stock vehicles before the local patrol replacement. Linux llvmpipe with six workers, NG 26443087b, 960 × 760, daylight, seed 74, paused city, full parked shadows, adaptive resolution off. The camera moved from station-relative (8.5, 1.8, −5.3) to (8.5, 1.8, −13.1), aimed at (−2.55, 1.04, −8.25). Each direction used four warmups and eight paired blocks with three settling frames and eight measured frames per sample.

Grouping 93 small parts into 16 surfaces reduced mean draws from 3537.5 to 3383.5. Mean frame time changed from 197.32 to 195.22 ms forward and 168.31 to 172.57 ms in reverse. Ten of sixteen pairs improved. Three warmup comparisons differed by 10, 4 and 19 pixels. Reject the change because the timing result reversed. Hardware GPU and Windows performance remain unmeasured.

## City bus door rails and skirt trim

Baseline 94f02e1d. The earlier inspection looked for parts with the same mesh resource. The exporter also made separate resources with identical surface arrays. Reimport vehicles/city_bus.glb with Godot NG 26443087b to share matching pieces within each family. Keep the two rail lengths distinct. Nonuniformly scaled window pillars and door uprights still render separately. On the parked model only, submit 18 cross rails, six lower door panels and eight skirt mounts in four groups. The service bus keeps its individual moving door nodes.

A comparison of all 369 mesh nodes by path found identical transforms, surface arrays and material names. Unique meshes fell from 330 to 279. The imported scene fell from 2,690,985 to 2,335,849 bytes (13.2%). The source GLB is unchanged.

Linux Compatibility on llvmpipe with five workers, 960 × 760 under Weston and Xwayland. Seed 74, zero traffic colour offset, 60 initial steps and 360 throttle steps. Ten fixed views included the driving camera, both sides and two close views by day and night. Both driving views matched exactly. The other views differed by at most 20 pixels per image with a peak channel change of 14/255. One near view is partly obscured by street furniture. The driving camera saved 44 draws by day and 16 at night.

For the paired run, toggle just those 32 parts and four groups in one scene. Warm ten frames, then ABBA BAAB with three settling frames and six timed frames per block. The check compared the stored transforms for every instance including the wheel nuts. The table shows median block times and the last RGB pair. Other CPU tests overlapped this run.

| Side | Draws before → after | ms/frame before → after | Changed pixels |
| --- | ---: | ---: | ---: |
| Day −X | 4604 → 4548 | 132.67 → 138.46 | 0 |
| Day +X | 5089 → 5033 | 108.74 → 98.70 | 21 |
| Night −X | 3170 → 3114 | 124.23 → 120.49 | 0 |
| Night +X | 3707 → 3652 | 132.23 → 129.48 | 9 |

The draw saving is consistent. The timing varies by view. No general FPS or Windows claim follows.

A separate headless test held external dependencies warm and bypassed the scene cache. Each block loaded, instantiated, counted the 369 nodes and freed the bus 12 times. Median time per cycle fell from 16.71 to 14.51 ms in ABBA BAAB order and 15.73 to 13.21 ms in reverse. This excludes gameplay setup and does not measure total startup.

Passed bus_route including six stops and three journeys, closed_vehicle_surfaces, parked_vehicle_batch and fleet_parking. The first test expectation included the scaled pillars and uprights. The corrected test checks the actual grouped families, material, bounds and source mounts.

## Taxi and turbo coupe instruments

A fresh survey at d6d9593a found 81 separate instrument marks in the driving frustum within 100 m of the camera. The two taxi sizes are 4.06 and 7.28 mm. The 45 coupe marks all measure 7 mm but their vertex data falls into two groups of 26 and 19. Grouping by length alone would lose that distinction. Share matching meshes at import and use their identity to create instances under the original parent at assembly. Retain the separate needle nodes. Older caches retain individual marks until both vehicles are reimported.

With pinned Linux Godot NG 26443087b, compare the pre-change imported scenes with new imports. Every mesh node matched in local transform, surface arrays, decoded LOD indices and material name. The two cached scenes together fell from 5,980,718 to 5,587,865 bytes. Source GLBs are unchanged.

Use Compatibility on llvmpipe with seven workers and isolated user directories. For each car compare original, grouped and restored geometry in a 960 × 760 viewport at 39° vertical field of view. Use three cabin angles at ambient energies 0.85 and 0.16. All twelve restored RGB images matched exactly. OpenCV found zero to two changed pixels per grouped image, with a maximum channel change of 30/255. The nearer views isolate parts of the dial cluster. The steering wheel partially obscures the taxi in the wide angle. Visible draw counts dropped from 125 to 91 for the wider taxi view and 97 to 72 for the coupe.

### Station approach

Load the published vehicle directory, seed 74 and traffic colour offset 0. Start with the ambulance, run 60 idle steps and 360 throttle steps at 60 Hz. Freeze simulation, hide the HUD and disable adaptive scaling. Compare loose instances reconstructed from the four groups with the groups enabled and then the loose instances restored. Keep the same lens and transforms for each triplet. Use a far plane of 130 m for the driving camera and 28 m for the parked cars.

| View | Day draws loose → grouped | Night draws loose → grouped | Changed RGB pixels day / night |
| --- | ---: | ---: | ---: |
| Chase | 11,797 → 11,729 | 7,398 → 7,364 | 0 / 2 |
| Coupe | 6,194 → 6,074 | 3,482 → 3,396 | 2 / 5 |
| Taxi | 2,871 → 2,803 | 2,361 → 2,293 | 0 / 0 |

[City comparisons](../verification/station-instruments.jpg) show the grouped views in table order from left to right. At the coupe window, two daylight pixels on the tiny instrument marks changed by up to 118/255. The same area changed at night. The restored daytime chase differed by up to 7/255. The other five restored views matched exactly. These results establish fewer draw calls. The Radeon was busy with another workload, so there is no hardware FPS or Windows claim.

The first version of the expanded test also required equal vertex arrays for the unrelated rally intake bars. Those existing meshes have equal faces but different UV coordinates and small normal and tangent differences. Keep their face, LOD and shadow tests and require full surface arrays for the new instrument groups.

The final graphical rally_gauge_marks test matched all 81 additional marks. The taxi_dispatch and turbo_rear_seating scenarios passed, along with the model import and gallery inventory checks.

## Rally trim audit

With Godot NG 26443087b and game revision fcbeab55, 42 of the 48 intake bars have different UV arrays from the first mesh in their group. The largest UV displacement is 0.940005. All use the same satin black ABS material with no textures or additional passes. The UV displacement therefore does not move any sampled detail. The largest normal vector difference is 0.000824. The graphical comparison now checks every normal against a 0.001 limit. The gallery test checks all six groups on both the parked and driven coupe for texture, overlay or extra pass changes. If a new finish needs UVs, preserve each bar’s mapping before enabling it.

The [earlier parked trim trial](#parked-trim-trial) combined four changes. This time only the driven car’s 24 rear panel ribs changed, with one MultiMesh for each bank of twelve. Replay the first 24 samples of the 48-frame motion windows ending at steps 90 and 250. Keep the camera, vehicle, wheels, traffic and pedestrians on the same recorded transforms. Each block settled for eight frames before measuring sixteen focused frames. The table gives mean draws and the median of four block mean frame times per configuration. A uses individual ribs and B uses two banks.

| Window | Order | Draws A → B | Frame ms A → B |
| --- | --- | ---: | ---: |
| 90 | ABBA BAAB | 9,675.8 → 9,632.7 | 212.11 → 225.19 |
| 250 | BAAB ABBA | 10,427.0 → 10,381.7 | 236.66 → 242.45 |

The six RGB comparisons at samples 8, 16 and 23 matched exactly. These were Linux Compatibility runs at 960 × 760 with Mesa llvmpipe and ten worker threads while the Radeon was busy. The timing varied widely and neither window showed a median frame time improvement. Keep the original ribs. These results do not establish Radeon or Windows performance.

OpenCV also compared both banks up close, a rear quarter view and a straight rear view by day and night. Each daylight close-up differed at one pixel by at most 2/255. The other six pairs and all eight restored views matched exactly. The final gallery drive and graphical gauge comparison passed with the original rear ribs.

## Parked bus seats

Reimport `vehicles/city_bus.glb` with the pinned editor to update existing caches. The four seat families contain eight parts each. Matching mesh arrays and materials reduce these 32 resources to six. Different normals and tangents require two cushion meshes and two shell meshes. The imported scene fell from 2,335,849 to 2,143,890 bytes and from 279 to 253 unique meshes. Comparing all 369 mesh nodes retained transforms, surface arrays, LODs, shadow geometry where present, material names and albedo, with 82,806 full-detail triangles.

Only the parked bus groups the ten cushions and ten upholstered backs, including the additional route row. Three instance groups hold seven cushions, three cushions and ten backs. The service bus keeps separate seat nodes. The bus route scenario checks the import counts and grouped sources, materials and bounds.

On Linux with Godot NG 26443087b and Radeon Compatibility at 960×760, seed 74 and traffic colour offset zero, advance 60 steps then hold throttle for 360 steps at 60 Hz. Freeze the scene and hide the HUD. Alternate the original nodes and the three groups in the same scene. Warm up for ten frames and settle for three before each twelve-frame sample. Use ABBA BAAB outside and ABA inside. The four close views use a 21 m far plane.

| View | Day draws, separate → grouped | Night draws, separate → grouped |
| --- | ---: | ---: |
| Chase | 14,768 → 14,744 | 9,759 → 9,752 |
| Side A | 4,480 → 4,446 | 3,080 → 3,046 |
| Side B | 4,992 → 4,958 | 3,642 → 3,608 |
| Cabin A | 4,099 → 4,075 | 2,769 → 2,746 |
| Cabin B | 1,841 → 1,817 | 1,617 → 1,590 |

OpenCV found zero differing pixels in all ten pairs. Median submitted primitives also fell in every view. Concurrent load made frame times too variable to establish an FPS improvement. Windows was not measured.
