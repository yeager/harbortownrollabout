# Gallery slots 21–28

Daylight comparisons use [road IDs 20–23](../verification/district-fleet-0.jpg) and [24–27](../verification/district-fleet-1.jpg), with the original signal positions. Source photographs establish class proportions and details. Different paint options are acceptable. The closed food truck view cannot establish serving hatch operation.

| Road ID | Reference | Assessment |
| --- | --- | --- |
| 20 | [Wheel loader](<https://commons.wikimedia.org/wiki/File%3AVolvo_front_end_loader.jpg>) | Strong bucket tooth spacing, exposed hydraulics and access steps. The bonnet has broad uniform yellow highlights. Original signals missed the body on both ends. |
| 21 | [Farm tractor](<https://commons.wikimedia.org/wiki/File%3AValtra_tractor.jpg>) | Glazing, rear linkage, wheel sizes and cab mirrors read clearly. The bonnet is more bulbous than the reference and tread edges blend together at distance. |
| 22 | [Burger truck](<https://commons.wikimedia.org/wiki/File%3AAioli_Burger_Food_Truck.jpg>) | The service hatch, signage and vent establish the role. The black panel edges are hard to distinguish and the rear doors need more visible fittings. |
| 23 | [Front deck mower](<https://commons.wikimedia.org/wiki/File%3AHusqvarna-Rider.jpg>) | Good deck roller placement, tread and contrasting orange covers. The centre column looks oversized. Check the hands against the wheel during steering. |
| 24 | [Refuse body](<https://commons.wikimedia.org/wiki/File%3AWaste_collection_vehicle-Thai.JPG>) and [lifting gear](<https://commons.wikimedia.org/wiki/File%3AOrange_refuse_collection_truck_parked_on_a_city_street_beside_a_building.jpg>) | The rear platform and arms read well. The cab front looks flat with little separation around lamps and grille. The green body needs material variation. |
| 25 | [Shopping trike](<https://commons.wikimedia.org/wiki/File%3ANorsjoShopperRed01.JPG>) | Persuasive sloping nose, single headlight, small roof and basket. The broad red panels look uniformly dull. The screen surround and edges of the seat are thick. |
| 26 | [Crew cab pickup](<https://commons.wikimedia.org/wiki/File%3ADodgeRam1500_crewcab.jpg>) | Clear bed liner, side steps and rear lamp segmentation. The bonnet scoop and very narrow front lamps differ from the pictured generation. |
| 27 | [Rally coupe](<https://commons.wikimedia.org/wiki/File%3AAudi_Quattro_Red.jpg>) | Angular roof and flared arches match the period. See the [wheel wells](#rally-coupe-wheel-wells) and [lowered spoiler](#rally-coupe-spoiler). See the [grille and glazing comparison](#rally-coupe-grille-and-glazing). |

## Wheel loader indicators

[Revised front and rear views](../verification/loader-indicators.jpg) show the right indicators lit. The front pair now move with the articulated wheel guards, independently of the bucket. The rear pair sit on the outer ends of the combination lamps. The pinned Linux gallery test selected both directions and confirmed each centre was within 2 mm of the imported mounting surface. All 77 road selections and three special launches passed. The separate gravel test covered pickup, reload, unloading and receipt creation.

## Refuse truck intake and enamel

The [front reference](<https://commons.wikimedia.org/wiki/File%3AMercedes_Econic_2630L_Refuse_Truck.jpg>) and [oblique reference](<https://commons.wikimedia.org/wiki/File%3ANorse_Mercedes_Econic_2629_Refuse_Truck.jpg>) show a wide upper inlet tapering toward the bumper. The game keeps its own green finish, separate lamp pods and unbranded front. [Matched Godot views](../verification/refuse-intake.jpg) show the old model on the left. The right uses five folded blades, a rolled surround and darker enamel with roughness raised from 0.29 to 0.38 and metallic reduced from 0.35 to 0.24. The grille has clearer depth. The broad side panels still lack convincing surface variation. Detail rises to 65, likeness to 60 and material response to 50.

The initial unrestricted rebuild lost the newer dashboard and handle locks. The dashboard test caught it. The generator now reads the tracked assembled GLB and transfers only the intake and enamel. Keep that GLB as a build input. An independent rebuild matched positions, normals and indices. Two grille UV streams differed. All mesh streams outside the intake match the original. The Blender game profile on the procedural cab shell and intake passed with n-gon and unused material warnings. Its ground check covered the cab alone. Reimport of the assembled GLB found 568 UV-equipped meshes and no degenerate triangles, down from 572 meshes and 137,528 triangles to 136,024 triangles. No FPS inference follows.

The pinned Linux dashboard test passed ten sight lines for both drivers. Minimum seated roof clearance was 224 mm for Axel and 332 mm for Alma. The fixed geometry test retained 87 LOD levels.

[Assembled daylight views](../verification/refuse-city.jpg) include the town lettering, right signals and driver. The route test passed interrupted lift recovery, all villa pickups, unloading and payment.

## Ride-on mower controls

[Both riders at entry and opposite steering limits](../verification/mower-riders.jpg) follow the [front-deck reference](<https://commons.wikimedia.org/wiki/File%3AHusqvarna-Rider.jpg>) for the angled column and wheel position. The original entry pose missed the grip targets by 646 mm for Axel. Once driving, the original far palm reached 1.08 units per unit of driver scale for Alma, exceeding the combined 0.74 sleeve length.

The revised player rig keeps the column foot fixed and raises the hub 165 mm while moving it 177 mm toward the seat. The steering wheel turns up to 33 degrees each way. This changes neither road steering nor the cutting deck. Wrists rotate with the rim. The mower perimeter test checks the actual rim at entry, both limits and centre with each driver. It requires palm error under 5 mm, column endpoint error under 2 mm, aligned axes and reach within the sleeve length. The mower completed the meadow in seven passes and stayed within both play areas. Integration rises to 75. The material score still limits the overall estimate to 55.

## Refuse truck wheel hardware

[Matched views](../verification/refuse-wheel-trim.jpg), original left, revision right. The [side reference](https://commons.wikimedia.org/wiki/File%3AWaste_collection_vehicle-Thai.JPG) gives context for wheel proportions. The eight-bolt pattern follows the assembled asset. Chamfered steel hex nuts sit over darker washers with a projecting centre stud. Surface finishes are artistic choices. The hub cover and tyres still lack detail. Material response rises from 50 to 55. Overall provisional 55.

The [runtime fitting](../../scripts/refuse_wheel_trim.gd) replaces 96 separate meshes with six instances of one two-surface mesh. Fastener geometry falls from 16,896 to 4,320 triangles. The GLB is unchanged. The gallery test checks shared geometry on parked and active trucks, attachment to each rotating wheel, orientation and 576 washer perimeter samples against the six rim meshes. The route test also passed.

Godot NG 26443087b, Linux llvmpipe with shadows, isolated truck and moving camera, ABBA BAAB with 144 measured frames per variant per view. At 1.5, 6, 18 and 4 m lateral offsets, last view dim, mean milliseconds per frame changed from 20.77 to 20.29, 22.43 to 20.92, 14.19 to 13.12 and 22.12 to 21.21. Corresponding p95 changed from 22.84 to 22.17, 24.06 to 22.22, 14.92 to 13.75 and 23.88 to 22.86. Final frame draws fell by 112, 162, 210 and 112. These numbers do not establish city or Windows performance.

## Food truck rear hinges

[Matched views](../verification/food-truck-hinges.jpg) show the original on the left and the revision on the right. The [burger truck photograph](<https://commons.wikimedia.org/wiki/File%3AAioli_Burger_Food_Truck.jpg>) shows the service side and contrasts between the printed panel and metal trim. The [truck hinge photograph](https://shopee.com.my/Truck-bed-hinges-Box-Truck-Rear-Hinges-Box-Car-Door-Hinges-270MM-i.1483982840.28477654167) informed the strap shape. The rear layout follows the existing game truck. Door movement remains outside this visual revision.

The original hinge leaves did not bridge the gap to the fixed rear panel. [Runtime geometry](../../scripts/food_truck_hinges.gd) retains the four pivot centres and adds tapered leaves with bevels, steel mounting feet, split knuckles, darker pins and washers, and three hex fasteners per hinge. Four instances share one mesh with 378 triangles each, down from 392 per original pair of meshes. The gallery test casts rays from four corners on each mounting face to the actual door and body triangles. Moving the leaf ends 8 mm inward cleared the door bevel and seated all 32 points per truck within 3 mm. Active and parked truck tests passed. The mission test restored all three stops and verified instructions, stopped service, rewards and receipts.

Raise the provisional detail rating from 65 to 70 and material response from 50 to 55. The dark door edges remain difficult to distinguish and the seals need a closer review. Overall provisional 55.

### Isolated road model

The Compatibility renderer draws the opaque door and shutter skins before the kitchen equipment. Other renderers retain the original panel materials. Godot NG 26443087b on Linux llvmpipe with shadows, 960 × 760 captures, moving camera, ABBA BAAB, four warm-up frames and 20 measured frames per block. Each view compares 80 measured frames per variant. The revision includes the new hinges and draw order. These figures do not cover the full city, Windows or a hardware GPU.

| View | Mean ms | p95 ms | Final draws |
| --- | --- | --- | --- |
| Rear | 51.55 → 47.39 | 56.59 → 50.90 | 1143 → 1135 |
| Rear oblique | 84.58 → 66.48 | 90.57 → 73.82 | 1886 → 1867 |
| Service shutter | 94.13 → 55.64 | 107.94 → 64.04 | 493 → 488 |
| Hinge close-up | 80.82 → 63.37 | 94.13 → 73.28 | 1079 → 1072 |

The final shutter frames matched pixel for pixel. The isolated shutter result suggests that rendering hidden surfaces is expensive here. The test did not separate the timing contributions of geometry and panel order.

## Shopping trike shell and glazing

[Matched views](../verification/shopping-trike-body.jpg), original left and revision right. The [side photograph](<https://commons.wikimedia.org/wiki/File%3ANorsjoShopperRed01.JPG>) shows a glossy cherry shell, a thin dark border around the acrylic and highlights along the front arches. The [runtime fitting](../../scripts/shopper_body.gd) uses a deeper red nonmetal finish with lower roughness and separate satin rubber. The seat edges remain thick. The red can still look flat in strong sunlight and the basket and wheel faces need comparison from more angles. Raise provisional material response from 50 to 55. Overall provisional 55.

The exported windscreen extends into the bonnet, hiding much of the original seal. The new seal follows the intersection of the glass and bonnet and moves with the entry hinge. A 4 mm rise missed the two lower corners, now seated with a 1 mm rise. The gallery test checks all 41 lower sections against the bonnet triangles, both parked and active. It checks arch edges against a sphere enclosing each front tyre with a 5 mm margin. The kiosk test passed the wiper sweep, hinged boarding, exit and resume. Driver contact checks passed with Axel and Alma.

The two rolled arch profiles follow the [Blender source](../../tools/build_shopper.py). Each arch falls from 5,964 to 1,472 triangles. The rubber strip falls from 2,496 to 1,312. A runtime index audit found balanced directed edges and no reversed faces against the vertex normals on all three meshes. Total isolated triangles fall from 153,726 to 143,558.

### Isolated trike measurements

Godot NG 26443087b on Linux llvmpipe Compatibility with directional shadows, moving camera, 960 × 760 captures. ABBA BAAB, four warm-up frames then 24 measured per block, 96 per variant per view. This compares the imported model with the combined finish, geometry and early opaque shell draw order. Draw counts remained unchanged. No city, hardware GPU or Windows timing claims.

| View | Mean ms | p95 ms | Final draws |
| --- | --- | --- | --- |
| Front oblique | 27.30 → 24.00 | 31.97 → 27.74 | 1197 |
| Side | 35.32 → 33.29 | 40.05 → 37.31 | 818 |
| Windscreen | 27.53 → 23.87 | 30.82 → 27.91 | 548 |
| Wheel arch | 44.17 → 35.24 | 48.25 → 39.23 | 1078 |

## Rally coupe grille and glazing

The [front three-quarter reference](https://commons.wikimedia.org/wiki/File%3AAudi_Quattro_Red.jpg) shows thin horizontal reflections and a visible cabin behind blue-grey glass. Eight profiled blades now meet the side rails. Five recessed uprights share a mesh with those rails. The six cabin panes use the existing angle-dependent glass shader. The badge stays off. The spoiler height, bright flat paint and headlamp finish still limit fidelity. Material score rises from 50 to 55 provisionally.

[Before on the left and after on the right](../verification/rally-trim.jpg). Pinned Godot NG passed the gallery driving and left-seat checks and the wheel geometry test. The isolated GLB with the radiator shader went from 180,020 to 177,724 base triangles.

Linux llvmpipe Compatibility with directional shadows, 960 × 760, ABBA BAAB, four warmup frames per block then 24 measured frames, 96 per variant per view. This measures isolated software rendering only.

| View | Mean ms before → after | p95 ms before → after | Draws before → after |
|---|---|---|---|
| Grille | 46.38 → 45.71 | 52.77 → 52.08 | 1655 → 1636 |
| Front quarter | 34.24 → 31.77 | 38.86 → 35.86 | 1534 → 1520 |
| Windshield | 46.00 → 41.29 | 52.40 → 46.58 | 1225 → 1216 |
| Rear quarter | 35.15 → 33.13 | 40.51 → 37.84 | 1534 → 1520 |

## Rally coupe paint and controls

The [1984 coupe photographs](https://www.canepa.com/photo-gallery/1984-audi-sport-quattro6822/) show continuous red paint with fine highlights along the shoulder. The [comparison](../verification/rally-enamel.jpg) shows original and revised paint, followed by the same rear buckle with red and blue bodywork on the imported vehicle. Thirteen panels now use solid nonmetallic paint. Lowering the factory colour multiplier to .8225 and increasing roughness from .23 to .255 gives a darker shaded flank and a softer highlight. This is a visual approximation. The original UVs are untouched.

The standard glossy grain looked coarse across the door. Increasing UV frequency fourfold and reducing normal strength from .52 to .14 improved the appearance, but all four mean frame times rose on Linux llvmpipe. With linear mipmaps instead of anisotropic filtering the two door views still rose from 77.83 to 82.84 and 86.03 to 89.64 ms. Keep the existing shader without extra maps for this vehicle.

Five gauge needles and two buckle buttons shared the body material. The new importer isolates those red controls before workshop tinting and mud assignment. The player dashboard retains its illuminated needles. The workshop test verifies both parked and active controls while repainting blue, then restores factory paint. The gallery drive passed. Compared with the prior import, all mesh arrays and transforms matched, with 180,020 base triangles. The other 747 surfaces retained their base colour, roughness, metallic and normal texture. No Blender geometry or source asset changed.

Material response rises provisionally from 55 to 60, bringing the minimum to 60. The spoiler still sits high, and the wheel faces remain too bright in direct sun.

Final comparison on Linux with pinned NG 26443087b, Compatibility llvmpipe at 960 × 760. Swap the original and new body finishes on the same paused city car in ABBA BAAB order. Four settling frames and five timed frames per block. In sheet order, mean frame times in ms were 78.66 → 81.80, 144.22 → 142.26, 72.71 → 74.84 and 84.77 → 82.08. Draw counts matched at 2,514, 8,554, 1,908 and 2,005. Mixed timing gives no evidence of a driving FPS improvement. The buckle pair uses the earlier mapped trial with the same cabin material.

## Wheel loader finishes

The [loader auction photograph](https://www.rebelauction.com/events/listing/15583/2023-volvo-l90h-wheel-loader) shows warm yellow bodywork with a darker bucket and bright worn edges. Blender inspection of wheel_loader.blend and wheel_loader.glb confirmed UV layers on the painted panels, bucket and wear parts. The loader import uses the existing fine grain normal and roughness maps on dielectric enamel. Machined steel maps vary normal, roughness and metallic response on the bucket and wear edges. The edge remains smoother than the shell. The seven chrome surfaces retain their original finish.

![Original at left and revised at right, front, rear, bucket, bonnet and hydraulic assembly](../verification/loader-finishes.jpg)

The full 960 × 760 bonnet view had 122,362 pixels with red and green at 255 and blue below 128. The first enamel trial left 38,264 and the final one left 201. This measures clipping under one light, not calibrated paint colour. Material response rises from 55 to 60 for a provisional **60/100**. The bucket still lacks directional wear along the teeth and the bonnet needs a wet-weather comparison.

Godot NG 26443087b on Linux llvmpipe with eight workers, isolated imported model against the previous import, ABBA BAAB per view, four settling and twelve timed frames per block. In picture order mean ms/frame changed from 32.60 to 30.66, 37.15 to 34.28, 41.01 to 38.29, 64.00 to 51.05 and 47.10 to 47.28. Draw and primitive counts matched within each pair. These isolated timings do not establish gameplay FPS. The gravel mission checked the active materials, tangents, texture channels, pickup, reload, unloading and payment.

## Closed food truck

The [black catering truck](https://www.kleinanzeigen.de/s-anzeige/foodtruck-vw-crafter-verkaufsaufbau-verkaufsfahrzeug/2574543396-276-16924) and [burger truck](https://commons.wikimedia.org/wiki/File%3AAioli_Burger_Food_Truck.jpg) informed the satin finish and contrast with the graphics. The dark seal now separates two individually readable rear doors. The shutter and doors use fine normal and roughness maps on their existing UVs. Material response and overall provisional rating rise from 55 to 60. The metal fittings still look dull in shade.

![Original left and revised right under matching light](../verification/food-truck-shutter.jpg)

Blender 5.3.1 inspection covered the source, road export and separate kiosk. Both road doors and the shutter are closed positive-volume meshes after a one-micron weld. The cab still has four nonmanifold edges in the source and road export. The importer skips 52 fixed kitchen meshes (10,476 triangles) only on the closed road truck. The open kiosk keeps its own geometry. The first removal trial showed kitchen parts through a 45 mm gap above the plinth in three of twelve views. A recessed frame now overlaps the shutter and plinth. The local imported road scene went from 3,220,425 to 2,902,680 bytes. The gallery test checks the closure, finish and hinges on the parked and driven versions.

Godot NG 26443087b on Linux Compatibility, llvmpipe eight workers, 960 × 760. Five isolated views in image order, ABBA BAAB with four settling and twelve timed frames per block. Mean ms changed from 30.21 to 23.06, 49.57 to 36.15, 39.93 to 33.85, 57.65 to 34.88 and 74.11 to 48.46. These are isolated software renders.

Restoring the 52 interior meshes behind the revised shutter gave identical RGB in all 12 orbit views (30° spacing, three camera heights, alternating low and high sun). The targeted gallery drive and kiosk and shopper scenarios passed.

For the moving comparison, restore the previous finishes and kitchen and hide the frame on the active truck for the baseline. Seed 74, daylight, four 1/60 s steps between 72 paired poses, alternating AB BA BA AB with one settling frame and one timed frame. Positions and speeds matched. The revised truck saved a median 102 draws and 12,144 primitives. Mean render time went from 119.25 to 118.13 ms and p95 from 142.84 to 139.69 ms. The 95% bootstrap interval for mean time saved in four-pose blocks spans −2.23 to +4.27 ms. No reliable gameplay FPS gain. The four captured differences stayed within the truck silhouette.

## Ride-on mower enamel

The [front-deck rider](https://www.lloydlawncare.co.uk/husqvarna-r-214tc-ride-on-mower-with-94cm-combi-deck-1037-p.asp) and [side view](https://commons.wikimedia.org/wiki/File%3AHusqvarna-Rider.jpg) informed the orange covers and contrast with the dark vinyl. The bonnet and wheel arches now share a dielectric finish with softer highlights. The service lid is more matte, and the deck keeps a darker rolled edge. The seat uses stronger normal detail than the paint. Material response and overall provisional rating rise from 55 to 60. The broad arches still look inflated and the centre column housing is bulky.

[Five isolated views](../verification/mower-enamel.jpg) and [both drivers in town](../verification/mower-daylight.jpg), original left and revised right. Blender 5.3.1 checked the procedural source before export and the delivered GLB. The nine affected meshes have positive signed volume and no nonmanifold edges after welding at one micron. All 4,234 affected exported triangles have nonzero UV area. The importer uses the existing UVs and culls back faces on the six finishes. No change to the detachable tractor blade.

Linux Godot NG 26443087b Compatibility, llvmpipe eight workers, 960 × 760. ABBA BAAB per isolated view, four settling and twelve timed frames per block. Mean ms in image order changed from 39.47 to 37.38, 58.83 to 52.77, 38.41 to 36.52, 51.16 to 49.86 and 55.43 to 47.41. Draw and primitive counts matched. No city or Windows FPS conclusion. Gallery driving passed. The perimeter test verified the finishes, both drivers at entry and steering limits, cutting sound, seven mowing passes, boundaries and reward.

## Mower guard clearance

The [front-deck rider photographs](https://www.husqvarna.com/pl/ridery/r214tc-comfort-edition/) informed the taper toward the footwell and the flare over the rear tyres. Each guard now follows twelve cross sections and returns underneath the outer lip. The column housing tapers above the footboard without moving the shaft. Silhouette rises from 70 to 75. Materials still limit the provisional score to 60. The rear bonnet remains boxy.

[Five model views](../verification/mower-guards.jpg) and [both seated drivers](../verification/mower-guard-riders.jpg), previous left and revised right. Blender 5.3.1 triangle intersection checks found both original footboards and two carriers crossing the front tyres. None of the revised parts cross the tyres. Both guards meet the bonnet, and the cover meets the shaft. Checked the procedural source and delivered GLB. Bob 1.3.1 and Blender confirmed both exported guards are closed with positive volume after separating the mirrored triangle indices. Each uses 284 triangles instead of 300. Only nine mesh streams changed, preserving unrelated UVs from the earlier export.

The perimeter test checks matching guard winding and 10 mm clearance from the tyre sweep and footboard bounds. Both drivers passed entry and steering checks. Seven meadow passes and the gallery drive passed. Same isolated setup as the enamel comparison above. Mean ms changed from 44.09 to 43.88, 51.07 to 50.89, 36.55 to 36.78, 50.73 to 49.84 and 48.44 to 47.70. The last close view added two draws, the other four were unchanged. No demonstrated FPS gain.

## Compactor enamel

The [green rear loader](https://www.directindustry.com/pt/prod/dennis-eagle/product-154381-2744241.html) informed the continuous paint across the hopper cheeks and compactor. The [daylight comparison](../verification/refuse-body-enamel.jpg) shows the original on the left. The revised finish reduces the broad roof highlight and adds fine normals and rougher lower edges where road spray hits. Local coordinates keep the effect attached to each panel. The separate mud overlay remains washable. The first dielectric pass looked brighter than the cab, so the final tint scales the imported green by 0.93. Material response rises to 60 and overall to 60/100. The front lamp pods and bright rear access panel still stand apart from the shell.

Blender 5.3.1 checked the procedural study and the assembled GLB separately. The compactor and both cheeks have positive volume, UVs and no nonmanifold edges after welding at one micron. No mesh changes. The fixed geometry check retained 83 combined LOD levels. The route test checked the material on parked and active trucks, mud application and removal, interrupted lift recovery, pickups, unloading and payment.

Linux Godot NG 26443087b Compatibility on llvmpipe, eight workers at 960 × 760. Five stationary city cameras with twelve settling frames per view, ABBA BAAB, three settling and six timed frames per block. Mean ms in image order changed from 79.35 to 78.87, 114.47 to 115.56, 55.39 to 55.79, 89.96 to 87.59 and 102.07 to 98.28. Draw and primitive counts matched at each first pair. Other verification overlapped the run. No driving FPS or Windows claim.

The Compatibility startup test sampled the compactor once among 13 approach surfaces and left no warm-up viewport. This checks coverage, not first-use latency.

## Shopping trike basket

[Five paired views](../verification/shopping-trike-basket.jpg) show the previous [shell and glazing](#shopping-trike-shell-and-glazing) on the left and the revised carrier on the right. The [Auctionet photographs](https://auctionet.com/sv/3697163-norsjo-shopper-norsjo-mekaniska-ab-forshaga-1970-tal/images) show the open rear carrier behind the black seat. The satin zinc finish is an interpretation. Its cooler highlights separate the wire from the feet under side lighting. The difference is slight at chase distance. Keep the provisional 55/100 pending work on seat edges and the bright red shell in direct light.

Blender 5.3.1 found positive volumes and manifold edges on all 46 basket parts in both the generated source and the delivered GLB after welding at 1 µm. Bob inspected the GLB. The runtime lattice preserves the axes and lengths of 28 rods, using ten sides per rod and one shared surface. The two curved rims retain their profiles. The 1,120 triangles have 1,680 paired edges after welding at 1 µm. The gallery test checks the bounds, triangle count and shared finish. Driving, reversing, shop actions and parked re-entry passed.

Godot NG 26443087b on Linux Compatibility with llvmpipe at 960 × 760 saved 54 draws in each isolated view. Four warm-up and twelve timed frames per block in ABBA BAAB order gave mean times of 23.42 → 23.48, 20.28 → 17.13, 35.95 → 37.46, 55.53 → 52.55 and 62.35 → 60.43 ms from top to bottom. Timing was mixed.

At the busy junction a turning car delayed the trike before it drove forward. With seed 74 and the chase camera, 72 paired poses matched in position and speed. Each pair alternated order in an AB BA BA AB cycle with one settling frame and one timed frame per variant. All pairs saved draws (median 54) and primitives (median 528). Four captures differed only around the basket. Mean render time went from 184.08 to 185.95 ms, with a four-pair block bootstrap 95% interval for time saved of −5.15 to +1.37 ms. No demonstrated FPS gain or hardware GPU or Windows result.

## Shopping trike upholstery

[Before and after](../verification/shopping-trike-seat.jpg), previous [basket revision](#shopping-trike-basket) on the left. The [Auctionet reference](https://auctionet.com/sv/3697163-norsjo-shopper-norsjo-mekaniska-ab-forshaga-1970-tal/images) shows a dark upright seat against glossy deep red bodywork. The narrower ivory edge now follows the seat through both upper corners. The side light breaks up on the vinyl while the bonnet retains a smoother highlight. The material score rises from 55 to 60. The shade and 6 mm piping diameter are visual estimates. The broad cushion stripe, wheel faces and very bright roof still warrant comparison.

Bob inspected the original separate piping. Blender 5.3.1 found 30 closed positive-volume seat parts in both the generated source and the delivered GLB after welding at 1 µm. In Godot the 28 rods become one 448-triangle loop instead of 5,264 triangles. A first pass sorted interned names incorrectly and cut across corners. Sorting the numbered strings and checking all adjacent endpoints restored the 2.057 m route. The runtime loop has 672 paired edges and each guard has 2,208, with positive volumes. The guards now have separate end-cap UVs and an underside seam. Both retain the original tyre clearance. Gallery driving, kiosk purchases and parked re-entry passed.

The first triplanar paint showed streaks and raised mean frame times in all five isolated views. The final version samples normal and roughness maps on UV1. Linux Godot NG 26443087b Compatibility, llvmpipe 960 × 760, ABBA BAAB with four settling and twelve timed frames per block gave 35.22 → 40.45, 22.99 → 22.41, 57.96 → 54.98, 45.89 → 44.98 and 52.36 → 49.26 ms in image order. The third camera looks through the acrylic. The front view was slower despite fewer draws.

Repeating the basket junction protocol with 72 paired poses, 28 original rods, both guard meshes and 14 material slots switched in place saved a median 54 draws. Position and speed matched throughout. Changes in four captured pairs were confined to the trike. Mean time was 126.30 → 126.16 ms with a four-pair block bootstrap 95% interval of −1.37 to +1.66 ms saved. This establishes no reliable FPS improvement. Compare only within this run. Hardware GPU and Windows performance remain untested.

## Pickup intake

The [2022 pickup](https://www.dallasleasereturns.com/pre-owned-cars/detail/2022-Ram-1500/867500) and [2023 off-road variant](https://www.planetcarsz.com/carros/ram-1500-trx-lunar-edition-2023) show the raised intake, dark grille and thin lighting that distinguish this version from a standard crew cab. In the [comparison](../verification/pickup-intake.jpg), the original on the left hides the amber lights behind the bonnet. The new tapered lip leaves all three visible, including in backlight. The grille has coarse openings for readability and omits the branding.

Bob found 23 openings and no non-manifold edges in the new lattice. Blender checks reported zero errors on the editable source and reimported GLB, with 149 and 423 warnings respectively. These include n-gons in the source and duplicate vertices after export. Replacing six bars with one mesh and reshaping the scoop removed 184 source triangles overall.

Five fixed views in Godot NG 26443087b on Linux llvmpipe used four settling frames and twelve timed frames per sample in ABBA BAAB order. The new model saved 2–15 draws per view, but submitted 196–1,164 more primitives. Mean frame time rose from 64.16 to 65.90 ms under competing CPU load. Three view medians improved and two regressed. This is a visual change with no demonstrated FPS gain.

[Daylight in town](../verification/pickup-road.jpg) shows factory silver and workshop blue with both drivers. The clearcoat and subtle grain separate the paint from the graphite trim. Materials and likeness rise from 55 to 60 each, bringing the provisional rating to 60/100. The coarse cell scale, simple lamp optics and flat glazing still limit realism. Shadows can look detached at some angles. The lowest tyre vertices matched the flat street to within 0.001 mm across four wheels, two headings and both steering locks. This check excludes slopes and jumps.

The pickup gallery drive, freight route and paint workshop passed. The workshop test now checks the grain and clearcoat on active, dirt-overlay and parked paint, the three scoop markers, the grille colour after repainting and restoration of the factory finish.

## Rally coupe spoiler

The rear three-quarter and front photographs in [Canepa's 1984 Sport Quattro gallery](https://www.canepa.com/photo-gallery/1984-audi-sport-quattro6822/) show a low black blade with a small gap above the hatch and pale multi-spoke wheels. The [earlier street reference](https://commons.wikimedia.org/wiki/File%3AAudi_Quattro_Red.jpg) has a different wheel pattern. The in-game coupe keeps the light multi-spoke finish.

The shared trim script shortens both supports by 30% around the base height and lowers the blade 40 mm. Its top now reaches 973 mm above the model origin. The 70 mm blade thickness is unchanged. The drop is a visual estimate. The imported GLB and Blender source retain the original part dimensions.

Bob found closed geometry on both supports and the blade. Blender 5.3.1 found contact between each support and both adjoining parts, with no blade to body intersection. At five sections per side the support extended 7.5–21.5 mm into the shell and 10.8–22.0 mm into the blade. The gallery test casts rays through ten sections on each of the parked and driven versions. The coupe also passed selection, driving, steering, braking and reversing.

[Three before and after comparisons](../verification/rally-spoiler.jpg) show the original on the left. The last row shows the revised driver's view and front quarter. The instrument view matched pixel for pixel. The smaller gap above the hatch improves likeness from 60 to 65. The blade still projects above the end of the rear glass and the side intake is shallower than the reference. Material remains 60 for the uniform paint and wheel finish. The overall rating stays at **60/100**. The [distance test](../test-reviews/station-drive-draws-20261227.md#rally-coupe-cabin-distance-test) was separate and the cabin keeps its full detail.

## Rally coupe wheel wells

The front and rear three-quarter photographs in [Canepa’s 1984 Sport Quattro gallery](https://www.canepa.com/photo-gallery/1984-audi-sport-quattro6822/) show dark recesses above the tires. The imported coupe let the background show through the open arches. The parked and driven game models now have four charcoal inner tubs behind the painted lips. Wheel centers, steering, the body silhouette and the source GLB are unchanged. The squared front bumper corners still need work. Keep the 60/100 overall score.

[Before on the left and after on the right](../verification/rally-wells.jpg). Godot NG 26443087b Compatibility on Linux, directional shadows, 960 × 760 per original capture. The gallery regression checks the inner walls, the roof of each arch and that the outer edges stay behind the body panels. An initial wider version protruded at the sills and was discarded.

Bob inspected the exported lining mesh and reported 560 triangles, open boundaries and zero non-manifold edges. A separate check took the spin radius and lateral offset of each imported tire vertex, conservatively applying 0–33° steering in one-degree steps in both directions. The first version had at least 55 mm of inboard clearance. The tire bounding radius stayed about 7 mm inside the minimum radius of the segmented arch. These checks cover the tires, with no suspension travel assumed.

The side view covered 63 previously visible background pixels. A fine red edge remained inside the rear arch in this version. The four views added 2, 2, 2 and 4 draws including shadows. With the [alternating isolated setup](../test-reviews/station-fleet-backfaces.md#alternating-isolated-views) and both versions using the optimized import, median block times were 49.26 → 46.59, 55.50 → 55.18, 41.02 → 40.19 and 53.23 → 43.82 ms. The host load varied, so these results do not establish a performance improvement from the lining.

### Rear lining depth

[Four close-ups before and after the depth correction](../verification/rally-rear-lining.jpg). A ray through the red strip hit the painted cabin wall 26.5 mm before the lining. Reducing the rear lining depth by 170 mm keeps the painted wall hidden and leaves 17 mm between the backing and each rear tire. The fixed rear axle needs no steering clearance. The front retains at least 55 mm inboard through ±33° and both axles retain about 7 mm radially. The gallery test now checks three sightlines on each rear arch on parked and driven cars.

In the upper tire region of the four original 960 × 760 captures, the red pixels between dark surfaces dropped from 301, 0, 568 and 1,304 to zero in each view. Bob reported the same 560 triangles and no non-manifold edges. Draw and primitive counts matched within each view. Under the same alternating setup, median frame times in ms were 44.91 → 50.21, 59.82 → 55.99, 69.97 → 64.28 and 75.32 → 78.68. These mixed results show no consistent speed change.
