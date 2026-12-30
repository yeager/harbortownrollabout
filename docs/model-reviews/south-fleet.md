# Final road vehicle group

The three sheets show [54–56](../verification/south-fleet-0.jpg), [57–59](../verification/south-fleet-1.jpg) and [63–65](../verification/south-fleet-2.jpg) from two angles. The dumper uses a wider road position to keep the entire bed visible. These daylight scores compare the visible assembly with representative photographs. Open equipment and paint differences limit direct comparison.

| Road ID | Reference | Assessment |
| --- | --- | --- |
| 54 | [Electric pickup](<https://commons.wikimedia.org/wiki/File%3ATesla_Cybertruck_dark_gray_01.jpg>) | The angular roof, load bed and rear light bar are close. The side panels have little surface variation. The reference is darker and shows only the rear quarter. |
| 55 | [Heavy recovery](<https://commons.wikimedia.org/wiki/File%3AScania%2C_Vogelaar_recovery_vehicle.JPG>) | The cab visor, light bank and forward axle group read well. The reference has different paint and a casualty in tow, limiting the rear comparison. The lifting gear looks sparse. |
| 56 | [Endurance racer](<https://commons.wikimedia.org/wiki/File%3A1969-Porsche917K.jpg>) | Low arches, canopy and headlamp covers are convincing. The green graphic and racing number differ from the photo. The pale body washes out in direct sun. |
| 57 | [Two-tone saloon](<https://commons.wikimedia.org/wiki/File%3AMercedes-Maybach_Z223_S680_V12_2-Tone_Nautical_Blue_Hightech_Silver.jpg>) | Good two-tone split, grille and wheels. Squared shoulders and abbreviated headlight surrounds lose the more flowing bonnet line. |
| 58 | [Truck platform](<https://commons.wikimedia.org/wiki/File%3AAerial_work_platform_on_truck_in_Russia.jpg>) | The stowed basket and outriggers are clear, but the boom lacks visible hose runs, pivot detail and bracing. The equipment lockers resemble plain yellow blocks. |
| 59 | [High cab hooklift](<https://commons.wikimedia.org/wiki/File%3AScania_G410_8x8_Hooklift_Truck.jpg>) | Recognisable hook post and twin rails. Compared with the loaded four-axle reference, the cab has flat door skins and the empty rails expose little plumbing. Check lamp fit. |
| 63 | [Low cab hooklift](<https://commons.wikimedia.org/wiki/File%3ACleanaway_2001_Volvo_FM12_hook_lift_truck%2C_8_February_2009.jpg>) | The curved roof and side tanks read well. The windscreen looks dark and the underframe lacks the piping density of the loaded example. |
| 64 | [Articulated hauler](<https://commons.wikimedia.org/wiki/File%3AVolvo_A40G_Dump_Truck_%2827169803174%29.jpg>) | Strong tyre pattern, steps and cab outline. Compared with the [rear view](<https://commons.wikimedia.org/wiki/File%3AVolvo_A40G_Dump_Truck_%2827781448065%29.jpg>), the bed interior and side plates are very clean and bright. |
| 65 | [Cruiser](<https://commons.wikimedia.org/wiki/File%3AHD_Heritage_Softail_Classic_Motorcycle.jpg>) | The low saddle, twin pipes and fork are distinct. Missing luggage and windscreen are variant differences. The helmet and jacket appear almost featureless. Rider anatomy needs separate review. |

## Dumper indicators

The front pair now mounts above the two white LED strips on the moving nose. The rear pair sits inboard of the red stop lenses on the chassis and stays down when the body tips. The pinned Linux playable test checked both choices of direction and all four mounts at 45 degrees of articulation and 69 degrees of tip. Nine points per lens intersect the imported mounting mesh. This measures mechanical contact. Brightness at night remains unverified.

## Bucket truck revision

Road ID 58 rises provisionally from 40 to 50. The [utility truck side view](<https://commons.wikimedia.org/wiki/File%3AAT%26T_Repair_Bucket_Truck_%2814148521837%29.jpg>) and [equipment display](<https://commons.wikimedia.org/wiki/File%3APepco%E2%80%99s_hybrid_diesel-electric_bucket_truck_WAS_2010_8914.JPG>) informed the separate service doors, visible hinges and reflective markings. The [paired inspection](../verification/lift-comparison.jpg) shows the original on the left. The [revised street views](../verification/lift-lockers.jpg) show the painted boom, retained feed lines, collar and basket bracing. The upright cab outline and simple hose ends still limit likeness.

The pinned Linux fixed-parts test checked 68 stationary meshes grouped into five surfaces and 138 separate moving or optical meshes. The three jobs, basket levelling, traffic restart, front clearance at 23 positions per side and two checkpoint recoveries passed.

An isolated 900 × 720 Compatibility run on llvmpipe used the same three camera transforms, 12 warm-up frames and 30 measured frames per view. Draw counts fell from 310 to 306, 156 to 151 and 184 to 181. Median frame intervals changed from 16.670 to 16.694 ms, 16.615 to 16.624 ms and 16.670 to 16.640 ms. No measurable FPS gain at this cadence.

## Bucket truck hydraulic fittings

[Matched views, original at left](../verification/bucket-unions.jpg) show the hinge, extension collar, outer boom and full truck. Both lines now terminate in transverse elbows through brass compression nuts and steel sleeves. Three saddles on each side clear the connections. The fittings are a generic interpretation. The utility fleet photographs in the [earlier review](#bucket-truck-revision) establish the truck class but do not resolve individual ports. Detail rises from 60 to 65. Likeness remains 50 and limits the overall score because the cab still has a boxy profile.

The 22 outer boom parts share three surfaces. The 21 rails, kick plates and treads share two on the independently leveling basket. Native distance meshes are generated for both groups. The job test checks plumbing alignment during travel, rail alignment at each destination, bus clearance and lamp clearance. All three jobs and 184 carrier clearance poses passed.

Both checkpoint recoveries passed. With both trucks loaded, the second model was slower in every view regardless of which version loaded first. The comparison below therefore used four separate Linux llvmpipe Compatibility processes in ABBA order, only one model per process, 960 × 760 with shadows. Each view used ten warm-up frames then two 24-frame sweeps per process, giving 96 samples per variant. Counts include shadow passes. Values run from original to revised.

| View | Draws | Mean ms | p95 ms |
|---|---:|---:|---:|
| Hinge | 430 → 358 | 29.67 → 29.71 | 32.64 → 33.44 |
| Collar | 122 → 118 | 22.65 → 22.95 | 25.27 → 25.70 |
| Boom | 430 → 375 | 22.94 → 23.54 | 25.14 → 27.93 |
| Full truck | 635 → 584 | 21.90 → 21.03 | 24.50 → 23.16 |

The full truck improved in this sample. The close views cost slightly more, especially the boom p95. Check that view on hardware before drawing gameplay or Windows conclusions.

## Bucket truck cab and grille

The [N-series front photograph](https://cdn.images.stock.i-motor.net.au/vehicles/medium/3652859-MY25NQR-5c15b97f-6f48-5132-b3bc-7e3bdfa818de.jpg) provides a cab-over reference for the shallow roof crown and the rise at the ends of the paired grille bars. The game retains its own horizontal service lamps, twin mirrors and warning beacons. The one-piece sun visor is a design choice.

[Four matched views, original at left](../verification/bucket-crown.jpg) show the rolled roof edges, thinner front lip and continuous dark panel behind the lamps. The roof has flat lands under the beacons. The geometry test samples 16 points around each mounting foot with 1 mm tolerance. The visor and lamp carrier share the existing cab batch. The upper grille bars clear the cowl.

Silhouette rises from 60 to 65 and class likeness from 50 to 55. The front still looks wide against the photograph, the side panel lacks a clear door perimeter and the white paint has little variation. Likeness and materials limit the provisional overall score to 55.

[Game views](../verification/bucket-crown-game.jpg) show the driver's sightline, parked cab and two raised positions. The graphical mission test passed both live mirrors, both player sizes, wheel clearance, all three jobs, leveling and traffic restart. The lighting test retained four projectors and both working indicators. Fixed cab grouping and distance mesh reuse passed.

The isolated test used the same separate Linux software-rendered processes as the hydraulic review, 96 samples per version per view. The camera shifted laterally through 24 positions, twice per process after ten settling frames. Draw counts include shadows. This compares the cab alone against a5e189af with the hydraulic changes present in both versions.

| View | Draws both | Mean ms before → after | p95 ms before → after |
|---|---:|---:|---:|
| Front quarter | 540 | 22.90 → 22.80 | 24.76 → 24.43 |
| Front | 646 | 23.14 → 23.20 | 24.98 → 25.83 |
| Side | 412 | 24.28 → 23.90 | 26.25 → 27.29 |
| Full truck | 660 | 18.12 → 18.01 | 19.82 → 19.66 |

Mean differences were under 0.4 ms. Front and side p95 increased. No sustained frame rate improvement is established by this model change.

### Cab door seams

The [Westar cab reference](https://www.westar.com.au/all-stock/view/2025-Isuzu-N-Series/33937907) informed the door divisions beside the handle and above the wheel arch. [Original and revised views](../verification/bucket-door-seams.jpg) show the four narrow shadow strips following the actual stamped metal. A 1.5 mm offset left a visible interruption across the front fold. The final 3.5 mm offset keeps the lines continuous. These are fixed visual seams. The white paint still washes out under direct light, so the rating stays at 55.

The 32 new triangles share the fixed cab batch. The fixed parts check verified outward winding, wheel clearance and grouping. The shared LOD check passed, as did all three bucket jobs and 23 steering positions per side. In pinned Linux Godot NG Compatibility with llvmpipe, four moving views alternated old and new in ABBA BAAB order with four settling and eight measured frames per block. Draws stayed at 345, 295, 522 and 541. Mean frame times in image order were 52.13 → 49.66, 40.73 → 40.42, 42.58 → 47.45 and 45.55 → 44.74 ms. The front three-quarter view slowed and there is no consistent speedup.

### Compatibility cab paint

The [utility truck reference](https://www.customtruck.com/new-used/aerials/bucket-truck/2016-freightliner-m2106-4x4-terex-5tc-55-bucket-truck/GDHE4194) informed the target contrast between white panels and their edge shadows. [Matched isolated views](../verification/bucket-paint.jpg) show the original on the left. The fixed lighting uses the city’s daylight colors and energies, with the sun turned toward the first door. The last view uses dimmer light. [Night parking in the game](../verification/bucket-paint-night.jpg) shows the darker shaded finish.

The Compatibility renderer clipped all 31,500 pixels in the right door sample (x 410–759, y 390–479 at 900 × 720) to pure white. An intermediate #bfc6c3 still clipped that entire area. Using #a2a3a9 brought the fully white pixel count to zero and restored the pressed fold. This is a renderer-specific albedo adjustment. Other renderers, reflective markings, lamps and the rest of the fleet retain their colors. The cab looks greyer in shade. Material variation and class likeness remain incomplete.

Pinned Linux Compatibility with eight llvmpipe workers used four settling frames and eight timed frames per block in ABBA BAAB order. Mean ms in image order were 41.77 → 45.58, 48.89 → 50.10, 38.28 → 44.61 and 48.46 → 49.49. A reversed run with 16 timed frames per block gave 49.81 → 49.69, 49.87 → 49.24, 46.34 → 48.50 and 44.38 → 48.11. Draw counts matched within each pair. The two wider views were slower in both runs. Hardware timing remains open.

The fixed assembly test checked the doors, roof and rear closure headless and graphically. The graphical bucket scenario passed the mirror, steering, clearance, basket and three job checks.

## Three-axle cab glazing

Road ID 63. The [low cab reference](https://commons.wikimedia.org/wiki/File:Cleanaway_2001_Volvo_FM12_hook_lift_truck,_8_February_2009.jpg) review above flagged the dark screen. [Four studio views](../verification/carrier-glass-studio.jpg) show the original on the left. Reduced blue-green tint opacity from 33% to 22% and lowered roughness from 0.23 to 0.12. Lighter woven inserts separate the seat centres from the dark bolsters. [City views with driver](../verification/carrier-glass-city.jpg) show the side profile clearly. The visor still hides part of the face from elevated front angles and the shaded cab remains dark. Material estimate rises from 50 to 55. Underframe plumbing remains simplified.

Pinned Linux Compatibility on llvmpipe with shadows, isolated truck, four ABBA launches, ten warmup frames per view per launch and 96 measured frames per variant per view. Mean milliseconds in sheet order went from 31.19 to 31.71, 30.48 to 30.42, 22.74 to 22.40 and 29.15 to 28.95. Draw counts remained 1018, 347, 1238 and 918. No consistent speed gain. Container fixed parts, mechanism, jobs and clearance passed, including 76 ram poses and the delivery replay.

## Three-axle carrier rims

Road ID 63 shares the visual approach of the [construction wheel review](civic-fleet.md#construction-truck-wheel-hardware). The narrower flange and angled rim require different dimensions. The six outer wheels now instance one two-surface mesh. Each has ten chamfered hex nuts and ten dark inserts with rolled edges following the slope of the dish. The inserts simulate holes. The hardware receives shadows but the wheel itself casts them. The plain axle covers and bright finish still limit the rating to 55.

[Studio comparison](../verification/carrier-rims-studio.jpg), original left, revised right. Linux Compatibility on llvmpipe with shadows and the pinned engine at 960 × 760. Four ABBA launches, ten warmup frames per view per launch, 96 samples per variant per view. The sum of source mesh triangles fell from 111,184 to 105,064, including hidden source parts.

| Camera | Draws before / after | Mean ms before / after | p95 ms before / after |
| --- | --- | --- | --- |
| Front wheel | 454 / 338 | 36.25 / 42.07 | 42.35 / 51.70 |
| Tandem | 1213 / 856 | 43.00 / 42.58 | 49.38 / 52.99 |
| Whole truck | 957 / 709 | 34.65 / 32.50 | 40.97 / 37.28 |
| Shaded front | 855 / 624 | 44.97 / 44.91 | 49.72 / 51.20 |

[Street comparison](../verification/carrier-rims-city.jpg) at x −218, z 2.35 with simulation paused and the camera far plane at 80 m. The active truck switched between its old cylinders and the shared mesh. The first run had a slow initial side block (122.6 ms) and a sign obstructing the rear view. For the repeat, move the rear camera closer, warm each view for 22 frames and reverse the order to BAAB ABBA. Each block settled for three frames and measured ten. Draws fell from 1752 to 1524, 1436 to 1250 and 1198 to 970. Mean frame times went from 79.03 to 78.23, 71.65 to 69.73 and 70.73 to 68.47 ms. These small differences overlap block variation. The reduced draws are repeatable in the two matching views. The close-up regression merits a hardware retest before claiming a general FPS gain.

The fixed parts test now covers unnamed rear axles through wheel group membership and both hydraulic cylinders. The jobs test checks shared geometry, ten nut faces, ten vent centres and local transforms against each rim. Both passed along with mechanism, clearance and the filtered picture menu drive.

## Electric pickup cladding

The [open bed photograph](https://www.edmunds.com/car-news/2024-tesla-cybertruck-intro-long-term-update.html) and [exterior detail](https://paultan.org/2024/04/08/tesla-cybertruck-in-malaysia-stainless-steel-pick-up-ev-on-display-in-showrooms-in-may-not-for-sale/2024-tesla-cybertruck-preview-malaysia_ext-19/) guided the contrast between the ribbed bed, arch mouldings and steel. The existing [orbital finish](sybertrak-steel-20261207.md) remains on the body. The liner and graphite trim now have nonmetallic fine grain, normal and roughness maps. The bed has a rougher finish than the arch flares. The same source materials cover smaller parts including the door releases and floor.

[Studio comparison](../verification/ev-cladding.jpg) shows original left, revised right. Within each affected GLB primitive, welding by exact vertex position left one reverse edge per directed edge. Backface culling now covers 92 graphite, 16 liner, 40 equipment metal, 28 driveline metal and 6 rubber parts. Five shared runtime finishes leave the imported asset unchanged.

Pinned Linux Godot NG Compatibility on llvmpipe with eight workers, directional shadows and 960 × 760 output. Each isolated camera moved 14 mm per frame in ABBA BAAB order with four settling and twelve measured frames per block. Mean ms changed from 62.30 to 62.46 over the bed, 44.78 to 38.88 at the rear quarter, 54.27 to 42.71 at the wheel and 44.61 to 42.88 at the front quarter. Draw counts remained 441, 962, 393 and 608. The studio lacks the street panorama, so the steel appears very dark at some angles. These results do not establish city or Windows FPS.

[Street views](../verification/ev-street.jpg) show the steel and graphite separation. A star overlaps the rear view. The gallery drive passed and all four wheels cleared the body at 384 steering and rolling poses. Material 55 → 60 brings overall quality to **60/100**. Side reflections remain broad and the driver sits low behind the wheel.

## Electric pickup driving position

[Axel and Alma](../verification/ev-driver.jpg) show the former torso and camera placement on the left and the revised fit on the right. Both columns use the revised legs. The [driver photograph](https://celebmafia.com/jojo-siwa-and-girlfriend-dakayla-wilson-hit-starbucks-in-brand-new-tesla-cybertruck-11-08-2024-4329936/) informed the sightline. The in-game seat and glass determine the actual fit.

The previous eye height of 1.476 m barely cleared the 1.456 m rim. Axel now sits at roughly 1.60 m eye height and Alma at 1.56 m. The gallery test checks seat and floor contact, windscreen clearance, grips and camera alignment for each driver. The speed label still extends beyond the right edge in the narrow Linux software captures. Overall score remains 60/100.

### Speed display follow-up

The speed label now occupies the driver side of the central display. The reverse feed keeps its original center. The existing sign fitter limits text to 195 mm when the reading changes. [Six cockpit crops](../verification/ev-speed.jpg) show Axel on the left and Alma on the right at 0, 36 and 125 km/h in the 960 × 760 Linux Compatibility view. Each crop reaches the right edge of the frame. The units are now fully visible. These checks cover the default cockpit angle.

## Luxury saloon grille

[The reference close-up](https://www.autobics.com/wp-content/uploads/2022/12/2023-Mercedes-Maybach-S-Class-Haute-Voiture-Grill.jpg) shows continuous bright vertical ribs against dark recesses. The old ribs tipped through the backing at their upper ends. [Four paired views](../verification/saloon-grille.jpg) show the original on the left. The right uses one shared array of 21 vertical blades with 11 mm depth and a brighter polished finish. The first darker trial lost contrast and full-depth blades obscured too much of the backing from the side.

Material rises from 55 to 60. The rectangular surround, simplified lamps and squared shoulders still limit likeness. Provisional minimum 60/100.

Pinned Linux Compatibility on llvmpipe at 960 × 760, four alternating blocks per variant and view, four warm-up frames then twelve moving frames per block. Including shadows the isolated views saved 40 draw calls each. Mean milliseconds changed from 37.39 to 35.54, 28.31 to 25.62, 30.21 to 26.79 and 31.35 to 32.90. Timing was mixed and excludes city traffic.

## Cruiser grip and cuff

The [rider reference](https://northofberlin.com/wp-content/uploads/2022/10/DSC06585.jpg) shows fingers wrapping around the rubber grip and a distinct cuff. [Axel and Alma](../verification/cruiser-grips.jpg) show the former spheres and straight sleeves on the left. The right uses four curved finger sections, a wider palm toward the wrist and a rolled sleeve. The hands follow the fork and the roughly 31 degree sweep on both bikes. The thumb and individual finger joints remain simplified. Cruiser detail rises from 65 to 70. The material minimum remains 55.

The [previous trial](../test-reviews/traffic-moped-geometry.md) kept matching radii at the hand and sleeve, producing flecks. This revision changes the join and shares both meshes across the cruiser, player moped and traffic moped. The pinned engine measured 864 triangles per hand and 520 per sleeve instead of 4,224 and 3,456. Across both arms this saves 12,592 triangles per rider, with no change to the upper arms or legs. No FPS gain is inferred.

At full lock the first cuff trial exposed the bar through Alma's sleeve. The inside elbow now swings outward as the grip approaches the body. The Linux Compatibility captures show both hands for Axel and Alma at [20 degrees](../verification/cruiser-turn.jpg) and [33 degrees](../verification/cruiser-lock.jpg) in both directions. The cruiser test checks grip position, hand alignment and forearm angle at full lock. The moped test covers the two player profiles and the traffic rider. The outside arm still stretches to reach the far grip.

## Cruiser saddle and alloy

The [brown leather saddle](https://store.shopping.yahoo.co.jp/hd-parts/52000278.html) guided the warmer hide color. The [full motorcycle reference](https://collectingcars.com/for-sale/1995-harley-davidson-heritage-nostalgia-softail) informed the contrast between chrome and cast metal. The piping is an original design choice matching the fender accents. [Four paired views](../verification/cruiser-saddle.jpg) show the former seat on the left. The right uses the existing fine-grain rubber detail tile and normal and roughness maps to approximate leather. The 6 mm cord follows the widest point of each cross-section and wraps around the tail. It adds one draw within 12 m and shares geometry across the player and parked motorcycles.

A directed edge check found closed shells for the 21 affected parts, allowing backface culling on the saddle, alloy, chrome, castings and tires. Open fender surfaces retain their original rendering. The cruiser driving test checked both riders, shared piping and tire mud application and removal. Material rises from 55 to 60. The provisional minimum is 60/100. The squared saddle tail, angular exhaust bends and simplified helmet still need work.

Pinned Linux Compatibility on llvmpipe, 960 × 760 with shadows. Each view used four alternating blocks per variant with four settling and twelve moving frames per block. Final mean milliseconds changed from 40.22 to 40.14, 31.02 to 27.89, 44.53 to 39.27 and 47.87 to 42.22. The earlier prototype was slightly slower in the first view. All four final RGB frames matched the prototype exactly. These are isolated studio measurements.

## Recovery winches

The [hydraulic winch reference](https://extrailauto.com/products/warrior-yp9-20000lb-9-industrial-hydraulic-winch) informed the raised retaining flanges and the contrast between steel cable and darker hardware. [Four paired views](../verification/recovery-drums.jpg) show the former drums on the left. Their inner ends overlapped the 450 mm boom by 145 mm on each side. Centers now sit 510 mm either side of the centerline, leaving 75 mm clear and placing the outer ends against the cabinets. The paired drums share a grooved steel mesh with 13 turns per drum. This approximates a winding without a moving free cable. The core stays visible beyond 24 m. The cabinets still need surface detail. Material increases from 55 to 60 and the provisional minimum rises to 60/100.

The 32-sided trial slowed both close views. The final 24-sided profile uses 1,728 triangles per winding including its flanges. Under pinned Linux Compatibility on llvmpipe at 960 × 760 with shadows, four alternating blocks per variant and view used four settling and twelve moving frames each. Draw calls fell from 199 to 151, 1,306 to 1,258, 96 to 70 and 1,329 to 1,257. Mean milliseconds changed from 55.66 to 52.73, 52.87 to 57.70, 45.72 to 44.62 and 70.85 to 69.10. The full truck view slowed. No gameplay FPS gain established.

The heavy recovery scenario checked both parked and driven drums, bus and truck deliveries, checkpoint completion, and both receipts and rewards after reopening.

## Carrier axle hubs

Road ID 63. [In-game comparison](../verification/carrier-axle-hubs.jpg), original left, revision right. The [three-axle hooklift photo](https://www.klaravik.se/auktion/produkt/lastbil-3-axlad-lastvaxlare/) shows a darker wheel centre and less uniform highlights than the previous flat discs. The eight inner drive fasteners are a design choice. The ten outer wheel nuts remain separate from this circle.

The flange started 23.5 mm out from the wheel centre plane, leaving a 9.5 mm gap to the 14 mm dish face. Its new base starts at 9 mm. Each of the two shared profiles combines a flange with a front dust cap or rear drive hub. The dish has a warmer, rougher steel finish. Raise materials and overall from 55 to 60. Remaining limitations include simulated ventilation holes and clean, uniformly coloured sidewalls.

Pinned Godot NG 26443087b on Linux Compatibility with llvmpipe. Draws in four paused yard pairs fell from 743 to 731, 2978 to 2966, 3781 to 3777 and 1648 to 1640. The whole truck view added 1,072 visible primitives, down from 2,208 in the discarded detailed version. Six isolated views saved 3–16 draws with directional shadows. Four 12-frame blocks per variant suggested a rear close-up slowdown from 30.82 to 35.31 ms, with substantial drift.

Repeating with 18 warmup frames per view and 16 adjacent pairs of six measured frames per variant (two settling frames, ABBA BAAB repeated four times) still gave a median paired penalty of 0.96 ms rear and 1.64 ms front. Draw the opaque outer rims and tyres first in Compatibility so they occlude the inner twins. The table shows median paired changes in ms/frame versus the original truck. Negative values are faster. The first test applied priority overrides in the fixture. The second used the final builder in reverse comparison order.

| Camera | Early draw trial | Final builder | Final draws before → after |
|---|---:|---:|---:|
| Rear wheel | −2.36 | −2.17 | 212 → 205 |
| Front wheel | −0.52 | −0.72 | 191 → 188 |
| Front quarter | −0.10 | +0.48 | 595 → 583 |
| Side | +1.10 | −1.04 | 582 → 570 |

Both close-ups improved in both orders. The wider views changed direction. This does not establish a city or Windows FPS improvement.

The fixed parts, route, jobs, traffic, clearance and mechanism scenarios passed. The fixed parts check accounts for six merged flanges and verifies hub dimensions, shared meshes and alignment on all six wheels.

## Bucket truck door pulls and painted panels

[Original left and revised right](../verification/bucket-panel-finish.jpg). The [N-series handle pair](https://gotrucky.com/products/2x-door-handle-outside-left-right-for-isuzu-nrr-npr-npr-hd-nqr-08-25) and [left door handle](https://www.ebay.com/itm/177385994364) informed the dark mounting plate and raised grip. The light grip and its dimensions are design choices. The two feet enter the plate and the centre leaves 30 mm of clearance. The other work trucks retain their own handles.

The old formed doors had no UVs for the roughness texture. The new doors, roof and rear closure share a single fixed surface with tangent-space grain and roughness mapped at five repeats per metre along the projected axes. Vertex colour adds a slight dust tint below the pressed fold. The Compatibility renderer draws the opaque panels early. The earlier triplanar colour layer produced visible bands on the large panels and was removed from these four parts. The right door sample at x 410–759 and y 390–479 in the 960 × 760 capture retained zero pure white pixels and mean green intensity of 211/255.

Detail rises to 70 and material response and likeness to 60. The broad cab, simplified grip ends and even distribution of dust still limit realism. Overall provisional rating 60/100.

Pinned Linux Godot NG 26443087b Compatibility, eight llvmpipe workers at 960 × 760. The isolated fixture applied the game material textures and moved the camera through the same positions on each pass. Compare f32824a5 and this revision in ABBA BAAB order and its inverse. Each block settled for four frames and timed eight. Times are median block means in ms/frame.

| Camera | Draws before → after | First run | Reverse run |
| --- | ---: | ---: | ---: |
| Handle | 210 → 208 | 68.54 → 42.08 | 81.40 → 48.80 |
| Right door | 322 → 320 | 43.36 → 37.15 | 59.03 → 60.32 |
| Left door | 379 → 377 | 58.81 → 51.04 | 65.33 → 61.60 |
| Front quarter | 538 → 537 | 54.62 → 57.36 | 59.55 → 58.54 |
| Rear quarter in dim light | 776 → 774 | 51.48 → 56.64 | 48.61 → 41.57 |

The handle close-up saved 39–40% of frame time and the left door saved 6–13% in both orders. The other results changed direction. This covers isolated software rendering only.

[In-game side view](../verification/bucket-panel-city.jpg). The fixed assembly scenario passed headless and graphically, including UV coverage, tangents, colour arrays, handle mounts and grip clearance. All six carrier variants passed the geometry cache and independent material checks. The three jobs passed in both test modes with 23 steering positions per side, work zone clearance, traffic restart and basket levelling. The graphical run also verified both live mirror feeds.
