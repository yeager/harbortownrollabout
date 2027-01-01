# Open cars and touring vehicles

[Road IDs 46–49](../verification/east-fleet-0.jpg) and [50–53](../verification/east-fleet-1.jpg) show paired daylight views. The two towing combinations use a wider stretch of road to keep the trailers visible. Scores cover the visible vehicle assembly, with separate character and animation reviews still needed.

| Road ID | Reference | Assessment |
| --- | --- | --- |
| 46 | [Turbo cabriolet](<https://commons.wikimedia.org/wiki/File%3APorsche_911_Turbo_Cabriolet_RUF_BTR_%281987%29_%2853998868727%29.jpg>) | The lamps and rear wing are distinctive. The square bumper and narrow wheel arches lose the broader stance of the reference. |
| 47 | [Military utility vehicle](<https://commons.wikimedia.org/wiki/File%3A1942_Willys_MB_%22Jeep%22_%28VFF_182%29.jpg>) | The split screen, vertical grille and spare are convincing. The original pale olive finish and flat discs prompted the [wheel revision](#off-road-wheels). Verify signals near the rear corners. |
| 48 | [Convertible tourer](<https://commons.wikimedia.org/wiki/File%3ABentley_Continental_GTC_1.jpg>) | The [revised lamps](#grand-tourer-front) have distinct surrounds. The [revised shoulders](#grand-tourer-roof-and-shoulders) rise over both axles. The [interior](<https://commons.wikimedia.org/wiki/File%3A2009_blue_Bentley_Continental_GTC_side.JPG>) has more pronounced seat bolsters. |
| 49 | [Low-profile motorhome](<https://commons.wikimedia.org/wiki/File%3AAdria_Matrix_670_SL_%2801%29.jpg>) | The white shell and high windows are recognisable. Flat, very dark glass, plain sides and an overly rounded cab transition weaken the match. Inspect front indicator positions. |
| 50 | [Utility quad](<https://commons.wikimedia.org/wiki/File%3APolaris_Sportsman_ATV_quad_bike.jpg>) | The winch, raised racks and footboards read well. The fenders are smoother and narrower than the photo. The rear lamps are tiny in daylight. |
| 51 | [Conventional tractor](<https://commons.wikimedia.org/wiki/File%3APet_trak_379.JPG>) | The tall stacks, tank and long bonnet convey the correct proportions. Trailer panels and the sleeper finish look uniform. The frontal photo offers limited evidence for the trailer. |
| 52 | [Twin-axle caravan](<https://commons.wikimedia.org/wiki/File%3AAirstream_trailer.JPG>) | The curved alloy corners and tandem wheels suit the reference. The window band is fragmented and the towing vehicle shares the plain finish of ID 49. Check signal fit separately with the trailer attached. |
| 53 | [Conversion van](<https://commons.wikimedia.org/wiki/File%3AChevrolet_G-Series_conversion_van_G20_-_Netherlands.jpg>) | The ladder and chrome bars read well. The artwork adds colour, but the cab has a short, flat nose and the windscreen frame appears thin. |

## Quad indicators

The original signals used generic body bounds. The revised front pair sits on the leading cargo crossbar while the rear pair illuminates the two existing amber lenses. [Right signal in daylight](../verification/atv-lights.jpg) shows the front lamp above the headlight and the small rear flash below the rack.

The pinned Linux gallery drive checked both directions, the inactive side, front mounting intersection and rear mesh identity. All 77 road vehicles and three special launches passed. Night visibility and moving rider clearance remain open.

## Motorhome revision

[Daylight close-ups](../verification/camper-lights.jpg) show the right indicators under the headlamps, tail lamps and articulated caravan lamps. Each pair follows its own housing. Nine points per lens intersect the imported rim triangles on both configurations, including the front corners that initially missed the bevel.

The six living-area panes share an opaque material. A view-dependent gradient approximates sky tint over the insulated panels. The lower glazing still reads very dark and the rounded transition above the cab needs more definition against the motorhome photograph. ID 49 moves from 45 to 50 overall. ID 52 stays at 50 despite improved signal placement.

The pinned Linux gallery drive passed all 77 road vehicles and three special launches. The campsite phone job passed alignment, stopping, reward and receipt checks with a maximum approach articulation of 18.76 degrees. Night readability and frame time remain unmeasured.

## Motorhome side trim

The [side reference](https://commons.wikimedia.org/wiki/File%3AAdria_Matrix_670_SL_%2801%29.jpg) shows two vertically spaced vents, a dark wedge and a thin lower stripe. The [comparison](../verification/camper-trim.jpg) shows the original on the left. The stripe stops before the door seal and the wedge fits between the existing windows and the rear hatch. Both sides use the same simplified treatment. The vents and seals share a satin finish, so the alloy still needs a distinct response. The dark lower glazing, rounded cab transition and separate caravan shell remain unchanged. Both configurations provisionally reach 55/100.

The pinned Linux gallery tests passed for IDs 49 and 52, including the six glazed panes and the single trim surface. The articulated campsite test passed with 18.76° maximum approach angle. All 226 trim triangles agreed with their vertex normals. Replacing the six separate seals reduced the shared motorhome from 50,086 to 49,184 base triangles including the new details.

Isolated motorhome without trailer, Linux llvmpipe Compatibility at 960 × 760 with directional shadows. ABBA BAAB, four warmup frames per block and 96 measured frames per variant per view. Concurrent compilation and other CPU work make timings provisional. Draw counts fell throughout, but the rear view slowed and three p95 values increased. No gameplay FPS gain established.

| View | Mean ms before → after | p95 ms before → after | Draws before → after |
|---|---|---|---|
| Side | 43.29 → 37.68 | 55.31 → 50.23 | 643 → 630 |
| Front quarter | 48.55 → 47.84 | 59.21 → 61.37 | 886 → 869 |
| Vent detail | 46.47 → 41.54 | 58.02 → 62.31 | 177 → 170 |
| Rear quarter | 46.47 → 51.00 | 60.94 → 67.83 | 589 → 579 |

## Off-road wheels

The [1942 utility vehicle reference](https://commons.wikimedia.org/wiki/File%3A1942_Willys_MB_%22Jeep%22_%28VFF_182%29.jpg) shows alternating tread shoulders, recessed wheel faces and muted olive paint. The [four-view comparison](../verification/utility-wheels.jpg) shows the original on the left. The road rims now have a rolled lip and a shaded channel around the five studs. The staggered tread is shared across four rolling wheels and the scaled spare. The paint is darker and less glossy. The simplified square tread edges, bright headlamps and bare body still limit the match. The provisional minimum rises from 50 to 60.

Both rim profiles passed winding checks on all 680 triangles each. The pinned gallery drive checked steering, movement, braking, reverse and common tread geometry attached to the original pivots. The isolated model fell from 71,222 to 58,382 base triangles. Ninety separate tread objects became five.

Linux llvmpipe Compatibility, isolated GLB with directional shadows, 960 × 760. ABBA BAAB, four warmup frames per block and 96 measured frames per variant per view. Other CPU activity varied. The reduction in draw calls was consistent. Full-city, hardware GPU and Windows performance remain unmeasured.

| View | Mean ms before → after | p95 ms before → after | Draws before → after |
|---|---|---|---|
| Front wheel | 24.49 → 22.14 | 27.85 → 26.33 | 371 → 283 |
| Front quarter | 33.74 → 25.65 | 45.96 → 33.33 | 704 → 534 |
| Rear quarter | 38.96 → 30.72 | 49.22 → 36.65 | 704 → 534 |
| Side | 44.47 → 38.60 | 58.55 → 51.53 | 730 → 560 |

## Grand tourer front

The [front three-quarter reference](https://commons.wikimedia.org/wiki/File%3ABentley_Continental_GTC_1.jpg) shows four distinct round projectors with reflective bowls. In the [comparison](../verification/tourer-front.jpg), the original white discs on the left overlap and disappear into the bonnet. The new housings follow the two local slopes. Dark gaskets separate the faceted chrome bowls from the paint. The stylized glass and shallow shoulder profile still limit the match. The provisional minimum rises to 55/100.

The pinned gallery drive checked both grille batches, all four beam origins and the day/night switch. For each front-facing section of the four housings, the test casts rays from the mesh vertices toward the actual body triangles and requires 1–45 mm clearance. The grille preserves the clipped profiles of 38 upper bars and 73 lower bars in two surfaces. The complete isolated model rises from 40,176 to 40,592 triangles.

Linux llvmpipe Compatibility, isolated model at 960 × 760 with directional shadows. ABBA BAAB, four warmup frames per block and 96 measured frames per variant per view. Mean changes were small and the close-up p95 increased slightly. No full-city or hardware FPS inference.

| View | Mean ms before → after | p95 ms before → after | Draws before → after |
|---|---|---|---|
| Headlights | 28.46 → 28.20 | 31.95 → 32.30 | 300 → 271 |
| Front quarter | 18.83 → 18.05 | 22.41 → 21.57 | 493 → 275 |
| Grille | 28.86 → 27.86 | 34.73 → 32.94 | 569 → 359 |
| Opposite corner | 31.16 → 30.96 | 36.81 → 35.86 | 595 → 388 |

## Classic sports car enamel

The [rear three-quarter photograph](https://rennlist.com/forums/market/1352871) shows solid red bodywork with a narrow reflection along the shoulder and dark spoiler trim. [Five views, original left](../verification/classic-sports-enamel.jpg) show the reduced metallic shading below the shoulder. The import keeps the factory red and maps fine normal and roughness variation through the existing UVs. Metallic falls from 0.22 to zero and roughness from 0.33 to 0.255. The values are visual estimates. Material rises from 55 to 60 and the provisional rating to 60/100. The squared bumpers, narrow arches and overbright front lenses remain visible.

Godot NG 26443087b compared nine painted surfaces against the previous import. All preserved base color, face culling and filter settings. Another 224 surfaces retained base color, culling, metallic, roughness and normal enablement. The paint_workshop test covered the player, dirt coat and parked copy, repainting and factory restoration.

Linux Compatibility with eight llvmpipe workers at 960 × 760 alternated the original and revised imports in ABBA BAAB order. Each block settled for four frames then timed twelve. Draws and primitives matched in all five views. Mean milliseconds in sheet order were 48.67 → 47.50, 49.17 → 55.84, 60.55 → 58.16, 46.68 → 36.39 and 30.74 → 33.55. Concurrent CPU load varied. No FPS gain is established. Anisotropic filtering slowed all five views in a separate trial. Culling the eight closed panels changed one to seven high-contrast pixels per view and gave mixed times. Keep the original mip filter and two-sided rendering, including the open roof.

[Street views](../verification/classic-sports-street.jpg) show Axel with factory paint and Alma with a blue workshop finish at opposite steering locks. Check the front tyre clearance and the apparently open roof glazing in a future geometry pass.

## Front wheel wells and roof seam

The [coupe reference](https://rennlist.com/forums/market/1352871) guides the outer arch silhouette. Internal depth is inferred from the steering envelope. Before the repair each front tyre intersected the pressed shell at 54 of 67 sampled angles, starting at ±7 degrees. The cutter now reaches 155 mm farther inboard. The footwell and carpet start 40 mm farther back to preserve the partition. Axle positions, outer arch profile and steering limits are unchanged.

Run `blender -b --factory-startup --python-exit-code 1 -P tools/check_turbo_clearance.py`. Blender 5.3.1 found no tyre intersections with the exported shell or carpet at one-degree intervals from −33 to +33. This samples one rolling orientation. After joining split vertices, the upper glass and roof meet. All 104 open canopy edges are below 0.83 m at the omitted underside and end caps. No glazing geometry change was needed.

Bob inspection showed changes only to the body and carpet in the geometry summary. The body stayed watertight and fell from 2,292 to 2,278 triangles. Blender game checks found zero errors, 70 source warnings and 249 reimport warnings, including split vertices. Wire and random-color views were reviewed for both. Pinned Godot NG 26443087b passed turbo_rear_seating. [Street crops](../verification/turbo-clearance.jpg) show the previous model at left and the revised one at right at both verified steering locks. Passenger selection varied between runs. The hidden inner clearance is measured by the mesh test. No frame-rate or rating change claimed.

## Grand tourer wheel wells and intakes

The [blue coupe photograph](https://www.gq-magazine.co.uk/article/new-bentley-continental-gt-video-review) shows the rising front arch and lower bumper openings. The inner dimensions are inferred from the steering envelope. Each front tyre intersected the original shell at 64 of 67 angles. Deepening each front recess by 185 mm preserves the outer profile, axle and steering range. The lower intake bezels now reach the bumper, with the backing and clipped lattice aligned along each opening's tangent. The bars finish inside the perimeter to avoid coincident faces.

Run `blender -b --factory-startup --python-exit-code 1 -P tools/check_turbo_clearance.py` to test the delivered coupes. Both front tyres on both cars cleared the body and carpet from −33 to +33 degrees at one-degree intervals at the exported rolling orientation. The grand tourer test also checks three bezel connections and contact between all 73 bars and their backing.

Bob reported 40,176 triangles in each raw grand tourer GLB. This count excludes Godot additions. Blender 5.3.1 game checks found three detached intake parts in the source after the wheel repair. An intermediate deeper lattice introduced coplanar faces. The final source and reimport passed with zero errors and 75 and 253 warnings respectively, including n-gons in the source and split vertices after import. Reviewed wire and random-color views from four directions.

[Street views](../verification/tourer-clearance.jpg) show the original at left and the revised car at right. Godot NG 26443087b confirmed both 33° locks with Axel and Alma on Linux Compatibility. The filtered vehicle_gallery_drive passed starting, steering, braking and reversing. The amber front indicators appear to project beyond the bumper. The shoulder and reference likeness still limit the rating to 55/100. No frame-rate change was measured.

## Grand tourer indicators

The [bumper marker reference](https://www.ebay.com/itm/297173224994) shows a compact amber strip. The game uses a simpler rectangular flashing lens. The former front pair sat at model x = ±0.783 m, y = 0.485 m, above the bumper and beyond the receding sides of the nose. The new pair is centred at ±0.610 m beside the grille. Rear lenses now sit lower on the straight part of the bumper.

The original failed the new tourer_indicators test at x = 0.751 m. Both flash cycles now pass. Twelve samples per lens check at least 2 mm of mounting depth and 2 mm of exposed lens at the actual body or bumper triangles. The grand tourer vehicle_gallery_drive passed. Shape and reference likeness still limit the rating to 55/100.

On AMD Linux with pinned Godot NG 26443087b, the model-specific mounts skip the generic mesh scan. On CPU 6, after two warmup rounds, twenty alternating pairs of thirty fits on the imported vehicle took a median 829.5 µs per fit before and 340.9 µs after. All twenty pairs improved. The timer excludes node cleanup and controller creation. This is setup work and provides no evidence of improved driving FPS.

[Front, oblique and rear views](../verification/tourer-indicators.jpg) compare previous mounts at left with new mounts at right. A discarded capture changed the model without refreshing the seated pose, leaving the driver above the roof. Selecting the vehicle before starting and refreshing the pose put the top centre of the driver hair bounds 105 mm below the roof in the recorded frame.

## Grand tourer roof and shoulders

The [Anglia Car Auctions side view](https://angliacarauctions.co.uk/auctions/2718-30-Aug-2025/10223~4-2004-bentley-continental-gt) and [Collecting Cars rear quarter](https://collectingcars.com/for-sale/2006-bentley-continental-gt-5) show the roof arch and a pronounced rise behind the door. [Three isolated comparisons](../verification/tourer-shoulders.jpg) show the previous car at left. The crown rises from 1.28 to 1.39 m with the side seals and pillars moving with the glass. The front shoulder rises 46 mm and the rear 93 mm at the axles. These are visual estimates. The rear deck remains long, the wheels are plain and the lamps still look too bright in the isolated front view. Shape rises from 55 to 65 and reference likeness from 55 to 60. The provisional minimum is 60/100.

Blender 5.3.1 game checks passed the generated source and independently reimported car with 75 and 253 warnings respectively. Reviewed wire and random-color views. Both tyres cleared the body and carpet through 67 steering angles. All three lower intakes and 73 bars remained seated. Godot NG 26443087b passed tourer_indicators and the grand tourer vehicle_gallery_drive including the headlamp fit checks.

Compatibility on Linux llvmpipe with eight workers, 960 × 760 and shadows alternated old and new imports in ABBA BAAB order. Four settling frames preceded twelve measured frames per block. Mean milliseconds changed from 32.82 to 34.80 rear, 30.37 to 27.17 front, 20.40 to 20.16 side, 24.13 to 27.07 head-on and 15.97 to 15.76 distant. The side view added one draw while other draw counts held. No consistent speedup.

Bob counted 40,176 triangles in each GLB. [Street views](../verification/tourer-roof-street.jpg) show Axel and Alma with opposite steering locks. At the top centre of the hair bounds the vertical gaps to the roof measured 217 and 240 mm. From the side the light through the upper glazing makes the painted roof look narrow. Recheck the extent of the roof panel against a view from above.

## Grand tourer roof width

The [overhead coupe drawing](https://dimensionsguide.s3.amazonaws.com/10-TRANSPORT/SPORTS-CARS/BENTLEY-CONTINENTAL-GT/Dimensions-Transport-Sports-Cars-Bentley-Continental-GT.jpg) shows the painted roof following the window surrounds. It depicts a later generation, so only the relationship between panels informed the change. [Godot close-ups](../verification/tourer-roof-width.jpg) show the previous car on the left. The raised ends of the pillars still look like separate tubes. Keep the minimum at 60/100.

On each reimported GLB, intersect the upper surround edges with transverse planes at the 16 painted loft rows. Compare the innermost absolute lateral coordinate with the outer paint edge on each side. The previous 11.6–80.9 mm exposed glass strip is gone. Paint now extends 7.0–7.5 mm under the trim in plan at all 32 points.

Bob counted 40,176 triangles in both versions. Blender 5.3.1 source and delivery checks returned zero errors and 75 and 253 warnings respectively. Reviewed wire and random-color views. Both tyres cleared 67 angles, all 73 bars remained seated and Godot NG 26443087b passed tourer_indicators and the grand tourer gallery drive.

With the same Linux llvmpipe setup and alternating test order as the shoulder check, mean frame times in milliseconds changed from 37.92 to 37.07 overhead, 45.31 to 47.97 oblique, 28.22 to 30.90 side, 35.83 to 35.60 front and 20.29 to 19.66 distant. Draw counts held. No consistent speedup.

## Grand tourer pillars

The [2005 coupe rear quarter](https://www.privatecollectionmotors.com/used-vehicle-2005-bentley-continental-gt-gt-c-325/) has a smooth transition from the side glazing to the roof. [Godot comparisons](../verification/tourer-pillars.jpg) show the old raised tubes on the left and the flatter pillars on the right. The rear pillars still look narrow. Keep the minimum at 60/100.

The new pillar test in tools/check_turbo_clearance.py failed on the previous GLB and passed on the replacement. Across the centre band from −240 to +230 mm longitudinally, the outermost points of the four ends were 34–47 mm proud and now sit 1.7–2.4 mm beneath the crown. The steering and intake checks passed. Blender 5.3.1 source and delivery QA had zero errors and 75 and 253 warnings. Reviewed wire and random-color views. Godot NG 26443087b passed tourer_indicators and the grand tourer gallery drive.

Bob counted 40,176 triangles before and 39,848 after. The Linux llvmpipe setup above ran ABBA BAAB and then BAAB ABBA. Mean frame times in ms for the two runs follow.

| View | Old | New | Old reversed | New reversed |
| --- | ---: | ---: | ---: | ---: |
| Overhead | 31.44 | 32.48 | 41.51 | 43.67 |
| Front quarter | 46.40 | 47.80 | 45.54 | 42.30 |
| Rear quarter | 45.05 | 46.01 | 46.27 | 44.23 |
| Front | 36.32 | 37.29 | 38.65 | 39.22 |
| Distant | 28.88 | 33.58 | 30.51 | 32.34 |

Draw counts held. Distant primitives rose from 55,496 to 55,864 and three views were slower in both orders. The machine was busy and the gallery check overlapped the start of the second run. Retain the visual correction and investigate distant detail separately. No speedup established.

## Grand tourer front setup

At the 14 m camera the right windscreen pillar alone drew 488 primitives at normal bias and 332 at half bias. With the game grille and lamps fitted, applying half bias to all Continentale-prefixed parts reduced that view from 59,868 to 54,352 primitives but changed 240 pixels. A closer rear quarter changed 1,524 pixels including the window surrounds. Three of five views took longer. Suppressing shadows on the two grille lattices saved 2,828 primitives but changed 6,063 pixels near the front. Neither experiment shipped.

Instead, retain the two immutable reflector meshes across fits. The first fit still constructs them. The updated tourer_indicators test checks that two cars share geometry but have independent material overrides, then exercises both flash cycles and 48 mounting points. It passed along with the grand tourer gallery drive on Godot NG 26443087b.

Headless Linux timings cover only tourer_front.fit on fresh instances. Eight blocks in ABBA BAAB order and a second run in reverse each dropped the first fit per block and measured 88 fits per version. Median time fell from 2.352 to 0.939 ms and from 7.173 to 4.510 ms under varying load. The reflector surface arrays matched byte for byte. Five paired 960 × 760 Linux llvmpipe views of the fitted car matched exactly in RGB. This reduces repeated setup cost only. No sustained frame rate or Windows result is established.

## Quad saddle

The [two-up seat cover reference](https://www.ebay.com/itm/155135579129) shows dark panels with contrasting seams. In the [paired views](../verification/quad-saddle.jpg), the original saddle on the left reflects light like the frame trim. The replacement on the right uses nonmetallic vinyl with a rougher insert and orange piping on both cushions. The molded shell stays dark. Material and provisional overall scores rise from 55 to 60. The seat still lacks the reference's contoured padding and ribs.

Road ID 50 passed the menu driving test, including active cushion materials, grain texture, backing, steering and braking. Isolated Godot NG 26443087b Compatibility results below use Linux llvmpipe at 960 × 760. Each time is the median of four six-frame means per finish in ABBA BAAB order with four settling frames per block.

| Light and view | Draws each | Original ms | Vinyl ms |
| --- | ---: | ---: | ---: |
| Bright front quarter | 1540 | 55.78 | 52.64 |
| Bright close | 1342 | 37.49 | 46.92 |
| Bright rear | 376 | 35.27 | 33.81 |
| Dim front quarter | 1540 | 56.95 | 54.60 |
| Dim close | 1342 | 44.31 | 50.61 |
| Dim rear | 376 | 35.88 | 35.89 |

The material costs more when the seat fills the screen. These samples establish no general gameplay FPS gain or Windows result.

[City comparisons](../verification/quad-saddle-city.jpg) show the seated driver from three angles in daylight and at night. The rear shell stays unchanged and the seam remains visible behind the rider.

## Motorhome glazing and vents

[Daylight comparison](../verification/camper-reflections.jpg) and [opposite side in low light](../verification/camper-dusk.jpg) put the previous model on the left. The [side photograph](https://commons.wikimedia.org/wiki/File%3AAdria_Matrix_670_SL_%2801%29.jpg) and [additional vehicle gallery](https://campercenterrotterdam.nl/camper-kopen/details/kampeerauto/1045560-adria-matrix-m-670-sl-160-pk-lengtebedden.html/) informed the smoked glazing and light metal vent surrounds. Both motorhomes use the existing Portland Landing Pad panorama by Greg Zaal, Poly Haven, CC0. The reflection follows the camera and dims with the surface lighting. It cannot show passing game traffic. All six insulated windows remain opaque.

Each of the four vents has eight sloping blades with a 9 mm projection. Vertex colors separate satin alloy from graphite seals in one surface. The shared motorhome retains 49,184 base triangles. Four daylight views on pinned Linux llvmpipe Compatibility retained 101, 260, 511 and 468 draw calls. Mean frame times in ms were 29.61 to 27.61, 23.51 to 22.17, 27.47 to 27.42 and 17.49 to 17.67. Short static samples with timing spikes cannot establish a driving FPS gain.

Material response rises from 55 to 60 on both entries. The standalone motorhome remains at 55 overall because the cab transition is too round. The combination reaches 60 provisionally. The caravan shell still needs separate work.

Both gallery driving tests passed, including the blade counts and glass texture checks. The campsite test verified approach, parked alignment, payment and receipt with a maximum articulation of 18.76 degrees.

## Motorhome roof transition

[Front and profile comparisons](../verification/motorhome-crown.jpg) and [both sides](../verification/motorhome-sides.jpg) show the previous model on the left. The [panoramic roof reference](https://www.peterrobertsmotorhomes.co.uk/new-adria-matrix-670-sl) and [side photograph](https://commons.wikimedia.org/wiki/File%3AAdria_Matrix_670_SL_%2801%29.jpg) guided the sloped fairing. It bridges the ledge above the windscreen and supports the forward edge of the roof unit. The exterior glass is opaque. The original insulated shell remains beneath it. The standalone silhouette rises to 65 and likeness to 60. Both entries now score 60 overall. The short bonnet and plain rear wall still limit the resemblance.

The fairing shares the trim surface. The six side panes and roof glass share a second surface. All 462 trim and 1,134 glass triangles agreed with their vertex normals. Both configurations passed the gallery driving and seven-opening checks. The campsite task passed with a maximum articulation of 18.76 degrees.

Pinned Linux Compatibility on llvmpipe against 435efdbb, four eight-frame samples per variant per view in ABBA BAAB order. Base triangles rose from 49,184 to 49,426. Draw calls fell from 1089 to 1064, 159 to 155, 482 to 469 and 951 to 933. Mean frame times in ms were 50.51 to 56.06, 26.10 to 25.50, 27.81 to 29.00 and 19.03 to 18.76. The close overhead view slowed down. These studio samples establish no gameplay FPS gain.

## Camper van glazing and alloy

The [conversion van photographs](https://classiccardb.com/chevrolet/142254-1986-chevy-g20-gladiator-conversion-van-immaculate-low-mileage-survivor-loaded.html) and the Road ID 53 reference above informed the dark rear glazing and bright wheels. [Shade](../verification/van-shade.jpg) and [direct sun](../verification/van-sun.jpg) show the former materials on the left. The two rear panes use the motorhome panorama, so the reflection follows the view direction but cannot show moving traffic. Cab glass retains its transparency. The first brushed finish obscured the spokes in shade. Lighter alloy with metallic 0.65 restores the contrast. All 28 spokes, caps and rims share the machined normal, roughness and metallic maps.

The GLB was unchanged. Welding by exact position within each primitive gave one reverse edge per directed edge on 47 brightwork parts, 28 alloy parts, four tyres and two rear panes. These closed shells now cull backfaces. The gallery test verified both panes, the 28 wheel parts, launch, steering, braking and reversing.

Pinned Linux Godot NG Compatibility with llvmpipe, eight workers at 960 × 760. Two isolated runs with directional shadows moved the camera 14 mm per frame. Four settling frames and twelve timed frames per block. B is revised. Shade used BAAB ABBA. Sun used ABBA BAAB, with the gallery test running concurrently for part of the second run. Mean frame times in ms follow. Draw counts were unchanged.

| View | Shade A → B | Sun A → B |
| --- | --- | --- |
| Rear doors | 30.18 → 27.52 | 33.88 → 28.08 |
| Rear quarter | 32.43 → 26.20 | 28.59 → 26.92 |
| Wheel | 27.66 → 24.67 | 29.23 → 24.33 |
| Front quarter | 39.54 → 32.90 | 34.76 → 33.44 |

The isolated results do not establish city or Windows FPS. Material 55 → 60 brings the provisional overall rating to **60/100**. The shallow nose, thin windscreen surround and simplified hubs remain visible.

[Street views](../verification/van-street.jpg) show the assembled van. A star overlay obscures part of the rear doors in the second capture. The isolated views show both panes unobstructed.

## Long-nose truck trailer

The [dry van side view](https://www.tecequipment.com/inventory/150103460268/) informed the contrast between the light panels, narrow seams and reflective edge. [Four paired views](../verification/trailer-silver.jpg) compare the old left column with the new right column. The original sunlit wall clipped to white. The revised silver enamel separates the doors from their hardware and keeps the side seams visible. The illuminated front panel at pixel (250, 380) in the third 960 × 760 view reads (175, 183, 186). The sleeper still needs more finish variation. Material 55 to 60, provisional minimum 60.

All 58 original strips had matching position and normal arrays. Two shared batches follow the articulated trailer. Each side keeps 29 original local placements and uses a rectangular section in the original bounds. This gives up the small end bevels. Keeping the original rounded profiles in batches increased close-up frame time in the first trial. The first lighter enamel trial still clipped in the sun.

Linux Compatibility llvmpipe with shadows, 960 × 760, four alternating blocks per variant per view, four warm-up frames then twelve moving frames each. The studio comparison used separate material instances for the candidate to keep the control unchanged. Draw calls fell from 331 to 238, 804 to 692, 408 to 396 and 1004 to 838. Mean milliseconds changed from 45.22 to 44.10, 31.83 to 32.53, 55.14 to 53.51 and 50.42 to 47.63. These isolated results do not establish city FPS.

The saved enamel reproduced all four candidate RGB frames exactly. The focused cab, semitrailer and gallery tests passed, including the shared seam banks on the parked and driven truck.

## Classic sports car instruments

Road ID 46. The [European turbo dashboard photograph](https://www.british-sportscars.com/sites/default/files/styles/car_slider/public/2025-06/DSC08540_0.jpg?itok=FrJNQFj9) from [British & Sportscars](https://www.british-sportscars.com/cars/porsche-930-33-turbo-coupe-eu-spec) shows a large central tachometer, a small boost scale below its pivot, a 340 km/h dial on the right, orange-red hands and pale markings. The original model used the same pointer angle on all five faces. The game uses simplified single scales for fuel and oil. Centre caps are printed. No reference pixels are included.

Bob 1.3.1 produced the tapered pointer and the 568 × 178 × 102 mm curved housing. Regenerate each OBJ with the command in its corresponding tools/turbo_*.pipe file. Run python3 tools/build_turbo_dials.py to rebuild the original scale artwork. The instrument faces and their side walls share one surface. Only the driven model uses the new assembly. Parked cars retain the grouped marks.

The speedometer follows absolute road speed. The clock follows the school clock. Four virtual gear ranges, throttle and road speed approximate engine speed, oil pressure and boost. Fuel remains at three quarters because there is no fuel consumption simulation. The turbo_rear_seating scenario checks the imported housing bounds and bezel overlap, printed geometry and pointer dimensions, reverse and forward speed, saturation, throttle response, 13:30, both rear occupants and a switch to the taxi.

### Sightline and cost

Linux Godot NG 26443087b, Compatibility, llvmpipe, 960 × 760. [Eight fixed comparisons](../verification/turbo-review.jpg) show the previous model from e606a870, the new instruments and OpenCV absolute difference heatmaps in each triplet. Close cameras deliberately remain aimed at the previous gauge centres, so the raised faces extend above several crops. One exploratory angle was entirely inside the steering wheel and was replaced before the final comparison. [Four oblique pairs](../verification/turbo-side.jpg) also check the sides and top. In these isolated comparisons draws changed from 92/55/67/67/48/56/64/64 to 89/54/64/64/46/53/64/63 and from 50/29/29/68 to 48/26/27/66. These counts do not measure gameplay FPS.

The initial printed faces were too light because the material added a white emission term. Multiplying the ink by the emission texture restored the dark background. At the old height the wheel crossed the tachometer. [Before and after raising the cluster](../verification/turbo-sight.jpg) compare the first working dials on the left with the final housing on the right. The central dial moved up 55 mm, its neighbours 42 mm and the outer pair 24 mm. [Actual cockpit views](../verification/turbo-play.jpg) use the same eye point, the default look and a downward look in day and night lighting. Inputs in the frozen city were 0, 54, 90 and 115.2 km/h. The change leaves the upper 404 rows of the default views within five channel levels but covers some of the nearby bonnet and foreground. The roof edge and floating objective star still obstruct parts of the view.

Detail and integration each rise from 65 to 70. Material and likeness remain at 60, limiting the overall estimate to **60/100**. The square bumper, wheel arches and cabin finishes still need work.

## Classic sports car headliner

The [Artcurial 1986 cabin photograph](https://www.artcurial.com/en/sales/M1115/lots/5-a) shows dark trim joining the roof to the window seals and a folded visor above the side glass. Road ID 46 previously showed red sheet metal overhead and sky between the seals. The new charcoal lining follows the existing canopy. Unroll the four seal paths, triangulate around the window openings and project the lining back onto the curved surface. Increase clearance at the rear deck. Bob 1.3.1 makes the two padded visors from the [visor profile](../../tools/turbo_visor.pipe). Blender bends them to the lining and joins the clips and panels into one mesh with two finishes. Rebuilding the turbo coupe now needs bob on PATH.

The initial triangulation covered one side window. Winding both side outlines consistently reopened the glass. The [Blender check](../../tools/check_turbo_clearance.py) verifies contact with each seal, no intersection with the canopy, nine covered roof samples and 36 clear sightlines. Rear passengers retained 159 and 163 mm of overhead clearance. The 229 previous mesh nodes retained their geometry, UVs, local transforms and materials. The GLB now has 57,356 triangles and 24 materials. Khronos validation reported zero errors and warnings.

[Driver views](../verification/turbo-headliner.jpg) and [exterior and night views](../verification/turbo-headliner-exterior.jpg) compare lining off, on and OpenCV difference at fixed poses. Godot NG 26443087b on Linux, Compatibility, llvmpipe, local bodies, seed 74 and 960 × 760. The camera, window seals and dashboard stayed fixed. All eight views returned to identical pixels when the lining was hidden again. The new assembly costs four to six draws in these views. No FPS gain is claimed.

The side comparison uses cockpit mode, which hides the driver. The green shirt belongs to the passenger. [Exterior mode after 60 updates](../verification/turbo-seated.jpg) shows the driver holding the wheel and the passenger sitting across the cabin. Nine overhead samples per driver gave at least 109 mm of clearance for Axel and approximately 100 mm for Alma. Both palms stayed within 5 mm of the grip targets at 21 wheel angles from −1.2 to 1.2 radians.

Material and likeness rise from 60 to 65 for the dark continuous lining and fitted pillar silhouettes. Overall **65/100**. The pillars still look broad and the door cards lack the diagonal seams in the photograph. The bumper and arches also need refinement.
