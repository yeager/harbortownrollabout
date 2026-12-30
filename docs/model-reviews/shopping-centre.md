# Shopping centre

The [Sickla Galleria entrance photograph from Atrium Ljungberg](https://www.al.se/press/nyheter/2026/nya-butiksetableringar-starker-sicklas-utbud/) provides the brick, glazing, canopy and sign reference. The game uses a fictional symmetrical plan. The repeated display bays and continuous brick band read well at street distance. The simplified entrance treatment and uniform glass limit resemblance and material quality to 55/100.

Three timber beams now reach the end walls and ceiling, closing 140 mm end gaps and a 105 mm gap overhead. The test measures these contacts. Each elevation combines 165 fixed parts into four meshes while keeping glass, collision and automatic doors independent.

![Original left and revised right, front and rear by day, front and entrance by night](../verification/shopping-centre.jpg)

The Linux comparison uses Godot NG 26443087b Compatibility, Mesa llvmpipe with eight workers, 960 × 760, a 52 m far plane and paused city simulation. Each view settles for six frames before twelve timed frames. The rear view includes the neighbouring wall. The close view checks the doorway, with beam contact verified separately by geometry.

| View | Draws before → after | Mean ms before → after |
|---|---:|---:|
| Front day | 3252 → 2689 | 26.81 → 25.27 |
| Rear day | 3568 → 2995 | 25.39 → 24.13 |
| Front night | 1797 → 1475 | 23.07 → 21.38 |
| Entrance night | 889 → 809 | 41.04 → 37.55 |

One paired run indicates lower rendering cost in these views. Gameplay, hardware GPU and Windows performance remain unmeasured.

## End walls

The reference shows tall divided glazing beside brick. It does not show both ends. The high windows are a design choice that keeps the shop walls usable below 3.08 m. Four openings on each side leave solid piers where the roof beams meet the wall. Each side uses three meshes and retains its full collision envelope. The canopy already projects 2.35 m from the wall centreline with recessed lights and a timber lining. I retained it because the photograph gives no reliable depth measurement.

![Before at left and after at right, east and west by day, corner and entrance at night](../verification/endwalls.jpg)

Grouping the 33 roof seams into one mesh reduced total draws even with the new glazing. Under the same Linux protocol as above, timings were mixed. This pass improves detail without demonstrating a frame rate gain.

| View | Draws before → after | Mean ms before → after |
|---|---:|---:|
| East | 2678 → 2620 | 26.30 → 27.07 |
| West | 2796 → 2738 | 24.57 → 25.20 |
| Corner | 1473 → 1445 | 22.16 → 21.32 |
| Entrance | 1379 → 1335 | 26.73 → 27.15 |

## Opaque panels

Five inset boxes cover the roof, both brick bases below the upper windows and both horizontal bands above the entrances. The building occlusion test independently checks their fit and counted 61 building occluders. Glass and doorways remain clear.

[Ten paired crops](../verification/shopping-panels.jpg) show the control on the left of each pair. The full 960 × 760 captures matched exactly. Linux llvmpipe Compatibility, frozen scene, 95 m far plane, six daylight and four darker views. Each view alternated on/off in BAAB ABBA order with B enabled, four settling and six measured frames per block.

The west wall reduced draws from 2,144 to 1,032 but mean frame time rose from 23.63 to 26.86 ms. Inside looking east, draws fell from 205 to 90 and mean time fell from 30.99 to 21.04 ms. Looking through the high windows kept all 152 draws. The evidence supports less hidden geometry submission. See the subsequent moving comparison below. No art rating change.

## Avenue and storefront comparison

The five panels are now limited to the benchmark. In both storefront pairs they saved 45.5 draws per frame but took longer. They saved almost nothing on the normal drive. Timing drift between repeats is material, so the trial does not establish a general slowdown or speedup.

| Camera | Mean frame ms A1 / B1 / B2 / A2 | Average draws off → on |
|---|---|---|
| [Driving](../test-reviews/mall-panels.csv) | 69.77 / 69.55 / 69.37 / 68.79 | 3918.45 → 3918.34 |
| [Storefront](../test-reviews/shop-side.csv) | 47.27 / 48.78 / 55.13 / 53.93 | 2117.76 → 2072.26 |

Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 960 × 600. Each 150-frame drive advanced 26.25 m. Player checksum 2657388991 and traffic checksum 2178687816 matched across all eight runs. Each camera produced identical final images within its group. The storefront camera matched all 150 poses by checksum 2719875099. These measurements preceded the sign relocation. A hid the five panels and B enabled them. The final tool omits the panels entirely in A.

Use `tools/station_frame_times.gd` with `--vehicle=45 --shopping-center --drive --frames=150 --daylight --no-radio --fixed-traffic-paint --view-130 --no-adaptive-graphics --warm-equipment --engine-times --draw-scheduler --update-scheduler --min-drive-progress=15`. Add `--shopping-side` for the pavement camera and `--shopping-panels` for B.

A separate instrumented drive traced the first frame 5 stall to the refuse truck hopper liner (195 ms of draw time). The food truck vent screen took 186 ms at frame 112 and the bicycle brake track took 189 ms at frame 135. Check startup costs before adding more shader preparation.

## Entrance lettering

The old canopy obscured the localized name from the pavement. The two boards now sit flush on the outer canopy edge. Their light arms overlap the top of each board and both beams still land near its centre. The placement is an original adaptation informed by [commercial canopy designs](https://dcisigns.com/news/post/4-trends-popularizing-aluminum-canopies-for-commercial-use) and the Sickla reference above.

[Six paired views](../verification/shopping-signs.jpg) show the old placement on the left of each pair. The neighbouring wall still blocks the lower rear entrance from beyond the path. On the frozen scene with the experimental panels enabled, draw counts fell by two to six. Timing changes ranged from −0.15 to +0.95 ms per view. No new geometry, translation or rating change.

## Parked vehicle stalls

On the Supercar avenue drive, the first view of the refuse hopper liner, food truck vent screen, strap hinge and tricycle plate triggered long draws at frames 5, 112, 124 and 141. The existing Compatibility splash viewport now draws the four live meshes away from the beam. The plate has two surfaces. Preparing only the ceramic backing left frame 141 at 215 and 227 ms in the first trial. The final version uses the printed enamel from surface 1 on the offscreen copy.

[Per-frame measurements](../test-reviews/avenue-warmup.csv) use the avenue protocol above with the ordinary driving camera and no shopping panels. The comparison ran A1, B1, B2, A2 with fresh profiles and separate copies of the same shader cache. A uses the equipment preparation script from 1ce311cd. The last control of the first trial also served as A1. B uses the new preparation script. Local sweeper edits were identical throughout. Times are milliseconds. Preparation includes the wait for the first post-draw callback and excludes other startup stages.

| Run | Preparation | Mean frame | Median | p95 | Hopper | Vent | Hinge | Plate |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| A1 | 3283.10 | 67.70 | 58.35 | 164.83 | 265.14 | 239.54 | 195.39 | 220.21 |
| B1 | 4071.14 | 68.15 | 61.33 | 85.98 | 71.17 | 61.35 | 57.05 | 61.23 |
| B2 | 3991.46 | 63.17 | 56.57 | 87.46 | 70.88 | 53.73 | 51.83 | 56.65 |
| A2 | 3279.53 | 69.49 | 59.12 | 164.53 | 265.80 | 249.58 | 201.30 | 219.66 |

Across the two 150-frame runs per variant, frames above 150 ms fell from 20 to 12. The four targeted frames improved in both pairs. Other stalls remain, including the cyclist and bicycle at frames 133 and 135. The pooled rate rose from 14.58 to 15.23 FPS, though the first pair was slightly slower on average. Every frame still exceeded 33.33 ms under Linux llvmpipe. No hardware GPU or Windows timing is inferred.

Preparation averaged 750 ms longer while measured driving averaged 440 ms shorter. The sum of those two phases increased by 310 ms. Keep this tradeoff visible when reviewing startup. The benefit is fewer interruptions during the drive. The traffic and player checksums matched the avenue trial. Every sampled world position, draw count and primitive count matched, as did the final RGB captures.

The graphical equipment test verified the live meshes, finishes and lighting, one sample per part and no leftover warmup viewports. The 1280 × 720 menu matched the prior indicator test exactly. One separate splash run took 78.97 seconds to reach the menu on the software renderer. This is a startup observation, not a paired measurement.

## Shop racks

[Book aisle with shelf occlusion](../verification/mall-racks.jpg). The [book display reference](https://elyerromenu.com/b/the-story-shop) informed the review of spine color, height and shelf contact. All 144 hardbacks and 72 cartons previously floated 6 mm above the boards. Their bases now meet all sixteen shelf tops. The plain title bands, empty carton panels and repeating layout still limit detail. Shopping centre quality stays at 55.

The December 14 whole-mall native instance trial removed only six median driving draws. A new per-rack trial combined 864 stock parts into 42 meshes. The moving book aisle average dropped from 1,519 to 357 draws but submitted more primitives. Mean frame time changed from 41.73 to 47.53 ms and from 52.71 to 49.88 ms with reversed order. The grouping was discarded.

The retained version uses only the four opaque shelf backs for additional occlusion. Every box stays inside its 13 cm thick backing. The stock meshes and independent culling remain intact.

Pinned Godot NG 26443087b, Linux Mesa llvmpipe with eight workers, Compatibility at 960 × 760, paused simulation, 55 degree field of view, 45 m far plane. The camera travels 4.8 m from mall local (−6.3, 1.52, −7.45) in 10 cm steps facing (−9.1, 1.12, same z). Both variants use the corrected stock height. After a warm traversal, each of four passes settles for twelve frames then measures 49 frames. Captures every sixth frame are saved outside the timer.

The on/off/off/on run measured 18.41 → 20.09 FPS, the off/on/on/off run 17.54 → 21.97 FPS. Both averaged 1,519 → 1,224 draws and approximately 140,053 → 122,200 primitives. All 36 paired captures matched in RGB. The second baseline varied from 43.14 to 70.86 ms per pass, so timing magnitude is uncertain. This test covers a moving aisle camera on software rendering only. The mall gameplay and building containment tests passed.

## Entrance glass

[Six comparisons with the previous glass on the left](../verification/mall-entry-glass.jpg) cover daylight head-on, oblique, fully open, half open from inside, north at night and an angled night approach. The [Sickla Galleria photograph](https://www.boneo.se/bostad/id-3469026-bostadsratt-35rum-sickla-alle-nacka-kommun-sickla-alle-57) informed the green tint. The [glass marking examples](https://www.toughglaze.com/a-guide-to-safety-markings-manifestations-on-glass-doors) inspired the two dotted rows. These are a game design choice.

The four moving panes and four sidelights use one shared material. Marks at 0.95 and 1.45 m stay in local coordinates and have a rougher finish than the surrounding glass. Opacity increases at grazing angles. Four separate stripe boxes were removed. The shopping centre test verified the panes, independent automatic doors, indoor contacts and parking. Material rises to 60. The fictional symmetrical layout and simplified entrance still limit reference likeness and overall quality to 55. The storefront glass remains unchanged.

Pinned Godot NG 26443087b on Linux llvmpipe, Compatibility, 960 × 760, paused simulation, 45 m far plane. Four alternating blocks per variant used four settling and six measured frames. In image order, draws fell by 8, 5, 10, 4, 6 and 5. Mean frame times in ms changed from 48.84 to 45.45, 58.77 to 56.03, 57.63 to 57.65, 56.83 to 56.23, 64.10 to 61.08 and 52.26 to 53.14. These fixed views establish no general FPS improvement.

## Exterior daylight

[Before left and after right](../verification/mall-daylight.jpg). Six canopy spots and two parking lamps previously ran at full power in daylight. Their diffusers now use a separate material from the indoor lights. The exterior fixtures fade with the sign lighting at dusk. The two night comparisons matched exactly in RGB. The change addresses daytime glare and leaves the architectural likeness score unchanged.

Linux Godot NG 26443087b, Compatibility, eight llvmpipe workers, 960 × 760, paused simulation and 45 m far plane. Four six-frame blocks per variant after four settling frames per switch measured 62.31 → 54.06, 62.61 → 56.53, 54.14 → 46.94 and 75.66 → 69.02 ms for the four daylight views in image order.

A daylight camera approached from local (0, 1.6, 24) towards (0, 1.6, 12) in 25 cm steps looking at (0, 2, 9). After a warm traversal, four passes in revised/original/original/revised order each settled for twelve frames then measured 49. Mean draws stayed at 2,443 and primitives at 74,448. Median frame time fell from 66.55 to 63.83 ms. Throughput rose from 14.92 to 15.20 FPS. This small result covers one Linux software camera path only.

## Sliding frame fit

The [SL500 SE slim door](https://www.assaabloyentrance.com/global/en/solutions/products/automatic-doors/sliding-doors/sliding-door-systems/slim-doors/assa-abloy-sl500-se) provides a framed sliding entrance reference. Dimensions follow the game's existing opening and travel. The closed stiles now meet across the previous 17 mm gap. Reducing the jamb depth from 160 to 82 mm replaces 32.5 mm of overlap with 6.5 mm clearance. Hangers now reach 4 mm into the housing across the former 22 mm air gap.

[Original left and revised right](../verification/mall-closing.jpg) shows exterior and interior crops in daylight and at night on Linux Compatibility, Godot NG 26443087b. The shopping centre scenario checked both entrances, their moving frames and walker passage. No new mesh instances or changes to walking bounds. The fictional facade layout still limits reference similarity to 55/100.

## Fixed entrance hardware

Each entrance now uses one threshold mesh and three overhead meshes for 33 fixed boxes. The two entrances stay independent. The shopping centre test checks all 396 triangles per entrance by count, component counts, door clearances and walking through both sides.

[Original left and grouped right](../verification/mall-fixed-trim.jpg). Linux Godot NG 26443087b Compatibility on eight llvmpipe threads, 960 × 760, paused simulation, 52 m far plane. Switch between the original boxes and grouped meshes in the same scene. Mean absolute RGB differences were below 0.0013 per channel on a 0–255 scale. Each measurement averages ten frames. Run one used five settling frames and ABBA BAAB order. Run two used fifteen settling frames and BAAB ABBA BAAB order. A is original.

| View | Draws | Run one median ms | Run two median ms |
|---|---:|---:|---:|
| Exterior day | 2431 → 2299 | 62.17 → 59.96 | 73.38 → 70.95 |
| Interior night | 769 → 706 | 48.14 → 49.39 | 82.72 → 82.54 |
| Threshold day | 2518 → 2395 | 38.59 → 38.80 | 64.75 → 63.96 |
| Operator night | 725 → 688 | 45.32 → 45.44 | 83.17 → 83.98 |

The daytime approach improved in both runs. The overhead close-up slowed slightly. Absolute times varied substantially between runs. This supports fewer draws across the four views and no general FPS or Windows claim.

## Outdoor paving

The four outdoor approaches previously shared the indoor floor colour and lost surface definition in daylight. [S:T Eriks Klara City](https://steriks.se/produktsortiment/mark/plattor/klaracity-400x600x80-naturgra/) supplies the natural grey colour and 400 × 600 mm format reference. The staggered layout is an artistic choice. One shared ground shader tracks wetness, partial snow retention and clearing. A separate material keeps the paths out of the sidewalk-based scooter classification. The shopping centre test verifies four outdoor surfaces, registered driving bounds, weather registration and walking through both entrances.

[Before left and after right](../verification/mall-paving.jpg) shows dry front, wet rear, snowy side and night front. Wet and snow values were forced on the paving alone to isolate its response. Linux Godot NG 26443087b Compatibility, llvmpipe, 960 × 760. For each paused view alternate ABBA BAAB, settling six frames and measuring ten per block. Median block means in ms were 75.89 → 73.70, 76.98 → 78.54, 57.77 → 55.89 and 72.01 → 57.26. Draw counts remained 2399, 1470, 1783 and 941 respectively. Timing varied and the wet view slowed slightly. No overall FPS claim. The architectural likeness limit remains 55/100.

## Parking bay paint and asphalt

[Parking line reference](https://www.taktilprofil.se/linjemalning/garage-och-parkeringar/) and [outdoor layout reference](https://terhexagone-immo.fr/marquage-au-sol-parking-prive/). Use flat white markings on grey asphalt. Two banks of seven dividers retain the original 2.45 m spacing. Dividers now meet the end line without overlapping its top face. The paint sits 7 mm above the asphalt to match the crossing and avoid depth conflicts. The paint no longer casts shadows. Sixteen boxes became two planar meshes, reducing 192 triangles to 32. The dedicated asphalt finish participates in ground weather without registering the lot as a road for puddle spawning.

[Original left and revised right](../verification/mall-parking.jpg). The overview, night approach, snow and wet night comparisons isolate the material response by forcing snow or wetness on the asphalt and marking shaders only. The shopping centre scenario checked divider positions, joins, paint height, weather registration and walking access.

Linux Godot NG 26443087b Compatibility on eight llvmpipe workers at 960 × 760. Draw counts fell from 3110 to 3080, 540 to 528, 2916 to 2892 and 579 to 564. The first ABBA BAAB comparison overlapped another renderer during the overview and recorded 84.12 → 93.38 ms there.

A second comparison ran alone in BAAB ABBA order with A as original. Each block settled for ten frames then measured ten. Median block means in image order were 81.69 → 63.96, 73.77 → 71.52, 94.13 → 93.82 and 80.73 → 77.01 ms. Draw counts repeated exactly. The reversal in the overview and noisy block timings preclude a reliable overall speed claim.

## Crossing geometry

Keep the existing stripe layout and the [Swedish road marking reference](https://www.transportstyrelsen.se/sv/vagtrafik/trafikregler-och-vagmarken/vagmarken/vagmarkeringar/). The paint now uses one mesh with 26 triangles instead of thirteen boxes with 156 triangles. The shopping centre scenario verifies the width, length, centre, spacing and top elevation of all stripes as well as paint material and shadow settings.

[Original left and revised right](../verification/mall-crossing.jpg). Linux Godot NG 26443087b Compatibility on eight llvmpipe workers at 960 × 760. The daylight overview matched exactly in RGB. Two driver-height night approaches and the pedestrian view under partial snow showed small differences from removing vertical faces. The snow and wet settings were applied to the paint and parking surface in isolation.

| View | Draws | Median block time per frame in ms |
|---|---:|---:|
| Daylight overview | 3080 → 3068 | 71.26 → 72.37 |
| Night approach | 496 → 484 | 69.45 → 67.41 |
| Partial snow | 1385 → 1374 | 76.36 → 74.83 |
| Wet night | 819 → 807 | 47.71 → 63.08 |

The first run alternated BAAB ABBA with A as original. Each block settled for ten frames then measured ten.

A fresh wet-night run used six ABBA BAAB cycles of five settling and five measured frames per block. The median of 24 block means per variant changed from 71.89 to 69.99 ms and draws from 847 to 835. The scene draw totals varied between launches. The draw reduction repeated but timing was inconclusive.

## Cafe seating

[Original left and revised right](../verification/mall-cafe-seating.jpg). All twelve chairs originally stood on two rear legs. The [Loft chair photograph at Nordic New](https://www.nordicnew.nl/en/loft-chair-oak-seat-steelcut-535-tube-grey.html) informed the bowed oak back, exposed frame, open lumbar space and upholstered seat. The original teal and russet distinguish the cafés. Six rounded tabletops now rest on flared pedestals with broad feet. The base is visibly faceted at floor level and the fabric lacks seams. The seating scores 65/100 provisionally, with shape 75, detail 65, color 70, materials 65, reference fidelity 65 and integration 70. This interior change leaves the shopping centre's architectural fidelity at 55.

Rebuild with `blender -b --factory-startup --python-exit-code 1 -P tools/build_cafe_setting.py`. Bob 1.3.1 checked the 22 source parts and all three exported surfaces for open boundaries. Blender 5.3.1 reimported the GLB and confirmed that every part connects to one of nine floor contacts. A second clean build produced an identical GLB. The first design used 1,244 triangles per setting. Simplifying the tube sections, cushion bevels and pedestal reduced that to 908, compared with 120 for the previous boxes.

The pinned Godot NG shopping centre scenario passed headless and graphical checks for both entrances, indoor steps for both avatars, all eight chair feet per pair, three shared materials, six instance placements and two upholstery colors. A separate comparison checked all 18 walking bounds against the original objects. The final implementation applies the world transform to each furniture center before applying its half-extents to preserve the original floating-point results.

### Furniture timings

Linux Godot NG 26443087b Compatibility, 960 × 760, eight llvmpipe workers, 55° vertical field of view, 34 m far plane. The paused city alternated the original 60 boxes from 61c012ff with two batches of three settings in BAAB ABBA order. A is original. Each block settled for five frames then measured ten. The isolated test used a directional light, 36 timed frames and both orders with reversed cameras. Other local checks overlapped. Values are median block means in milliseconds.

| Camera | City draws | City ms | Isolated ms | Reverse ms |
| --- | --- | --- | --- | --- |
| West aisle | 310 → 262 | 92.12 → 96.31 | 3.55 → 3.74 | 4.00 → 5.46 |
| East tabletop | 287 → 258 | 88.97 → 79.77 | 6.28 → 6.06 | 13.65 → 9.20 |
| West frame | 970 → 935 | 47.64 → 53.01 | 8.07 → 10.55 | 7.11 → 6.64 |
| East evening | 630 → 576 | 79.26 → 79.20 | 7.15 → 8.68 | 7.00 → 7.76 |

The isolated views took three draws instead of 16–30. Only the east tabletop was consistently faster. Two city views slowed down and the evening difference was negligible. This is a visual improvement with lower draw counts. Overall frame-rate gains and Windows performance remain unverified.

## Canopy suspension

The [hanger rod canopy examples](https://www.mlhcompany.com/all-commercial-products/hanger-rod-canopies) informed the wall plates and sloping stays. Both entrances now have two rods with centre sleeves and fitted shoes. The side trim reaches the folded drip edge. The new hardware and the fifteen existing dark parts share one surface per entrance. The two sign lenses and three soffit diffusers per entrance still respond to daylight independently of the hardware.

The original fictional storefront scored 55 for likeness. The visible attachment to the brick band and the finished corners bring the provisional likeness to 60 against the combined architectural references. This is a design judgement. The repeated glass bays and plain fascia still limit the comparison with Sickla Galleria. The separate café furniture rating is unchanged.

![Original at left and revised at right, including both stays and the underside](../verification/mall-canopy.jpg)

The shopping centre scenario checks each rod rim at its intended upper and lower attachment, single-surface batching, clearance, lighting, both automatic entrances and parking. The sign scenario checks all seven locales.

Linux Godot NG 26443087b Compatibility, Mesa llvmpipe with eight workers, 960 × 760. The paused city used a 27 m far plane. The control restores the original thirty fittings while retaining the same lenses, lights and building. Isolated tests remove the building and city and retain the canopy hardware and light fittings. The reverse pass reverses camera order and swaps A and B. Each view warmed up for six frames and then alternated ABBA BAAB with four settling frames per block. Values are median block means over eight timed frames in the city and forty in isolation. Draw counts use the last frame in each block.

| Camera | City draws | City ms | Isolated ms | Reverse ms |
| --- | --- | --- | --- | --- |
| South | 889 → 836 | 52.57 → 50.00 | 2.83 → 2.48 | 1.45 → 1.45 |
| South stay | 631 → 580 | 72.38 → 72.55 | 2.71 → 3.00 | 1.69 → 1.77 |
| Soffit | 171 → 147 | 69.81 → 70.65 | 3.40 → 3.70 | 1.84 → 1.82 |
| North | 601 → 570 | 79.15 → 82.35 | 4.34 → 4.47 | 1.57 → 1.52 |
| North stay | 937 → 901 | 94.13 → 91.08 | 4.48 → 4.94 | 2.73 → 3.96 |
| Approach | 247 → 219 | 91.32 → 100.09 | 1.90 → 2.15 | 1.93 → 2.18 |

The entrance batches saved 24–53 draws per city view. Two of six city medians improved. The approach slowed by 8.77 ms in this run and the isolated close-ups also show costs from the extra geometry. An earlier ten-sided rod trial with a different north camera also produced mixed timings. These results establish a submission reduction only. They do not establish an FPS improvement on Linux or Windows.
