# City and course vehicles

Road IDs 77–85 extend the gallery to 105 selections. Existing IDs and save keys stay in place. The nine additions have individual Firing Order engine loops, horns, localized labels and [street views captured in the game](../verification/city-and-course-streets.jpg). The [course and driver report](../test-reviews/offroad-course.md) covers gameplay and the two driver poses.

## Model review

[Four views of each body](../verification/city-and-course.jpg) show the pickup, V12 grand tourer, muscle coupe, performance 4x4, stainless coupe, buggy, trail SUV and tuk-tuk in row order. See also the [motocross review](motocross.md). The references guided the shapes. No brand markings or source photographs are embedded in the models.

| Road ID | Reference | Features and limitations |
| --- | --- | --- |
| 77 | [Bajaj RE](https://www.91trucks.com/auto-rickshaws/bajaj/re-cng) | The yellow fabric canopy, green apron, curved windshield, split passenger area and turning front fork follow the photo. The seat piping and fabric still need closer material work. |
| 78 | [Mercedes-AMG G 63](https://www2.mercedes-benz.com.br/passengercars/buy/new-car/product.html/MB58UHRK8B) | Vertical grille, circular lights, exposed hinges, side outlets and a rear spare. The front pillars are thicker than the reference. |
| 79 | [Motocross bike](motocross.md) | High forks, tread blocks and visible spring. See the separate rider checks. |
| 80 | [Polaris RZR](https://www.mega-motorsports.com/default.asp?page=xPrintInvDetail&tid=2488081&unit=-Polaris174-RZR174-XP-1000-EPS-Toccoa-Georgia-id-2488081) | Exposed cage, bucket seats, orange panels and shoulder lugs. The visible suspension is static. |
| 81 | [1971 Plymouth Road Runner](https://www.mecum.com/lots/1145568/1971-plymouth-road-runner/) | Paired round lights, hood scoop, sloped hardtop and wing. See the [revised rear quarters and split lights](#muscle-coupe). |
| 82 | [1976 Ford F-100](https://www.fastlanecars.com/vehicles/3598/1976-ford-f100) | Wide bright grille, round lights, single cab, two-tone sides and ribbed bed. The fixed tailgate has a framed insert and upright lights. |
| 83 | [1992 Nissan Pathfinder](https://www.motortrend.com/features/0404-4wd-1992-nissan-pathfinder) | The trail SUV uses oversized 920 mm tires, arch extensions, roof bars and a rear spare. The [revised rear quarter](#trail-suv) has a steeper door edge and sloping tailgate glass. |
| 84 | [BMW 850 CSi](https://www.carswp.com/images-bmw-850-csi-us-spec-e31-1993-95-174273-1280x960.htm) | [Revised front](../verification/grand-tourer-lights.jpg) with tapered lamp covers, four round optics and a painted lower spoiler. The greenhouse is taller to accommodate both drivers. |
| 85 | [1982 DeLorean](https://www.carandclassic.com/l/C1588043) | [Stainless coupe close-ups](../verification/stainless-coupe.jpg) show the folded hood, segmented lamps, black beltline, fine radial wheels and rear louvers. The doors stay closed. See the later [brushed panels review](#stainless-coupe-brushed-panels). |

## Validation

Bob 1.3.1 built the closed sections. Blender 5.3.1 assembled and exported the models. Run tools/build_touring.py, tools/build_tuk_tuk.py and tools/build_motocross.py with Blender in factory background mode. The touring script accepts individual asset stems after a double dash. The glass, wheels, lamps and steering assemblies are separate from the enamel where present.

The first wheel sweep exposed intersections at the engine wells, rear cushions, pickup bed and buggy suspension. After narrowing the inner boxes and relocating suspension mounts, tools/check_touring_clearance.py measured zero intersections in 952 poses in the Blender sources and another 952 after GLB import. Each front wheel turns from −33° to +33° in one-degree increments. Rear wheels use their straight rolling envelope. The indicator check in everyday_cars now samples the centre and four corners of each lens on the seat-anchored models. Recessed front and rear markers were moved to the outer housing faces.

Blender game QA passed for the sources and reimported models. We retained the opposing internal faces at closed component joints, coincident vertices at the ends of the tuk-tuk's separate rods and split vertices at exported normal and UV seams. Welding these would alter the closed components or their shading. The [motocross sheet](motocross.md) records that model separately. Triangle counts here include each wheel instance.

| Model | Triangles by mesh | Total |
| --- | --- | ---: |
| tuk_tuk | Body and fittings 6616, Canvas canopy 708, Fixed glazing 176, Fork sliders 292, Front mudguard 290, Headlight lens 216, Reverse lamp 152, Tail lamp 152, Tire and pressed rim 1852, Tire and pressed rim.001 1292, Tire and pressed rim.002 1292, Tuk enamel 1420, Twist grips and levers 600 | 15058 |
| performance_4x4 | Body and fittings 9452, Everyday enamel 1562, Fixed glazing 48, Headlight lens 184, Reverse lamp 152, Steering rim 416, Tail lamp 152, Tire and alloy 1364, Tire and alloy.001 1364, Tire and alloy.002 1364, Tire and alloy.003 1364 | 17422 |
| trail_buggy | Body and fittings 4176, Buggy enamel 1114, Headlight lens 152, Reverse lamp 152, Steering rim 524, Tail lamp 152, Tire and alloy 2204, Tire and alloy.001 2204, Tire and alloy.002 2204, Tire and alloy.003 2204 | 15086 |
| muscle_coupe | Body and fittings 5564, Everyday enamel 2802, Fixed glazing 48, Headlight lens 368, Reverse lamp 24, Steering rim 416, Tail lamp 48, Tire and alloy 1196, Tire and alloy.001 1196, Tire and alloy.002 1196, Tire and alloy.003 1196 | 14054 |
| classic_pickup | Body and fittings 5708, Everyday enamel 2588, Fixed glazing 48, Headlight lens 184, Reverse lamp 56, Steering rim 416, Tail lamp 56, Tire and alloy 1360, Tire and alloy.001 1360, Tire and alloy.002 1360, Tire and alloy.003 1360 | 14496 |
| trail_suv | Body and fittings 6232, Tailgate spare 2180, Everyday enamel 1500, Fixed glazing 48, Headlight lens 152, Reverse lamp 152, Steering rim 416, Tail lamp 152, Tire and alloy 2180, Tire and alloy.001 2180, Tire and alloy.002 2180, Tire and alloy.003 2180 | 19552 |
| grand_tourer | Body and fittings 4440, Everyday enamel 2640, Fixed glazing 48, Headlight lens 240, Reverse lamp 152, Steering rim 416, Tail lamp 152, Tire and alloy 1460, Tire and alloy.001 1460, Tire and alloy.002 1460, Tire and alloy.003 1460 | 13928 |
| stainless_coupe | Body and fittings 6076, Everyday enamel 2472, Fixed glazing 48, Headlight lens 304, Reverse lamp 152, Steering rim 416, Tail lamp 152, Tire and alloy 1556, Tire and alloy.001 1556, Tire and alloy.002 1556, Tire and alloy.003 1556 | 15844 |

## V12 grand tourer

The [1993 auction photo](https://www.iconicauctioneers.com/1993-bmw-850-csi-rec15614-1-silverston-0825) and [1994 front view](https://topclassiccarsforsale.com/bmw/743328-1994-bmw-8-series-red-csi.html) guided the narrower centre grilles, full lighting strip and painted spoiler. The [street capture](../verification/grand-tourer-street.png) shows four lit lenses under tapered covers and amber indicators at the outer ends of the strip. This supersedes row two of the original sheet. The revised nose raises detail from 60 to 65 and likeness from 55 to 60. The cabin is still tall, the bumper corners are square and the lamps stay raised. Overall provisional rating 60/100.

The additional 336 triangles use existing surfaces. Both source and GLB passed Blender QA with the joint and normal seam warnings above. Each passed all 136 wheel poses. Pinned Godot NG ran everyday_cars with zero failures, including the five-point lens checks, and closed_vehicle_surfaces verified 102 surfaces. The earlier culling timings predate this change.

## Trail SUV

The [five-door WD21 profile](https://www.autoevolution.com/cars/nissan-terrano-5-doors-1990.html) and [Pathfinder owner photos](https://www.nissanpathfinders.net/forum/topic/47592-it%E2%80%99s-1994-again/) guided the sloped tailgate, angled pillars and high rear door pulls. The [four views](../verification/trail-suv-carrier.jpg) supersede row seven above. The first carrier hid a tail lamp and clipped the plate. The raised hinges and repositioned plate clear both in the straight rear view. The shorter front guard clears the amber lenses. Detail rises from 65 to 70 and likeness from 55 to 60. The square front corners, simplified glass and static carrier keep this a provisional 60/100.

Bob and Blender rebuilt the roof and fittings. Both Blender source and reimported GLB passed mesh QA and 136 wheel poses each. Opposing internal faces at the hub mount and closed joints, and split export vertices at shading seams remain. The spare shares the 920 mm wheel mesh. Unique geometry dropped by 428 triangles to 10,832, while the extra instance brings the assembled total to 19,552 triangles, up 1,752. No frame rate gain is claimed.

Pinned Godot NG captured the [street view](../verification/trail-suv-street.png). The everyday_cars scenario passed with both drivers and checked mesh sharing and the fixed spare transform after driving. The closed_vehicle_surfaces test passed on 103 surfaces.

## Muscle coupe

The [1971 rear view](https://www.planetcarsz.com/carros/plymouth-road-runner-green-go-1971) and [orange hardtop gallery](https://www.marinoperformancemotors.com/1971-plymouth-roadrunner-c-15343/) guided the upswept rear quarters, slim bright trim, split lamps and twin exhausts. The [four revised views](../verification/muscle-coupe-fenders.jpg) supersede row three above. Silhouette rises to 65, detail to 70 and likeness to 60. The cabin still sits high, the front bumper is square and the chrome reads as flat grey. Overall provisional rating 60/100.

Bob reshaped the roof. Blender built the flared sides and fitted the wing, scoop and exhausts. Replacing separate headlamp rings and drums with profiled bezels and simplifying the rear lenses saved enough geometry to reduce the assembled model from 14,674 to 14,054 triangles. Source and reimported GLB each passed all 136 wheel positions and Blender game QA. Internal joint faces and split vertices at export seams remain.

[Street capture](../verification/muscle-coupe-street.png) and [rear view](../verification/muscle-coupe-rear.png) after seating the scoop and routing the exhaust below the bumper. The everyday_cars scenario passed with both drivers and closed_vehicle_surfaces checked 103 surfaces. Rebuilding the other six touring models produced byte-identical GLBs.

Linux Godot NG 26443087b, Compatibility, eight llvmpipe workers at 960 × 760. Compare the standalone GLBs at 6cb33533 and this revision using the [exterior cameras](../test-reviews/closed-vehicle-surfaces.md). Each view used ABBA BAAB BAAB ABBA then a second run with order reversed, four warm-up frames and 15 timed frames per block. Median block means went from 4.16 to 4.31 ms in front and 4.65 to 4.92 ms behind. The reverse order gave 7.34 to 6.85 ms and 8.10 to 6.49 ms respectively. All views used 11 draws. The timing changes reversed direction, so the smaller mesh does not establish an FPS improvement.

## Stainless coupe glazing and bumper

The [1982 DeLorean side view](https://www.carandclassic.com/car/C2035920) guided the small inset windows, slanted black door frames and taper of the six quarter vents per side. The front now has a continuous impact strip, corner returns around the indicators and a recessed lower intake. The [comparison](../verification/stainless-coupe-comparison.jpg) shows the previous GLB on the left and the revision on the right. Detail rises to 70 and likeness to 65. At this stage the roof was tall for driver clearance and the steel lacked directional brushing, limiting the score to 60/100.

Bob 1.3.1 and Blender 5.3.1 rebuilt road ID 85. Both the editable model and reimported GLB passed the game mesh checks and 136 wheel positions each. Hidden contact faces remain. The extra 476 triangles share the existing fittings mesh. Godot NG 26443087b passed the indicator fit and switching checks and the gallery drive scenario through starting, steering, braking and reversing.

The [street capture](../verification/stainless-coupe-street.png) supplies the new menu thumbnail. Both drivers cleared the roof and the closed-surface scenario verified 114 surfaces across the fleet.

Isolated GLB comparison against 99082bdb on Linux Compatibility, llvmpipe with eight workers at 960 × 760. Each camera used ABBA BAAB BAAB ABBA then the inverse order, four warm-up frames and 15 timed frames per block. Median block means in milliseconds for front three-quarter, side and head-on views were 5.76 → 6.15, 5.76 → 5.77 and 5.71 → 5.90. The second run gave 7.16 → 7.65, 8.74 → 8.45 and 7.95 → 9.31. Both models used 11 draws. The front views cost more in both runs. These measurements cover software rendering only.


## Classic pickup tailgate

The [1973–79 Styleside parts illustration](https://media.lmctruck.com/pdf/FC/0044.pdf#page=1) shows a framed centre panel, the handle above it and narrow upright end bezels. The [1976 two-tone truck](https://bringatrailer.com/listing/1976-ford-f-100-14/) informed the trim treatment. The [before and after views](../verification/classic-pickup-gate.jpg) show the former flat panel and low horizontal lights beside the new gate, then both quarters. The side stripe now stands 5 mm proud of the body and meets the height of the cream insert. The gate remains fixed and unbranded.

Bob 1.3.1 and Blender 5.3.1 rebuilt road ID 82. Face-oriented bevels on the lamp assemblies and four indicator housings reduce the assembled model from 14,568 to 14,304 triangles with the same six materials. Both the editable source and reimported GLB passed mesh validation, positive triangle area checks and 136 wheel positions each. Godot NG 26443087b checks the clearance of the grip and samples three points per lens against bezel and paint. The old import failed the grip check. Both drivers cleared the roof, with about 46 mm above Axel and 165 mm above Alma. The five-point indicator fit and gallery driving scenarios passed.

Detail and likeness rise from 60 to 65. Material response still limits the overall score to 60. The metal surround shares the castings finish and needs separate assessment in wet and night lighting.

### Pickup rendering cost

The GLB retains all 27 node records, six materials and the mesh buffers for the wheels, steering rim, glazing, enamel and headlights. Only the fittings, tail and reverse lamp meshes changed. The refreshed [menu portrait](../../vehicles/classic_pickup_thumbnail.png) uses the existing street position. Isolated rear, rear quarter, front quarter and distant views retained 29, 30, 27 and 36 draws respectively while dropping 600, 296, 336 and 408 submitted primitives including shadows. Median block times were mixed, with a large load change during the fourth view.

[Street measurements](../test-reviews/classic-pickup-route.csv) use the Linux integrated Radeon on the Ryzen 9 9950X3D, Mesa 26.2.4, Compatibility at 960 × 760, scale 1, daylight and a 45 m far plane. Select road ID 82 with seed 74 and adaptive resolution off. Start at x = −55, accelerate at 60 simulation steps per second and replay 48 transforms ending at steps 250 and 310. Switch the three changed meshes between the 54dcbbee import and the rebuild using the same materials. Discard 16 frames per block and measure 32 focused frames. Pair neighbouring blocks and calculate the median of new/old wall time minus one.

The first two runs used opposite orders. Their recorded transforms and [six pairs of chase crops](../verification/classic-pickup-chase.png) matched across runs. Each pair shows old then new. At step 250 paired wall time increased by 3.35% and 9.64%, with just three of twelve pairs faster. At step 310 the differences were −0.65% and +0.25%, with six of twelve faster.

A longer repeat at step 250 reproduced all six full screenshots byte for byte. Across 24 pairs, wall time fell in 13 (median paired change −1.30%) and GPU time fell in 11 (median paired change +2.09%). All three runs together cover 3,072 focused frames. System load varied substantially. These results establish a geometry reduction and a visual change without a consistent frame rate improvement. Windows remains unmeasured.


## Classic pickup wheel wells and trim

The [1976 pickup photo](https://barrettjacksoncdn.azureedge.net/staging/carlist/items/Fullsize/Cars/260453/260453_Front_3-4_Web.jpg) shows bright bumpers, polished trim and painted inserts. The [Styleside wheel housing diagram](https://media.lmctruck.com/pdf/FC/0019.pdf#page=1) informed the inner panels. The [street lighting comparison](../verification/pickup-trim.jpg) shows the former uniform finish on the left and the revised fittings on the right, in dry daylight, dry night, wet night and wet daylight. These are visual approximations.

The first metal trial used metallic 0.88 on bright trim. It made the bumper and the tailgate pull too dark in shade. The final 64 × 32 embedded texture uses roughness 0.25 and metallic 0.62 for brightwork, 0.32 and 0.03 for cream enamel, and 0.83 and 0 for tyre rubber. The body fittings, steering rim and all four wheels share the finish. The main body keeps the workshop paint material.

[Wheel close-ups](../verification/pickup-wells.jpg) exposed the far tyre and street above the near tyre. The first dark liners left triangular patches above the lips. The painted wings now follow the curves on all four sides. The front walls sit 168 mm farther inboard than the rear walls for steering clearance. The wells add 240 triangles, while the contoured panels save 48. The assembled pickup now uses 14,496 triangles and six materials.

Bob 1.3.1 and Blender 5.3.1 rebuilt the pickup. Source and reimported GLB passed mesh validation, positive triangle area checks and 136 wheel poses each. Godot NG 26443087b checks the texture channels and material regions, 60 rays through the wheel openings and eight painted corners. These checks exposed the uniform material, missing liners and first liner corners in sequence. Both seated drivers and the indicator fit passed.

The refreshed menu portrait passed the gallery drive through steering, braking and reversing. The material score rises from 60 to 65 and the overall minimum is now 65/100. The front grille and wheel spokes are still simplified. Fine surface wear and accurate mirror reflections remain unverified.

### Finish and liner timing

The [finish comparison](../test-reviews/classic-pickup-finish.csv) repeats the route above against 46598128. Runs 1 and 2 compare the finish alone in opposite orders, run 3 adds the first liners, and runs 4 and 5 compare the final curved wings and liners with the new finish against the original. Each pair uses the same recorded poses. The isolated final model retained 29, 30, 27 and 36 draws. Median block times in milliseconds for rear, rear quarter, front quarter and distant views changed from 1.792 to 2.000, 1.342 to 1.239, 1.250 to 1.159 and 0.810 to 0.781. Each view used four 32-frame blocks per variant after 12 settling frames each.

Across the final two runs in opposite orders, all 1,536 measured frames retained focus and all 12 captures matched their counterparts byte for byte. The new pickup had lower wall time in seven of twelve pairs on each segment. Median paired changes at steps 250 and 310 were −3.45% and −4.02% for wall time, +1.73% and +2.30% for GPU time and zero for draws. The step 250 wall time changed direction between runs (+8.69% then −11.11%). This is a visual improvement with a small increase in submitted geometry. The timing variation prevents a reliable FPS claim.

## Stainless coupe lower intake

The [MotorTrend front view](https://www.motortrend.com/news/perfectly-restored-delorean-dmc-12) guided the separation of the impact strip and lower intake. The panel behind the bumper previously masked two bars. The revised panel ends inside the strip, with a single backing 15 mm behind the bars. The [in-game comparison](../verification/stainless-intake.jpg) shows the original on the left and the revision on the right in dry daylight, dry night, wet night and wet daylight. The intake alone left the score at 60.

The gallery test checks the three bars and backing at left, centre and right. This failed on the old import and passed on the revision. The picture menu drive passed. Bob reported closed meshes and both Blender and GLB tyre sweeps cleared 136 poses. Removing the duplicate insert saved 76 triangles.

On Linux Radeon Compatibility at 960 × 760 with shadows and indicators, four isolated views each submitted 228 fewer primitives with unchanged draw counts. Median block means in ms were 7.021 → 7.678 close, 1.265 → 1.384 rear quarter, 1.098 → 1.091 front quarter and 0.825 → 0.706 distant rear (ABBA then BAAB, 12 settling and 32 measured frames per block). Results were mixed.

## Stainless coupe brushed panels

The [DMC-12 satin finish close-up](https://images.squarespace-cdn.com/content/v1/512f9596e4b0ed945e3306aa/1401383787009-S8OHDQFFR764EPAJSLNU/L1260007.jpg) from [Watch Collecting Lifestyle](https://www.watchcollectinglifestyle.com/home/experience-delorean-dmc-12-with-a-stainless-steel-satin-brushed-body-just-like-an-audemars-piguet-royal-oak) guided the fine linear highlights. The [in-game comparison](../verification/stainless-grain.png) pairs the previous finish on the left with the new one on the right. Rows show the dry door in daylight, dry bonnet at night, wet-weather door at night and wet-weather bonnet in daylight. Material response rises from 60 to 65, bringing the provisional minimum to 65. The roof remains tall, the doors stay closed, and the finish approximates brushed metal with varying roughness. It lacks true anisotropic reflections.

The original 64 × 256 procedural tile runs lengthwise on the doors and bonnet. Mean roughness is 0.391 with metallic fixed at 0.78. An extra tangent normal map made little visible difference at driving distance. Godot extracted the retained roughness map with eight mip levels. The embedded-only trial had none. Blender produced byte-identical GLB and texture files on a repeat build. All 11,176 unique triangles kept their positions and normals. Bob reported 11 closed mesh instances. The gallery drive and everyday car tests passed, including both drivers, steering, repainting and mud.

In isolated Linux Radeon Compatibility tests at 960 × 760, eight blocks per version with 12 settling and 32 measured frames gave median block means of 4.135 → 4.322 ms on the bonnet, 4.314 → 4.276 on the door, 1.139 → 1.461 at the front quarter and 5.339 → 5.391 from behind. Each view retained its draw and primitive counts.

Two seed-74 chase replays used the same transform trace in opposite comparison orders. Each segment had six paired blocks per run, with 16 settling and 32 focused measured frames per block. Median paired wall-time changes at steps 250 and 310 were +6.90% and −7.19%, then −5.98% and +4.41%. The signs reversed on both segments. No city FPS gain is established. In each run the six chase pairs differed by at most five channel levels on the car. Outside its screen rectangle only three pixels changed by one level across the six pairs. These measurements cover Linux only.

## Rear light pairs

[Before, after and live lamp states](../verification/rear-light-pairs.jpg). The [E31 rear view](https://www.iconicauctioneers.com/1995-bmw-850-csi-rec12760-1-silverston-0823) and [lens close-up](https://collectingcars.com/for-sale/1995-bmw-e31-850-csi-3) informed the diagonal boot cuts, dark centre panel, red upper strip and integrated flashers on road 84. The [1976 V4](https://www.mathewsons.co.uk/auction/lot/450-1976-saab-96-v4/?lot=14087&sd=1) and [replacement lenses](https://www.ebay.co.uk/itm/326955661765) informed road 8's rounded amber caps, red stop sections and scalloped reflectors. The separate low reversing lamps preserve gameplay. Both cars retain stylised proportions.

Blender game QA passed for both sources and both GLBs after separating the fastback bezel faces. UV overlap, duplicate vertex and hidden face warnings remain. All 162 rear support samples passed. Godot NG 26443087b on Linux passed everyday_cars and both targeted gallery drives. Seven fixed Radeon Compatibility views per car and separate brake, turn and reverse captures verified lens placement. Approximate left lens colour-mask overlap with hand-drawn reference outlines improved from 37% to 64% and 34% to 51% respectively. These depend on alignment and exclude clear lenses. Both whole-car scores remain provisional at 60/100.
