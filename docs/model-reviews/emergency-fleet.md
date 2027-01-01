# Emergency vehicle review

The [six-axis estimates](../Modellbetyg.md) cover the assembled vehicles. The Linux Godot NG Compatibility captures use fixed daylight, the refreshed driver pose and two opposing views in the city. Vehicles are staged for inspection. Wikimedia Commons photographs are linked as class references and are excluded from the build. Night visibility, weather and full interior fidelity remain open.

![Ambulance, police car, fire engine and police SUV](../verification/emergency-fleet-0.jpg)

- 0. The compartment seams, green blocks and blue lamp housings read well. The long bonnet and square patient box differ from the [Swedish ambulance](https://commons.wikimedia.org/wiki/File:Ambulans.jpg). The original yellow roof lost detail in sun. See the [paint revision](#ambulance-yellow-paint).
- 1. The [patrol SUV](https://commons.wikimedia.org/wiki/File:BMW_X5_Police.jpg) has a similar tall cabin and bumper treatment. The [Swedish police reference](https://commons.wikimedia.org/wiki/File:Polisbil_Volvo_V70.jpeg) supports the colour split. The dark wheels and bright rear glass obscure detail.
- 2. Compare the [crew cab and lockers](https://commons.wikimedia.org/wiki/File:Fire_engine_Scania_P114G_front.jpg). The steps, shutters and ladder distinguish the equipment bays. The front trim is simpler and the shutters look uniformly clean.
- 12. The [Stockholm patrol vehicle](https://commons.wikimedia.org/wiki/File:Stockholm,_Polis_31-9340_Volvo.jpg) has a similar blue bonnet stripe and bright flanks. Windshield reflections wash out the pillars, and the rear quarter graphics have blunt edges.

![Police motorcycle, emergency doctor SUV and armoured police vehicle](../verification/emergency-fleet-1.jpg)

- 60. The [police riders](https://commons.wikimedia.org/wiki/File:Swedish_police_on_motorcycles.jpg) informed the helmet contrast and fairing comparison. The bike has legible panniers and a beacon, but the fairing is narrow and the windscreen is too opaque. Rider clothing remains generic.
- 61. The [Stockholm medical SUV](https://commons.wikimedia.org/wiki/File:Akutbil_Region_Stockholm_Volvo_XC90_2024_%28front%29.jpg) carries distinct orange lower markings. The game has the stepped side pattern and tall rear lights, but simplified nose graphics and nearly flat yellow paint.
- 62. The [Göteborg photograph](https://commons.wikimedia.org/wiki/File:Sandcat_Polisen_G%C3%B6teborg_2009-06-24_1.jpg) shows inset lamp groups and dark armour. The game preserves the winch, rack and mirror arms. The panels still need more variation in finish.

## Lamp placement

![Old detached indicators above and corrected indicators below](../verification/armoured-lights.jpg)

The overall bounds include the winch and rear equipment. They previously placed amber boxes in mid-air. The four overlays now sit on the imported amber and red lens clusters. The driving test checks both turn directions, one front and one rear light per side and contact within 2 mm of the imported surface using triangle intersections. Camera distance and location differ between the two rows.

## Shared helmet

![Old and revised helmet followed by Axel and Alma close-ups](../verification/helmet-fit.jpg)

The previous hemisphere extended about 126 mm above the standard hair mesh. The replacement shares one rounded shell with a raised brow, lower ear coverage and a dark lining. The classic moped test checks both characters, visible headwear, crown clearance and the triangle budget. These images check the open face and glasses from two angles. The model still lacks a strap and visor.

The isolated test rotated one helmet at 900 × 720 using Godot NG 26443087b on Linux llvmpipe Compatibility. Two uncapped ABBA BAAB runs each used six settling frames then 30 timed frames per pass. The original 4,224 triangles became 864 with two reported frame draws in both cases. Median pass means across the runs fell from 2.13 to 1.61 ms. This measures the isolated shell only. City FPS, physical GPU and Windows performance remain unverified.

## Touring shield

Road ID 60. The [Swedish police rider photograph](https://commons.wikimedia.org/wiki/File:Swedish_police_on_motorcycles.jpg) shows a broad shield with a blue lettering area and a visible rider behind it. The [four matched views](../verification/motorcycle-shield.jpg) show the former solid slab at left and the new 424 mm curved shield at right. A single clear layer above a solid lower panel keeps the instrument cover independent. The screws now flank the tilted text. The narrow headlight housing, simple fairing shoulders and generic riding gear still limit likeness. Material response rises from 55 to 60 for the see-through pane and separated optics. S70 D65 C65 M60 L60 I75 gives **60/100**.

Rebuild the motorcycle alone with Blender 5.3.1 from the project root using `blender -b --factory-startup --python-exit-code 1 --python-expr "import sys; sys.path.insert(0,'tools'); import build_police_fleet as p; p.build('police_motorcycle','Police motorcycle',p.motorcycle)"`. The builder limits bevels by lens thickness, triangulates the drilled rear disc, adjusts the brake housing and mast clamps, fits lettering and tread, and converts tubes and lettering to UV-mapped meshes. The saddle welt uses the local mesh radii after applying scale.

Both [Blender source and reimported mesh](../verification/motorcycle-shield-qa.jpg) passed the game audit. The 143 source and 347 import warnings include source cap n-gons, empty rotor material slots from drilling, seam and normal splits and hidden contact faces between fitted parts. These closed components retain separate serviceable pieces. The wire display exaggerates sharp angles. No flicker or stray projections appeared in the sampled gameplay views.

The GLB dropped from 76,391 to 65,407 triangles. Linux llvmpipe Compatibility, pinned Godot NG, 960 × 760, isolated GLBs under the same procedural sky and directional light. ABBA BAAB measured 30 frames after ten settling frames per view per block. The extra transparent surface costs up to one draw. These means describe the model viewer only.

| View | Mean ms before → after | Draws before → after |
|---|---|---|
| Front quarter | 11.96 → 10.80 | 182 → 182 |
| Side | 11.14 → 9.39 | 332 → 333 |
| Front | 11.51 → 10.60 | 243 → 244 |
| Rider side | 7.84 → 7.77 | 81 → 82 |

[Road portrait](../verification/motorcycle-city.png) for the shared gallery. The fixed capture hides both language-dependent marking meshes. Only atlas tile 60 changed. The live game test checks that each of the seven locales fits between the screws. At the capture position both tyre meshes reach road height −0.020 m within 0.001 mm in the headless geometry replay. The original capture showed a gap between the tyres and the directional shadow. Gallery driving and the station scenario passed, including saddle trim bounds, mounting, siren, gates, dismount and the three-stop patrol.

## Motorcycle contact shadows

[Matched crops](../verification/motorcycle-contact.png) show the player motorcycle at the road portrait location, original left and revised right. The top row uses a 48° sun elevation and the lower row 24°. Reversing the global roof fix would risk the [previous striping](sun-roof-shadows-20261207.md). Casting both sides of just the tyres left the gap visible. The same trial on the tractor also cost extra time. The ambulance probe picked up valve fittings instead of tyre rubber, so it provides no evidence about ambulance tyre contact.

The active motorcycle now uses a single soft contact layer with two falloffs centred 1.56 m apart. This approximates local occlusion while retaining the directional tyre shadows. The layer follows the chassis pitch and disappears in flight. It cannot conform independently to sharp kerbs. Only the active police motorcycle uses this layer. Sub-50 mm fittings measured by local bounding-box diagonal stay visible without individual shadow passes. Parked models and overall lighting settings are unchanged.

Pinned Godot NG on Linux llvmpipe Compatibility, 1280 × 720, held city view, 45 m far plane. The comparison toggled the contact layer and shadow casting of 100 small pieces together. After 30 settling frames, ABBA BAAB used five warmup and 16 measured frames per block. The means show fewer draws and no clear timing improvement. Background draw counts varied more at 48°. No Windows or hardware GPU claim.

| Elevation | Mean draws before → after | Mean ms before → after |
|---|---|---|
| 48° | 2321.75 → 2190.00 | 79.90 → 80.10 |
| 24° | 2807.50 → 2676.50 | 84.67 → 84.36 |

The bridge jump test checks both travel directions, contact within 12 mm of the surface on approach and landing, hidden shading while airborne and cleanup on vehicle change. The station, gallery drive and seven-locale scenarios passed. The refreshed portrait changed only tile 60. The provisional rating remains 60/100.

## Ambulance unit numbers

Use printed markings on the patient compartment, following the [Stockholm ambulance photograph](https://commons.wikimedia.org/wiki/File:Ambulans.jpg) and [regional vehicle examples](https://www.regionstockholm.se/visuellidentitet/visuell-identitet/visuella-exempel/fordon/). Keep 3 26-9310 on both flanks and the rear. The [comparison](../verification/ambulance-unit-numbers.jpg) shows the original on the left. The flatter digits have a slightly lighter stroke and no raised edges. The wider body and roof issues still limit the rating.

Blender 5.3.1 generated the three flat meshes with tools/build_vehicles.py. The older Ambulans_9310.blend retains the raised lettering for editing. A full export changed unrelated buffers, so only transplant the three number meshes and their node transforms. Compared with e5782f06 all other 585 mesh payloads, 39 materials and embedded plate image match. The builder can also use the tracked plate PNG when the original is absent. A second isolated build using that fallback reproduced the same three replacements. Bob 1.3.1 inspected the exported GLB. Each intentionally open decal has 321 vertices and 311 triangles, down from 17,764 triangles. The GLB fell from 268,746 to 216,387 triangles and from 7,980,124 to 6,790,480 bytes.

On Linux Godot NG 26443087b, tests/ambulance_fittings.gd checked all three flat meshes, patient fittings and 166 exterior parts. The running game retained all three visible number nodes with 933 indices each. Compare the imported scenes in isolation at 900 × 720, 39° vertical field of view, software OpenGL, eight llvmpipe threads, shadowed sunlight. Alternate ABBA BAAB, then invert in a fresh process. Warm four frames and measure twelve per block. Values below are medians of four block means per version per run.

| View | Primitives old / new | First run ms old / new | Reverse order ms old / new |
| --- | ---: | ---: | ---: |
| Positive X side | 33,969 / 21,893 | 19.252 / 17.964 | 20.931 / 18.097 |
| Negative X side | 33,662 / 21,586 | 15.924 / 15.654 | 16.154 / 15.806 |
| Rear | 97,174 / 81,280 | 34.984 / 32.807 | 32.296 / 30.123 |
| Rear quarter | 229,035 / 219,002 | 46.751 / 46.912 | 39.933 / 40.419 |
| Front quarter | 237,223 / 231,630 | 43.634 / 42.714 | 48.095 / 50.842 |

Draw counts stayed equal. All three close views improved in both orders. The wider views show no consistent gain. These isolated measurements cannot establish gameplay FPS or Windows performance.

The [in-game rear quarter](../verification/ambulance-unit-live.png) shows readable rear digits and thinner, partially aliased side digits at a grazing angle. Retain the existing score.

## Doctor SUV glazing

Compared with the Stockholm medical SUV linked under 61, double tint obscured the cabin. The windscreen, both front doors and tailgate now cull back faces at the original 0.38 alpha. The rear privacy panels are unchanged. [Original left, revised right](../verification/doctor-glass.jpg). Paint and markings still limit the score.

Export with `--from-source` to retain the hand-finished master. The only GLB change is removal of doubleSided from Smoked blue glazing. Blender game QA passed with [184,709 triangles at each stage](../verification/doctor-triangles.csv). Unused slots, coincident vertices, UV overlap and hidden face warnings remain accepted for this material change because the binary mesh payload is identical. The dense wire view is hard to interpret. Godot seating tests checked two ray intersections per pane and the active materials. Headlamp tests and all 244 imports passed.

Linux Godot NG Compatibility, 960×760 capture, eight llvmpipe workers, ABBA BAAB, four settling and twelve measured frames per block. Front, side, rear and full vehicle means in ms were 69.33 → 69.36, 76.09 → 69.29, 92.28 → 87.82 and 66.24 → 58.26. Draw counts stayed at 168, 144, 265 and 199. The final view overlapped other tests. These isolated results cannot predict city or Windows FPS.

## Distant cabin detail

The hospital SUV keeps the dashboard, displays, steering and seats. Fourteen smaller console and ventilation meshes use an 18 m visibility range with a 2 m margin. No per-frame script runs. The seating scenario checks the range and the dashboard and seat exceptions.

[Matched isolated captures, original left](../verification/doctor-street.jpg) use the same Linux software renderer and block sequence as the glazing test. Both variants use the revised glass. The generated instrument panel and surround were excluded from both. The near view at 7.5 m and the front and side views at 23 m matched exactly. Seven of 729,600 pixels differed at the oblique angle around 26.5 m.

| View | Original draws | Revised draws | Original mean ms | Revised mean ms |
| --- | ---: | ---: | ---: | ---: |
| Near | 193 | 193 | 64.22 | 62.40 |
| Front | 279 | 219 | 64.66 | 66.72 |
| Side | 186 | 146 | 58.64 | 52.64 |
| Oblique | 235 | 190 | 69.41 | 54.64 |

Distant draw submissions fell 19–22% including shadow passes. Block times varied substantially and the front mean increased. Whole-city and hardware frame rates remain unmeasured for this change.

## Doctor SUV paint

[Stockholm reference](https://commons.wikimedia.org/wiki/File:Akutbil_Region_Stockholm_Volvo_XC90_2024_%28front%29.jpg) for the yellow body and separate lower orange band. [Hospital comparison](../verification/doctor-body-paint.jpg) with the original on the left and the revision on the right. The yellow shell now uses the existing enamel shader with normal detail on its UVs and a rougher road spray band fading from 0.36 to 0.86 m. The pattern is an artistic estimate. The teal and orange film retain their original materials. Material response rises from 55 to 60 in the provisional review. The door bottoms show grain in sunlight and shade. The roof still loses highlight detail and the safety film lacks a convincing reflective response at night.

NG 26443087b on Linux Compatibility. Isolating back-face culling on the original yellow shell changed zero to three pixels in each of 24 exterior views. Four isolated paint comparisons retained 93, 93, 83 and 93 draws. The first wide hospital view had changing background counts and is for visual review only. The headlamp test checks the two safety films, finish inputs and day/night lighting. Doctor seating and the hospital handoff with all three medical responses passed.

Isolated llvmpipe median frame times in ms for four ten-frame batches per version in ABBA BAAB order were 19.95 → 18.19, 30.70 → 34.85, 41.14 → 41.87 and 42.91 → 44.63. Reversing order with eighteen frames per batch gave 37.07 → 26.87, 28.33 → 28.62, 42.46 → 43.75 and 36.30 → 32.54. The door close-up cost slightly more both times. These noisy results establish no general FPS benefit or Windows performance.

## Doctor SUV brake detail

Baseline e0a59173. The four mounting bells and one combined caliper mesh use the existing 18 m visibility range with a 2 m margin. The four steel brake discs, spokes and tyres stay visible. The doctor seating test checks the five range limits, their margins, and the four unrestricted discs.

Rejected three alternatives on pinned Linux NG 26443087b. Culling tyre and graphite wheel back faces slowed three of four isolated views. Removing brake shadows slowed four of six views and changed 1,303 pixels in one close crop. Limiting all nine brake meshes darkened the spaces between spokes, changing up to 265 pixels in the distance.

[Original left and revised right](../verification/doctor-brake-range.png) at 23–26 m. Native pixel crops of 960 × 760 Compatibility frames with directional shadows, eight llvmpipe workers. Four blocks per version in BAAB ABBA order with four settling and twelve measured frames per block, translating the camera by 6 mm per step then returning. Compare the first capture per version. The near control is outside the montage.

| View | Draws before → after | Median ms before → after | Changed pixels |
| --- | --- | --- | --- |
| Near control | 193 → 193 | 71.27 → 69.51 | 0 |
| Front | 219 → 204 | 68.22 → 60.27 | 0 |
| Side | 146 → 136 | 54.51 → 55.95 | 35 |
| Front quarter | 190 → 178 | 72.82 → 54.78 | 19 |
| Opposite side | 219 → 204 | 51.18 → 46.16 | 30 |
| Rear quarter | 146 → 136 | 68.32 → 62.69 | 42 |

Timings varied across blocks. These isolated draws and frame times do not establish city-wide FPS or Windows performance. The material rating is unchanged.

## Armoured police vehicle surfaces

[Göteborg street photograph](https://commons.wikimedia.org/wiki/File:Sandcat_Polisen_G%C3%B6teborg_2009-06-24_1.jpg) and [Swedish police vehicle photographs](https://feber.se/bil/art/153852/polisens_sandcat/) informed the dark body, recessed windows and contrast with the surrounding trim. [Police yard comparison](../verification/armoured-body-glass.jpg) with the original on the left. The driver and seat backs read more clearly through the windscreen. The bonnet has a broader highlight and retains fine grain at close range. The lower doors and hinges still look uniformly clean. Material response moves from 55 to 60. Other axes remain unchanged.

Baseline a9e0396b. All ten connected glass shells in the GLB have positive signed volume and paired opposite edges across 408 triangles. Cull inward views of the back faces, preserving 0.38 alpha. The two navy panel meshes share a dielectric finish with mapped roughness and normal detail. Keep the original two-sided rendering on the panels because one contains open edges.

Pinned NG 26443087b on Linux Compatibility, 960 × 760 llvmpipe. Four alternating ten-frame batches per version in each isolated view retained 38, 38, 36 and 37 draws. Median frame times in ms were 16.79 → 16.63, 16.61 → 16.47, 16.18 → 15.58 and 16.63 → 16.67. These near-refresh timings do not establish an FPS improvement. The city views are for appearance only. Model, driving, yard exit and seven-locale gallery tests passed.

## Armoured vehicle hidden faces

Baseline eef3ae96. The four rubber surfaces contain 29,952 triangles in 260 closed components. The main black trim surface contains 24,016 triangles in 171 closed components. Every component has positive signed volume in the GLB and paired oppositely directed edges. Imported positions coincide on 64 directed edges per tyre and six on the trim. Counting both directions with multiplicity leaves no unmatched edges. The model test checks this separately per surface and keeps the stricter unique-edge requirement for glass. Other black trim and the steel inserts include open surfaces and retain their original materials.

[Six inspection views](../verification/armoured-closed-trim.jpg). Pinned NG 26443087b on Linux Compatibility, 960 × 760, eight llvmpipe workers and directional shadows. Compare the current assembly against the same assembly with the five new overrides cleared. Alternate four blocks per version with four settling and twelve measured frames, moving the camera 6 mm per frame then returning. The first prototype ran faster in the four exterior views and slightly slower in both wheel views. The table uses the installed implementation and reports median block time in ms. Pixel differences compare the first capture per version.

| View | BAAB ABBA before → after | ABBA BAAB before → after | Pixels changed in each run |
| --- | --- | --- | --- |
| Front quarter | 50.00 → 46.15 | 54.36 → 43.37 | 3 |
| Front | 45.71 → 36.66 | 52.36 → 40.27 | 1 |
| Side | 52.65 → 41.49 | 52.86 → 45.42 | 1 |
| Rear quarter | 53.32 → 47.30 | 59.63 → 54.98 | 1 |
| Front wheel | 40.89 → 36.15 | 50.69 → 37.02 | 0 |
| Rear wheel | 40.86 → 32.32 | 36.58 → 31.16 | 1 |

Draws stayed at 76, 73, 95, 98, 44 and 30 respectively. No visible openings in the comparison. The model, driving, yard exit and seven-locale tests passed. These isolated results do not measure city frame time or Windows performance.

## Police SUV glass

The [Sveriges Radio patrol photograph](https://sverigesradio.se/artikel/kameror-inne-och-ute-sa-ser-polisens-nya-bilar-ut) shows a bright sky reflection across the front pane, a defined pillar edge and darker flanks. Compare the original on the left with the new finish on the right. These captures are from the existing playable road ID 12. The private generated vehicle studies are separate.

![Patrol SUV front, side and rear in daylight and two night views](../verification/police-suv-glass.jpg)

Both occupant lookups searched for a paint name instead of the imported cabin node. Select the transparent laminated surface on the shared roof mesh once during assembly for all four roles. The glass uses a cooler tint with alpha 0.39, zero metalness, specular 0.28 and roughness 0.175. The painted roof, mirror glass and light lenses keep their own materials.

Linux Godot NG 26443087b, Radeon Compatibility at 960 × 760. The initial start point placed a collectible star in front of the windscreen. Repeat both versions at x = −17 m, z = 2.35 m with the same camera and light per pair. One of eight views was obstructed and excluded from visual assessment. All eight pairs had equal primitive counts. In the daytime side crop (160,277) to (800,485), 26,815 pixels changed by at least two grayscale levels. Their mean fell from 141.88 to 118.14 on the 0–255 scale. The rear seat shapes and the driver remain visible. Reflections along the side are less distracting. The front and rear still share a tint and the rear quarter graphics need refinement.

The gallery drive checks the actual material on the player, parked, station and traffic copies and exercises driving, steering and braking. Station gates and display distance scenarios passed. Material estimate 60 → 65. The overall estimate is now 65/100.

## Ambulance yellow paint

The [Swedish ambulance builder’s photos](https://www.ambulansproduktion.se/produkter/chevrolet-ambulans/) show yellow paint across the separate patient module in daylight. They guide the appearance only. The seven yellow panels now share a nonmetallic finish with lower specular intensity. Only the bonnet and patient module have UVs for the fine normal and roughness maps.

![Six views with original paint on the left of each pair and revised paint on the right](../verification/ambulance-yellow-paint.jpg)

Godot NG 26443087b on Linux, AMD Radeon Compatibility, seed 74, paused at 960 × 760 with a 43° camera. Reversing the comparison order with the imported finish reproduced all six pairs. In the overhead roof crop (x 240–689, y 120–599), green reached 255 in 216,000 of 216,000 pixels before and zero after. Mean RGB changed from (249, 255, 143) to (233, 244, 106). Decals, lights and seams stayed visible. Draw counts matched within every pair. No frame rate gain established.

Material response rises from 60 to 65. Likeness holds the overall score at 60. The upper stripe, rear glazing, lamp layout and [dimensions](vehicle-dimensions.md#pickup-ambulance) still differ. The fittings, closed surfaces, wheels and seating scenarios passed.

## Rear door vinyl

The [builder’s rear photograph](https://www.ambulansproduktion.se/wp-content/uploads/2023/11/Chev709back.webp) shows blue service lettering below the glazing and tapered green strips beside the upper lamps. The [front photograph](https://www.ambulansproduktion.se/wp-content/uploads/2023/11/Chev709front.webp) confirms the pickup layout. Keep the game’s double doors, unit 3 26-9310 and AXL 310 plate. Fit AMBU and LANS to separate skins, with 46 mm clearance on each side of the centreline. The raised number clears the door tops and the strips run above the work lights.

![Previous and revised markings in daylight, at an angle and at night](../verification/ambulance-rear-vinyl.jpg)

Blender 5.3.1 reimported both the generated and delivered GLBs. The new lettering uses 183 triangles instead of 8,600. Both strips together add four triangles to the existing green surface. All faces pointed outwards, with no triangle crossing the door gap in the blue lettering. The delivered GLB has 207,974 triangles, 39 materials and one texture. Khronos validation reported zero warnings or errors. Godot NG 26443087b passed fittings, wheel, seating and closed surface scenarios.

Likeness rises from 60 to 65 for the upper markings and door fit. This puts the provisional minimum at 65/100. The split windows, rectangular tail lamps and [body dimensions](vehicle-dimensions.md#pickup-ambulance) still differ from the single-door reference. The digits remain hard to read at night.

With seed 74 and a fixed 42° camera, six 960 × 760 Linux Compatibility captures (llvmpipe) covered front, front quarter, side, rear and two night views. The vinyl alone added one draw in the rear view. Disabling shadow casting on the three flat number markings and rear service lettering produced six pixel-identical OpenCV comparisons against the revised model with shadows. The body panels still cast shadows. Relative to the original, the final captures saved four draws per view and five at the rear. Reported primitives fell by 2,894–7,856 per frame. No GPU frame-rate improvement is established.

## Patrol car finish

Road ID 1 retains the twin spokes and Swedish markings. The [patrol vehicle photograph](https://commons.wikimedia.org/wiki/File:BMW_X5_Police.jpg) shows pale metal spokes against a dark barrel, with darker privacy glass than the windscreen. The [Swedish patrol photograph](https://commons.wikimedia.org/wiki/File:Polisbil_Volvo_V70.jpeg) is the livery reference. The Godot importer applies satin silver to the spoke recesses, preserves the polished edges and changes the rear glass from metallic to dielectric. The taxi retains its own settings. The original GLB is unchanged.

![Original and revised patrol car in the city, with rear glass and wheel crops](../verification/patrol-car-finish.jpg)

With the original material on the left and the revised material on the right, the brake disc and spoke webs are easier to distinguish. OpenCV mean grayscale rose from 77.8 to 92.2 in the wheel crop (x 285–619, y 280–629). Rear glass fell from 84.0 to 71.1 (x 340–614, y 316–384). Values use the original 960 × 760 frames. Material response rises from 60 to 65, bringing the provisional minimum to 65/100. The wheel and lamp designs differ from the photograph, and the rear plate area still needs closer review.

### Rendering checks

Godot NG 26443087b, Linux Compatibility on llvmpipe, seed 74, fixed 42° camera, two night and six daylight views. The material edits alone held draw and primitive counts constant. The 32 reflective side patches and the rear badge no longer cast separate shadows over the body. Removing just the patch shadows left four captures identical. OpenCV detected up to 801 changed pixels in the other four, including fine shadow edges. Final savings relative to the original follow the camera order.

| Camera | Fewer draws | Fewer primitives |
| --- | ---: | ---: |
| Front | 41 | 5,444 |
| Front quarter | 43 | 5,364 |
| Side | 33 | 3,900 |
| Rear | 41 | 4,672 |
| Rear quarter | 40 | 6,194 |
| Wheel | 67 | 6,976 |
| Night rear quarter | 33 | 3,900 |
| Night front quarter | 33 | 4,750 |

The Radeon was busy with another workload. These counts do not establish an FPS improvement.

### Rear lettering in seven languages

The tailgate lip covered the bottom of the police marking. The revised lettering follows the slope above it. A 9 × 7 grid across the lettering plane measured 2.54–7.18 mm clearance along the longitudinal axis against the imported tailgate triangles. The ambulance uses the actual rear-facing normal for the new vinyl. Each translated half ends 46 mm from the centreline. Translated ambulance labels use one additional text surface per vehicle. Swedish keeps the combined native mesh.

![Ambulance and police rear labels in Swedish, English, German, Spanish, French, Finnish and Norwegian Bokmål, from top to bottom](../verification/emergency-rear-locales.jpg)

The patrol glazing and closed surface tests check imported materials, sorting, shadow surfaces and geometry. The live vehicle localization scenario checks the translated text, door bounds and outward orientation across the seven locales. Catalog checks passed without changes to the translations. The police display distance and rain drive mix scenarios also passed.

## Touring cases

The [Swedish patrol photograph](https://commons.wikimedia.org/wiki/File:Swedish_police_on_motorcycles.jpg) informed the white rounded covers, dark lower cases and blue markings. The game retains its lime patches and generic hardware. Bob 1.3.1 lofts both watertight solids in `tools/patrol_pannier.bob` before the Blender build above mirrors them. The 1.5 mm film offset avoids coincident surfaces. The side patches stop 11 mm below the latch bases. The case supplies the shadow behind each patch.

Only the ten luggage meshes changed in the shipped GLB. The other 320 retained their previous geometry, UVs and finishes to avoid unrelated Blender repacking. The Khronos validator found no errors or warnings. The Blender game audit on the reimport passed with 343 warnings. On the editable source the audit still reports 15 existing contact findings on the knee grips, front mudguard, fairing and lettering, down from 16 findings on the previous source. None involve the cases. The station scenario checked both rear strips, mounting, wheels, warning lights and all three inspections. The gallery test passed in seven languages. The gallery thumbnail was not recaptured.

[Fixed views and OpenCV differences](../verification/patrol-panniers.jpg) show the old bike, revised bike and amplified absolute differences from left to right. Godot NG 26443087b ran in Linux Compatibility mode with llvmpipe at 960 × 760, seed 74 and a 42° field of view. The asset dropped from 65,407 to 65,323 triangles. Draw calls fell by 6, 4, 8, 4, 4, 4, 4 and 4 in row order. No frame-rate change was measured.

Provisional score **65/100**. The two-tone shell and recessed seam improve finish and likeness. The top box remains a simplified black case, the reflective film has no directional return and rider clothing still differs from the reference.
