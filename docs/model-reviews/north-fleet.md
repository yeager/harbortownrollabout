# Utility and leisure vehicles

[Daylight views 36–41](../verification/north-fleet-0.jpg) and [42–45](../verification/north-fleet-1.jpg) show the original vehicles from two angles. Numbers identify road IDs. The photographs serve as visual comparisons, with equipment variants and viewpoint differences limiting precision.

| Road ID | Reference | Assessment |
| --- | --- | --- |
| 36 | [Ladder apparatus](<https://commons.wikimedia.org/wiki/File%3ABrandbil_sk_h%C3%A4vare.JPG>) | The lattice, basket and hydraulic struts read well. The reference shows a raised platform, so folded ladder clearance remains unverified. Flat scarlet turret and locker fronts. |
| 38 | [Paint carrier](<https://commons.wikimedia.org/wiki/File%3ADY-TMAL_cold_paint_road_marking_truck.jpg>) | The paint vessels and trailing applicator are clear. Missing perimeter boards, work rails and visible hose connections leave an empty deck. |
| 39 | [Sewer jetter](<https://commons.wikimedia.org/wiki/File%3ASewage_vacuum_jetting_truck_C_IMG_8679.JPG>) | Plausible tank bands and reel. The tank ends look flat and the immaculate white cylinder lacks the pipework and side protection visible in the photograph. |
| 41 | [Log carrier](<https://commons.wikimedia.org/wiki/File%3ALogging_truck.webp>) | The stakes and crane establish function. Logs are unusually uniform in colour and diameter. The high reference angle limits cab comparison. |
| 42 | [Folded pump](<https://commons.wikimedia.org/wiki/File%3ALKW_mit_Betonpumpe-zusammengefaltet.JPG>) | The deployed mechanism has four distinct sections. The folded stack is much more open than the reference and the cabinet initially lacked service panels. |
| 43 | [Compact sweeper](<https://commons.wikimedia.org/wiki/File%3ABucher_CityCat_2020_in_Moscow.JPG>) | The brush colours, hopper curve and tall glazing read clearly. Cab corners are square and the front brush linkages look thin. The capture includes local sweeper work outside this patch. |
| 44 | [Touring car](<https://commons.wikimedia.org/wiki/File%3A1913_Ford_Model_T_Touring.jpg>) | The brass surround, spoked wheels and green body match the period. Low sides, rectangular rear upholstery and a sparse folded top weaken the outline. Check the four signal mounts. |
| 45 | [Roadster](<https://commons.wikimedia.org/wiki/File%3ALamborghini_Aventador_LP_700-4_Roadster_%2854193820008%29.jpg>) | The orange finish and rear vents are recognisable. The high blunt nose, shallow windshield and little side sculpting lose the pronounced wedge and triangular intakes. |

## Concrete pump revision

The [folded assembly and safety strip](<https://commons.wikimedia.org/wiki/File%3ASany_concrete_pump_trucks1.jpg>) informed the treatment of the deck equipment. The [revised vehicle](../verification/pump-service.jpg) has rounded cabinet edges, latches, vents and reflective bands. Two saddles and bands per pipe follow the separate hinges. The cabinet, inlet and pipe fittings group by material within each rigid section. The inlet alone went from 16 individual surfaces to two. This is a structural saving. Frame rate remains unmeasured.

The original provisional 40 for material response rises to 50. The open zigzag, simple hopper and lack of visible flexible hoses remain. The full gallery still needs night and moving views.

Pinned Linux headless checks passed the pump and timber sequence with the default Swedish locale and with the English language flag. Both runs reported 301 concrete flow frames and completed the log delivery. The gallery drive checked 77 road vehicles and three special launches.

### Pump swivel joints

[Folded reference](https://commons.wikimedia.org/wiki/File:Sany_concrete_pump_trucks1.jpg) and [operating boom](https://commons.wikimedia.org/wiki/File:Concrete-pump-20120210-001.jpg) informed the articulated delivery line. [Before and after](../verification/pump-swivels.jpg) and [in the city](../verification/pump-city.jpg) show the darker metal pipe, red enamel sections and four stepped couplings. Dimensions are illustrative. The deployed city image uses a forced pose at the parking yard. The mission test operates in the actual work bay.

Each moving section carries its own pipe, two supports, two bands and three swivel parts as one steel surface. Fixed base hardware shares a separate surface. The ram, piston and moving pin stay independent. The assisted work test checked outlet alignment with the next inlet or hose within 1 mm throughout 640 frames and completed 301 concrete flow frames and the log delivery.

The first triplanar paint and rounded panel prototype was slower in every view. The final version retains straight box sections, uses simpler enamel and shares 12-sided cylinders for the thin pipework. Layer-enabled MeshInstance3D source triangles fell from 96,582 to 96,198. This excludes MultiMeshes and does not measure submitted LOD counts.

Pinned Linux Compatibility, llvmpipe eight workers, directional shadows, 960 × 760. Isolated runtime models, ABBA BAAB display order with four settling and 24 measured frames per block. Repeat with model construction order reversed. Each column gives original → revised mean ms across 96 samples per version.

| View | Draws | Original built first | Revised built first |
|---|---:|---:|---:|
| Folded | 991 → 983 | 28.63 → 31.83 | 28.75 → 28.42 |
| Deployed | 888 → 882 | 23.81 → 24.47 | 26.96 → 25.76 |
| Coupling | 647 → 639 | 16.32 → 16.88 | 15.76 → 16.51 |
| Base | 137 → 133 | 13.02 → 15.14 | 15.11 → 13.38 |

The close coupling costs 0.56–0.75 ms more on this renderer. Other timing differences reverse with construction order. No gameplay speedup established. Detail rises to 65, material and likeness to 55. The simplified joints, open folded zigzag, missing hydraulic hoses and plain hopper still limit fidelity.

## Timber load

[Before and after](../verification/timber-load-20261228.jpg) from the cab quarter, side, crane and rear cut faces. The [logging truck reference](https://commons.wikimedia.org/wiki/File:Logging_truck.webp) informs the parallel stack and stakes. The goal is natural variation in diameter, bark and pith position. The chosen sizes are game dimensions. Material response rises from 45 to 50. The longitudinal grain and annual rings are still too regular, with no broken bark or knots.

The previous lower row penetrated the steel bunks by 80–104 mm. The new 394–502 mm diameter logs use tangent circular sections. After assisted loading, tests/assisted_work_jobs.gd checks each lower log against the actual bunk height and each upper log against both supporting logs within 1 mm. This checks nominal cylinders, excluding small differences from the 24-sided approximation. The crane collected, secured and delivered the log. The seven independent pivots remain intact. Shading the existing caps eliminates fourteen secondary cylinders.

An initial shader using angular coordinates throughout looked striped and took longer in three separate process comparisons. The revised shader uses side UVs and limits the angle calculation to the ends. For the final comparison one paused city alternated the original and revised assemblies in ABBA BAAB order. Linux Godot NG 26443087b, Compatibility, eight llvmpipe workers, 960 × 760, three settling frames then eight measured frames per block. Each mean covers 32 frames per assembly. Draws include the city and shadow passes.

| View | Original draws | Original ms/frame | Revised draws | Revised ms/frame |
| --- | ---: | ---: | ---: | ---: |
| Cab quarter | 1709 | 52.69 | 1681 | 51.05 |
| Side | 1647 | 42.38 | 1632 | 42.82 |
| Crane | 1250 | 42.19 | 1236 | 42.04 |
| Cut ends | 2826 | 55.29 | 2802 | 55.02 |

Draw counts fell in every view. Timing was mixed, including a small side-view regression. These samples do not establish an overall gameplay or Windows speedup.

### Timber grain

[In-game comparison, previous left and revised right](../verification/timber-grain.jpg). The [Wernigerode spruce stack](https://commons.wikimedia.org/wiki/File:Stack_of_spruce_logs_near_Wernigerode,_Germany_%E2%80%93_side_view.jpg) is the side reference. Compare the broken brown bark and lighter exposed wood with the previous continuous stripes. The cut faces now have narrower, less uniform growth bands and an uneven bark boundary. No reference pixels were used.

Run `python3 tools/build_timber_grain.py` with NumPy, SciPy and Pillow to bake the shared 256 × 512 linear texture. Red modulates surface brightness, bark thickness and roughness. Green changes ring spacing. Blue marks exposed wood. All seven logs sample different offsets. The mipmapped image adds one texture fetch and replaces the old sinusoidal bark calculation. The delivery test checks shared texture identity, mipmaps, unique phases and stack contacts. The graphical splash test verified the same texture binding and removal of the warmup views.

Pinned Godot NG Compatibility on Linux llvmpipe with eight workers, 960 × 760, same loaded truck and city held still. Switch the seven log materials via matched duplicate nodes with only one set visible. ABBA BAAB order with four blocks per variant and view, three settling frames then eight measured per block. Mean milliseconds follow.

| View | Draws both | Before ms | After ms |
|---|---:|---:|---:|
| Cab quarter | 1562 | 54.21 | 53.95 |
| Side | 1447 | 42.38 | 43.34 |
| Crane | 1136 | 45.77 | 45.98 |
| Cut ends | 2372 | 59.01 | 58.12 |

Timing changes went both ways, with the largest increase of 0.96 ms from the side. No overall FPS gain established. Material estimate rises from 50 to 55. The trunks still have straight cylindrical silhouettes, knots lack physical relief and both ends share a pattern. Wet and low-light response remain unreviewed.

## Vacuum tank and hose storage

[City comparison](../verification/vacuum-side-20261228.jpg) with the previous model above and revised truck below. The [sewer jetter](https://commons.wikimedia.org/wiki/File%3ASewage_vacuum_jetting_truck_C_IMG_8679.JPG) and [ZWAR service truck](https://www.zwar.de/abwasser/kleinklaranlagen) informed the side equipment and pipe storage. The new truck carries a suction extension with paired cam couplings on each flank. Steel rails protect the gap between axles. Their mounts line up with the chassis beams. The pipe straps sit on the two existing hoops.

The first review mistook the overexposed crowns for flat discs. Both heads already had curvature. The new blue-grey enamel covers the exterior only. The inner lining and double-sided front shadow setting remain intact. Barrel highlights still clip in direct sunlight. The stored extensions have simplified closed sockets and do not deploy. Provisional detail rises to 60, material response to 50 and likeness to 60.

The door bolts, jetting hose windings and hanging hose ribs now each share a mesh under their respective moving parent. On repeated construction only the fixed groups are reused. The hinge barrels and latch handles remain on each door.

The Linux Compatibility checks covered head curvature, 50 tyre poses against cabinets and new equipment, 100 saddle clearance poses, 95 door sweep samples and 96 hydraulic poses. The body test checks repeated construction and the inlet, reel and fastener group counts.

[Rear service views](../verification/vacuum-door-20261228.jpg) use a separate fixture at 0°, 45° and 95° because a building blocked the fourth city camera. The drain scenario verified hose lowering, retraction, saved drainage and renewed flooding after heavy rain.

Godot NG 26443087b on Linux Compatibility with eight llvmpipe workers at 960 × 760. Two fresh profiles used matching daylight cameras and six settling frames before twelve timed frames per view. Draws changed from 1609 to 1557 at the cab quarter, 1255 to 1261 broadside and 1276 to 1234 near the rear. Mean milliseconds per frame changed from 46.50 to 46.87, 38.95 to 37.47 and 48.10 to 48.87 respectively. These short samples are mixed.

## Road marking platform

The [cold paint carrier](https://commons.wikimedia.org/wiki/File%3ADY-TMAL_cold_paint_road_marking_truck.jpg) and [Hofmann H75](https://www.hofmannmarking.de/en/products/machines/h75) informed the side protection, tank access and machinery layout. The game retains its two upright vessels and original chassis. [Rear and side comparisons](../verification/marking-deck-20261228.jpg) show the original above and revision below. The previous rails had no uprights, the seat lacked a base and the tank straps projected square corners.

Each tank now has round bands, a sealed lid with a handle and a shutoff feeding the transverse header. The fixed hose reaches the existing carriage lead. A supported seat, double yellow rails, toe boards and vented generator replace the bare platform. Enamel, rubber, painted panels and steel use five shared surfaces. The spray mechanism remains independent. The rigid hose bends, simple valve handles and lack of an operator console limit the result. Provisional detail rises to 60, material response to 50 and likeness to 55.

The assembly restore test checks the deck on initial and cached builds, including mesh identity and the independent spray carriage. Carrier frame, rear bodywork and cab LOD checks passed. The marking job test now checks the source key separately from localized phone, marker and HUD text. The Swedish run painted the crosswalk, centerline and parking dividers, including progress, sound, receipts and rewards.

[Matched city views](../verification/marking-city-20261228.jpg) compare original equipment on the left with revised equipment on the right. A building hid the rear in the initial separate runs. The paired test uses a closer rear camera. Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 960 × 760, same paused city, ABBA BAAB order. Each block settled for three frames and measured ten frames for 40 timed frames per version per view.

| View | Original draws | Original ms/frame | Revised draws | Revised ms/frame |
| --- | ---: | ---: | ---: | ---: |
| Cab quarter | 1483 | 46.70 | 1469 | 46.46 |
| Side | 1251 | 36.80 | 1239 | 36.87 |
| Rear deck | 870 | 36.19 | 861 | 37.87 |

The first revision cost 2.43 ms/frame in the rear view. Reducing small fittings to eight or twelve sides, simplifying the access doors and removing the clearcoat layer left 2,504 source triangles across 69 batched parts. The final rear view still costs 1.68 ms/frame more than the original. The other timings are close. Draw counts fell across all three views. These measurements do not establish a general speedup.

## Supercar intakes

The [orange roadster photograph](<https://commons.wikimedia.org/wiki/File%3ALamborghini_Aventador_LP_700-4_Roadster_%2854193820008%29.jpg>) shows a central opening under the nose, tall side ducts and a strong shoulder above the rear wheel. The revised coupe has three recessed frontal openings, broader rear shoulders, rising painted side edges and dark rails outlining the canopy. Dimensions are estimates. The hood lacks the reference creases and the rear diffuser remains blocky. Provisional S60 D60 C70 M50 L55 I60 gives **50/100**. Uniform trim and lamp surfaces are now the weakest area.

![Original left and revised right](../verification/supercar-ducts.jpg)

Blender 5.3.1 game checks passed across all 180 source meshes and 105 reimported meshes after correcting overlapping sills and seating the light guides. Warnings include wheel n-gons and an unused body slot. The paint booth restored the original finish. The wheel test measured tyre contact, front and rear radii and quarter turns on each pivot.

Simpler small bevels reduced triangles from 40,026 to 28,050. Grouping fixed grille, diffuser and cooling parts and joining each wheel's spokes to its rim reduced draws from 180 to 112 across four views. Linux Godot NG 26443087b Compatibility, eight llvmpipe workers, uncapped 960 × 760, isolated original and revised GLBs in ABBA order with ten settling and thirty timed frames per block.

| View | Original ms/frame A1, A2 | Revised ms/frame B1, B2 |
|---|---|---|
| Front quarter | 6.20, 6.42 | 6.33, 6.14 |
| Side | 5.30, 5.47 | 5.13, 4.79 |
| Tail | 7.13, 7.50 | 7.05, 6.67 |
| Rear quarter | 6.40, 6.71 | 6.16, 5.94 |

Side, tail and rear quarter improved in both orders. The front quarter was mixed. These short software-rendered samples do not establish citywide or Windows performance.

## Track supercar

Road ID 45 keeps the Supercar name, orange factory finish, save identity, wheelbase and driving setup. The [manufacturer overview](https://www.lamborghini.com/en-en/history/aventador-svj) and [rear photograph](https://platform.cstatic-images.com/in/v2/stock_photos/c35eea5a-096e-4d00-9ab8-2f9626b6be0e/2fa18f47-d690-4b96-af6e-79398c6505b2.png) informed the swept wing, lower vanes, central spine, three pairs of rising engine vents, mirrored light guides and higher twin outlets. The front has a split lip, corner fins and two nose slots. The wing is fixed. The game does not simulate active aerodynamic channels. The simplified cooling grille, hood contours, cabin and carbon finish leave the provisional minimum at 60/100.

Run Blender 5.3.1 with Bob 1.3.1 on PATH using `blender -b --factory-startup --python-exit-code 1 -P tools/build_aventaro.py`. The Bob foil is 1.88 m across. The source retains separate parts for editing. The export batches static trim and the red light guides. The game mesh audit passed all 224 source and 88 exported objects after correcting coincident outlet liners. Warnings include stacked UVs on solid materials, split vertices and source n-gons. Both assets rest at ground level. Gallery driving, wheel radius, wing span, outlet spacing, workshop repaint and restoration passed.

[In-game capture](../verification/supercar-city.png) and [matched comparison, original on the left](../verification/supercar-aero.jpg). Only tile 45 changed in the gallery atlas. The isolated GLBs went from 28,050 to 27,894 triangles. Linux llvmpipe Compatibility with shadows at 960 × 760, ABBA BAAB, four warmup frames per block and 96 measured frames per variant per view. Fewer draw calls did not translate into faster software rendering. Keep the timing regression open for profiling in gameplay.

| View | Mean ms before → after | p95 ms before → after | Draws before → after |
|---|---|---|---|
| Rear quarter | 14.63 → 15.09 | 17.97 → 19.23 | 224 → 184 |
| Front quarter | 12.70 → 13.89 | 14.50 → 16.47 | 234 → 192 |
| Rear | 12.55 → 13.24 | 15.05 → 15.51 | 224 → 184 |
| Side | 11.98 → 12.24 | 13.77 → 14.83 | 289 → 249 |

## Road marking operator station

The [earlier carrier references](#road-marking-platform) establish the platform layout. The pedestal, pressure dials and yellow controls are a generic interpretation for the two onboard supplies. Both pointers are fixed decorative geometry. The switches sit between the dials to leave the pointers readable. [Matched studio views](../verification/marker-controls-studio.jpg) show the original on the left.

The five existing deck surfaces now use the project paint, rubber and brushed steel textures, normal and roughness maps and a metal mask for the exposed steel. Existing UVs avoid the cost of the initial three-axis projection. The carriage groups its fixed hardware separately from the deck, nozzle and gauge wheel. The assembly test checks material maps, cached mesh reuse and independent pivots. The crosswalk, centerline and parking jobs passed with a 40 cm offset.

Isolated comparison on Linux llvmpipe Compatibility with eight threads, 960 × 760 and shadows, one truck per process, ABBA, ten settling frames followed by 48 samples per block. Each view has 96 timed frames per variant.

| View | Draws before → after | Mean ms before → after | p95 ms before → after |
|---|---:|---:|---:|
| Instruments | 635 → 627 | 26.45 → 30.06 | 27.94 → 31.64 |
| Platform | 168 → 168 | 18.86 → 20.50 | 20.08 → 21.63 |
| Generator | 116 → 116 | 16.52 → 17.75 | 17.33 → 18.74 |
| Full truck | 371 → 359 | 16.21 → 17.06 | 17.23 → 18.04 |

[City comparison](../verification/marker-controls-city.jpg) in the same paused scene, swapping the deck and carriage at the earlier three camera transforms. ABBA BAAB, three settling frames and ten samples per block, 40 frames per version per view.

| View | Draws before → after | Mean ms before → after |
|---|---:|---:|
| Front quarter | 1332 → 1324 | 45.62 → 44.46 |
| Side | 1108 → 1109 | 37.13 → 37.08 |
| Rear platform | 777 → 775 | 39.92 → 40.71 |

The close views cost more on the software renderer. City results vary by angle and do not establish an overall gameplay speedup. Detail rises to 65 and materials to 55. The static instruments, sharp supply hose turns and plain chassis deck keep the overall score at 55.

## Vacuum tank enamel under direct sun

[Original left and revised right](../verification/vacuum-enamel-studio.jpg). The [earlier reference review](#vacuum-tank-and-hose-storage) identified glare on the tank. Darker blue-grey paint and a softer, weaker clearcoat keep the barrel and rear door readable without changing the lining. Material response rises provisionally from 50 to 55. The upper barrel still loses blue-channel detail and the finish lacks local wear.

Both repetitions gave the same near-white counts (all RGB channels at least 250 in the original 960 × 760 PNGs, upper bounds excluded). The rear crop (460,130)–(670,300) went from 24,853 to 2,115 pixels and the side crop (200,280)–(610,380) from 28,831 to 218. The latter still has 25,277 pixels with at least one channel at 255.

Pinned Linux Compatibility on llvmpipe with shadows, separate launches in ABBA order, ten warmup frames per view per launch and 96 measured frames per variant per view. Mean milliseconds in sheet order went from 31.24 to 30.80, 28.07 to 27.43, 18.51 to 18.47 and 21.44 to 21.29. Draw counts held at 185, 437, 513 and 463. Side p95 rose from 19.44 to 19.80 ms. Treat this as a visual improvement only. A separate mapped barrel trial showed coarse grain and higher mean times across all four views, so the shared enamel remains.

All six vacuum tests passed, including 96 hydraulic poses, 95 door sweep poses, tyre clearance and the repeat drain job. The filtered picture menu drive passed.

### Signal mounts on road IDs 44 and 45

The [vintage retrofit kit](https://www.modeltford.com/item/T-SIGN-6KIT.aspx) shows separate paired lights. The game uses compact rectangular lenses on the bumper and ladder chassis to leave the single red lantern clear. The [Supercar headlamp photograph](https://www.linternaute.com/auto/voiture-de-luxe/1748017-la-lamborghini-aventador-svj-en-images-au-mondial-de-l-auto/1748067-le-regard) informed the use of the existing Y shape. Flashing the guide amber is a gameplay choice. Two slim rear strips sit below the red optics. This removes two permanent box meshes from the player's Supercar. No FPS or rating change claimed.

[Comparison](../verification/signal-mounts-44-45.jpg) shows the previous left flash, revised left flash and revised right flash. Each car appears from the front and rear in daylight and at night. The old Supercar boxes projected outside the body. In 48 pinned Linux Compatibility captures at 960 × 760 with llvmpipe, each of the 16 revised flashes changed 1,228 to 2,130 pixels on the expected half versus lights off and zero on the opposite half, using a change above 60 in any RGB channel. Both filtered vehicle_gallery_drive runs passed. They check corner assignment, mesh contact or shared guide geometry, steering, blinking and cancellation.

### Ladder truck outrigger covers

[Stockholm ladder apparatus photographs](https://www.magirusgroup.com/de/de/serving-heroes/auslieferungen/detail/delivery/fuenfte-von-sechs-m32l-as-fuer-stockholm-04-2024/) informed the separation of the roller shutters from the lower body. The dimensions follow the existing game truck. [Four paired Godot views](../verification/ladder-lockers.jpg) show the original on the left. The forward shutter guides ran through the latches and the rear handles crossed the covers. The rear apron also hid most of the yellow reflectors.

The gasket now clears the foot by 10.5 mm and the guide by 11 mm. Rear assemblies move 54 mm outboard to sit on the apron. Reducing the latch bevel to 5 mm keeps the edges separate on the 14 mm housing. The source and GLB retain the existing lower body pressings. Bob reported unchanged bounds and topology metrics outside the assemblies. Blender game checks on all meshes went from 166 to 158 errors in both files, with no new errors. Unrelated UV and geometry findings remain. The material score still limits the rating to 55/100.

The pinned Linux engine failed the original on 16 of 20 parts in tests/ladder_lockers.gd. All 20 now clear the strip boundaries by at least 9 mm. All four paired views retained their draw and primitive counts.
The gallery drive passed selection, acceleration, steering, braking and reverse for the ladder truck.

### Ladder truck finishes

[Stockholm deliveries from Sala Brand](https://salabrand.se/stegbil-magirus-m32l-as-nr-5-och-6-levererade-till-storstockholms-brandforsvar/) show the contrast between the red cab, bright equipment and black tyres. [City comparisons](../verification/ladder-enamel.jpg) show original materials on the left and revised ones on the right, with both driver selections. The 50 painted surfaces now use the same dielectric enamel treatment as the other rescue vehicles. Six shutters use a satin aluminium finish independent of the mirror glass. Six tyres use a circumferential unwrap with one seam and a rubber finish. Both have normal and roughness maps. The cab looks less washed out in daylight. Material response rises from 55 to 60. The turret and ladder hardware still need more varied finishes. Likeness remains 60, so the provisional minimum is 60/100.

Use the current ladder_truck.blend as the editable master. The original Python generator predates the lower body and mesh repairs. The repairs remove collapsed bevel triangles, project missing or collapsed UV faces, bring the plate lettering closer to its backing and separate coincident surfaces around the liners, suspension, brake clamps, steps, outriggers and basket. Bob inspection and Blender game QA covered the delivered GLB. The source and independently reimported GLB each went from 158 reported errors to zero. There are still 944 source and 969 export warnings, mostly duplicate vertices on split surfaces. Overlapping UV islands are acceptable for repeated grain but unsuitable for baking unique wear.

The pinned engine passed ladder_lockers, ladder_finishes and the gallery drive for the ladder truck. The GLB now has 153,190 triangles instead of 153,958. UV splits increased the raw vertex count from 142,997 to 144,525.

Six isolated Linux llvmpipe views compared 442abfb3 against the combined mesh and finish revision at 960 × 760 in Compatibility. Each view used ABBA BAAB, four settling frames and twelve timed frames per block. Draw counts matched in every view. Primitive differences ranged from −1,464 to +1,872 with distance and shadows. Mean frame time across the 24 blocks per variant went from 95.86 to 96.86 ms, while the median went from 93.33 to 91.30 ms. The rear plate close-up was slower (median 129.59 to 143.79 ms) under concurrent CPU load. No sustained FPS gain established.

### Ladder truck front apron

The [Stockholm delivery photograph](https://www.magirusgroup.com/de/en/serving-heroes/deliveries/detail/delivery/fifth-of-six-m32l-as-for-stockholm-04-2024/) shows a light bumper contrasting with a red cab and dark lower intake. Follow that separation on the in-game truck. Its three-axle chassis and existing equipment layout remain distinct from the photographed vehicle.

The wraparound panels, step returns and upper bridge carried a second red material with metallic 0.22 and no surface maps. The five parts now share a pale dielectric enamel with roughness 0.36, fine-grain normal and roughness maps. The lamp bezels, reflectors and lenses retain their finishes. The source GLB and editable scene are unchanged. The importer assigns the runtime finish.

The [station views](../verification/ladder-apron.jpg) compare previous and revised finishes on the same player vehicle, from the front and both corners. On pinned Linux Compatibility, Radeon at 960 × 760, the three views changed 29,870, 21,775 and 31,973 pixels within the apron bounds. Each retained its draw and primitive counts. A fourth, wider station angle was behind a wall and was discarded. This is a material correction. No frame rate or rating change claimed.

The expanded ladder_finishes scenario failed on all five previous panels and passed after reimport. Local transforms, surface arrays and detail indices matched across all 938 mesh nodes. The truck retained 153,190 full-detail triangles, with 112,040 on 814 closed surfaces. Tests passed for closed_vehicle_surfaces, ladder_lockers, parked_vehicle_lod, fire_engine_driver and pancake_rescue.

The original capture position showed the rear. The [new road portrait](../verification/ladder-road.png) shows the apron, both visible rear wheels and the basket within the gallery crop. Reproduce with `tools/capture_menu_locations.gd`, `MENU_CAPTURE_ONLY=36` and an absolute `MENU_CAPTURE_OUT` on a 1280 × 720 display. Only tile 36 changed in the atlas. The reimported tile matched the 256 × 128 capture. The filtered vehicle_gallery_drive scenario confirmed menu selection, movement, steering, braking and reverse.

## Timber drying checks

The [Woodcraft cut log photograph](https://www.woodcraft.com/blogs/magazine/hot-new-tools-issue-24) shows drying checks extending inward from the rim. The seven logs now use different grain offsets on opposite cuts. Each end has a separate check direction and the slit tapers toward the pith. Width is an artistic estimate. The existing texture supplies the slight deflection. The shader filters narrow checks at distance without adding geometry or texture reads.

[Matched truck views](../verification/timber-checks.jpg) show the previous finish at left. The crane view changed by at most two RGB levels per channel. The last row shows the splits best. Material rises from 55 to 60 for distinct cut surfaces, bringing the provisional rating to 60/100. The repeated single split, circular sections and lack of saw marks still limit realism.

Godot NG 26443087b on Linux passed assisted_work_jobs through grapple pickup, securing and delivery. A 960 × 760 Compatibility run with eight llvmpipe workers switched the seven materials on the same loaded vehicle in ABBA BAAB order. Each block settled for three frames and measured eight. Cab, side, crane and rear draws stayed at 1,515, 1,381, 1,136 and 2,370 respectively. Mean frame times in ms changed from 136.90 to 121.93, 101.97 to 109.65, 119.58 to 107.50 and 167.78 to 165.99. The side view slowed and the machine had concurrent CPU load. No FPS gain is established.

## Satin tank paint

The blue [Clean S sewer cleaning truck](https://www.clean-s.jp/car/) informed the tone of the painted tank. In the [studio comparison](../verification/vacuum-satin.jpg), the previous finish is on the left. The barrel and both ends now share a satin blue finish with roughness 0.54 and no additional clearcoat. The rim, door hardware and inner lining keep their separate finishes. The metal still lacks local wear around fittings. Material and provisional overall scores rise from 55 to 60.

Using the crop bounds from the enamel review above, pixels with any channel at 255 fell from 23,782 to 2,209 on the rear and from 25,243 to 238 on the side. The counts include nearby hardware. Near-white counts held at 2,105 and 230 respectively. The intermediate lighter blue left 19,282 clipped pixels on the side in a slightly different camera position.

[Day and night city views](../verification/vacuum-satin-city.jpg) retain the separate straps and side pipe. All six vacuum tests and the menu drive passed. Two isolated 960 × 760 Linux llvmpipe comparisons used four moving views, five settling frames and twelve measured frames per block. ABBA BAAB throughput rose from 20.48 to 21.35 FPS and BAAB ABBA from 23.38 to 25.05 FPS. Each finish had 192 frames per run. All eight final RGB frames matched their repeats. Close-up mean time rose slightly in the reverse run (52.41 to 52.78 ms). These results cover the fixture only.

## Marking carriage fork

The [striping machine reference](https://en.hardmanuh.cz/linelazer-iv-3900/) shows the relationship between the side spray equipment and rolling support. The twin fork is an original fit to the existing gauge wheel. In the [comparison](../verification/marker-fork.jpg), the previous single block on the left extended 51.5 mm into the tyre width and ended 50 mm above the axle. The two steel cheeks on the right reach the hub through brass pins. A bridge joins the cheeks to the yellow shield. The nozzles have separate collars.

The assembly check clips every fixed carriage triangle against the tyre cylinder with a 5 mm margin. The nozzle remains the job origin and the gauge wheel retains its independent rolling pivot. Cold and cached builds matched. Detail rises to 70. The plain deck and sharp supply bends still limit material and likeness, leaving the provisional minimum at 55.

Pinned Linux Compatibility on llvmpipe with eight workers, 960 × 760, ABBA BAAB, four settling and eight timed frames per block. In sheet order draw calls changed from 501 to 495, 139 to 133, 134 to 128 and 479 to 470. Mean frame times in ms changed from 76.88 to 75.97, 43.97 to 48.83, 36.95 to 37.92 and 58.78 to 57.29. The full model gained 576 base triangles. No overall FPS gain was established.

[Level asphalt views](../verification/marker-fork-road.jpg) show the wheel on the road. At truck position (−218, −0.02, 2.35) the gauge tyre can still sink into the raised sidewalk because the carriage follows the chassis. The crosswalk, centerline and parking jobs passed at a 40 cm offset. The picture-menu drive passed.

## Marking carriage curb contact

[Before and after at the same city cameras](../verification/marker-curb.jpg). With the truck at (−218, −0.02, 2.35) and zero yaw, the outboard wheel crosses onto a surface 85 mm higher than the chassis road. Its hub now rises from 90 to 175 mm above world zero, leaving the 110 mm radius tyre on the sidewalk. The slide, spray nozzle and fork move together inside a taller guide housing. The [fork reference](#marking-carriage-fork) informed the layout. Travel is a gameplay approximation.

The driven truck samples one height beneath the rest axle after bridge alignment. Lift is capped at 180 mm and resets in the air. This covers raised surfaces at the hub center, without simulating the leading edge of the tyre, downward suspension or parked vehicles. The road marking regression visits asphalt, the curb twice and asphalt again. Contact stayed within 1 mm and the local paint guide stayed within 0.1 mm horizontally. Crosswalk, centerline and parking jobs, cold and cached assemblies and the filtered gallery drive passed on pinned Linux Godot NG. No FPS or rating change claimed.

## Parked marking truck

[Driving, parked and re-entered](../verification/marker-parked.jpg) in the playable city. Before this follow-up, getting out at (−218, −0.02, 2.35) dropped the hub from 175 mm to 90 mm above world zero. All three states now give (−216.18, 0.175, 6.09). The parked copy samples the surface when placed or returned to the depot. There is no parked per-frame update.

The road marking test switches seats at the curb and on level asphalt, checks the visible axle within 1 mm and completes the three painting jobs. Fleet parking passed. A separate pinned Linux headless check cleared traffic, saved at x = −218, reset slide height and resumed through menu mode. Slide heights were 660, 745 and 745 mm at z = 0, 1.4 and 2.35 respectively, matching the saved poses before another drive tick. The existing 180 mm upward travel limit still applies.

## Marking pressure gauges

[Same cameras, previous left and revised right](../verification/marker-dials.jpg). The [Bourdon dial reference](https://ancor.com.my/Pressure-Gauges.php) informed the pale face, steel rim and black scale. Each gauge has nine long divisions and sixteen subdivisions on a 270 degree arc. Shared flat marks replace seven cylindrical bars per gauge. The bezels and faces now have 24 sides. Lower grips near the middle leave the dials clearer from the seat. The pointers remain static and the scales have no numeric calibration. Detail stays at 70 pending work on the plumbing.

The complete fixture dropped from 111,874 to 111,718 triangles with unchanged draw counts across four cameras. Cold and cached assembly checks and all three road marking tasks passed on pinned Godot NG 26443087b.

Two Linux llvmpipe runs reversed the order of four eight-frame blocks per variant per view. Mean frame times in ms (old to new) were 56.8 to 63.2 and 57.7 to 58.3 head-on, 43.9 to 50.9 and 28.2 to 28.8 oblique, 62.6 to 62.5 and 58.1 to 58.1 above the controls, 66.2 to 66.0 and 48.3 to 52.7 wide. Close-ups were slower. This is a visual change with no demonstrated FPS gain.

### Pump inlet

[Comparison with the previous truck on the left](../verification/pump-inlet.jpg). The intake now has flared cheeks, protective edge caps and two transverse supports under the eleven bars. The bar ends seat 15 mm into each lip. The darker metal separates the hopper from the white carrier. The [boom pump hopper reference](https://www.forconstructionpros.com/concrete/equipment-products/concrete-pumps/press-release/10863724/putzmeister-america-putzmeister-america-inc-introduces-upgrades-to-entire-boom-pump-line) is illustrative. The simplified basin still lacks the discharge mechanism and the truck remains at 55/100.

Pinned Linux Compatibility on llvmpipe, alternating old and new assemblies in four eight-frame samples per variant per view. Draw counts remained 836, 249, 147 and 854. Mean frame times in ms changed from 44.31 to 50.25, 33.59 to 36.95, 25.62 to 28.78 and 36.07 to 36.92. The four extra boxes add 48 visible mesh triangles. The audit also counted their 48 hidden source triangles. Close-ups regressed even after dropping the streaky texture. The assisted work test passed with 301 flow frames and log delivery.

Two identical trucks gave different timings despite pixel-identical close-ups. The follow-up swapped only the batched inlet mesh on one truck. Eight blocks of eight frames per variant averaged 42.48 to 46.14, 29.95 to 30.73, 34.07 to 36.31 and 42.48 to 41.73 ms. Per-vertex lighting and bars-first submission still lost all three close-ups and were discarded. A moving rear camera swept across the stationary truck at 12 m radius and 5 m height. Four 96-frame passes per variant in ABBA BAAB order averaged 34.59 to 33.58 ms. Individual passes varied from 28.63 to 39.12 ms. This supports keeping the visual change at driving distance without claiming an FPS improvement in gameplay.

### Rear jack clearance

[Before and after](../verification/pump-outriggers.jpg). The pump support beams ran through the last tyres. Moving the pair aft by 0.76 m puts the complete jacks behind the splash flaps. The [rear support examples](https://schwing-stetter.com/de_en/technology/outriggers/rear-outriggers.html) informed the placement, with the game's existing horizontal stroke retained. Material and likeness still limit the score to 55.

Each moving housing carries one mesh for six red stripes. The pump, lift and timber trucks reuse the two handed meshes within each builder. The assisted work test checks both pads against the rear guard bounds over 150 deployment and 150 retraction steps. It also checks the six boxes per marker and all four supports. Bucket truck jobs and fixed parts passed.

Pinned Linux Compatibility on llvmpipe recorded 143 to 123, 432 to 384, 145 to 125 and 815 to 745 draws in the four paired views. A 12 m moving camera sweep swapped only supports and receivers on the same carrier. Four 96-frame blocks per variant in each order averaged 23.55 to 23.27 ms and 30.21 to 30.50 ms. An overlapping run with other tests was excluded. Draws decreased without a repeatable frame rate change.

### Parked timber supports

[Old and revised parked poses](../verification/timber-supports.jpg). The unoccupied truck used to extend both supports into the parking area until the player selected it. Construction and crane control now share the driving pose. Pad bottoms are 23 cm above the road and centres are 1.12 m from the centreline. The working pose retains 1.47 m reach and ground contact. [Timber carrier gallery](https://www.riedler.com/fahrzeuge/rungenfahrzeuge/aufbauten/galerie-ohne-plateau) for comparison. Dimensions follow the existing game crane. No material or likeness score change.

A separate trial grouped the headboard, four bunks and eight stakes into two surfaces. The same truck with stowed supports alternated between its original rack and the combined rack during four 96-frame camera sweeps per variant per run. Mean frame time increased from 25.14 to 28.04 ms and from 40.04 to 43.46 ms with reversed order on Linux llvmpipe. The rack change was discarded.

## Paint vessels

[Matched views, previous left and revised right](../verification/marker-enamel.jpg). Compare the [carrier references](#road-marking-platform) and [Transline paint equipment](https://translineinc.com/products/pavement-marking-equipment/intermediate-paint-stripers/airless-line-striper-ch200at/) for separation of painted vessels and fittings. Lower albedo and a rougher enamel restore the cylinder shading under strong light. The dials share this enamel. Full-frame pixels at maximum 8-bit luminance fell from 247,227 to 1,461 in the first view and 329,555 to 1,346 over the lid. Material rises to 60. Likeness remains 55 given the simplified plumbing and generic cab.

Pinned Godot NG 26443087b on Linux llvmpipe, 960 × 760. Two separate truck instances showed consistently slower candidate timings even after reverting all geometry changes. Switching just the material values on one truck reproduced the clipping counts exactly. Four blocks of eight timed frames per finish per view gave mean milliseconds of 31.15 → 31.05, 44.53 → 46.28, 24.21 → 24.23 and 41.72 → 40.31. No consistent speedup. Draws stayed at 137, 473, 81 and 625. Retained 24 sides and 111,718 fixture triangles. Rejected separate enamel with extra draws and 28/36-sided trials with inconclusive cost. Cold and cached assembly checks and three marking jobs passed.

## Paint feed

[Matched views](../verification/marking-feed.jpg) show the former hose on the left. Compare the [LineLazer hose routing](https://en.hardmanuh.cz/linelazer-iv-3900/) for flexible bends and the [truck references](#road-marking-platform) for the overall layout. The smaller striper informs hose shape only. The original crossed cylinders left a flat end exposed at the gland. Two 105 mm radius bends now connect the header collar to the deck gland. The operator station stays on the opposite side. The hose has continuous longitudinal UVs. Buried caps under the tanks, lid seals, lids and instrument faces were removed. The fixture drops from 111,718 to 111,542 triangles and retains five platform surfaces. The generic cab and simplified spray head still limit reference likeness to 55.

Pinned Linux Godot NG 26443087b, Compatibility, llvmpipe at 960 × 760. The rejected four-step version kept the triangle count unchanged. Swapped platform meshes on one visible truck in ABBA BAAB order. Four blocks of eight timed frames per mesh and view after four warmup frames per block. Mean ms per frame at the header, gland, side and rear were 55.02 → 57.33, 55.36 → 59.64, 64.53 → 63.68 and 65.69 → 66.23. Draws stayed at 575, 535, 589 and 603 respectively. The extreme close-ups cost more in this software run.

Moving comparison with a single truck, same order, 32 frames per block at 27 mm lateral steps. The first version cost 53.18 → 54.20 ms at the side and 38.66 → 40.22 ms behind. The final three-step bends and cap removal gave 50.81 → 50.62 and 39.91 → 39.17 ms against the original in a fresh run. The two end frames retained 596 and 627 draws. These small differences do not establish an FPS improvement. Cold and cached assembly checks and the crosswalk, centerline and parking jobs passed.

## Spray carriage lead

[Matched views](../verification/marking-slide-hose.jpg) from the front, below the slide, beside the tyre and under the chassis. Left is the old straight shaft. Right is the curved lead at 0, 85, 180 and 0 mm lift respectively. See [RoadLazer truck equipment](https://www.forconstructionpros.com/pavement-maintenance/maintenance/striping/product/10086689/graco-inc-roadlazer-truckmounted-airless-striping-system) for the application and the [LineLazer reference](#paint-feed) for the hose shape. The truck remains a composite design.

The old inlet travelled with the slide. A single curved mesh now keeps the inlet inside the supply pipe. The outlet follows the carriage. Only the transform changes with lift. This approximates the bend and permits slight stretching. The regression measures both ring centres to within 1 mm and checks hose vertices against the shield height and mudguard limit at 181 lift positions. Parked and driven checks, all three paint jobs and cold versus cached assembly checks passed. This does not certify full mesh collision clearance.

Pinned Linux Godot NG 26443087b on llvmpipe Compatibility at 960 × 760. The complete fixture stayed at 111,542 triangles. Draws stayed at 84, 155, 90 and 84. Four blocks of eight timed frames per version per view in ABBA BAAB order gave 27.97 → 26.33, 40.79 → 40.51, 26.95 → 24.66 and 24.94 → 25.10 ms. Separate truck instances and short samples limit interpretation. No general FPS or score change claimed.

## Spray guns

[Before and after](../verification/marker-guns.jpg). The [RoadLazer gun photograph](https://spraywell.com/graco-238377-single-acting-paint-spray-gun-for-roadlazer-roadpak/) informed the stepped body, hex fitting and split guard. The two forward guns share the existing steel, brass, rubber and safety yellow surfaces. The rear pair retain their broader shapes. The active paint job still uses one forward outlet. A plain pivot keeps the original mission coordinates while both gun meshes are now part of the cached carriage. The regression checks the pivot, the stream attachment and the outlet height. Cold and cached assemblies, tyre clearance, crosswalk, centerline and parking jobs passed on pinned Linux Godot NG 26443087b.

The fixture fell from 111,542 to 111,534 triangles. At 960 × 760 in Compatibility on llvmpipe the four fixed views fell from 65/74/120/90 to 63/72/118/88 draws. Alternating separate trucks in ABBA BAAB order with four warmup and eight timed frames per block gave mean frame times of 16.72 → 14.43, 21.05 → 21.28, 57.29 → 59.13 and 22.92 → 24.95 ms respectively.

[Spray alignment](../verification/marker-stream.jpg). The milling checkpoint scenario resumed from a partial cut and the truck painted the full eight metres. A second comparison on a single truck swapped carriage meshes and toggled the old cylinder while the same stream ran. With 16 timed frames per block and a lateral step of 5 mm the close-ups took 16.96 → 17.24, 17.80 → 19.80, 47.19 → 47.85 and 15.43 → 15.97 ms. All four moving macro views were slower. Use a separate comparison at driving distances for the in-game cost.

At driving distances with 55 mm lateral steps, the same comparison gave 27.90 → 29.32, 31.73 → 31.88, 37.75 → 39.84 and 35.66 → 34.91 ms. Reversing the order and repeating the path twice per block gave 32.43 → 31.75, 38.36 → 38.30, 37.53 → 35.38 and 35.49 → 36.07 ms. End-frame draws consistently fell from 107/406/471/590 to 105/404/468/587. Timing direction changed in every view. No FPS gain established. The generic cab and rear applicators still limit overall likeness to 55.

## Concrete pump outlet

[Before and after](../verification/pump-outlet.jpg). The [boom-end hose photograph](https://www.betonpompmaterialen.com/en/products/concrete-pump-materials/concrete-pump-hoses/boom-end-hose-4-5.html) shows the reinforced inlet and open rubber outlet. The previous solid end discharged a square column. The revised 1.25 m hose has a 110 mm bore, a bevel at the lip and a thicker wall near the swivel. Its round stream narrows from 100 to 92 mm. These are game dimensions. The flow is still a geometric approximation without fluid simulation.

The inspection fixture used angled light below the outlet for the first view. On pinned Linux Compatibility, Godot NG 26443087b, 960 × 760, llvmpipe, alternating the two assemblies in ABBA BAAB order with four warmup frames and eight timed frames per block gave 7.17 → 6.91, 9.78 → 9.43, 5.61 → 5.91 and 7.06 → 7.16 ms per frame. Draws held at 51, 88, 9 and 83. Removing buried saddle caps kept the layer-enabled truck at 96,246 source triangles. The separate stream adds 24 triangles while pouring. No FPS gain established.

[City inspection](../verification/pump-pour-city.jpg) at 44.7% fill with the truck placed at the pour pad. The separate seed 2 driving scenario reached the pad in traffic, completed the pour and folded the boom with one receipt and 20 coins. Assisted jobs verified the stream met both the outlet and slab within 1 mm for 301 flow frames. Cold and cached assemblies matched. The remaining generic cabinet finishes and boom silhouette keep the overall estimate at 55.

## Pump lift ram

[Matched views](../verification/pump-ram.jpg) show the old assembly on the left and the revised one on the right, folded, partway up, extended and at negative trim. Compare the contrasting painted barrel and bright sliding rod on this [cross-tube cylinder](https://premium-supply.com/products/pcc2512-orb-hydraulic-cylinder) and the [operating boom](#pump-swivel-joints). Dimensions are fitted to the game pivots. The previous barrel stretched from 776 to 910 mm during deployment and reached 966 mm with trim. The replacement barrel is 980 mm long and the rod is 780 mm long. At maximum extension 202 mm of rod remain inside. The end caps of the buried rod are omitted. The assembly uses 96,198 layer-enabled source triangles, down 48.

The assisted work scenario checked the two pins, overlap and rigid part lengths across 300 steps and both trim extremes. Concrete flowed for 301 frames and the log delivery passed. The seed 2 pump trip completed with one receipt and 20 coins. A Linux headless test alternated 16,000 changing poses per block in ABBA BAAB order. Advancing the rig through progress 0.300 to 0.618 in steps of 0.002 averaged 2.437 → 1.792 microseconds per call. This excludes rendering and full scene updates.

Pinned Linux Godot NG 26443087b, Compatibility, llvmpipe at 960 × 760. Draw counts remained 118, 116, 110 and 175. Separate truck instances gave slower candidate means in all four views. Switching the meshes, materials and transforms on one truck in BAAB ABBA order with four warmup frames and 16 measured frames per block gave 20.84 → 20.19, 13.91 → 14.01, 20.13 → 11.96 and 21.36 → 29.52 ms. High variation prevents an FPS conclusion. Overall rating remains 55 given the simplified cabinet and boom.

## Pump cabinet

[Original left and revision right](../verification/pump-cabinet.jpg) show the vents, both sides and a dim view. Compare the [folded truck](https://commons.wikimedia.org/wiki/File:Sany_concrete_pump_trucks1.jpg) and [truck toolbox hardware](https://www.cpopowertools.com/delta-1-301000-aluminum-single-lid-deep-full-size-crossover-truck-box--bright-/dtbn1-301000.html). The four doors have darker enamel and angled paddle pulls. Forward+ adds fine-grain normal and roughness maps. The five vent hoods per side shade dark backing strips. The openings are simulated. The twenty tape patches retain their spacing and color order on both sides. Replacing solid boxes with film offsets the new geometry. Layer-enabled triangles fell from 96,198 to 96,166. Forward+ retains four surfaces.

Linux Godot NG 26443087b, Compatibility, eight llvmpipe workers, 960 × 760. One truck swapped only the grouped cabinet mesh in ABBA BAAB order. Each static block settled for four frames and timed eight. An initial mapped Compatibility trial matched draw counts at 757, 675, 190 and 879. Mean frame times in image order were 43.41 → 49.57, 41.51 → 45.71, 31.20 → 32.73 and 46.08 → 44.94 ms. The moving trials also averaged 32.01 → 35.65 and 33.04 → 33.88 ms. This motivated sharing shell paint in Compatibility and Mobile.

Final Compatibility draws dropped to 752, 670, 187 and 874. Static times under concurrent load were 64.88 → 70.04, 83.71 → 96.54, 49.22 → 46.06 and 74.09 → 79.18 ms. A 12 m moving camera arc with ten settling frames and 96 timed frames per block averaged 40.73 → 44.01 ms in ABBA BAAB order and 36.31 → 34.38 ms in reverse order. No reliable FPS gain. [Forward+ comparison](../verification/pump-cabinet-forward.jpg) used software Vulkan and retained the same draw counts as its baseline. Mobile and Windows were untested.

Assisted work checked the tape normals and alternating colors, 301 flow frames and log delivery. The seed 2 pump trip reached full fill with one receipt and 20 coins. Cold and warm carrier assemblies matched. The overall estimate stays at 55 because the folded silhouette and finishes elsewhere on the truck still need work.

### Touring canvas

[Earlier and revised roof](../verification/vintage-canvas.jpg) in matching rear, side and full views. The [1912 touring car photograph](https://www.oldcarsweekly.com/features/car-of-the-week-1912-ford-model-t) and the 1913 reference in row 44 guide the period silhouette. The straps, hinge locations and crease spacing are interpretations. Three tapered folds now wrap around the rear bench. Rough charcoal canvas replaces metallic trim. Leather straps, brass snaps and hinge bosses use existing finishes. This is a fixed folded roof.

Godot NG 26443087b on Linux Compatibility, llvmpipe. Direct GLB comparisons returned 349, 134 and 406 draws for both variants. Roof triangles rose from 564 to 1,396. The other 200 meshes retained identical index and attribute payloads. The replacement triangles had nonzero area. No FPS gain claimed.

Fresh scene import and steering_rake passed. In a [daylight drive](../verification/vintage-canvas-drive.jpg) with seed 74 and held throttle, road ID 44 moved 3.899 m over 180 manual steps at 60 Hz. The roof leaves the rear lantern and bench visible. The [overhead replay](#touring-intersection) resolves the apparent traffic overlap. Material and detail estimates rise to 60 and 70. The low tub sides, slab seats and limited driving checks leave overall confidence at 55.

### Touring intersection

Compare the [rear camera](../verification/vintage-canvas-drive.jpg) and [overhead camera](../verification/touring-overhead.jpg) after 180 fixed steps at 60 Hz. Both runs moved the vintage car 3.899 m. The two white vehicles turn past one another with a visible gap.

Run [touring_intersection.gd](../../tests/touring_intersection.gd) with pinned Godot NG 26443087b, headless and fresh XDG paths. At the photographed step, projecting visible MeshInstance3D vertices onto the second vehicle's lateral axis separated the two intervals by 0.602 m. This is a lower bound on separation for the sampled geometry. The projection uses mesh vertices before shader deformation. Across 360 steps, none of 68,400 automated traffic pair checks exceeded 1 mm of footprint overlap. The pair count excludes the player and parked cars. No driving logic changed.

### Touring benches

[Original above and revised below](../verification/touring-seats.jpg). The dark upholstery and curved top line in the [1912 touring car gallery](https://www.schmitt.com/inventory/ds-1912-ford-model-t-touring/) and [Hershey photographs](https://rmsothebys.com/auctions/hf25/lots/r0011-1912-ford-model-t-touring/) guided the bench silhouette. The diamond pattern and spacing are artistic estimates. Both backrests now curve forward at the edges and drop toward the corners. The four upholstered surfaces use recessed folds with vertex shading. The mesh checks found finite normals and nonzero areas across all 10,568 seat triangles. The other 199 mesh payloads matched the previous export. The file grew by 69,764 bytes.

[Axel and Alma](../verification/touring-drivers.jpg) after 180 fixed steps with a fresh Godot NG 26443087b import. Both pairs of boots sat within 2.3 mm of the floor. The touring_intersection test passed all 68,400 traffic comparisons. The benches support both poses in the exterior views. The low sides, simple backs and lack of visible stitching still limit likeness. Provisional S/D/C/M/L/I now 75/75/75/60/65/60. Integration draws on the imported driver views, steering check and intersection replay. Overall 60/100.

Linux Compatibility on llvmpipe with shadows. Alternate original and revised GLBs in ABBA BAAB order. Four warmup and ten measured frames per batch. Mean milliseconds per frame in image order changed from 53.15 to 51.73, 43.30 to 45.04 and 39.23 to 41.12. Draw counts remained 904, 361 and 406. The revised full-car view was slower in this sample. No FPS gain established.

### Touring grille and wheel batches

Baseline dbe8d969. Use the [1913 touring car photograph](https://www.handh.co.uk/auction/lot/lot-14---1913-ford-model-t-tourer/?lot=40009&sd=1) to check the radiator outline and wheel layout. [Original above and revised below](../verification/touring-batches.jpg). Keep all 30 ribs together under the body and twelve spokes together under each of four independent wheel pivots. Use an eight-sided beveled profile with closed ends for each bar. This takes 28 triangles per piece instead of 188. All new faces had positive area and aligned normals. All unrelated indexed geometry and attribute streams matched. The full model fell from 61,189 to 48,709 triangles. Source GLB size fell by 656,612 bytes and the local imported scene by 526,682 bytes.

Fresh pinned Godot NG 26443087b imports, Xvfb Linux Compatibility, llvmpipe with eight workers and directional shadows. Compare original A with candidate B in ABBA BAAB order and reverse the order in a fresh launch. For each orbit, place the camera 2 m above the target at a horizontal radius of 6 m, discard four initial angles, then sample every 10 degrees. Allow one frame to settle and time the next. Four passes per variant give 144 measured frames each. Draw counts include shadows.

Grouping alone reduced average draws from 500 to 323 but produced inconsistent mean frame times. Original versus grouped was 22.73 versus 24.31 ms, then 24.54 versus 23.74 ms in reverse order. Discard that version.

With the simpler profiles, mean frame time fell from 27.80 to 24.29 ms and from 22.92 to 21.07 ms in reverse order. The revised car was faster at 34 and 33 of the 36 angles respectively. The 95th percentile fell from 38.85 to 32.99 ms and from 29.65 to 26.64 ms. This measures an isolated car on a Linux software renderer. City FPS, physical GPU and Windows performance remain unverified.

For the four fixed views, warm up four frames and measure ten frames per batch. Mean milliseconds per frame, 40 frames per version per view per launch. Import LOD selection and culling can change primitive totals.

| View | Draws A / B | Primitives A / B | First A / B | Reverse A / B |
| --- | ---: | ---: | ---: | ---: |
| Radiator | 402 / 268 | 119088 / 98828 | 43.32 / 41.37 | 53.91 / 54.21 |
| Wheel | 244 / 150 | 67540 / 53456 | 23.39 / 21.42 | 31.05 / 28.97 |
| Whole car | 819 / 533 | 199064 / 175518 | 32.38 / 28.55 | 43.87 / 43.81 |
| Distant | 691 / 455 | 98860 / 94446 | 18.58 / 17.16 | 17.68 / 16.44 |

The close radiator showed slightly sharper corners, and its reverse-order timing rose 0.30 ms. The wheel view improved in both runs. The [street turn](../verification/touring-turn.jpg) covered 0.929 m in 45 fixed steps with the cabin wheel turned. All four spoke meshes remained visible at identity transforms under rotating wheel parents. The extended touring_intersection test also passed with 68,400 traffic pair checks. The model score remains 60/100.

## Sweeper cab and hopper

Road ID 43 retains the local rounded roof, deeper windscreen and tapered hopper. Compare the panoramic cab and curved collector with the [CityCat photograph](https://commons.wikimedia.org/wiki/File%3ABucher_CityCat_2020_in_Moscow.JPG) and [Bucher listings](https://www.agropool.ch/de/search/?a=7870&q=bucher). The mirrors and indicators follow the pillars. The stripe and vents follow the taper. The gasket now extends into the hopper and the fixed hinge leaves reach farther into the shell.

[Six matched views](../verification/sweeper-cab-fit.jpg) show main at f1da8963 on the left and the revision on the right. The driver clears the roof. Pinned Linux Compatibility software captures establish appearance only. Street sweeper checks covered gasket and stripe contact, steering and the twelve piles. The pedestrian scenario passed 128 checks and the picture-menu driving scenario passed for the sweeper. Material quality remains the limiting score at 55.

## Sweeper enamel

Compare the white equipment panels in the [City Cat reference](https://www.ricardo.ch/de/a/bucher-city-cat-2020-euro-6-reinigungsmaschine-putzmaschine-1308843936/) and [CityCat equipment listing](https://www.agropool.ch/de/bucher-citycat-2020/a488241/). The cab roof, hopper lid and discharge hatch now have face-plane UVs for roughness at the same density as the triplanar detail normal. The earlier mesh omitted UV1, leaving the roughness map at a single coordinate. A slightly darker off-white and rougher top surfaces preserve more detail in direct sunlight.

[Matched daytime views](../verification/sweeper-enamel.jpg) show 267205d7 on the left and the revised paint on the right. In the 960 × 760 lid capture, the 500 × 480 crop starting at (230, 180) had 211,482 pixels with at least one RGB channel at 255 before and 23,045 after. This is a joint material comparison. It does not isolate the effect of UVs alone.

Pinned 26443087b on Linux Compatibility with llvmpipe reported identical draws in each pair of six views (3160, 884, 1524, 1602, 666, 811). No frame-rate inference follows. The street sweeper scenario checks the UVs against every panel vertex, normal and roughness texture presence, steering, traffic and the twelve piles. Material score rises from 55 to 60. The sunlit hopper side and wheel centres still lose highlight detail.

## Rear bead dispensers

[Four comparisons, original left and revised right](../verification/marker-beads.jpg). The [pneumatic bead gun reference](https://shop.stramat.com/it/9473/kamber-p-90-st-pistola-pneumatica-per-perline) informed the separate valve, nozzle and diffuser. These are simplified fittings with a steel body, rubber seal, brass flats and angled plate. The two rear units are visual only. The front paint origin remains unchanged. The shared cab still limits whole-truck likeness to 55.

On Linux Godot NG 26443087b Compatibility with llvmpipe the complete fixture grew from 109,326 to 109,506 triangles. Four 960 × 760 views kept 391, 60, 122 and 478 draws respectively. Alternating the two builds in ABBA BAAB order with four warmup frames and eight timed frames per block gave mean frame times of 50.00 → 49.66, 25.79 → 24.33, 52.71 → 47.27 and 55.54 → 50.95 ms. These isolated views do not establish a driving FPS gain. Cold and cached carrier assembly, wheel clearance, road marking jobs and milling checkpoint recovery passed.

## Marking truck grille

[Original left and revised right](../verification/marker-grille.jpg). Compare [truck-mounted marking equipment](https://www.eastwardtraffic.com/product/en/Product-20250806-105733.html) and the [cold paint carrier](https://commons.wikimedia.org/wiki/File%3ADY-TMAL_cold_paint_road_marking_truck.jpg). The intake now narrows at its base and four separate bars turn back toward the lamps. The outline is a design approximation. The cab doors, roof and axle proportions still differ from the references. Retain 55 for likeness.

Applying the timber cab deformation added 12,340 fixture triangles with little visible change at driving distance. The grille revision adds 352 including retained source meshes, from 109,506 to 109,858. Draw counts remained 339, 314, 348 and 329. The cab export tool and wheel test now use the same marking carrier builder as the game.

Linux Compatibility on pinned Godot NG 26443087b, llvmpipe at 960 × 760. Alternating separate trucks in ABBA BAAB order with four warmup frames and eight timed frames gave means of 46.50 → 50.83, 35.95 → 37.04, 43.55 → 45.84 and 42.61 → 44.94 ms. Swapping only the combined fixed mesh on one truck in BAAB ABBA order with 16 timed frames gave 44.63 → 41.80, 41.26 → 40.72, 46.32 → 46.01 and 42.25 → 41.23 ms. Timing direction reversed throughout. No reliable FPS change. All eight captures matched after restoring the inherited carrier signature.

The final runs passed 184 steering poses, cached assembly and LOD checks, cab fit, lighting, all three marking tasks and four GLB review exports.

## Generator vents

[Current left, rejected trial right](../verification/marking-vents.jpg). The fourteen bars angled upwards away from the grille. The proposed pressed hoods slope down to a shorter outer lip, following this [sheet metal louvre reference](https://astratekgroup.ru/koordinatno-probivnoj-raskroj-listovogo-metalla-i-plastika). Flat normals prevent a diagonal highlight across each fold. The dark recess still simulates the interior. This change alone leaves the vehicle score at 55.

Each hood uses six triangles with the hidden rear omitted. The assembled mesh count fell from 109,858 to 109,774 triangles. The experimental assembly test checked all fourteen outward slopes on the merged deck and compared fresh and cached assemblies. It passed along with the marking job scenario on Godot NG 26443087b.

Rejected after two comparisons on Linux Compatibility with eight llvmpipe workers at 900 × 720. ABBA BAAB, four settling frames per block. Both runs retained 62, 402, 44 and 122 draws in image order.

| Measured frames per variant per view | Front ms | Upper ms | Lower ms | Opposite side ms |
| --- | --- | --- | --- | --- |
| 32 | 20.51 → 22.47 | 40.68 → 42.55 | 28.51 → 27.55 | 38.52 → 41.22 |
| 96 | 32.57 → 33.49 | 58.45 → 60.40 | 29.73 → 30.29 | 37.07 → 42.77 |

Absolute times varied between runs. The opposite side regressed in both. The cause remains unproven. Next compare a single baked grille surface with a normal map against the original under a moving camera. Keep the existing geometry and tests until the replacement passes.

## Slim generator hoods

[Original left, accepted right](../verification/marking-slim-vents.jpg). Using the stamped louvre reference above, reduce the rejected 55 mm profile to 40 mm and projection from 41 to 35 mm. Retain the tapered ends and downward slope with 84 fewer triangles than the original. The simulated grille interior still limits detail. Overall rating remains 55.

The two earlier builders used separate deck cache keys. To isolate changes further, keep one truck visible and swap only the deck mesh. Move the camera 72 mm and back in each 24-frame measurement after four settling frames. Repeat with both view and variant order reversed. Same Linux Compatibility renderer and resolution as above. Each row gives the mean milliseconds for 96 frames per variant per view.

| Order | Front | Upper | Lower | Opposite side |
| --- | --- | --- | --- | --- |
| ABBA BAAB | 37.71 → 29.90 | 52.54 → 53.39 | 29.88 → 29.91 | 32.00 → 34.69 |
| BAAB ABBA | 35.97 → 34.67 | 50.30 → 53.34 | 31.74 → 31.40 | 40.02 → 36.21 |

Mean across views changed from 38.77 to 37.94 ms with unchanged draw counts. The upper view was slower twice. This isolated trial cannot establish city FPS or Windows performance. The assembly test now checks all fourteen lip positions and outward normals. Fresh and cached assemblies and the road marking job passed on 26443087b.

## Carrier steering wheel

[Original left and revised right](../verification/carrier-wheel.jpg). The original lower shaft met the wheel at an angle of about 28 degrees from its spin axis. A 100 mm upper section now follows the wheel axis down to the lower column. The [two-spoke truck reference](https://www.4statetrucks.com/20-inch-black-2-spoke-black-poly-taft-steering-wheel-kit-with-black-bezel-horn-button-ppr_200996) informed the raised horn pad and slimmer spokes. Retain the game wheel diameter and palm targets. The rim now uses 40 × 10 segments, down from 64 × 32. The spindle, pad and spokes share a single cached mesh. Total geometry fell by 3,196 triangles per truck.

[Actual marking truck driving camera and downward inspection](../verification/carrier-driver-view.jpg). The earlier isolated dashboard close-up suggested an obscured digital speed number. The normal driving camera already cleared it. Preserve the angle and eye position. The far plane was shortened to 25 m for these cab captures, so distant scenery is incomplete. The hub still lacks contrasting trim. No score change.

Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 900 × 720. Moving camera, ABBA BAAB, four settling and twelve measured frames per block on isolated marking trucks. Sheet order mean ms 68.06 → 65.83, 48.20 → 43.66, 32.58 → 31.50 and 63.25 → 64.14. Draw counts remained 426, 377, 95 and 172. One run with concurrent game capture cannot establish a general FPS improvement.

Steering rake checks the shared rim budget and spindle joint on parked and active marking, vacuum, timber, pump, bucket and container trucks. Container jobs checked both drivers' grips. Both fixed-part scenarios and carrier assembly restoration passed.

### Grate clearance

[Before on the left, revised on the right](../verification/pump-grate-fit.jpg). The second view exposed eleven dark tips breaking through the hopper rim. The [pump inlet reference](#pump-inlet) informs the layout. Clearances come from the game mesh. Lowering the bars 5 mm leaves 1.5 mm of cover and keeps contact with both transverse supports. Each end still extends 15 mm into the steel. One open-ended grating replaces eleven boxes, reducing the grouped inlet from 240 to 196 triangles across the same two surfaces. The discharge mechanism remains absent, keeping the score at 55.

Godot NG 26443087b on Linux Compatibility with llvmpipe, one stationary truck with alternating inlets in ABBA BAAB order. Four settling and eight timed frames per block. Mean ms in image order changed from 55.91 to 57.55, 39.29 to 40.98, 31.66 to 33.95 and 46.18 to 40.89. Draw counts remained 723, 225, 125 and 752. No consistent speedup. Cold and cached assemblies matched. The assisted job checked clearance, geometry and 301 concrete flow frames.

## Spray carriage gauge wheel

[In-game comparison](../verification/marker-gauge-wheel.jpg), previous cylinders left and revised wheel right. The [truck-mounted striping system](https://www.lesas.it/traccialinee-vernici-per-segnaletica-orizzontale/42-graco-roadlazer-roadpak.html) shows a compact rolling support beneath the spray assembly. The [pressed steel wheel photograph](https://www.nalburcuk.com/urun/yuk-tasima-dolgu-lastik-teker-celik-sac-jant-200-x-50-mm) informed the rounded shoulders, offset dish and fasteners. The game retains its own 220 mm tyre diameter and 83 mm width. The bearings meet the pins at 48 mm either side of centre.

Both faces share one surface with a smooth tread, hard rim creases and four fasteners per side. The two cylinders used 192 triangles. The full mesh has 864 with native simplifications of 432, 206 and 106 triangles. The clearance test reads raw vertices, avoiding the rounding in Mesh.get_faces(), then checks the original tyre envelope against the fixed hardware with a 5 mm margin. The job test verifies that 110 mm of travel rotates the assembly by one radian and reversing restores the pose.

Review road ID 38 against the [original paint carrier](https://commons.wikimedia.org/wiki/File%3ADY-TMAL_cold_paint_road_marking_truck.jpg) and the equipment photographs above. The original gaps in perimeter boards, work rails and hose connections have been addressed. The rear assembly now reads as a supported pair of applicators with separate paint and bead delivery. Raise provisional likeness from 55 to 60 for the combined changes. The generic cab, rigid supply bends and simplified carriage controls limit closer matching. Overall 60/100.

Pinned Godot NG 26443087b on Linux Compatibility with llvmpipe and directional shadows. Six moving views in BAAB ABBA order with four warmup frames and eight timed frames per block. Median block times in ms/frame and total draws include shadow passes.

| View | Draws | Median ms/frame |
|---|---:|---:|
| Outer face | 126 → 124 | 58.79 → 69.60 |
| Inner face | 12 → 10 | 41.77 → 38.98 |
| Shoulder | 505 → 503 | 67.46 → 61.07 |
| Carriage | 444 → 442 | 64.73 → 63.01 |
| Rear quarter | 555 → 551 | 45.23 → 42.21 |
| Distant | 502 → 498 | 32.86 → 32.45 |

The outer close-up was slower. These timings do not establish an overall FPS improvement or Windows performance.

Fresh and cached assembly, shared wheels, curb contact, seat changes and all three painting jobs passed. The four in-game pairs used 2–3 fewer draws each and 672 additional visible primitives at close range.

## Pump slew bearing

[Folded and deployed comparisons](../verification/pump-bearing.jpg), previous left and revised right. The [slewing ring assembly photograph](https://www.slew-bearing.com/amp/Concrete-Mixing-Pump-Truck-Used-Slewing-Ring-Bearing-id3953552.html) informed the stepped shoulder and recessed joint. The game uses a solid turntable cover. It omits individual gear teeth and race fasteners.

The old 260 mm cylinder at 1.41 m started 25 mm above the deck. A flared mounting skirt now seats 2 mm into the 1.255 m deck surface. The lower face is concealed and omitted. The top remains at 1.54 m. The rotating metal assembly keeps the same bracket and pin transforms. The test checks the merged skirt around its circumference before deployment and at 0.14 radians of slew. The open folded stack still limits the provisional score to 55/100.

On pinned Godot NG 26443087b the assisted scenario verified 301 frames of flow and log delivery. Seed 2 drove to full fill, paid 20 coins and produced one receipt. Fresh and cached carrier builds matched. All four in-game pairs kept their draw counts and added 264 visible primitives.

Linux Compatibility llvmpipe with directional shadows, four settling frames and eight moving frames per block. Switching whole fixtures in BAAB ABBA order slowed three close-ups and improved the whole truck. Swapping only the merged base on one truck in ABBA BAAB order twice reversed that pattern. Median block times were 27.92 → 27.64, 33.24 → 31.81, 47.70 → 44.62 and 60.74 → 65.68 ms. Draws stayed at 108, 108, 455 and 680. No consistent FPS change established.

## Pump transport fold

[Before and after in the studio, on the work pad and in the parking yard](../verification/pump-transport-fold.jpg). Compare the [folded road truck](https://commons.wikimedia.org/wiki/File:LKW_mit_Betonpumpe-zusammengefaltet.JPG) and [Z-fold boom](https://dyconcretepumps.com/concrete-pumps/boom-pumps/38x-5zr/). The reference machines have a compact transport stack with parallel members. This interpretation keeps four sections, the existing boom lengths and the playable delivery position. The stills use scripted poses at 0, 0, 68 and 100 percent deployment.

Alternating box sections run on opposite ends of shared cross-pins. The delivery pipes run between them at 200 and 380 mm from centre. Each transverse coupling accepts both lines. The final hub extends to the last beam and the hose returns to the original 200 mm offset. Fine normal and roughness maps break up the red enamel. The uppermost folded joint centre dropped from 3.323 to 2.876 m above the vehicle origin. The fully deployed hose pivot remained at (0.20, 3.65, 5.39) m in vehicle coordinates.

An initial calculation incorrectly assumed the hinge rotations wrapped at π. A 1,001-pose Godot comparison showed that the original rig retained its full angles. The deployment controller is unchanged. The new regression checks conservative beam clearances during 300 extension and retraction steps, the cabinet corner when folded and the deployed outlet. Pipe and hose ends meet their respective coupling axes within 1 mm over 640 frames. The assisted scenario recorded 301 flow frames and passed log delivery. The seed 2 drive filled the target and earned 20 coins with one receipt. Fresh and cached assemblies matched.

The isolated comparison used pinned Godot NG 26443087b on Linux Compatibility with llvmpipe and shadows. Both turrets shared one visible truck. Each moving camera used ABBA BAAB order with four warmup frames and eight timed frames per block. Side, overhead, opening and extended median ms/frame were 50.37 → 43.28, 67.87 → 68.76, 54.07 → 52.29 and 49.45 → 49.45. Draws stayed at 463, 392 and 561 in the three static poses and changed from 457 to 459 during opening. These mixed results do not establish an overall FPS improvement.

Raise the provisional material and likeness bands to 60. The four-section silhouette and metal connections are clearer, while the simple box profiles, exposed pins and missing secondary hydraulic lines limit the match. Overall 60/100.

### Ladder truck attachment review

The [Stockholm delivery](https://www.magirusgroup.com/de/en/serving-heroes/deliveries/detail/delivery/fifth-of-six-m32l-as-for-stockholm-04-2024/) shows a compact rescue cage ahead of the cab. The [earlier Stockholm pair](https://www.magirusgroup.com/de/en/serving-heroes/deliveries/detail/delivery/two-turntable-ladders-for-stockholm-06-2017/) provides another view of the articulated ladder. These are visual references. The 112 plate belongs to the game. The mechanical clearances below come from the game model.

[Seven matched views](../verification/ladder-contacts.jpg) compare the old model on the left with the new one on the right. [Basket close-ups](../verification/ladder-number.jpg) show the lettering fix on the fitted truck at rest and during the café rescue.

The [geometry audit](../test-reviews/ladder-station.md#blender-geometry-audit) grouped connected pieces under a representative name. Five groups were named after tyres. The nearest body panel or liner needs running clearance, so the tyre positions, diameters and treads stayed unchanged. Each wheel now has a stepped drum on the inboard face of each of the six rims. The new inner face lies 922 mm from the vehicle centreline and the axle extends to 950 mm. The existing rotating rim carries the drum. The driven test checks the inboard and outboard span on every wheel.

The other six reports covered the grille, windscreen seal, two shaft groups and two sets of chevrons. The grille perimeter now sits against its recess, the gasket reaches the pillars and the shaft ends reach the yokes. A 5.5 mm edge bridges the 4.5 mm gap behind the red and white basket markings. The fitted shell hid the 112 digits and the stock ladder left them at the transport position. The number now follows the same level basket as the backing plate.

Re-exporting the unmodified Blender master and sharing identical meshes reproduced the baseline GLB byte for byte. Only 13 of the 938 mesh nodes changed in the final export. Materials stayed identical. The initial separate drum geometry failed the closed-shell test. The final connected profile passed at all five tested detail levels, retaining 814 culled and 132 double-sided surfaces. Full-detail geometry rose from 153,190 to 154,782 triangles including instances. The register counts shared meshes once. File size rose by 40,256 bytes.

Both the Blender 5.3.1 master and reimported GLB passed the same 2 mm contact and 1 mm coplanar checks with no skips or reported gaps. Warnings remain, including duplicate vertices and overlapping UVs, 950 on the source and 977 on the export. Khronos reported zero errors and warnings. Modelled detail rises from 70 to 75. Material response and class likeness remain at 60, particularly the simplified metal and [shorter body](vehicle-dimensions.md). Overall 60/100.

Seven scenarios passed on each Linux Godot NG build (`26443087b` and `84f437b4b`). They covered finishes, lockers, closed surfaces, driving and parking, parked detail levels and the rescue with both the original and fitted bodies. In seven paired 960 × 760 Linux Compatibility views, five draw counts held steady, including 946 in the wide front view. Two close-ups added one draw each. This check measured geometry and draw counts only.
