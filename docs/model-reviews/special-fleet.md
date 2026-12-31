# Gallery slots 67–73

[Excavator, tram and boat](../verification/special-fleet-0.jpg) and [four workplace machines](../verification/special-fleet-1.jpg) use isolated orthographic views of the assembled game meshes, including instanced crawler belts. The captures preserve the parked poses and material overrides, with a neutral background and inspection lighting. The crane includes its work area. These views cannot establish driver animation quality or night visibility.

| Slot | Reference | Assessment |
| --- | --- | --- |
| 67 | [Tracked excavator](<https://commons.wikimedia.org/wiki/File%3AVolvo_EC220DL.jpg>) | Convincing segmented belts, hydraulic routing, cab grille and service doors. The dark counterweight loses separation from the arm. The photograph shows a different paint split. |
| 68 | [Sickla Udde tram](<https://commons.wikimedia.org/wiki/File%3AA35B_474_Provk%C3%B6rning_Sickla_Udde.jpg>) | Three sections, blue skirt and wide windows convey the [tram in service](<https://commons.wikimedia.org/wiki/File%3ATv%C3%A4rbanan_Sthlm_01_Hammarby_Sj%C3%B6stad_2019_DSCN6104.jpg>). The cab ends look square and the roof equipment is sparse. Station signs and passenger movement need separate review. |
| 69 | [Outboard boat](<https://commons.wikimedia.org/wiki/File%3ACentury_2400_CC.jpg>) | The rail and white hull read clearly. The reference has a canopy and a different seat plan. Broad unbroken white surfaces flatten the console, outboard and bow. |
| 70 | [Combine harvester](<https://commons.wikimedia.org/wiki/File%3AJohnDeereCombine9660STS.jpg>) | Good reel, ladder and contrasting tyre sizes. Different paint scheme and grain tank shape. The open tank panels have sharp corners and the sides need more surface variation. |
| 71 | [Mobile crane](<https://commons.wikimedia.org/wiki/File%3AEmpting_Liebherr_Mobilkran.jpg>) | The telescoping stages, hook and stabilisers are identifiable. The cab glazing reads as a single black band and the carrier deck lacks service equipment. The photo shows a larger folded crane. |
| 72 | [Warehouse forklift](<https://commons.wikimedia.org/wiki/File%3AForklift.jpeg>) | Mast channels, chain and overhead bars are clear. The exposed operator area and counterweight are simple compared with the warehouse photograph. |
| 73 | [Ice resurfacer](<https://commons.wikimedia.org/wiki/File%3AZamboni.jpg>) | Rounded tank, lid ribs and trailing conditioner suit the machine. The colour is a design choice. Dark wheel centres and seat controls lose contrast. |

## Excavator signals

The first inspection omitted the instanced belts. Both revised angles include them. Four lamps previously placed from overall bounds now mount on the fixed cross carriage. The gravel job checks both directions, the four corners of each lens against imported triangles, track pin clearance and separation from the cab turntable. The excavator and tipper completed their linked jobs for 25 coins. The Linux gallery drive passed all 77 road vehicles and three special launches.

## Coverage

Run `python3 tools/check_gallery_ratings.py` from the project root to verify slot order, labels, stable identities, minima, gaps and indexed ratings. The checker reports the current score ranges and counts at the minimum for each group. It also compares the [mesh register](../ModelRegister.md) with tracked source files. Visual quality still needs manual review. Separate buildings, people, props and variants remain under review.

## Motorboat console and engine cover

The Century 2400 CC reference in row 69 shows a pale hull, contrasting trim and a separate outboard. The game keeps its open seating layout. The navy skirt and narrow blue line on the swivel cover echo the existing waterline stripe. The forward console has a shaded inspection hatch with a recessed seal and metal latch. It has no physical depth or opening animation. The hatch and color layout are design choices. Broad sunlit seat backs still lose detail.

A rejected experiment merged 42 fittings into two surfaces. The daytime overview dropped from 838 to 758 draws, but seven of eight views took longer, the merged meshes lost their imported levels of detail and an ordered triangle comparison failed. The final model retains the original meshes and limits 14 gauge ticks and 16 screw heads to 12 m with a 1 m margin. Rails, steering, needles and swivel movement remain independent.

[Berth comparison](../verification/motorboat-berth.jpg) shows original left and revised right, day then cycling light (mode 2). Paused city, Linux Godot NG 26443087b Compatibility, eight llvmpipe workers, 960 × 760 before cropping. Each camera ran original, revised, revised, original with four settling and twelve measured frames per block. The overview looks from offset (10,6,13) with 40° vertical field of view. The close-ups use the same camera transforms within each pair.

| View | Original draws | Revised draws | Original ms/frame | Revised ms/frame |
| --- | ---: | ---: | ---: | ---: |
| Overview day | 512 | 452 | 22.48 | 22.30 |
| Engine day | 864 | 812 | 70.04 | 60.15 |
| Helm day | 1507 | 1449 | 73.69 | 78.76 |
| Hatch day | 1704 | 1678 | 38.77 | 40.90 |
| Overview cycle | 733 | 673 | 47.33 | 46.33 |
| Engine cycle | 678 | 648 | 81.09 | 80.60 |
| Helm cycle | 1225 | 1199 | 83.06 | 82.98 |
| Hatch cycle | 2187 | 2161 | 76.47 | 79.55 |

The 30 small fittings no longer cast individual shadows. All repeat captures within each state matched. The final run used dummy audio. Cycle lighting differed between runs, so compare only within each pair. Draws fell in every view. Both hatch views and the daylight helm took longer. No general frame rate gain established. Both player profiles passed the helm fit check. Material rises from 45 to 50 for the new surface separation, setting the provisional overall score at **50/100**.

## Mobile crane carrier cab

The mobile crane photo linked in row 71 shows a broad glazed carrier cab below the rotating machinery. The revised lower cab has open window frames, three tinted panes, a dashboard and two seat backs with head restraints. The seating layout is an estimate. The upper operator station retains its original sightlines. Dark trim and yellow panels are grouped separately from the glass. The inspection test checks the three transparent panes and two opaque batches. Crane pickup, operator view, swing clearance, drop and saved completion passed.

[Matched site views](../verification/crane-carrier-cab.jpg) show original left and revised right. Linux Godot NG 26443087b Compatibility, llvmpipe eight workers, 960 × 760 before cropping. Each paused view used original, revised, revised, original with four settling and twelve timed frames per block. The comparison restores the original seven solid cab meshes in the same scene. A first pass allocated 25 separate draws per fully visible cab pass because each box received a unique material instance. Grouping by paint color retained five surfaces.

| View | Original draws | Revised draws | Original ms/frame | Revised ms/frame |
| --- | ---: | ---: | ---: | ---: |
| Front quarter day | 5800 | 5790 | 61.03 | 61.61 |
| Side day | 5720 | 5712 | 44.87 | 46.34 |
| Front day | 2914 | 2907 | 28.76 | 29.43 |
| Front quarter cycle | 12592 | 12582 | 87.81 | 86.95 |

Repeated captures matched within each state. Draw counts fell throughout. The glass and interior cost time in all three daylight views. The small cycle-mode gain is within run variation. Material rises from 45 to 50 for visible glazing and separate paint response. Overall **50/100**. The squared seat silhouettes and missing lower steering column remain visible.

## Crane axle draw comparison

The parked carrier uses nine shared meshes for 64 fixed cylinders across four axles. All eight road tyres remain individually addressable. The larger group bounds trade fine culling for fewer draws. The model score stays unchanged.

[Original left, revised right](../verification/crane-axles.jpg). The paused site used the original wheel builder from 2b9cc9f4 for the 64 control pieces. Each camera alternated revised, original, original, revised then the inverse order. Four settling frames preceded each twelve-frame block. All eight full 960 × 760 captures matched pixel for pixel per camera. Linux Godot NG 26443087b Compatibility with eight llvmpipe workers.

| View | Original draws | Revised draws | Original primitives | Revised primitives | Original ms/frame | Revised ms/frame |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Front quarter day | 5790 | 5665 | 776662 | 780502 | 61.56 | 60.75 |
| Side day | 5712 | 5623 | 467772 | 475068 | 54.07 | 56.24 |
| Front day | 2907 | 2790 | 211742 | 216350 | 32.85 | 31.17 |
| Front quarter cycle | 11129 | 11019 | 1502569 | 1504201 | 93.20 | 94.32 |

Draws fell in all views. Side and cycle-mode timings regressed. Neither a whole-game improvement nor full recovery of the previous cab cost is established. The comparison harness reported three orphan objects on exit. The second crane built only its wheels, leaving its turret, hook and boom marker unattached.
The full crane test passed with and without graphics and had no orphan warnings. The graphical run also checked axle orientations and wheel centers because the headless dummy renderer returns identity transforms.

## Crane stabilizer draw comparison

The four stabilizers share one mesh with four surfaces for 68 rigid parts. Each retains two cassette bolts, two carry handles, four mounts, one jack, one piston gland, one collar, one keeper pin, two washers and three angled warning stripes. Ground pads still fit the local surface individually. The collision beams, foot meshes, hoses and jack housings remain independent. No change to the visual score.

Compared against the original parts from 6f6e221b in the same paused construction site. Linux, Godot NG 26443087b, Radeon Raphael, OpenGL Compatibility, 960 × 760, VSync off. Camera and target in local metres for each row below. Alternate original and revised in ABBA BAAB order and reverse the order on a second launch. Each block settled for four frames before timing twelve frames. Times are medians of block averages. Counts include shadow passes.

| View | Camera → target | Draws saved | Extra primitives | Median ms before → after | Changed pixels |
|---|---|---:|---:|---|---:|
| Site | (9,5,-10) → (0,1.1,0) | 128 | 0 | 29.831 → 28.184 | 0 |
| Front left | (-4.4,1,-3.3) → (-3.4,.4,-2.26) | 124 | 3504 | 29.401 → 24.937 | 21 |
| Rear right | (4,1.1,5) → (3.4,.4,3.85) | 126 | 3312 | 20.445 → 17.093 | 68 |
| Night | (-8,3,9) → (0,1,0) | 128 | 0 | 22.156 → 22.312 | 1 |

[Matched views, original left](../verification/crane-stabilizers.jpg). Larger shared bounds submit some extra geometry in close-ups. The front left improved in both runs (31.053 → 24.937 and 26.910 → 25.161 ms). The other three views changed direction between runs. Background load varied. These measurements do not establish city-wide or Windows performance.

An earlier nine-MultiMesh trial matched every pixel but saved only 109–118 draws and slowed both wide daytime runs. Use the four static surfaces for this fixed assembly.

All 10,512 indexed triangle corners matched the original transformed render positions exactly when grouped by albedo and roughness. Use surface_get_arrays on both sides. Comparing get_faces on one side gave an apparent 0.057 mm deviation because Godot NG snaps TriangleMesh positions to a 0.1 mm grid. Reviewed all four views. No missing or displaced parts were visible. The mobile_crane scenario passed headless and on graphical llvmpipe, including the per-foot triangle counts, tire clearance, lift, drop and saved completion.

## Motorboat bench panels

[Berth comparison](../verification/motorboat-seats.jpg). Original left, revised right. The Century photo in row 69 informs the hull and trim contrast. The blue inserts and piping are original design choices for the existing open boat. Both 1.42 m shells use one mipmapped panel texture. The channels line up with the front seams at ±430 mm. These are shaded details without relief. The white deck and outboard still clip under direct sun. Material estimate rises provisionally to 55. The hull needs further work.

Pinned Linux Godot NG Compatibility, llvmpipe with eight workers, 960 × 760. Paused city, 80 m far plane, 40° vertical field of view. Launch-local camera positions (0.32,1.44,4.35), (5,4,7) and (−1.85,1.88,2.1). Day and cycling mode both showed bright daylight. Each view warmed for 14 frames and switched only the two seat materials in ABBA order with four settling and twelve measured frames per block.

| Light and camera | Draws both | Original ms | Panel ms |
| --- | --- | --- | --- |
| Day stern | 2273 | 62.71 | 64.06 |
| Day berth | 895 | 45.74 | 46.52 |
| Day side | 710 | 77.79 | 83.41 |
| Cycling stern | 2294 | 61.57 | 68.79 |
| Cycling berth | 895 | 42.33 | 42.09 |
| Cycling side | 768 | 83.84 | 83.21 |

The overview changes by under 1 ms. Close-ups still cost up to 7.22 ms more in this short run. A procedural panel trial added 5–7 ms across all four close-ups. The vertex lighting trial overlapped compilation and produced unstable timings. Retain the textured version for visual contrast and recheck hardware cost. No FPS gain claimed.

Helm fit verified both seat overrides share the panel and leave the imported seams intact. Both player profiles passed hand placement checks. Boat steps and wake tests passed.

## Carrier controls and glazing

[Site comparison](../verification/crane-controls.jpg) with the original on the left. The [carrier reference from row 71](https://commons.wikimedia.org/wiki/File:Empting_Liebherr_Mobilkran.jpg) informs the broad front opening. The placement of the lower steering column, three spokes and instrument hood is an estimate. The carrier remains stationary. The player operates the separate upper station.

The two lower seats have rounded backs and head restraints. Each of the three glass sheets has a darker upper edge and remains independently sortable. Rubber lips reach the outside of the windscreen. The fixed wipers and jets now share the cab batches with a separate metallic finish for steel. The front pillars are still angular and the panel lacks gauge detail. Provisional detail rises to 70 and materials to 55. Likeness remains 55.

The mobile crane test checks all twelve sectors of the steering rim, the three graded panes, four distinct contact corners per rubber lip and separate metal trim in the merged cab. Pickup, swing, phone lockout, drop and saved completion passed.

Linux Godot NG 26443087b Compatibility on eight llvmpipe workers at 960 × 760. The paused site alternated the original cab and wipers from 874c8603 with the complete revision. Four settling frames preceded each twelve-frame block. Each view used 48 measured frames per variant per run. The second run reversed the block order and freed the comparison builder's three unused detached nodes.

| Camera | Draws saved | Added primitives | First ms before / after | Reverse ms before / after |
| --- | --- | --- | --- | --- |
| Front quarter | 44 | 4248 | 85.44 / 89.87 | 75.19 / 75.23 |
| Side | 59 | 4068 | 81.56 / 76.46 | 58.68 / 54.87 |
| Windscreen | 40 | 2696 | 46.53 / 50.66 | 40.53 / 36.87 |
| Cycling light | 44 | 4248 | 106.01 / 106.09 | 77.14 / 79.12 |

Each of the four captures per variant and view was pixel-identical within that run. Differences between variants were confined to the carrier cab. The second run used the same cameras with reversed order. Ambient scene totals varied between launches, so compare only within a run. The side view was about 6% quicker both times. Extra curved geometry raised primitive counts and the other timings were mixed. This does not establish a general frame rate gain.

Workplace selection and resume passed, including the saved crane swing, height, load attachment and cab view.

## Warehouse forklift operator station

[Working and parked comparisons](../verification/forklift-station.jpg), original left, revision right. The [warehouse reference in row 72](https://commons.wikimedia.org/wiki/File:Forklift.jpeg) informed the open station. Support shapes and finishes are estimates. Previously the dashboard and valve housing stopped 125 and 487.5 mm above the floor respectively. Both now sit on steel supports. Rounded seat pads, housing, console and lever grip replace sharp boxes. The metal tread strips contrast with the darker pedals. The rear counterweight still needs surface detail. Provisional detail rises to 65 and materials to 55.

On each machine the 25 fixed station parts render as three surfaces with native distance levels. The 45 overhead guard parts render as five surfaces. Moving controls and work lamps stay independent. The loading test checks merged support and housing vertices within one micrometre, verifies floor contact and traces through the seven roof slats and six openings on both machines.

### Paused warehouse measurements

Linux Godot NG 26443087b Compatibility on eight llvmpipe workers at 960 × 760, 48° vertical field of view and 45 m far plane. Both forklifts switched together between the previous station geometry with individual guard parts and the revision. Ten warmup frames per camera, then BAAB ABBA with four settling and twelve measured frames per block. All four repeated captures per variant and view were identical.

| View | Draws before / after | Primitives before / after | Mean ms before / after |
| --- | --- | --- | --- |
| Driver and controls | 2286 / 2177 | 325467 / 327359 | 45.87 / 44.93 |
| Empty station | 1049 / 991 | 103314 / 108022 | 29.33 / 29.86 |
| Working forklift | 2203 / 1964 | 183868 / 188720 | 36.95 / 36.76 |
| Parked forklift | 2397 / 2248 | 170368 / 173380 | 32.01 / 32.39 |

Draw counts fell in every view. Rounded geometry and larger group bounds increased submitted primitives. Frame times moved in both directions by less than a millisecond. No general FPS gain is established.

Warehouse loading, unloading, workplace selection and resume passed. Both saved jobs restored a carried pallet and completed with one receipt each.

## Tram roof collector

The [igus rail application photo](https://www.igus.pt/ramos-industriais/industria-ferroviaria/areas-de-aplicacao) shows the bearing assembly and insulated supports. The [paired city views](../verification/tram-collector.jpg) compare the old arrangement on the left with the new one on the right. Cylindrical pivots connect the painted arms and ribbed porcelain supports separate the base plates. The dark carbon strips have a rougher finish than the coated steel. The guide horns turn down below the strip tops. The cab shape, roof ventilation detail and broader body materials still limit the tram to 55/100.

Both full-length trains share one rigid mesh with three surfaces in place of 17 separate boxes per train. The shorter roof uses its own geometry. Each generated mesh has 868 triangles versus 204 on the original collector. Blender game checks on both Godot exports reported zero errors and three warnings per mesh. The roof-relative height is intentional. Primitive UVs repeat because the finishes use uniform colors. Coincident vertices remain at surface seams. Wire and random material views were reviewed for both heights.

The startup test checks the shared mesh, base height, highest point and all eight strip corners on both trains. The 4.19 m contact surface is measured in car space. This does not verify wire alignment through every curve.

The pinned Linux Compatibility renderer used llvmpipe at 960 × 760 in the paused city with a 45 m camera range. Both versions ran in the same scene in ABBA BAAB order, four settling and twelve timed frames per sample. Draw counts include shadow passes. Concurrent CPU load varied. Three views improved and one slowed down, so these results do not establish a driving FPS gain or Windows performance.

| View | Draws before → after | Mean ms before → after |
|---|---:|---:|
| Side close-up | 2937 → 2909 | 178.03 → 168.83 |
| Overhead | 4076 → 4014 | 218.47 → 200.17 |
| Both trains | 7264 → 7208 | 303.70 → 311.15 |
| Return service | 7472 → 7416 | 253.45 → 250.30 |

## Tram roof ventilation

The [Konvekta tram HVAC unit](https://www.konvekta.de/produkte/hvac-thermomanagement-systeme-fuer-schienenfahrzeuge/tram.html) informed the angled vents and circular fan guards. The placement between two louvre banks is an interpretation. [Matched Godot views](../verification/tram-roof-vents.jpg) show the original on the left. The two metal finishes still lack weathering and the cab remains angular. The overall tram estimate stays at 55/100.

Bob 1.3.1 generates the folded section and guard components. Build the bogie with Blender using `tools/build_tram_saloon.py -- --full-length-bogie`, then run `tools/build_tram_length_study.py`. The active model is the study export installed as `vehicles/tram_full_length.glb`. Both ends retain two single-surface equipment meshes each. Per end, triangle count fell from 5,452 to 2,460. The file shrank from 5,704,836 to 5,380,584 bytes. All 285 node names and parent relationships match. Outside the roof equipment and mounts, a binary comparison found only UV rounding differences up to 5.97e-8 in the geometry streams.

Blender game QA passed the two end roofs separately, including the supporting rounded roofs. Each had 55 source warnings and five reimport warnings for coincident vertices, internal faces and height above the origin. Repacking each finish eliminated the two original overlap warnings per end. Wire and random material views were reviewed for both source and export. The full-length startup test checks both services, roof seating, two batches and a 2,500-triangle equipment budget per end.

Pinned Godot NG Compatibility on Linux llvmpipe at 960 × 760 with directional shadows. Five isolated comparisons used ABBA BAAB, four settling and twelve timed frames per sample. Draw counts matched in every view. The distant view submitted 448 more primitives with automatic LOD despite the smaller source mesh. No inference about city-wide FPS or Windows performance follows from this test.

| View | Draws | Mean ms before → after |
|---|---:|---:|
| Overhead | 233 | 62.21 → 66.79 |
| Oblique | 111 | 49.91 → 47.55 |
| Opposite end | 56 | 39.51 → 38.85 |
| Car and joint | 299 | 57.78 → 55.73 |
| Distant | 469 | 64.14 → 61.30 |

## Tram cab clearance

The [Stockholm service photograph](https://sverigesradio.se/artikel/trasig-kontaktledning-problem-med-tvarbanan) and [Johan Hellström’s A35B photograph](https://www.lokman.se/Tagbilder/Svenska_tag/SL_Spartrafik/A35B_474_Bbs_210516.jpg) supplement the two local route references for slot 68. [City comparisons](../verification/tram-cab-clearance.jpg) show the original on the left. A cream vestibule header crossed the upper windscreen. The cab ends now have a narrower black backing behind the display. The parked blades follow the curved lower glass, leaving the driver visible. The amber flashes use the fitted lens meshes at both ends.

Following the roof and cab revisions, the provisional minimum rises from 55 to 60. The darker blue paint, less reflective black surround and separate roof finishes improve material contrast. The cabin still needs better glass reflections, more rounded outer corners and finer interior controls. The five shots assess daylight appearance only.

Small lamp and latch inserts use fewer subdivisions. The standalone cab fell from 11,863 to 8,815 triangles including the two new lenses. Blender game checks passed on the source cab, its GLB and the leading cab assembly in the long model before and after export. Wire and random material views were reviewed. UV overlap and coincident vertex warnings remain. Intersection checks on all four full-length blades found contact with their respective arms and no penetration of the shell. All four amber lenses meet their lamp clusters. Startup checks cover backing and blade height, flash mesh alignment, lamps, doors and displays on both services. The separate street test passed 683.5 m of track, opposing lanes, four stops, boarding, alighting and pedestrian protection.

Linux llvmpipe Compatibility, pinned engine, fixed city cameras, six settling frames then twelve measured frames per view. Mean frame times in ms changed from 258.61 to 215.75 head-on, 302.65 to 187.02 oblique, 202.45 to 212.36 from the side, 275.47 to 190.04 at the windscreen and 278.09 to 241.58 at the rear. CPU and memory pressure varied substantially between runs. This comparison checks the images and does not establish a general FPS improvement.

## Motorboat bow grip

[DEKitUp centre-console deck](https://www.dekitup.com/boat-flooring-near-me) informed the contrast between grey grip surfaces and the surrounding white moulding. The 70 mm deck margin and 16 mm locker margin clear the respective 65 and 11 mm bevels in tools/build_motorboat.py. The existing diamond relief now stops inside the dark border. This is a runtime material change only.

[Before on the left and after on the right](../verification/motorboat-grip.jpg). The first pair shows the live berth. The other two show the isolated GLB under strong and weak light. The hatch outline is clearer in direct sunlight. The white hull still clips, so the overall score stays at 55.

On Linux Godot NG 26443087b Compatibility with llvmpipe the berth close-up held at 365 draws. The city run stopped under memory pressure after that angle. Three isolated angles at two light levels held at 32, 162 and 45 draws each across both materials. No timing conclusion. The imported shell audit and helm fit test passed, including the two panel dimensions and both skippers.

## Motorboat gelcoat

The [Regulator side view](https://www.motorandkeel.com/boat-guide/2021-regulator-offshore-37-specs-tr35485) and the Century photo in row 69 show pale topsides with a distinct lower edge. The runtime ivory surface uses #c6cbc9 to retain shading in bright light. The stripe, lower hull, imported asset and clearcoat settings are unchanged.

[Original left, revised right](../verification/motorboat-gelcoat.jpg). The isolated broadside is followed by overhead and bow views at the berth in time modes 0 and 2. Compare with a 40° camera at local (3,5,-4) and (2.6,1.2,-4.1), aimed at (0,0.6,0.4) and (0,0.45,-1). The pier blocked the in-city broadside in both modes, so those frames are excluded.

Pure white RGB pixels across the four complete 960 × 760 marina frames fell from 73,270 to 44,006 before JPEG conversion. This includes the background and other bright fittings. The count measures lost highlight range only approximately. Draw counts remained 522, 1,069, 1,636 and 1,910 respectively. All six isolated comparisons held at 162 draws. Linux Godot NG 26443087b Compatibility, llvmpipe. No FPS claim. The helm fit scenario checked both skippers and verified the other hull colors remained unchanged.

Material response rises provisionally from 55 to 60. The side still looks flat in shade and the engine cover remains very bright. Detail and likeness remain at 55 because the fittings and seating layout still differ from the reference.

## Forklift counterweight

[Original left and revised right](../verification/forklift-counterweight.jpg). The [rear view of a diesel forklift](https://www.hd-xitesolution.com/material_handling/palletTruckView/355) informed the contrast between painted ballast and recessed cooling hardware. The slat spacing, round lights and unbranded proportions are game design choices.

Both counterweights now have mapped paint roughness and fine normal grain. Five angled metal vanes and two supporting rails share a single mesh per grille. The first bright alloy trial lost separation between vanes in direct light. The final finish is darker and rougher with a shallower angle. Material rises to 60. The simplified lower chassis, wheel finish and generic rear lamps still limit realism.

The loading test checks both machines for usable UV triangles, tangents, paint maps and rail contact with the inset. Paused Godot NG 26443087b on Linux llvmpipe at 960 × 760 used four alternating twelve-frame blocks per variant after four settling frames per switch. The comparison reused the unchanged counterweight shape with its previous flat material and five separate bars. Draw counts fell by 12, 8, 12 and 8. Mean frame times in ms changed from 87.13 to 91.90, 44.16 to 40.93, 90.22 to 87.18 and 58.96 to 57.61. The working close-up regressed. No general FPS improvement is established.

## Motorboat landing cleats

[Original left and revised right](../verification/motorboat-landing.jpg). The two rectangular bars floated 10 mm above their plates. The [open-base dock cleat reference](https://www.freeportmarine.com/products/seachoice-30600-open-based-galvanized-dock-cleat-6) shows tapered horns and separated legs. Both dock fittings now share a single mesh assembled from the exported boat's metal cleat parts, scaled to 354 mm and seated directly on the timber. The dark rail finish and four fasteners are game design choices. This version preceded the [braided mooring eyes](#motorboat-mooring-eyes). The motorboat itself remains at 55.

With the city paused at seed 74, Linux Godot NG 26443087b Compatibility on llvmpipe, 38 degree field of view, compare each anchor from 450 mm east and 190 mm up relative to a target 65 mm above the deck, offset along Z by +250 mm then −250 mm. Draw counts after nine frames in modes 0 and 2 changed from 158, 193, 169 and 284 to 156, 191, 166 and 281. The curved fittings add triangles. This does not establish a frame rate gain.

The boat_wakes scenario passed headless and with Xvfb. Both runs check seating and test actual mesh triangles near each rope endpoint. Only the graphical run verifies the MultiMesh transforms because the dummy renderer returns identity.

## Motorboat stern cleats

[Original left and revised right](../verification/motorboat-stern.jpg). The [gunwale photo](https://marinesource.com/boat/tracker-pro-guide-v-16-wt-2026-garner-25e9c5009-for-sale) shows a narrow fitting aligned with the rail. The original 101 mm plates overhung the sloping inner lip. The runtime now shares the bow casting with both stern positions. The 67 mm feet follow the taper and pitch of the final 670 mm hull segment. The standalone GLB retains its old aft fittings. The overhead view still loses highlight detail and the line lacks a hitch, so the overall rating remains 55.

On Linux Godot NG 26443087b Compatibility, llvmpipe, seed 74 and 38 degree field of view, aim at launch-local (.842,.58,1.92) from offsets (.53,.19,.32) and (.06,.43,-.45). After nine frames in each view in modes 0 and 2, draws fell from 183, 285, 217 and 210 to 160, 273, 193 and 184. This is a close-up draw comparison only. The batch also keeps screw geometry beyond the original 12 m screw cutoff.

The graphical boat_wakes test caught a displaced rope during development. After correction both headless and graphical tests confirmed eight points beneath the feet against the imported hull within 1 mm, plus rope contact while the civilian boat moved under wake action during police boat use. The graphical run also checked the actual three instance transforms. Boat helm fit passed for both skippers.

## Motorboat finish consistency

[Berth comparison](../verification/motorboat-finish.jpg) with the previous finish on the left. The [Regulator console and foredeck](https://www.regulatormarine.com/boats/28/) show pale mouldings with visible edge shading. The bench locker bases now share the hull's nonmetallic clearcoat. The console, cowling, casting deck and hatch rim use its ivory tint while retaining their individual grip, hatch and stripe shaders.

Linux Godot NG 26443087b Compatibility, llvmpipe, seed 74, paused city, 40 degree lens. In each of time modes 0 and 2, compare from (1.7,1.9,3.8) towards (0,.56,1.9), then use the overhead and bow positions from the gelcoat review. Switch original, revised, revised, original with four settling and two sampled frames per block. The original uses the GLB albedos on the four shaders and imported materials on both bench lockers.

Across the three 960 × 760 daylight frames the pure-white RGB count fell from 72,122 to 48,034 before JPEG encoding. The largest reduction came from the stern view (43,067 to 24,194). These whole-frame counts include unrelated highlights. The other three views held at 833, 1 and 124. Draw counts remained 500, 478, 1030, 308, 331 and 739. No FPS claim. The helm scenario checks all six surfaces and both skippers.

Detail rises to 60 for the fitted tapered cleats, four fasteners per foot and visible engine cover transitions. The cowling remains faceted and its top still clips. Likeness stays at 55 given the different seating and absent canopy compared with row 69.

## Outboard cover shading

[Previous left and revised right](../verification/motorboat-cowling.jpg). The [white outboard reference](https://www.dossmarine.com/inventory/outboards/yamaha/350-hp-outboard-motor) shows the continuous transition from the side wall into the shoulder. The game retains its own stripe, latch and intake. Only the main cover uses smooth loft shading. The top still clips in direct sun and the outer profile retains visible corners. Overall remains 55.

Bob 1.3.1 requires full output for the builder's component and genus assertions. Blender 5.3.1 reopened the saved source with 216 welded cover vertices and 428 smooth faces. Bob confirmed the exported cover is watertight. Against 944e8686 all 162 node surfaces retained their triangle counts and corresponding vertex positions within 0.001 mm in both directions. The cover dropped from 848 to 292 exported vertices and the whole GLB from 1,289,008 to 1,234,408 bytes. The imported shell test checks normal continuity at UV splits. Helm and wake scenarios also passed.

Paused Linux Compatibility, Godot NG 26443087b, llvmpipe, 960 × 760, seed 74. Aim at (0,.64,2.29) in launch space with offsets (.93,.38,1.04) and (-1.17,.69,.38), field of view 38 degrees. After nine frames in modes 0 and 2, draws were 181, 357, 194 and 233 before and 181, 357, 194 and 232 after. No frame rate claim.

## Outboard shoulder

[Before and after](../verification/motorboat-shoulder.jpg) using the same two angles and light modes as the cover shading review. The [compact outboard reference](https://www.dossmarine.com/inventory/outboards/suzuki/df60a-outboard-motor) informed the rounded transition from the side to the crown. The new Bob loft adds three rings above the trim while preserving the original top height and mounting area. Daylight still clips on top. The boat's seating and canopy differences remain, so likeness remains 55.

Measured on exported positions above 710 mm, including a vertical initial tangent and horizontal roof, the largest successive turns in the width, forward and aft profiles fell from 33.8°, 26.2° and 36.8° to 20.6°, 21.4° and 19.2°. The imported shell test limits each to 23°. The cover alone changed position sets and triangle count across 162 node surfaces. Bob 1.3.1 found a closed shell with 572 triangles. Blender 5.3.1 reopened 288 smooth vertices and Godot NG imported 384 vertices including UV splits. Total unique mesh triangles increased from 29,986 to 30,130. Draw counts in the four Linux captures changed from 181, 357, 194 and 232 to 181, 357, 195 and 231. No speed gain is inferred. Helm, wake and inventory checks passed.

## Motorboat sunshade

[Same occupants, original left and revised right](../verification/motorboat-sunshade.jpg). The [Century reference](https://commons.wikimedia.org/wiki/File:Century_2400_CC.jpg) shows shade above the helm. A [three-bow bimini](https://www.homedepot.com/p/317070402) informed the navy fabric and branching supports. The game uses a fixed arched cover spanning the four pin mounts. The short hull, seating plan and open sides differ from the reference. Shape and detail rise to 65, likeness to 60 and overall to 60. The fabric edge lacks stitched binding and the frame does not fold.

Bob 1.3.1 built the closed 472-triangle fabric shell. Blender 5.3.1 reopened the 1.856 × 1.86 m cover and the single-material frame. Shared node surfaces retained their triangle counts and vertex positions. Including the grouped hinge hardware, unique triangles rose from 30,130 to 32,218. The imported shell test passed. The minimum vertical gaps between head bounds and the lowest fabric edge were 242 mm for Axel and 347 mm for Alma. The helm scenario exercised both boats. The harbor-only water_exit run passed both bridges in both directions, camera clearance, checkpoint restoration and pier checks.

Linux Godot NG 26443087b Compatibility on llvmpipe, 960 × 760. The first runs had different passenger counts. For the paired comparison we kept the same scene and swapped the previous GLB's 20 metal fittings against the joined frame and canopy, retaining the gaskets and screws. Five settling frames per switch in original, revised, revised, original order. Draws changed from 481 to 445 at the bow, 684 to 648 aft, 627 to 591 in chase, 348 to 354 at the helm, 331 to 313 alongside and 487 to 451 at night. The cockpit gained shadows but the forward view stayed clear. These counts do not establish an FPS improvement.

## Combine steering column

[TRION cab reference](https://www.claas-weser-ems.de/produkte/claas/maehdrescher/trion). The in-game rim normal was about 38 degrees from the steering shaft axis. Derive the rest rotation from the imported shaft and apply it once to the wheel assembly at mounting. The same pivot carries the hand target through steering. The change is in the game rig and leaves the standalone GLB unchanged.

[Original left and corrected right](../verification/combine-wheel-axis.jpg) shows the empty cab, seated driver and both steering directions in Linux Godot NG 26443087b Compatibility. The harvest delivery scenario checks all rim vertices within 17 mm of the plane perpendicular to the shaft through the hub. Axel and Alma each maintain the palm target within 2 mm of the plane and nominal 162 mm radius at centre, ±0.35 radians and both locks. This verifies grip position, not individual finger contacts. Boarding, rear steering, harvesting and delivery passed. The material score remains unchanged.

## Combine steering hand

[Cab context](https://www.claas.com/en-ge/agricultural-machinery/combine-harvesters/dominator-260) and [in-game comparison](../verification/combine-rim-hand.jpg). The original pose is on the left. The right column aligns the hand to the shaft and radial direction, opens the curl around the 32 mm tube and blends back into the existing wrist. The two hand meshes are generated on first use and cached by operator scale. No other vehicle or lever hand uses these meshes.

On Linux Godot NG 26443087b the original grip reached 15.94 mm inside the nominal rim at sampled vertices. Rotation alone left 10.63 mm. With the new curl, testing vertices and triangle centroids at centre, ±0.35 radians and both steering locks measured at most 1.25 mm overlap for Alma and 0.82 mm for Axel. The harvest delivery scenario checks the depth and proximity on both sides of the hand. These samples use a circular tube approximation and do not certify every mesh intersection. No FPS or rating change claimed.

## Combine drive lever

[Combine control reference](https://world-agritech.com/2023/07/19/claas-launches-five-walker-evion/) and [Linux Compatibility comparison](../verification/combine-lever-hand.jpg), original left, revised right. The operator now rests the right palm over the front edge of the cap and follows lever rotation. The wrist offset stays in hand space, keeping the cuff behind the fingers.

On pinned Godot NG 26443087b, compare both profiles at −0.24, 0 and +0.24 radians. For each hand vertex take the maximum signed distance to the convex cap's outward triangle planes. The deepest sampled penetration dropped from 30.32 mm to 0.46 mm. The measurement covers vertices and does not guarantee clearance everywhere between them. The harvest delivery scenario now checks the wrist, grip position and cap penetration through profile selection, acceleration, braking and reverse. Boarding and delivery passed.

## Combine brake pedals

[TRION cab reference](https://e-farm.com/en/used-farm-machinery/combine-harvesters/claas/trion-540/9rdtxqv/) for context. The pedal spacing and angles fit the fictional vehicle and both game profiles. [Linux Compatibility footwell views](../verification/combine-brake-pedals.jpg) show Axel above Alma, released on the left and pressed on the right.

The old floor check allowed stationary boots and a descending pedal below the floor. The new linkage shares the heel pivot with the shoe. The shin fits the middle of the stroke. In harvest_delivery the closest sole vertex over each pad must lie within 2 mm of its top surface. Check both profiles, intermediate travel for Alma, steering column clearance, stationary heels and pad vertices above the floor. The restore scenario also passed on Godot NG 26443087b.

Linux headless control microbenchmark against a2637a43 with detached nodes, 40 alternating batches per version of 10,000 calls after warmup. Median and p95 in microseconds fell from 0.563/0.602 to 0.377/0.409 with steady brakes. Switching every eight calls at 0.035 radians per step increased cost from 0.596/0.650 to 1.366/1.455 including boot motion. Two short-range linkage meshes cast no shadows. Full frame time and Windows performance remain unmeasured.

## Combine pickup reel

[CLAAS front attachments](https://www.claas.com/caas/v1/media/66224/data/97b7e273d64262638954c52db2f73251#page=8) and the [TRION 530 with CERIO 620](https://www.landwirt.com/en/detail/claas-trion-530-cerio-620-6760350) informed the reel and cutter relationship. The game uses a fixed working pitch as a simplified cam action. The 0.51 radian rake and 116 mm tine length fit this fictional deck.

Previously the 90 fingers pointed towards the spindle, leaving their ends inside the rotating bars. Six rows now follow their respective bars while counter-rotating to keep their tips down. This is a runtime adjustment to the Kornvik combine. Standalone previews of the raw GLB retain the old setup. The visible header deck is green in this build. The side materials still limit the overall score to 55.

[Linux comparison and field views](../verification/combine-pickup-rows.jpg). The isolated model on NG 26443087b with llvmpipe used 330 → 246 visible draws close up and 334 → 250 at both longer distances. Median frame times across four alternating 16-frame batches per version were 18.00 → 18.12, 18.96 → 19.21 and 15.83 → 16.66 ms during concurrent testing. The lower draw count did not establish a frame-time gain.

The graphical check samples six rows every five degrees through one revolution. It checks all fifteen lateral positions and the shared tine section against the deck and auger envelope at those angles. Headless checks cover the row count, orientation, harvest, delivery and restore. The headless renderer does not expose the instance transforms for clearance checks.

## Combine panel enamel

[Manufacturer gallery](https://www.claas.com/fr-fr/machines-agricoles/moissonneuses-batteuses/trion-600) and [used 530](https://e-farm.com/en/used-farm-machinery/combine-harvesters/claas/trion-530/bzpdkpt/) for the green casing and pale cover contrast. [Kornvik comparison](../verification/combine-panel-enamel.jpg) shows baseline 86ad8217 on the left and the revision on the right. Material response moves from 55 to 60. The lower panels now have visible grain and reduced gloss in shade while the upper surfaces retain a cleaner finish. Bright sunlight still washes out the pale cover, the tank corners are sharp and the header retains simpler materials. Other axes unchanged.

Five meshes share two runtime enamel materials with fine normals on authored UVs and grain varying roughness by local height from 1.54 to 2.64 m. The wear pattern is an artistic estimate. The original GLB is unchanged. The refuse truck retains its previous range. Four paired isolated refuse views matched byte for byte.

Pinned NG 26443087b on Linux Compatibility, llvmpipe. Rejected triplanar close-ups at 30.49 and 27.91 ms versus 17.17 and 21.16 ms. For the selected shader, four alternating batches per version of ten frames each gave median isolated times of 18.75 → 18.43, 16.15 → 17.46, 21.80 → 19.92 and 23.71 → 21.08 ms. Visible draws remained 334, 334, 115 and 256. Field totals varied in wide views. No overall FPS or Windows conclusion. Harvest delivery, combine restore and refuse route passed.

## Crane sling connection

[Before and after, original on the left](../verification/crane-link.jpg). The two gold legs used to pass into the hook bowl. The [KSS multi-leg sling reference](https://www.kss-hebeshop.de/anschlagmittel/anschlagketten-und-kettengehaenge) shows the shared upper link. A transverse steel ring now carries both legs. The lower ends meet the crowns of the cast-in eyes. The legs still have simple rectangular sections and lack individual lower fittings, so the overall rating stays at 55.

The level beam keeps a constant offset from the hook. Building both legs in beam space removes two line transforms per loaded update. Eight paired batches of 10,000 sinusoidal swing poses in alternating order gave median batch means of 2.91 and 2.04 microseconds per pose on Linux Godot NG 26443087b with Compatibility and llvmpipe. This isolates script time. The ring adds a visible mesh during lifts and overall FPS remains unverified. The mobile crane scenario checked both endpoints within 1 mm at pickup and after slew, release visibility, reward and save state.

## Crane sling sockets

[Original left, revised right](../verification/crane-sockets.jpg). The [Monotaro sling connection photos](https://www.monotaro.id/blog/panduan-produk/cara-menyambung-sling-baja-dengan-shackle) informed the transverse pin and paired cheeks. The game uses a simplified fork socket. A 13 mm radius pin bears 26 mm from the centre of each 39 mm inner radius opening. Both round legs and sockets share a single surface. The mobile crane scenario checks the two pin ends per leg and upper contact at pickup and after slew, plus release and persistence. The 55/100 rating remains provisional pending carrier deck and finish improvements.

Automatic simplification still rendered 3,996 primitives in the isolated 9 m view. Beyond 5 m a shared 24-triangle pair retains the line of tension and returns to the original 2,484 scene primitives including shadows. With Godot NG 26443087b on Linux llvmpipe Compatibility, 16 alternating eight-frame batches per angle with four warmup frames per batch gave median block means of 13.69 to 14.80 and 12.59 to 14.18 ms for the two socket close-ups (8 draws each), 9.29 to 9.47 ms for the full beam (14 to 12 draws) and 7.88 to 8.19 ms at distance (21 to 18 draws). This is a detail improvement with a software rendering cost. Game-wide FPS and Windows performance remain unverified.

## Carrier wheel wells and service deck

[Original left and revised right](../verification/crane-service-deck.jpg). The [four-axle carrier from Mentner Krane](https://mentner-krane.de/Autokran_Mobilkran_LTM_1070-4.2) and the [Gyger Levages fleet photos](https://www.gygerlevage.ch/2x-liebherr-ltm-1070-4-2/) informed wheel clearance and the narrow equipment bay between the axle pairs. The locker hardware and step pattern are estimates.

The continuous carrier box cut through the upper tyres. A narrower central frame and a full-width deck above the tread crowns leave all eight wheel wells open. The original roadside bounds still cover the whole vehicle. Shorter locker doors clear the wheel guards. The service step has 15 raised bars per side. Dark cases, painted doors and metal fittings share one mesh with three surfaces in place of 38 separate objects. The turret and its controls stay separate.

Silhouette rises to 65, detail to 75, finish and likeness to 60. The upper body and flat panels still lack the reference's fine edge profiles and surface variation. Overall provisional rating 60/100.

The mobile crane scenario passed headless and graphically, including 24 tyre-clearance samples, all six doors, both sets of grip bars, the stabilizers, pickup, swing, drop and saved completion. The graphical run also checked axle and wheel transforms.

Linux Godot NG 26443087b Compatibility, eight llvmpipe workers at 960 × 760. Alternate the old carrier box and fittings from 93968904 with the revision in the same paused scene. Each view used ABBA BAAB and a second run in reverse order, four warm-up frames and eight timed frames per block. Values are median block means in milliseconds.

| Camera | First run, old → new | Reverse run, old → new |
| --- | ---: | ---: |
| Right side | 106.01 → 94.90 | 67.29 → 80.63 |
| Left side | 76.29 → 82.41 | 55.73 → 62.40 |
| Whole carrier | 120.10 → 113.32 | 79.59 → 86.84 |
| Right side in cycle mode | 123.85 → 112.48 | 56.17 → 62.20 |

Each view saved 70 draws and added 1,560 to 1,644 rendered primitives. Other local tests overlapped part of the comparisons and scene totals varied between runs. The left close-up slowed in both orders. The remaining timings reversed direction. No consistent frame-rate gain was established.

## Motorboat mooring eyes

[Before and after](../verification/motorboat-eyes.jpg) compares the bow, starboard stern and both landing cleats. The [open-base fitting](https://www.freeportmarine.com/products/seachoice-30600-open-based-galvanized-dock-cleat-6) and [Naos Yachts cleat photograph](https://naosyachts.com/basic-sailing-knots) guided the support clearance and direction of pull. The game uses a closed eye around both posts. It omits the crossing turns of a cleat hitch.

The old straight ropes ended inside the horns. Each new eye follows a rounded triangle around the two 17 mm radius posts and the splice throat. Both ends have the same 21 mm line diameter despite the larger castings on shore. Moving the landing bases 80 mm toward the water keeps the throat clear of the timber. The spare port cleat stays bare. A visible junction at the splice and uniform dry braid keep this assembly at 65/100. The complete motorboat remains at 60/100.

Bob checked both pairs of runtime triangle buffers. The closed 384-triangle loops had no boundary or non-manifold edges. Blender checked the raw meshes after welding seams within one micrometre. Both rope profiles had zero self-intersections and neither orientation intersected the 1,312-triangle casting. The casting itself includes intentional overlaps between the fasteners, foot and supports.

The boat wake scenario checked the two posts inside each loop, both line endpoints and visibility during departure, return and police patrol. Graphical readback also checked the actual instance transforms. During development the police switch separated the two levels of detail. A common parent now keeps both levels together on the civilian boat.

### Motorboat mooring cost

Godot NG 26443087b ran in Linux Compatibility mode with llvmpipe at 960 × 760. Six matched views after 450 wave steps compared with the previous plain ropes added 2–6 draws and 1,408–4,288 primitives. Four single 12-frame samples were faster and two were slower. Concurrent tests limit timing comparisons.

Beyond 38 m with a 3 m margin the five metal assemblies use 36 triangles each, retaining the bar and both feet. The loops remain visible. In the same paused city, four six-frame blocks per mode with three settling frames showed 6,380 fewer primitives at both 48 and 65 m. Only seven and three pixels respectively changed by more than ten channel levels. Median frame time changed from 119.28 to 124.62 ms at 48 m and 96.21 to 86.28 ms at 65 m. These results do not establish an overall gameplay FPS improvement or predict Windows performance.

With the city hidden, the same meshes used seven draws in both modes. Across eight 48-frame blocks per mode, the medians changed from 18.14 to 17.36 ms at 48 m and 14.56 to 16.16 ms at 65 m. The primitive reduction repeated, while the timing changes reversed direction.

## Front stabilizers and hoist

[Original, revision and difference map](../verification/crane-winding.jpg). The [four-axle reference](https://www.liebherr.com/en-us/mobile-and-crawler-cranes/mobile-cranes/ltm-mobile-cranes/ltm-1090-4-2-4407343) informs the carrier layout. The [winch drum photographs on page one](https://lebus-germany.com/wp-content/uploads/2024/10/dl-international-cranes-0510_web.pdf#page=1) show closely spaced turns leaving the drum toward a guide.

The front cassette extended from Z −2.49 to −2.03 m. The first tyre reaches −2.379 m before tread, so the two overlapped by 111 mm. A 240 mm cassette around a 200 mm beam now sits midway between the first two axles. The four jack pads still follow the ground. The graphical crane scenario tests all 448 tread blocks and 48 wheel guard segments against ten fittings with a 5 mm margin. It also checks the rope exit, the two drum visibility ranges, pickup, swing, delivery and saved completion.

Rebuild with `bob eval --out environment/crane_winding.glb tools/crane_winding.bob` using Bob 1.3.1. The winding is one continuous helix with 17 turns. Its last turn meets the outgoing line at a tangent. Beyond five metres a single cylinder replaces the drum and winding. The line remains attached during turret rotation. The winding does not pay out dynamically.

The first closed round profile used 4,496 triangles and was slower in isolated software close-ups. The revised shoulder profile uses 2,996. Comparing the startup crane to an original built later was also slower in the two Radeon close-ups (6.63 to 8.58 ms and 5.50 to 7.84 ms). The next comparison built both versions after loading the same paused city.

Two matched runs used Godot NG 26443087b on Linux with Radeon integrated graphics in Compatibility mode at 960 × 760. Hide the startup crane and build both versions at the site, reversing creation order on the second run. Alternate ABBA BAAB BAAB ABBA with four settling and eighteen timed frames per block. The two close-ups use turret-local offsets from the winch centre of (0.32, 0.54, −0.54) and (−0.20, 0.33, −0.40) m. The carrier cameras use local (2.15, 0.84, −2.62), (−2.31, 0.53, −1.70) and (7, 4.7, −8) m.

| Camera | Original built first, ms | Revision built first, ms |
|---|---:|---:|
| Winch right | 7.322 → 7.235 | 7.474 → 7.120 |
| Winch left | 5.720 → 5.576 | 5.768 → 5.675 |
| Front right | 7.331 → 7.525 | 7.562 → 7.374 |
| Front left | 7.609 → 7.402 | 7.270 → 7.683 |
| Whole crane | 6.483 → 6.157 | 7.284 → 6.969 |

Across 1,440 frames per version, the mean fell from 6.982 to 6.872 ms (143.2 to 145.5 FPS). Both close-ups saved 22 draws and the whole crane saved 24 draws and 9,216 submitted triangles. The wheel views changed direction. This is a local paused comparison, with no conclusion about driving or Windows. Integration rises from 60 to 65 for the front tyre clearance and rope connection. Material and likeness remain at 60, limiting the overall score to 60/100.
