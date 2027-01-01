# Gallery slots 4–11

These [first four](../verification/early-fleet-0.jpg) and [next four](../verification/early-fleet-1.jpg) daylight game captures show front and rear quarters in road ID order. The reference photographs below establish proportions and equipment for each class. Paint choice may vary. A single daylight view cannot establish wet or night response. The bus rear is partially obscured by a building, so its rear fittings remain unassessed.

| Road ID | Reference photographs | Assessment |
| --- | --- | --- |
| 3 | [Black SUV](https://commons.wikimedia.org/wiki/File%3ABMW_X5_G05_black_%282%29.jpg) | Good ride height, bright window border and wheel scale. The original broad shoulder reflection and narrow rear lamps prompted the [paint and lighting revision](#black-suv-rear-lights-and-paint). |
| 4 | [Stockholm taxi](https://commons.wikimedia.org/wiki/File%3ATaxi_Stockholm_taxi_in_Plantskoleomr%C3%A5det-1.jpg) and [roof light](https://commons.wikimedia.org/wiki/File%3ATaxi_Stockholm.jpg) | Black estate, roof light and green side graphic read clearly. See the [door lettering correction](#taxi-door-lettering). The rear side glass still blends into the pillar. |
| 5 | [Flatbed recovery](https://commons.wikimedia.org/wiki/File%3AFlatbed_tow_trucks_in_Germany_Towing_Tow_trucks_in_Germany_01.jpg) | The winch, textured deck and wheel lift communicate the function. The deck looks thin at the rear and the red cab lacks variation around the panel joints. The reference has different lifting gear. |
| 6 | [Red sports saloon](https://commons.wikimedia.org/wiki/File%3A1988_BMW_M3_E30_Evolution_Red.jpg) | Quad lamps, spoiler and wheel pattern are convincing. See the [front bumper](#sports-sedan-front-bumper) and [headlight seat](#sports-sedan-headlight-seats) revisions. |
| 7 | [Classic estate](https://commons.wikimedia.org/wiki/File%3AVolvo245.jpg) | The long roof and bumper strips work. The pillars look heavy, the grille shallow and the lamps read as flat white panels. |
| 8 | [Green fastback](https://commons.wikimedia.org/wiki/File%3ASAAB96-green.jpg) | Lowest likeness in this group. The curved roof ends in a conspicuous shelf, the wings blend into straight sides and the lamp blocks project beyond the body. Preserve the glass heater and cabin detail when reshaping the rear. |
| 9 | [White electric sedan](https://commons.wikimedia.org/wiki/File%3ATesla_Model_S_Solid_White_Front.jpg) | The blank nose and slim lamps fit the reference. See the [bonnet](#electric-sedan-bonnet) and [roof](#electric-sedan-roof) revisions. |
| 10 | [Stockholm front](https://commons.wikimedia.org/wiki/File%3A2015-04-23_0014_R%C3%B6d_SL-buss_som_f%C3%B6rst%C3%A4rkning_p%C3%A5_linje_4_p%C3%A5_Valhallav%C3%A4gen.jpg) and [side glazing on an articulated bus](https://commons.wikimedia.org/wiki/File%3ASL_Stockholm_bus_-_line_50_to_Odenplan_%28MAN_Lion%27s_City_4080%29.jpg) | Clear route display, doors, roof equipment and seats. Tyres and lower panels lack tonal separation. Compare window rhythm only on the articulated example. |

## Fastback revision

[Side and rear reference](https://commons.wikimedia.org/wiki/File%3ASaab_96_left_side_and_tail_view.jpg) and [matched Godot views before and after](../verification/fastback-rear.jpg) (original on the left). The raised rear wings now carry the housings, the bumper follows the corners and the lens faces sit 54 mm closer to the body. The earlier broad shoulder trial covered the lower glass and was discarded. The [front lamp revision](#fastback-front-lamps) addresses the deep pods. The roof arc is faceted and the body finish remains flat. Provisional likeness rises from 40 to 55 and silhouette from 50 to 60. Material response limits the total to 50.

Blender 5.3.1 game profile passed after triangulating the punched wheel caps. UV overlap and unused material slot warnings remain. Reimporting the GLB gave 80,158 triangles (up 222), 231 meshes and zero faces under 1e-12 square metres. This is no FPS measurement. Run `blender -b --factory-startup --python-exit-code 1 -P tools/check_fastback_lamps.py` in an isolated profile. On each housing 81 of 81 inset rays now cross the body inside its bounds, up from 30. The original housings had partial support. The pinned Linux steering and gallery drive tests passed, including all 77 road selections and three special launches.

## Classic estate headlamps

[Daylight comparison](../verification/estate-lamps-20261228.jpg). Left shows the revised car after normal selection. On the right the first pair shows the old glass at rest and flashing, followed by the same views with the new finish. The [H4 assembly reference](https://www.hova.com/stralkastare-vanster-volvo-240260-%2819751993%29/) shows a ribbed face with a darker perimeter and a brighter reflector. The shader varies roughness across vertical ribs and fades fine lines with distance. Both lenses share one material until the flash. No geometry change.

Material response rises from 45 to 50. The off state now shows depth but looks dark at an angle. A full flash still saturates the center. The [grille revision](#classic-estate-grille) follows below. Heavy pillars and wet and night checks remain open.

Godot NG 26443087b on Linux Compatibility llvmpipe, 960 × 760, matched daylight, camera and vehicle position. The initial direct model swap left the previous driver's pose above the roof. Only lamp crops from that baseline are used. Normal menu selection placed the driver below the roof. No performance inference.

The fleet_high_beams test passed on 77 vehicles after correcting the articulated dumper's shared LED surface lookup. The test checks both estate shader defaults, flash energy and restoration, the dumper's two beams and unchanged rear work lenses. The articulated_dumper_playable scenario also passed.

## Electric sedan bonnet

[Matched views before and after](../verification/electric-sedan-bonnet.jpg), original above. The [2018 front quarter](https://www.consumerreports.org/cars/tesla/model-s/2018/photos-and-video/) informed the taper toward the lamps and the bowed leading edge. The new seam is 4.2 mm across. A thinner 3.2 mm trial broke into dots at gallery scale. The roof and glazing still need smoother transitions. Keep the provisional 50/100.

Five hex fasteners now share one mesh per wheel with a single bevel segment. The complete car dropped from 78,380 to 75,436 triangles. Blender game checks passed on the source and reimported GLB with warnings including an unused paint slot and split rim vertices. The targeted vehicle_gallery_drive run checked steering, rolling bolt groups, spokes, valves, fixed calipers and reverse.

Godot NG 26443087b on Linux llvmpipe with shadows, one car and a moving camera, ABBA BAAB with 144 measured frames per version per view. At 2.5, 11 and 27 m and in low light at 6 m, mean frame times in ms changed from 21.78 to 21.59, 14.72 to 14.41, 11.82 to 11.65 and 18.36 to 17.95. The corresponding p95 values changed from 24.97 to 24.28, 15.84 to 15.33, 12.36 to 12.37 and 20.20 to 19.79. Final frame draw counts fell by 24, 48, 48 and 45. Small timing differences may include noise. City and Windows performance remain unmeasured.

## Electric sedan roof

[Three matched views](../verification/electric-sedan-roof.jpg) with the previous model on the left. The [side profile](https://www.cars.com/research/tesla-model_s-2018/) shows a continuous arch and a rising rear sill. The new cubic roof has a painted border, inset dark pillars and thin metal trim integrated into the side panels. Across the exported cabin centreline including the two windscreens, the largest angle between successive segments dropped from 14.9° to 8.9°. These raw GLB views omit the game glass shader. See the [runtime review](#electric-sedan-intake-and-glass). Raise silhouette from 65 to 70 and likeness from 60 to 65. Material response still limits the rating to 50.

The ten separate side trim meshes are gone. Shared node transforms match the original export. Triangle count fell from 75,436 to 75,124. Blender game checks passed for the source and reimported GLB with the same paint slot and split vertex warnings. The electric sedan gallery test passed roof opacity, driver clearance, steering, braking and reverse.

Using the bonnet benchmark setup above, the four mean frame times in ms changed from 21.76 to 22.03, 14.80 to 14.60, 11.64 to 11.39 and 17.46 to 17.73. The corresponding p95 values changed from 24.68 to 25.10, 15.88 to 15.93, 12.06 to 11.82 and 18.71 to 20.12. Final frame draws fell by 13, 24, 24 and 27. The close and dim views were slower. Retained for the smoother silhouette.

## Electric sedan intake and glass

[Lower intake before and after](../verification/electric-sedan-intake.jpg), original above. The [front reference](https://www.consumerreports.org/cars/tesla/model-s/2018/photos-and-video/) informed the narrow dark opening. Two continuous ribs replace 24 separate beveled boxes. Their roots now follow the same tapered cross sections as the insert. The old lower rib sat forward of the panel by several millimetres. The updated gallery test rejected the old assembly, then checked panel contact at every exported rib station and both active window shader assignments. Driver clearance, steering and reverse passed. Blender checks passed on both source and reimport with the previous split rim and material slot warnings.

The car now has 71,300 triangles, down from 75,124. Same isolated Linux software setup as the bonnet review. Excluded an initial run that overlapped the old asset test. Final frame draws changed from 370 to 326, 675 to 609, 675 to 609 and 672 to 606. Mean ms per frame changed from 25.15 to 25.47, 17.74 to 17.68, 15.15 to 14.77 and 22.85 to 20.97. Corresponding p95 changed from 30.16 to 32.70, 20.92 to 21.11, 18.25 to 18.88 and 26.78 to 26.28. Close views regressed and only the dim view improved at both mean and p95.

[Day and night city captures](../verification/electric-sedan-city.jpg) show the driver through the windscreen and occupants through the side windows. The raw export was misleading. Gameplay already applies the transparent glass shader. Calling the vehicle loader alone also left the previous driver's scale in the fixture. Refreshing the UI after the switch applied the seated scale of 0.60, consistent with the separate gallery test. Paint picks up street lighting at night, but shows repeated bands across the doors and a pale strip along the sill in daylight. Revise material response from 50 to 55 based on the runtime evidence. Other axes unchanged.

## Classic estate grille

[City comparison with lamps off and flashing](../verification/classic-estate-grille.jpg), previous car on the left. Reference context includes the [245 estate](https://www.volvocars.com/uk/cars/legacy-models/245/) and the classic estate photograph in row 7 above. The 27 upright fins, narrow edges, diagonal trim and generic diamond are a stylized interpretation. The dark recess now separates the trim from the backing. The thin highlights lose definition at distance. Heavy pillars, blocky mirrors and horizontal paint bands remain.

The [runtime insert](../../scripts/estate_grille.gd) replaces the grille, four bars and blank plate when building road model 7. The cached mesh has two surfaces and 510 triangles compared with 1,128 originally. The raw asset is unchanged. The source Blender file has fewer objects than the shipped GLB. The targeted gallery test verified depth, surfaces, removal of old parts, driving and steering.

The isolated moving camera used Godot NG 26443087b on Linux llvmpipe with shadows and 144 measured frames per variant per view in ABBA BAAB order. An early boxed edging trial increased close mean time. With only the exposed edge faces, final frame draw counts fell by 8, 8, 12 and 8 at 1.5, 6, 18 and 4 m forward offsets, last view dim. Mean ms/frame changed from 25.97 to 25.73, 12.31 to 12.09, 7.20 to 7.15 and 15.97 to 15.65. Corresponding p95 changed from 34.59 to 34.70, 13.94 to 13.49, 7.72 to 7.67 and 18.72 to 18.17. Small differences may include noise. No city or Windows speed claim.

Raise detail to 60 and material response to 55 for the fin depth and distinct metal and dark finishes. Provisional overall 55.

## Fastback front lamps

[Daylight and high beam comparison](../verification/fastback-front.jpg), previous car on the left. The [1975 V4 photo set](https://www.saab-freunde.de/meine-autos/Saab-96-V4-Bauj-1975/) and the green fastback reference above provide period context. The new painted carriers blend the rectangular lamps and amber indicators into the wings. The lenses and grille sit 29 mm farther back. The two lenses share the estate's filtered pressed glass shader with their own dimensions. This replaces 18 separate ridges. The unlit reflector reads more clearly but the bright centre still saturates on flash. Raise material response and overall provisional rating to 55. The upper carrier edges remain visible against the bonnet.

Blender game profile passed on both source and reimport with warnings including unused slots and split vertices. The [geometry test](../../tools/check_fastback_lamps.py) checks that the shell lies inside each front carrier at 54 samples per side and retains the 162 rear checks. Gallery driving and auxiliary high beam tests passed, including shader restoration on the sports sedan, estate and fastback. The export dropped from 80,158 to 77,534 triangles.

Two independent ABBA BAAB comparisons used the classic estate grille setup above, 144 measured frames per variant per view per run. Final frame draws fell by 32, 37, 48 and 32. Mean milliseconds per frame follow in the same order.

| Camera offset | First original | First revised | Repeat original | Repeat revised |
| --- | ---: | ---: | ---: | ---: |
| 1.5 m | 24.49 | 24.12 | 19.14 | 18.50 |
| 6 m | 18.47 | 18.25 | 15.82 | 15.10 |
| 18 m | 16.25 | 17.68 | 13.38 | 13.65 |
| 4 m dim | 22.72 | 21.71 | 16.79 | 16.11 |

The distant mean regressed in both runs. Its p95 changed from 20.89 to 22.34 ms and from 15.86 to 15.11 ms. Absolute timings varied substantially between runs. This isolated Linux software result cannot predict city or Windows performance.

## Fastback instruments

[Instrument cluster](../verification/fastback-dials.jpg) and [speedometer](../verification/fastback-needle.jpg), original above. These are inspection cameras placed between the steering wheel and the instruments. The [1971 V4 listing](https://www.carandclassic.com/auctions/1971-saab-96-v4-nJdqZ8) provides period context. The gauge layout, intermediate ticks and static auxiliary readings are artistic choices. The wide inspection view exaggerates parallax at the edges. At rest the speed needle crosses the zero label.

A common printed surface with 68 graduations (136 triangles) replaces 36 beveled blocks (6,768 triangles). Tapered needles with centre caps replace rectangular pointers. The three auxiliary needles now pivot visually from the dial centres. Only the speedometer responds to motion. Total exported geometry drops from 77,534 to 70,218 triangles. Blender flagged near-coplanar printing on the first attempt. Increasing the gap from 0.5 to 1.5 mm cleared those errors on source and reimport. Unused material and split vertex warnings remain.

The targeted gallery check rejected the previous cluster and passed the new one. It verifies the pointer origins, printed geometry per face and speed response. One successful driving run reported a resource still in use at shutdown. Neither a verbose repeat nor the final standard run repeated that error. The cause remains unknown. The front and rear lamp checks also passed.

Two ABBA BAAB runs with the front lamp fixture above applied the same pressed glass shader to both versions. Final exterior RGB captures matched exactly in all eight pairs. Each entry below reports original and revised milliseconds per frame, 144 samples per version. Final draw counts dropped by 45 in the closest view and 105 elsewhere.

| Forward offset | First mean | First p95 | Repeat mean | Repeat p95 |
| --- | --- | --- | --- | --- |
| 1.5 m | 21.63 → 17.24 | 27.59 → 20.59 | 19.60 → 16.98 | 23.30 → 20.36 |
| 6 m | 13.74 → 12.40 | 15.69 → 13.53 | 15.29 → 12.32 | 16.75 → 13.18 |
| 18 m | 11.93 → 10.83 | 12.36 → 11.16 | 12.39 → 10.88 | 14.28 → 11.40 |
| 4 m dim | 14.28 → 13.21 | 17.02 → 14.87 | 16.05 → 13.33 | 18.03 → 15.00 |

This establishes a saving on the isolated Linux software renderer. It does not isolate the cause of the earlier lamp regression or measure Windows or city performance. Raise detail from 60 to 65. Material and likeness still limit the overall score to 55.

## Fastback roof

[Roof comparison](../verification/fastback-roof.jpg). The first three rows show the prior shape on the left. The last row shows both sides of the revised car in the city. Following the [side and tail reference](https://commons.wikimedia.org/wiki/File%3ASaab_96_left_side_and_tail_view.jpg), the window tops now follow the continuous arc above the doors. The roof and side glass use the same longitudinal samples. The side profile no longer flattens abruptly over the pillar. Raise silhouette from 60 to 65. Material response and likeness still limit the score to 55. The door highlight remains broad in the light sweep and the in-game sill appears greener than the body.

Only Cabin changed vertex positions among 180 exported mesh nodes. Cabin dropped from 2,414 to 1,982 triangles and the vehicle from 70,218 to 69,786. The Blender test checks both seams, fixed header endpoints, decreasing slopes and the 270 existing lamp samples. Source and reimport passed Blender 5.3.1 game checks. Reviewed colour and wire views. Retain split panel boundaries for separate normals, planar source polygons for export triangulation and existing stacked UVs for non-baked finishes. Unused source slots, instrument overlays and hidden contacts at seat rails, lamps, plates and body remain outside this cabin change. The gallery drive passed forward, steering, braking and reverse.

Linux Godot NG 26443087b llvmpipe Compatibility with shadows, isolated GLBs at 960 × 760. Sweep sun elevation and azimuth for 20 measured frames after four settling frames per block, ABBA BAAB, 80 frames per variant per view. Side mean changed from 34.56 to 35.79 ms, rear quarter from 49.77 to 46.11 and front quarter from 42.14 to 47.41. Draw counts remained 270, 382 and 505 respectively. No overall speedup established.

## Solid enamel

[Daylight comparison](../verification/solid-enamel.jpg), original finish left, revised right. The green fastback and white electric sedan references for IDs 8 and 9 show continuous body colour across the lower panels. In the game the angled lower faces reflected yellow-green ground and a repeating colour texture produced horizontal bands. Setting metallic to zero alone left the bands. Using only the fine normal and roughness maps on the shell UVs cleared them. The unadjusted white was too bright in sunlight, so the importer scales the factory colours by .875 for the fastback and .82 for the sedan before workshop tinting. This is a visual approximation. At this stage only those two cars used this importer.

At 960 × 760 the shaded sedan sill sample (x 530–600, y 534–545) shifted from mean RGB (128,129,108) to (119,129,126). The shaded fastback shifted from (75,104,68) to (61,97,82). No channel reached 254 on the sunlit sedan door sample (x 530–600, y 380–469). Both pass the workshop drive, repaint and factory restoration test including parked and muddy material checks. Material response rises from 55 to 60 on both. Fastback likeness still limits its score to 55. The electric sedan reaches 60. The broad sunlit areas still lack fine reflections and the lower fastback seam has bright flecks.

Godot NG 26443087b on Linux llvmpipe Compatibility. Paused city cameras, ABBA BAAB, four settling and ten timed frames per block. Reconstructed the prior finish on the same body surfaces. Mean frame time in ms for shaded door, sunlit door and rear quarter respectively was 64.19 → 64.65, 65.01 → 59.96 and 57.17 → 57.37 on the fastback. The sedan gave 68.73 → 60.86, 69.18 → 67.07 and 71.43 → 65.65. Draw counts matched within each pair. The sedan sunlit p95 rose from 79.82 to 84.60 ms. These views do not establish a driving FPS gain.

## Fastback door gaps

[Moving light comparison](../verification/fastback-door-gaps.jpg), original left, revised right. Each side shows a close view and three narrow crops as the sun moves. The [side reference](https://commons.wikimedia.org/wiki/File%3ASaab_96_left_side_and_tail_view.jpg) shows a dark break between the door and the rocker. The previous metallic graphite tube caught the sun like bright trim. A matte nonmetallic gap sits 0.5 mm deeper, with four cross-section vertices in place of eight. Each door line drops from 1,568 to 784 triangles. Only those two mesh nodes changed vertex positions among 180. The fastback still has angular wings and a simplified mirror. Keep likeness and the overall rating at 55.

The generator now fails if a point misses the shell. The Blender test projects every exported seam face centre back onto the shell and checks the signed range, material and triangle budget. Both sides passed along with the roof and lamp checks. Blender 5.3.1 game checks passed on source and reimport, with colour and wire views inspected. Keep split vertices at exported UV and shading boundaries. The remaining warnings are the existing ones documented in the roof review.

Linux Godot NG 26443087b, llvmpipe Compatibility at 960 × 760. Pause the city, aim at each door from 2.7 m away, sweep the sun for 12 timed frames after four settling frames per block. Swap only the two seam meshes. Run ABBA BAAB with the baseline imported, then BAAB ABBA with the revised car imported. Each pass measures 48 frames per variant per side.

Across the six final crops, 2,597 pixels exceeded an RGB channel mean of 140 in the baseline and zero did in the revision (x 250–709, y 410–430, frames 0, 5 and 11). The first run changed mean frame times from 113.35 to 119.05 ms and 116.66 to 109.94 ms. The second changed them from 105.58 to 102.90 ms and 98.53 to 102.71 ms. Draw counts matched within pairs but varied between runs. No consistent speedup.
The targeted classic fastback gallery drive passed forward, steering, braking and reverse.

## Classic estate mirrors and distant grille

[Four angles, original left](../verification/estate-mirrors.jpg) and [city views](../verification/estate-mirrors-city.jpg). The [manual mirror reference](https://classic-volvo.com/mirror-240-260-manual-right-side-1985-1991-for-volvo.html) informed the dark rectangular case and inset glass. The original orange blocks had no visible connection to the doors. The first support crossed the pane. The revised support passes behind it. The silvered material responds to lighting without a separate rear camera. The two housings and mounts share 280 triangles and the panes share 56, replacing 376 triangles. Rebuild with `bob eval --scene --out vehicles/classic_estate_mirror.glb tools/classic_estate_mirror.pipe` using Bob 1.3.1. The runtime assembly keeps the existing car asset. The gallery test passed 18 pane sightlines on each of the parked and driven cars, grille checks, steering, acceleration, braking and reverse.

[Grille crops enlarged with nearest sampling](../verification/estate-grille-distance.jpg). Top to bottom at forward offsets 1.5, 6, 18 and 30 m. The full insert retains 510 triangles. The distant index buffers retain 132 including the backing, frame, diagonal and badge. Five frames each at the two closer offsets were pixel identical with only the grille change. With the camera moving laterally by 11 cm per frame, mean temporal RGB standard deviation near the centre over five frames fell from .87 to .54 at 18 m and .24 to .01 at 30 m. The dark recess is more uniform at distance. The transition still needs review at higher resolutions.

Linux llvmpipe Compatibility on Godot NG 26443087b, 960 × 760 with shadows. Combined mirror and grille sweep in ABBA BAAB order, six settling frames then 36 timed frames per block, 144 per variant per offset. Mean ms changed from 36.22 to 36.78, 21.74 to 21.09, 9.84 to 10.78 and 11.53 to 10.78. Midpoint primitive reductions were 80, 120, 690 and 460. No consistent speedup. Raise detail from 60 to 65 for the attached housings and inset panes. Body paint banding and heavy pillars remain, keeping the provisional minimum at 55.

## Classic estate enamel

[Original left, new import right](../verification/estate-enamel.jpg). Road ID 7 now uses non-metallic enamel with fine normal and roughness maps. The repeating orange bands are gone. The first trial flattened the doors, so the final finish uses .255 roughness and .48 specular. The shoulder still shows a grainy highlight. Material rises from 55 to 60 provisionally. The paint workshop passed for parked and driven paint, dirt and restoration.

Linux llvmpipe Compatibility at 960 × 760, ABBA BAAB, four settling and ten measured frames per block. Mean frame times in ms for 40 samples per finish went from 80.96 to 73.94 in shade, 88.71 to 82.96 in sun and 69.72 to 68.97 from behind. Draw counts remained 1349, 1477 and 1279 respectively. These close views cannot establish hardware performance.

[Grille before and after each switch, enlarged four times](../verification/estate-grille-transition.png). Isolated front view at 39 degrees with one metre steps. The mesh dropped from 510 to 132 triangles at 20 m for 1080p, 27 m for 1440p and 40 m for 2160p. The diagonal stays visible but fine bars darken and the small diamond can disappear.

## Sports sedan enamel

[Original left and revised right](../verification/sports-sedan-enamel.jpg). The red saloon reference for ID 6 shows a continuous red door finish. Replacing the metallic colour tile with solid enamel reduces horizontal colour variation while retaining the shoulder highlight. In the original 960 × 760 captures, the standard deviation of row means in the red channel over x 240–399 and y 365–419 fell from 1.67 to 0.29 in shade and 3.13 to 0.51 in sunlight. This measures banding in the selected patch, not colour accuracy. Material rises provisionally to 60. The shoulder still looks grainy, the door seams end midway and the front valance has square ends.

The paint workshop passed for active and parked finishes, repainting and restoration. Linux llvmpipe Compatibility, seed 74, alternating original and reimported paints in ABBA BAAB order. Each block settled for four frames before ten timed frames. Mean frame times in ms for 40 samples per finish fell from 98.51 to 87.04 in shade, 76.19 to 72.56 in sunlight and 81.95 to 77.70 at the front quarter. Sunlit p95 worsened from 90.00 to 95.46 ms. Draw counts stayed at 1521, 1702 and 1766. These software results cover stationary views only.

## Sports sedan doors

[Both sides, original left and revision right](../verification/sports-sedan-doors.jpg). The red saloon reference for ID 6 has long doors with a continuous lower edge. The two short shiny bars now follow the entire outline in matte charcoal. The first fixed-step projection cut 20 mm into the shoulder. Sampling each edge at 192 intervals and simplifying to 0.5 mm tolerance reduced each outline from 672 to 168 triangles. The original bars used 128 each. The bumper corners still need work. Keep 60/100.

[Blender check](../../tools/check_sport_sedan_doors.py) passed on the exported model. Face centres measured between −1.03 and +4.96 mm from the panel along the surface normal. The other 238 mesh nodes retained their positions and transforms to five decimals. Rebuilding the fastback with the shared generator preserved positions and transforms on all 180 mesh nodes, although the binary differed. Blender 5.3.1 game checks passed for source and reimport with unused material and duplicate vertex warnings. The gallery drive passed steering, braking and reversing.

Godot NG 26443087b on Linux llvmpipe Compatibility at 960 × 760. Swap the seam meshes and transforms only, with the camera 3.85 m to each side. Repeat a moving sun over four settling and twelve timed frames per block in ABBA BAAB order. Mean times over 48 frames per variant changed from 72.23 to 67.99 ms and 67.90 to 70.21 ms. Draw counts remained 2200 and 1289 respectively. No consistent frame rate gain.

## Sports sedan front bumper

[Three angles, previous left and revised right](../verification/sports-sedan-bumper.jpg). Following the red saloon reference for road ID 6, the lower lip turns into each front wing. The previous straight beam ended in square blocks. The first loft left a 0.3 mm gap at the lower duct samples. Bringing the lower face forward and narrowing the returns seats the ducts. The headlight frames still look heavy and the cooling ducts are flat inserts. Keep the provisional rating at 60.

The [Blender geometry check](../../tools/check_sport_sedan_bumper.py) verifies both corner sweeps, duct overlap and indicator clearance. The bumper went from 188 to 176 triangles. The other 239 mesh nodes retained their positions and transforms to five decimals. Door checks, source and reimport game checks and the menu driving test passed. Blender still reports unused material slots and duplicate vertices. Reviewed wire and colour views.

Pinned Godot NG 26443087b on Linux llvmpipe Compatibility at 960 × 760. Swap only the bumper mesh and transform with the city paused and a 15 m far plane. Repeat the moving light over four settling and twelve timed frames per block in ABBA BAAB order. Mean times over 48 frames per variant were 55.40 → 51.08, 53.22 → 54.18 and 46.74 → 46.69 ms in image order. Draw counts stayed at 908, 1059 and 762. Head-on p95 rose from 60.93 to 68.59 ms. No consistent speedup.

## Sports sedan grille

[Original left and revised right](../verification/sports-sedan-grille.jpg). The two rounded frames, two dark recesses, ten uprights and four horizontal strips now share three mesh nodes by finish. One chamfer on each narrow bar changes the highlight at close range. The frame profiles remain rounded. The grouped parts fell from 3,320 to 1,304 triangles. All 222 other mesh nodes retained their positions and transforms to five decimals. The GLB shrank by 120,784 bytes. Keep the rating unchanged.

Blender source and reimport game checks passed with unused material and duplicate vertex warnings. Checked wire and colour views, bumper clearances and door seams. The gallery drive verifies three single-surface groups spanning the grille and passed selection, steering, braking and reversing.

Linux Godot NG 26443087b, llvmpipe Compatibility at 960 × 760 with a 15 m far plane. Switch between the previous imported grille and the revised one in the same paused scene. Sweep the light for twelve measured frames after four settling frames per block. Run ABBA BAAB, then reverse both the view and variant order on a fresh launch. Each comparison has 48 frames per variant. Scene draw totals varied between launches, so compare within pairs.

| View | Draws first run | Draws repeat | Mean ms first run | Mean ms repeat |
|---|---|---|---|---|
| Close angle | 586 → 556 | 665 → 635 | 50.73 → 47.12 | 64.17 → 65.39 |
| Head on | 942 → 912 | 1052 → 1022 | 69.01 → 68.47 | 77.36 → 77.00 |
| Whole car | 900 → 870 | 1010 → 980 | 44.52 → 47.86 | 51.86 → 48.45 |

All six comparisons saved 30 draws. No reliable FPS gain. At whole-car distance, 635 to 747 pixels out of 729,600 differed by more than ten levels in any RGB channel at frames 0, 5 and 11 in both runs.

## City bus wheel fasteners

[Four hubs and both sides](../verification/city-bus-hubs.jpg). The tyre sidewalls still read as nearly flat discs in shade. Keep the 55 rating. The city bus importer now shares one steel nut mesh across 40 mounts with matching arrays and finish. The imported scene fell from 2,872,177 to 2,689,140 bytes in consecutive imports. The source GLB is unchanged. Each rolling pivot instances its own ten nuts to retain local texture coordinates, steering and spin. These are separate from the rejected fixed reflector rows.

Godot NG 26443087b on Linux with llvmpipe Compatibility at 960 × 760. Alternate original nodes and wheel instances after rolling 1.73 m. Four close views and two whole-bus views at three light angles matched exactly in RGB. Repeat along the road with the order reversed because one axle was over a kerb in the initial setup. All 18 repeat pairs also matched. Full views saved 72 draws each. Mean times over 48 frames per variant along the road changed from 62.49 to 61.23 ms and 67.30 to 66.94 ms. The initial cross-road views gave 65.09 to 62.60 and 64.79 to 70.99 ms.

For the moving test, select the bus, hold throttle, set camera range to 65 m and warm each lighting period for 24 frames. At each of 32 positions per period, advance three simulation steps, alternate which configuration goes first in ABBA order, settle one frame and time three frames per configuration. Only the player hub groups change within a pair. The route test ran concurrently during part of the measurement. Compare within each period only.

| Period | Mean draws before → after | Mean ms before → after | Median paired change in ms |
|---|---|---|---|
| Day | 13,526 → 13,454 | 169.76 → 169.43 | +0.88 |
| Night | 5,344 → 5,278 | 118.46 → 120.89 | −0.13 |

All 64 paired positions matched. Of eight RGB pairs sampled every eighth position, seven matched exactly. One night pixel changed from (11, 21, 33) to (11, 21, 32). Keep the smaller import and fewer draw calls. No consistent FPS benefit was measured.

The bus route passed headless and with graphics, including six stops, three fares, departure indicators and 1.89 m opposing clearance. Both modes check mount bounds and materials. Only the graphical run checks individual instance transforms because the dummy renderer returns identity.

## City bus sidewalls

[Previous left and revised right](../verification/city-bus-sidewalls.jpg). Road ID 10 now has a rounded shoulder, raised bead band and curved sidewall around each pressed steel wheel. Compare the Stockholm bus photographs above and [Continental's urban bus tyre](https://www.continental-tires.com/us/en/products/truck/tires/conti-urban-ha3/) for the reinforced shoulder. The dimensions follow the game, not a particular tyre product. The dark lower panels still lack separation in shade. Tread channels and sidewall markings remain absent. Keep the 55 rating.

The active bus GLB has 370 nodes and the older Blender scene has 286 objects. Preserve both. Build the [Bob 1.3.1 profile](../../tools/city_bus_tyre.pipe) with `blender -b --factory-startup --python-exit-code 1 -P tools/build_city_bus_tyre.py`. Blender 5.3.1 adds UVs and nonmetallic rubber. The project importer supplies the grain normal and roughness maps. Two builds produced identical GLBs. Bob reported a closed solid. Blender reimport passed with split vertex and origin warnings. The origin belongs at the axle. Inspected wire and colour views.

The first profile looked inflated at the rim and used 1,920 triangles. The revised shared casing uses 1,280 at full detail versus 572 originally. All variants keep the 460 mm rolling radius and 210 mm width. Godot NG 26443087b on Linux, llvmpipe Compatibility at 960 × 760. Roll the wheels 1.73 m, compare all four hubs and two whole-bus views in moving sunlight. Alternate the original and revised meshes in eight blocks of four settling and twelve timed frames per whole view. Reverse the order for the repeat.

The default detail setting added 912 submitted primitives per whole view. A tyre LOD bias of 0.5 reduced that increase to 272 in the trial. Draw counts matched within pairs.

The production setting reproduced the 272 extra primitives in both whole views. Close views added 2,260 primitives. On the first two wheels the mean absolute RGB difference between detail settings rounded to 0.0000 at each of three light angles. At 0.5 bias the first comparison changed whole-view mean times from 75.88 to 75.15 ms and 80.37 to 69.46 ms. Reversing the order on a fresh launch with the route test running changed 114.96 to 115.76 ms and 110.91 to 115.32 ms. No consistent timing benefit. The headless route passed including all six stops, three fares, opposing clearance and checks of shared tyre geometry, dimensions and materials on parked, traffic and driven buses.

## City bus enamel and indicators

The Stockholm references above guide the red finish. All 18 red panels share a nonmetallic enamel with fine normal and roughness maps. The white stripe and dark door trim retain their original finishes. The fuel door and radiator frame remain distinct in sun and shade. Material rises from 55 to 60. The abrupt ends of the lower skirt seams still need work.

![Original paint on the left and solid enamel on the right, shade above and sun below](../verification/city-bus-enamel.jpg)

At 960 × 760, the standard deviation of row averages in the red channel over the same plain panel patch (x 140–414, y 235–394) fell from 2.23 to 0.06 in shade and 3.61 to 1.70 in sun. The comparison used frame 5 of each moving light pass.

Linux Godot NG 26443087b Compatibility on llvmpipe, seed 74, parked at (-218, 2.35) in XZ. Alternating finishes in ABBA BAAB order with four settling and twelve timed frames per pass gave 48 samples per finish per view. Mean frame times in milliseconds changed from 88.13 to 90.00 and 84.09 to 76.07 for the two panel views, and from 88.68 to 90.88 and 97.89 to 89.69 for the whole bus. Draw counts stayed at 668, 612, 2292 and 2184 respectively. These paint comparisons show no consistent speedup.

Both indicators now sit 3 mm into the fixed panels. The former position left a 21 mm gap on one side and crossed the front door on the other. The bus route test checks all four corners of each housing against the actual body triangles on player, parked and traffic buses.

![Original indicators on the left and revised positions on the right](../verification/city-bus-indicators.jpg)

## Recovery truck enamel

The [flatbed reference](https://commons.wikimedia.org/wiki/File%3AFlatbed_tow_trucks_in_Germany_Towing_Tow_trucks_in_Germany_01.jpg) guides the contrast between painted rails and a working metal deck. Road ID 5 now imports Rescue red enamel as a dielectric instead of 22% metallic. All 17 meshes with that finish have UVs for the fine normal and roughness maps. The traction surface, yellow markings and separate cab finish remain unchanged.

![Original on the left and revised on the right, curved rail above and locker below](../verification/recovery-rail.jpg)

The rounded rail now has a continuous highlight without the coarse grain. In a 500 × 30 patch starting at (205, 190) in the original 960 × 760 close-up, the standard deviation of column means in the red channel fell from 1.38 to 0.58. Material rises to 60. The cab door seams and thin rear edge still limit realism.

The seed 2 winch-only recovery test checked the finish on the flatbed, locker door and headboard, then passed pickup with traffic, ramp contact, winching, save restoration and loaded vehicle fit. It stops before the delivery drive.

Linux Godot NG 26443087b Compatibility on llvmpipe, seed 74, paused city at (-218, 2.35) in XZ. A used the previous imported finish and B the revised one. Each block settled for four frames and timed ten, giving 40 frames per finish per view. Reversing both block and view order reproduced all four saved images pixel for pixel. Draw counts matched within each pair but changed between runs.

| View | ABBA BAAB mean ms A → B | BAAB ABBA mean ms A → B | Draws first / repeat |
|---|---|---|---|
| Locker | 82.56 → 73.33 | 71.86 → 67.87 | 1044 / 1135 |
| Deck | 101.59 → 96.66 | 98.33 → 91.23 | 1485 / 1574 |

The first run overlapped a headless test during startup. An intermediate reverse pass gave 97.62 → 103.61 ms on the deck. Its other camera targets did not match. A wall obstructed the original wide view. These results support a cheaper locker close-up but do not establish a gameplay FPS gain.

## Fastback mirrors and side mouldings

The [green side view](https://commons.wikimedia.org/wiki/File%3ASAAB96-green.jpg) and [1974 listing](https://www.carandclassic.com/auctions/1974-saab-96-v4-nMKkm8) informed the long dark side strip, bright rolled edges and chrome mirror on a thin stalk. The [paired views](../verification/fastback-mirrors.jpg) show the previous car on the left. The [city views](../verification/fastback-mouldings.jpg) show the fitted parts with occupants. The mirror has a recessed silvered surface and rubber lip. It does not render a live rear view. The shape and sizes are estimates. Likeness rises from 55 to 60. The angular wings, abrupt tail and wheel proportions still limit the comparison.

A first trial put the stem through the glass and overwrote the longitudinal lamp offset. The city view exposed another issue where the strip crossed the fuel cap. The final seven sections share one mesh with two finishes. The exported [geometry test](../../tools/check_fastback_lamps.py) checks the mounts, glass, cap clearance, trim projection and front lens positions alongside the door, roof and carrier checks. The other 170 mesh nodes retain their positions and transforms.

Blender 5.3.1 game checks passed on source and GLB reimport. Split vertices, unused slots and existing UV overlap warnings remain. Bob reports open material boundaries on the separate primitives. Welding at 1 µm in Blender confirmed closed positive-volume mirror assemblies, mounts and moulding on source and delivery. Each mirror housing falls from 564 to 428 triangles. The side moulding adds 1,472 triangles.

Gallery driving, auxiliary high beams and workshop repaint and restoration passed. Godot NG 26443087b on Linux Compatibility with llvmpipe at 960 × 760 compared the two imported models in ABBA BAAB order. Four settling and twelve timed frames per block gave means of 33.30 → 35.59, 32.91 → 34.85, 44.47 → 48.64, 39.31 → 38.25 and 34.40 → 34.35 ms in image order. The first two views added six draws and the close-ups added four. This revision costs rendering work. These isolated views cannot establish driving or Windows performance.

## Fastback rear window heater

The [rear profile](https://www.manorparkclassics.com/auction/lot/lot-16---1971-saab-96-v4/?lot=855&sd=1) and [left rear photograph](https://commons.wikimedia.org/wiki/File%3ASaab_96_left_side_and_tail_view.jpg) provide context for the sloped pane. Neither establishes the wire gauge. The eight cross lines and the two side feeds follow the existing game layout. The [paired inspection](../verification/fastback-heater.jpg) compares 89fb36b7 on the left with the new grid on the right.

The old 3.5–5 mm thick rounded bars stood off the glass. One continuous 2 mm thick grid replaces ten objects. An earlier 0.6 mm version produced dashed traces in the angled cabin view at 960 × 760. The first 0.4 mm clearance triggered coplanar warnings against the cabin. The final inner surface sits 1.5 mm from the pane. Blender 5.3.1 game checks passed on source and reimport. The original thin version also triggered a proximity warning for opposite faces. Retain the UV and normal splits at export. Bob reported 144 welded vertices, 312 triangles, seven openings, positive volume and no boundary or nonmanifold edges. The previous bars used 1,880 triangles. The GLB shrank by 95,144 bytes. The other 167 mesh nodes kept their positions and transforms.

The [Blender regression](../../tools/check_fastback_lamps.py) checks clearance, topology, winding and triangle budget. Both lamps, roof, door gaps, mirrors, side strips and fuel cap also passed their checks. Godot NG 26443087b on Linux Compatibility with llvmpipe at 960 × 760 saved 18 draws in each of five isolated views with shadows. ABBA BAAB, four settling and twelve timed frames per block gave mean ms of 41.43 → 40.33 rear, 39.92 → 40.74 oblique, 30.53 → 30.26 inside with opaque standalone glass, 25.15 → 27.98 rear quarter and 25.15 → 25.36 side.

Gallery steering, braking and reversing passed. With seed 74 and the chase camera, switch just the grid after four game updates at each of 72 poses, alternating AB BA BA AB with one settling and one timed frame per variant. Both positions and speeds matched. All pairs saved draws (median 18) and primitives (median 360). Mean render time went from 154.81 to 155.45 ms. A four-pair block bootstrap gave a 95% interval of −4.17 to +2.40 ms for time saved. There is no reliable FPS improvement here or evidence of Windows performance. The provisional 60/100 is unchanged.

## Recovery winch and keeper

The [roller fairlead reference](https://www.warn.com/products/m8274-winch-10-000-lb-capacity-106170) shows the drum feeding steel rope between horizontal and vertical rollers. The playable flatbed uses its original drum, rope finish and 11 mm rope radius. The [earlier rail and locker assessment](#recovery-truck-enamel) stays at 60/100. The cab seams and thin tail remain open items.

At 8606b45c the saddle, hook and safety latch stayed behind when the deck tipped. A short rope and ferrule hung in the air even while a separate square cable ran from inside the lower roller. The rig now keeps the saddle under the rollers and moves the hook, latch and ferrule together. The keeper passes through the closed hook when stowed. During loading the short rope disappears and the working rope leaves the drum at the end of the modeled lead. It bends over the rail when a direct run would pass below the edge. The winch sound follows the outlet and contact audio follows the recovered car.

![Hook clipped to the tilted deck, sideways pickup, aligned pull and stowed hook after loading](../verification/recovery-winch.jpg)

The toy recovery test casts 360 rays in the hook plane against the imported keeper, hook and latch, requiring at least 2 mm of clearance. It checks the outlet, joints, ferrule and moving toy attachment every 10 ms for 138 steps, including the transition from bent to straight. It checks the stored pose after loading. The two-delivery recovery route checks the moving hook and a mid-pull restore. The work audio mix test covered cable tension and stopping.

The four 960 × 760 views use seed 74 and the same toy recovery steps at 0.20, 0.45, 1.83 seconds and completion in Godot NG 26443087b on Linux with llvmpipe. The working line uses two or three instances of one 20-triangle tube. This adds visible geometry during loading. Scene counts differed across runs, so these captures establish no frame rate improvement. The rig applies to the playable deck. The parked source model is unchanged. The rope uses straight spans and switches between the keeper and load without simulating a person attaching it.

## Recessed recovery tie-downs

The [oval anchor photograph](https://www.qdmaxim-international.com/products/d-ring-oval-shape-trailer-tie-down-anchor) shows a D-ring retained by a pressed bridge in a rounded well. The original oval hoops rested across two blocks. The replacement uses a rolled flange under the bed lips, two hex fasteners and a curved hinge strap. The tread plate stops at the inner lips. The stowed winch adjustments now live in the source so the parked truck shares the same closed latch and keeper fit as the moving deck.

![Recess, loading rail, truck and parked keeper](../verification/recovery-tie-downs.jpg)

Rebuilding the donor cab changed unrelated parts. Instead, the [deck script](../../tools/recovery_deck.py) was applied to the tracked Blender file from 9992b16c. The fleet builder also calls the new rail function. The final Godot import matched 506 unaffected mesh transforms, surface buffers, detail indices, finish names and culling settings. Blender checked the source and GLB reimport for tiny faces and edges with more than two adjacent faces on the six sections. Bob reports open boundaries at the flange, feet and separate pocket floor. The hardware is decorative and fixed in its folded pose.

The toy recovery scenario probes six heights per pocket, compares parked and moving fittings, and checks hook clearance and the moving cable. The closed vehicle surface checks and seed 2 recovery route passed, including both payments and checkpoint restoration. The rating remains 60/100 pending work on body seams and material response.

### Rendering cost

Six instances of a shared three-pocket mesh replace 72 parts. The 18 pockets dropped from 17,064 to 10,728 full-detail triangles. The assembled truck dropped from 167,252 to 160,916. The register counts the shared mesh once.

The isolated comparison alternated both imported trucks in ABBA BAAB BAAB ABBA order with four settling frames and twelve timed frames per block. The camera moved 1 mm per frame. Godot NG 26443087b ran Compatibility under Linux Xvfb at 960 × 760 with eight llvmpipe workers. Times are medians of block means in milliseconds.

| View | Original draws | New draws | Original ms | New ms |
| --- | ---: | ---: | ---: | ---: |
| Pocket | 377 | 359 | 53.37 | 55.99 |
| Rail | 886 | 816 | 101.08 | 103.49 |
| Rear | 1,505 | 1,375 | 101.50 | 94.05 |
| Front | 2,759 | 2,510 | 140.12 | 127.92 |

The whole-truck views took 7.3–8.7% less time. Close views were 2.4–4.9% slower. An earlier single section per side kept all nine pockets at high detail. Splitting the rails reduced the excess primitive count in the isolated pocket view from 5,416 to 52. Four city captures showed fewer draws but three took longer and moving traffic differed. No general FPS gain or hardware performance claim follows.

## Fastback wheel arches

The [1975 photo series](https://www.saab-freunde.de/meine-autos/Saab-96-V4-Bauj-1975/), [front three-quarter view](https://commons.wikimedia.org/wiki/File:SAAB96-green.jpg) and [rear side view](https://commons.wikimedia.org/wiki/File:Saab_96_left_side_and_tail_view.jpg) show a flatter rear opening than the front. The wing wraps over the top of the tire and fades into the flank below the side strip. The [game comparison](../verification/fastback-arches.jpg) shows the original on the left. The new opening overlaps the tire by 60 mm and clears the rolled rim by 27 mm at the crown. Those are game dimensions. The first prototype left only 2 mm. Inner arches block the view across both axles.

Silhouette rises from 65 to 70 and likeness from 60 to 65. Material response still limits the overall estimate to 60. The front corners, glass profile and low exhaust need another pass. The original 169 mesh nodes retain their geometry, transforms and material assignments. The four additions bring the export from 67,850 to 69,702 triangles with 23 materials. Bob verified four closed solids. [Blender checks](../../tools/check_fastback_lamps.py) cover shell attachment, trim clearance, tire and rim envelopes, topology and sightlines. A separate fresh build also passed geometry checks. Its export differed on unrelated meshes, so the checked-in assets use the existing Blender scene with just the four additions.

Pinned Godot NG 26443087b on Linux Compatibility with llvmpipe at 960 × 760 compared the two imported scenes with shadows, FOV 39, ABBA BAAB, four settling and twelve timed frames per block. Median block times in ms were 68.52 → 70.97 (rear wheel), 62.28 → 64.28 (front wheel), 44.70 → 46.09 (side) and 41.78 → 44.98 (rear quarter). The panels cost six to eight extra draws. The same four views in the city, one 16-frame sample per view after 14 settling frames, gave 231.03 → 242.47, 159.50 → 198.23, 174.46 → 184.49 and 209.69 → 159.24 ms respectively. Background traffic varied. These runs establish no city speedup or Windows result. Follow up on batching the panels, the pointed front arch contour and the thin lower ends of the rear wings.

The targeted gallery drive passed selection, steering, braking and reverse. Both paint locations passed repaint and factory restoration. The import audit verified all 256 GLBs.

## Fastback wheel well finish

The [1974 front view](https://www.carandclassic.com/auctions/1974-saab-96-v4-nMKkm8) and [side reference](https://commons.wikimedia.org/wiki/File:SAAB96-green.jpg) show a clean dark reveal around the tire. The [comparison](../verification/fastback-lining.jpg) shows 7fb68c5a on the left and the revised wells on the right, with an isolated front view above and the city below.

The apparent point at the top was a color boundary inside a round opening. Blender side rays at four-degree intervals across the upper 80 degrees measured radii within 1 mm of 365 mm. The cut faces now use the same matte charcoal finish as the inner shell, keeping workshop paint on the outside. The existing inner arch pieces remain in place. The front corners, glass profile and thin ends of the rear wings still need attention, so the overall estimate stays at 60/100.

The exported shell retains all 3,150 oriented triangles. Bob reports open boundaries on each material separately. Combining their positions pairs all 9,450 directed edges exactly once with their reverse. The other 171 mesh nodes match the previous export. The [Blender regression](../../tools/check_fastback_lamps.py) casts five rays per wheel into the lining and passed on both the editable scene and the reimported GLB. A separate clean generation passed the same export checks. The [closed surface test](../../tests/closed_vehicle_surfaces.gd) still counts 124 culled and 59 double-sided surfaces.

[Workshop checks](../../tests/paint_workshop.gd) confirmed the active and parked shell repainted blue while the lining retained its own uncoated material. The shared interior finish also keeps the lining out of the paint dirt overlay. Both paint locations, factory restoration, the targeted gallery drive and all 256 model imports passed.

In the [same isolated Linux setup](../test-reviews/fastback-backfaces.md), the lining alone versus 7fb68c5a took 62.87 → 66.11 ms at the rear wheel, 63.82 → 68.77 ms at the front wheel, 41.98 → 41.97 ms from the side and 40.10 → 40.89 ms from the rear quarter (ABBA BAAB). Draw calls and submitted triangles matched in all four views. City checks gave 246.81 → 244.76, 206.68 → 210.54, 117.48 → 139.14 and 150.55 → 222.05 ms in that order. Each city view had just one 16-frame sample and different background traffic. No city speedup is established.

The longer comparison against 4ecc5d2b includes the rolled wings, inner arches, backface culling and lining together. Over 16 alternating blocks per angle, median ms per frame fell from 79.52 to 70.63, 70.41 to 59.45, 48.59 to 42.90 and 31.56 to 26.41 respectively. This is 11.2–16.3% lower in the isolated Linux software renderer. Windows and hardware rendering remain unmeasured.

## Classic estate cargo trim

The [rear cargo photograph](https://www.route66auctions.com/product/volvo-240-polar-estate-u9-1993/) shows the molded wheel covers below the side windows, inside the luggage compartment. In the [paired views](../verification/estate-cargo-trim.jpg) the original panels on the left extended up to 37 mm through the glass. The revised panels on the right taper inward. They keep the inner floor edge at 688 mm from the centerline and the original height while clearing both panes. The game still has a high load floor and chunky window pillars. The visual rating stays at 60/100.

The tracked historical Blender scene lacks these cargo parts. The [fleet generator](../../tools/build_passenger_fleet.py) reproduced both original trim meshes exactly, but a full regeneration changed 123 unrelated meshes. Only the two revised meshes were transferred to the active GLB. The remaining 187 mesh nodes and total 55,177 triangles are unchanged. Bob found two closed, positive-volume solids with 68 triangles each.

[Blender checks](../../tools/check_estate_cargo.py) found no glass intersections in the regenerated scene or reimported game asset. The smallest sampled horizontal clearance was 15.7 mm. Run the generator in a scratch copy with the classic_estate argument and run the check with the generated scene open. Starting the same check in factory settings tests the delivered GLB.

With [hidden faces skipped](../test-reviews/passenger-backfaces.md) in both versions, isolated ABBA BAAB times in ms were 55.24 → 53.33 and 49.94 → 52.01 near the two rear windows, 32.72 → 32.15 from the side and 34.85 → 36.32 from the rear quarter. The trim correction had mixed timing and unchanged draw counts.

## Taxi door lettering

The [Stockholm estate taxi](https://commons.wikimedia.org/wiki/File%3ATaxi_Stockholm_taxi_in_Plantskoleomr%C3%A5det-1.jpg) is the class reference for a black estate with contrasting door identification. The game retains its own localized city name and green graphics. Reimport taxi.glb after updating the patrol glazing importer. The source GLB still has the original placements.

[Both doors, before and after each correction](../verification/taxi-door-lettering.jpg). Each row shows the lit side before and after, then the shaded side before and after. From the top the languages are Swedish, English, German, Finnish, Norwegian Bokmål, Spanish and French. Captured in Linux Godot NG 26443087b Compatibility on llvmpipe with a 39° field of view.

The top line previously sank into the shoulder and the second line floated. Each line moved 230 mm down to a separate plane fitted to the door taper and slope. The city name now uses up to 490 mm of width with uniform scaling and flat lettering. The [localization scenario](../../tests/vehicle_localization.gd) samples 81 points on each of four text planes in each language. Across 2,268 points, clearance changed from −26.27 to +41.99 mm before the adjustment to +1.84 to +5.64 mm afterwards, rounded outwards. No sampled point was behind the paint.

The close camera views submitted 3,102–13,578 fewer primitives per frame depending on language, with unchanged draw counts. These captures provide no frame-rate estimate. Raise integration from 75 to 80 for the corrected fit and seven-language coverage. The shaded rear glass still lacks separation from the pillar. Material response keeps the overall rating at 60.

## Black SUV rear lights and paint

The [black SUV reference](https://commons.wikimedia.org/wiki/File:BMW_X5_G05_black_(2).jpg), [rear detail photo set](https://www.bmwofbridgeport.com/inventory/certified-used-2024-bmw-x5-xdrive40i-awd-4d-sport-utility-5ux23eu06r9s36411/) and [manufacturer description of the crossed light guides](https://www.press.bmwgroup.com/asia/article/attachment/T0408552EN/573799#page=2) informed the finish and lamp profile. Dimensions below describe the game model.

The strips now widen along the slope of the tailgate. The change tapers to zero before the first indicator station. In Godot, the lower inner tips grew from 6.7 to 11.0 mm and the upper pair from 7.8 to 12.8 mm. Both the revised Blender file and an independent generator build exported the same 496 guide and housing vertex positions as the shipped GLB. Only the four guides and two housings were transferred. The other 294 surface arrays and native LODs matched the previous import. Bob found 20 triangles per open guide with no non-manifold edges. The strips remain double-sided.

The old carrier was a single sheet. A probe near the outer bend measured up to 52 mm to the body behind it. Each new housing turns inward along the curve and extends into the bodywork. Bob verified two watertight shells with 84 triangles each, zero boundary edges and zero non-manifold edges. The change adds 128 triangles across the vehicle. Twelve pairs of ray casts through the imported housings check that the body lies between the front and back faces on both sides.

![Matched grazing views with the open sheet on the left and the closed housing on the right](../verification/suv-lamp-housings.jpg)

The factory tint stays the same. The painted panels use a nonmetallic finish with 0.26 roughness and 0.32 specular strength. The red brake calipers retain their original material. A separate import check verified 186 opaque closed surfaces at every mesh resolution. The other 114 surfaces retain double-sided rendering.

### Performance checks

Godot NG 26443087b on Linux, Compatibility under Xvfb with eight llvmpipe workers at 960 × 760. Before changing the paint, guides or housings, the import could cull 184 closed surfaces. For culling alone, four alternating blocks per variant and view used four settling frames and eight timed frames each. Median milliseconds per frame follow. Draw and primitive counts were identical within pairs. Each pair of captures differed at just one to six pixels.

| View | Original | Culling alone |
| --- | ---: | ---: |
| Front quarter | 40.66 | 36.63 |
| Side | 50.71 | 46.27 |
| Rear quarter | 49.09 | 46.83 |
| Close front | 49.72 | 50.30 |

For the city sweeps, select the SUV from the picture menu in a fresh profile with seed 74 and a fixed traffic color offset. Pause simulation in daylight, set the far plane to 45 m and move the camera over eight steps per block with five settling frames. After two warmups compare the original A and revised B with ABBA BAAB. Each value below is mean ms/frame for 32 steps. A second run reversed the camera and variant orders.

| Sweep | Paint, guides and 184 culled surfaces | Reversed order | Final with both housings |
| --- | ---: | ---: | ---: |
| Close rear | 192.13 → 205.83 | 234.47 → 211.03 | 200.78 → 214.98 |
| Wide rear | 202.90 → 230.15 | 211.64 → 232.83 | 196.90 → 219.31 |
| Side | 279.50 → 274.52 | 259.74 → 265.40 | 271.16 → 221.59 |

The final isolated comparison kept the draw counts and added 256–512 submitted primitives including shadow passes. Median block times in the same four views fell from 39.58 to 33.98, 50.68 to 47.51, 45.37 to 41.89 and 56.19 to 49.36 ms/frame. City timings were less consistent. Traffic and background visibility varied slightly across the sweeps.

A longer wide rear check used four warmups and eight timed blocks per variant (64 frames each). Wall time rose from 181.59 to 204.75 ms/frame. Mean process CPU time across all threads rose from 694.69 to 771.56 ms/frame, measured by Linux user and system ticks at 100 Hz. The range of individual block wall times was 133–219 ms before and 155–231 ms after.

To separate the three changes, repeat the wide rear sweep with local camera offset (−3 to +3, 1.2, −6.8) relative to a target 1.04 m above the vehicle origin. Use three settling steps and eight timed steps per block. Toggle the body parameters, the closed-surface cull modes and the six rear meshes independently. Use all eight combinations once for warmup. Then use four blocks per combination, ordering the variants by binary masks 01326754, 45762310, 70523416 and 61432507. Bits 1, 2 and 4 select paint, culling and rear geometry respectively. Each factor comparison pools 128 timed steps per state.

| Factor | Mean wall ms/frame off → on | Mean process CPU ms/frame off → on |
| --- | ---: | ---: |
| Body finish | 199.84 → 192.77 | 759.06 → 731.17 |
| Backface culling | 194.66 → 197.96 | 748.75 → 741.48 |
| Rear meshes | 186.39 → 206.23 | 714.61 → 775.62 |

With all three changes enabled, the wide rear sweep averaged 220.60 ms/frame against 205.71 with all disabled. The largest pooled difference coincided with the rear meshes. The individual blocks varied from 132 to 245 ms/frame, and the rear meshes alone averaged 198.27 ms/frame. These data do not establish which individual mesh causes the difference. [Radeon hardware measurements](../test-reviews/suv-radeon.md) show a much smaller difference. There is no overall FPS claim or Windows result here.

### Visual assessment

![Original on the left and revised SUV on the right, with close rear, wide rear and side views](../verification/suv-rear-and-paint.jpg)

In the close rear view the mean 8-bit grayscale value between the lamps fell from 93.3 to 73.7 in the original 960 × 760 crop (442, 373) to (549, 396). On the bonnet and shoulder at side step 7, pixels above 200 fell from 950 to 511 in the crop (231, 372) to (382, 396). The brighter ridge still follows the bonnet and the red guides remain visible against the tailgate. The material score rises from 60 to 65, bringing the provisional overall score to 65. The roof still looks flat in some lighting and the lenses lack internal optical detail. Wet and night conditions remain unassessed in this comparison.

The filtered gallery scenario checked the four light guides under braking and measured the inner ends. The workshop test drove the SUV into the bay, applied blue paint to both driven and parked bodies and restored the factory tint. The closed-surface and traffic indicator scenarios passed.

## Sports sedan headlight seats

The [front detail photograph](https://hypebeast.com/2020/7/1988-bmw-m3-e30-250000-usd-bring-a-trailer-auction-red) shows separate round lamps with narrow rims. On the game model the centres are 226 mm apart. The original 230 mm rubber seats overlapped. Each new seat is 206 mm across and each metal rim extends 3 mm beyond the lens. The 20 mm gap exposes the dark backing between the seats. These are game dimensions. The raw GLB preview shows white lenses. The [runtime comparison](#sports-sedan-reflectors) uses the separate material applied at selection.

![Previous left and revised right on both corners and head-on](../verification/sedan-lamp-seats.jpg)

Bob reported eight watertight trim parts. Reducing the circumferential segments from 40 to 32 saved 768 triangles. All 217 other mesh nodes kept their vertex positions and transforms. The [export check](../../tools/check_sport_sedan_bumper.py) measures both gaps and all eight rim edges. Bumper, door and closed-surface checks passed. Blender 5.3.1 source and reimport checks passed with unused material and duplicate vertex warnings. Four gallery runs started, steered, braked and reversed the sedan. The first reported two leaked objects and one resource at shutdown. Three repeats including one verbose run did not reproduce it. The cause remains unknown.

Linux Godot NG 26443087b on RadeonSI, Compatibility at 960 × 760, vsync off. Alternate the previous and current imported cars with directional shadows in ABBA BAAB order. Settle four frames and measure twelve per block, translating the camera 1 mm sideways each frame and returning after six steps. Reverse the camera and variant orders in a fresh process. Median block wall times in ms per frame follow.

| View | First run | Reverse run |
| --- | ---: | ---: |
| Positive X corner | 3.255 → 3.248 | 3.249 → 3.183 |
| Negative X corner | 2.787 → 2.775 | 2.814 → 2.764 |
| Front | 1.580 → 1.619 | 1.617 → 1.577 |
| Whole car | 1.467 → 1.481 | 1.478 → 1.470 |

Submitted primitives decreased by 1,244 to 1,536 per frame including shadow work. Timings are mixed. No city or Windows performance conclusion follows.

## Sports sedan reflectors

The [manufacturer photograph](https://www.press.bmwgroup.com/deutschland/photo/detail/P90233640/der-bmw-m3-e30-09/2016) and [front detail](https://hypebeast.com/2020/7/1988-bmw-m3-e30-250000-usd-bring-a-trailer-auction-red) show silvery optics with distinct centres behind the glass. The previous runtime material gave all four lamps a uniform yellow glow. The revised finish separates the outer projector and inner bulb cap, retains the flutes and shades the upper and lower halves of the reflector differently. These details use the existing shader and lens geometry.

![Original daylight, revised daylight and high beams after selecting the sports sedan](../verification/sedan-reflectors.jpg)

Four daylight views returned pixel for pixel to the revised appearance after switching off the high beams. A separate culling-only comparison matched the original in all four views. The [fleet check](../../tests/fleet_high_beams.gd) verifies the four centres, diameters and closed geometry at every imported distance level. It exercised beam activation and material restoration across 86 vehicles.

With the [red enamel](#sports-sedan-enamel), [slimmer rims](#sports-sedan-headlight-seats) and improved distinction between glass and metal, material response moves from 60 to 65, bringing the provisional overall rating to 65/100. The projector highlight is fixed in lens space. The shoulder still shows grain in sunlight. See the [wet and night comparison](#weather-and-night).

### Radeon camera sweeps

Godot NG 26443087b on Linux RadeonSI, Compatibility, 960 × 760, scale 1, vsync off. Select road ID 6 from a fresh profile, seed 74, traffic colour offset zero. Pause in daylight with UI hidden and a 45 m far plane. Swap only the four lens materials between d44de007 and the revised shader. The near target is (0.574, 0.679, 2.25) in car space with eye offset (−0.22 to 0.30, 0.06, 0.64). The wide target is (0, 0.68, 2.25) with offset (−2.2 to 2.2, 0.94, 4.2).

Use four warmup blocks, then BABA ABBA ABAB BAAB. Each block settles for 16 frames before four eight-frame sweeps. Reverse both camera and variant order in a fresh process. Times below are means of 256 frames per variant per view. GPU times come from Godot viewport measurements.

| Run | View | Wall ms, previous → revised | GPU ms, previous → revised |
| --- | --- | ---: | ---: |
| First | Near | 11.658 → 12.039 | 10.487 → 10.649 |
| First | Wide | 15.725 → 15.737 | 12.896 → 12.694 |
| Reverse | Near | 12.168 → 11.513 | 10.926 → 10.287 |
| Reverse | Wide | 14.912 → 14.625 | 12.077 → 12.337 |

Mean differences changed direction between runs. One wide comparison also varied around the windshield and marker, and scene draw counts varied slightly. These runs support no consistent speedup or Windows performance claim.

### Weather and night

![Dry noon, dry midnight, wet midnight and wet noon. Each row shows the lenses, high beams and restored appearance.](../verification/sedan-weather.jpg)

Godot NG 26443087b on Linux RadeonSI, Compatibility at 960 × 760. Starting from 80dc4fde with road ID 6 selected, set summer and advance weather 100 one-second ticks per state. The dry and wet samples measured 0 and 1 for both wetness and rain intensity. The camera check used paused simulation after applying the environment. The flutes and separate cap sizes remain visible at midnight. The wet road reflects bright lights and the high-beam centres clip white. The shared glass shader has no rain droplets. These views assess the wet environment and lighting, not moving precipitation.

## Sports sedan windscreen seals

The [E30 locking strip](https://racegerman.com/products/e30-windshield-seal-locker) and [front detail](https://hypebeast.com/2020/7/1988-bmw-m3-e30-250000-usd-bring-a-trailer-auction-red) informed the raised bead and continuous dark border. Two extrusions follow the upper and lower glazing edges. Each has a tapered lip and a raised centre bead. The previous twenty separate bars left visible joints. The wiper arms and blades follow the raised lower edge. The other 201 mesh nodes retained their positions and transforms. The GLB shrank by 196,480 bytes and the seals went from 3,760 to 432 triangles.

Bob reported two watertight shells. Blender source and reimport game checks passed with warnings including unused slots and split vertices. The [Blender check](../../tools/check_sport_sedan_bumper.py) casts rays at eleven columns per seal. The deepest vertex at each sample sits approximately 0.65–1.07 mm behind the glass plane along the test normal. The highest point sits 13.26–13.41 mm outside.

![Previous seals on the left and new seals on the right, with the pickup marker hidden for inspection](../verification/sedan-windscreen.jpg)

The door, bumper and lamp checks passed. The pinned engine imported 160 backface-culled and 55 double-sided surfaces. Both seals passed the closed-shell check at every native detail level. The menu scenario selected, drove, steered, braked and reversed the sedan.

An initial continuous lower strip followed the original straight edge. Removing the collectible star from the inspection view revealed that the bonnet hid the middle of the strip. Its height now varies from 2.2% of the glass height at each corner to 12.1% at the centre. The exported triangle test checks for bonnet intersections and verifies that both arms meet the seal and their respective blades.

Use the [reflector camera sweep protocol](#radeon-camera-sweeps) above with the car selected normally. Alternate the 20 previous seals and four wiper parts from 80dc4fde with the revised parts under the same parent. The close camera targets (0, 1.15, 0.76) with offset (−0.65 to 0.65, 0.69, 1.05). The rear camera targets (0, 0.94, 0) with offset (−2.4 to 2.4, 1.45, −5.7). The pickup marker remained visible during both timed runs.

| Run | View | Mean draws | Mean wall ms | Mean GPU ms |
| --- | --- | ---: | ---: | ---: |
| Reverse | Close | 8,224 → 8,194 | 20.243 → 20.323 | 17.179 → 16.835 |
| Reverse | Rear | 4,798 → 4,757 | 18.285 → 18.705 | 15.051 → 15.950 |
| Forward | Close | 8,227 → 8,192 | 36.098 → 36.848 | 28.170 → 28.360 |
| Forward | Rear | 4,796 → 4,759 | 22.803 → 24.463 | 18.183 → 18.611 |

Both runs were unfocused throughout measurement. The counts fell in every view but mean frame time increased in every pair. Baseline times varied substantially between processes. Keep the visual correction and the 65/100 rating. The [focused station drive](../test-reviews/sedan-station-route.md) confirmed fewer draws but timing varied with run order. No Windows measurements were made.

## City bus kerb guards

[Before on the left and after on the right](../verification/city-bus-kerb-guards.jpg). The [X InCity Z photograph](https://advantagetyres.co.nz/commercial/michelin/x-incity-z/) and the earlier Continental reference guided the reinforced shoulder. The shared tyre now has a raised ring on each side between the curved wall and the shoulder. The 389 mm radius recess and 399 mm radius rib differ by 5 mm axially. Slightly lighter rubber separates the shoulder from the wheel well. Keep the current 60/100 after the enamel revision. Tread details and skirt seams still need work.

Bob 1.3.1 found one watertight solid, 1,280 triangles, 40 radial segments, 460 mm rolling radius and 210 mm width. Two Blender 5.3.1 exports matched byte for byte. The Blender game profile passed on both source and reimport. The axle origin accounts for the −105 mm minimum Z in Blender. Split normals and UV seams account for the duplicate vertex warnings (240 source, 336 reimport). The welded Bob geometry has no open boundaries. Inspected colour, wireframe and in-game views.

The first version cut three drainage grooves into the tread. At 2,232 triangles it cost 3,020 extra submitted primitives in each whole-bus view with little visible change beneath the arches. A 36-segment sidewall trial without grooves added 1,976. Keep 40 segments and redistribute the existing profile rings. The first imported detail threshold changed from 0.00528 to 0.01077. At bias 0.5 the new tyre added 2,560 primitives. A sweep from 0.5 to 0.08 found that 0.25 preserved the two checked close-up images exactly relative to 0.5 while matching the previous whole-bus primitive counts. At 0.12 one close-up changed by over ten levels on 5,702 pixels.

Baseline c00d3d0b. Linux, pinned Godot NG 26443087b Compatibility on AMD Raphael, 960 × 760. Repeat the sidewall procedure above with camera offsets of (±1.6, .18, .38) and (±1.18, .15, 1.08) for the four hubs and (±9, 2, 7) for both whole views. Across three sun angles, OpenCV grayscale row means in the shaded first hub patch (x 465–495, y 92–156) rose from 22.11 to 28.03 and their standard deviation rose from 1.95 to 2.67. This measures local contrast only.

Draws and primitives matched within all six daylight pairs. Whole views retained 2,123 and 2,075 draws with 306,812 and 332,576 primitives respectively. Mean ms across 48 frames per variant changed from 11.978 to 11.846 and 11.948 to 12.089. No consistent speed gain.

Two further night checks covered an oblique hub and the side of the bus. A building obscured the first wide pair, so repeat both versions from the road at offset (side × 8, 3, 5). The hub and replacement wide views matched their controls at 572 and 1,847 draws, 81,676 and 258,592 primitives. The headless bus_route test passed for the shared imported profile, all six stops, three receipts and opposing clearance of 1.89 m.

## Taxi instrument sightlines

The [estate review](https://www.garaz.cz/clanek/testy-ojeta-auta-test-ojetiny-bmw-525d-xdrive-touring-f11-je-normalni-rodinne-auto-a-jak-dokazuje-tento-konkretni-kousek-muze-byt-i-spolehlive-21011748) and [interior photograph](https://d62-a.sdn.cz/d_62/c_img_QI_u/WGRBt/bmw-xdrive-diesel.jpeg) informed the dark hood, paired large scales and smaller outer gauges. The driven taxi now centres the cluster on the wheel, correcting a 68 mm offset. A 22 mm lift exposes the speed markings. A 37 mm lift obscured the bottom of the scale behind the hub. The camera stayed fixed.

Bob 1.3.1 built the hood from `tools/taxi_binnacle.pipe`. Run `python3 tools/build_turbo_dials.py` to regenerate the printed scales. One surface carries all four faces. The speed needle uses absolute road speed, the tachometer estimates revs from speed and throttle, and fuel and temperature are printed illustrations. Parked taxis retain their original grouped dial marks.

[Dashboard crops](../verification/taxi-dials.jpg) show the old and new views. [Full views](../verification/taxi-views.jpg) show baseline 90ba13fe, revision and OpenCV maximum absolute channel difference amplified threefold. Each driver appears in daylight, at night, looking down and from outside. Linux Godot NG 26443087b ran in Compatibility mode with llvmpipe at 960 × 760, seed 74, adaptive quality disabled, 60 idle updates and six settling frames per view. The top 375 rows matched exactly in all four forward day and night comparisons. Every view used 15 fewer draw calls. This does not establish an FPS change. Four matching classic sports car views checked the shared dial code. Three matched exactly and one differed by 2/255 in one channel of one pixel.

`taxi_dispatch.gd` checked seven speed label sightlines, needle response, both drivers at 21 steering settings, passenger clearance and five fares. The gallery drive checked both cars through braking and reverse. Detail rises from 70 to 75 for the scales and column. The matte hood and matching graphite controls lift materials from 60 to 65, leaving the taxi at **65/100**. The hub and controls remain simplified, the outer dials are partly hidden and the centre display lacks detail.

## Recovery truck deck wear

[Original and revised deck](../verification/recovery-deck-wear.jpg). The [steel rollback carrier](https://ricksautosales.com/vdp/23584550/New-2026-Freightliner-M2-106-Plus-for-sale-in-Kenton-OH) and [dark tilt trailer](https://www.trailershopper.com/kwik-load-22-10k-black-equipment-roll-back-tilt-car-racing-trailer-ITM-387785) informed the distinction between the painted truck, the load surface and its edge. No photographs are embedded in the material. The wear pattern is an estimate based on the model's dimensions.

Run tools/build_recovery_wear.py with NumPy and Pillow to generate the 256 × 512 deck texture. The two paths are centred 0.77 m either side of the winch axis, aligned with the raised traction strips. A single RGBA texture carries the scuffed colour and roughness in alpha. The bed stays opaque. The machined finish uses the original UVs on the raised plates. The folded edge keeps its brushed projection. Material response rises from 60 to 65. The thin rear edge and cab door seams remain simplified.

The eleven loading lip fasteners share one mesh only when material, primitive, vertex arrays and LODs agree. Group them per parent when assembling the truck and move the batch with the tilting bed. Older imports with distinct meshes retain the loose fasteners.

### Visual comparison

Godot NG 26443087b on Linux, Compatibility, llvmpipe with eight workers, 960 × 760. Loaded road ID 5 in a fresh profile with seed 74 and froze simulation for each series. The first finish flattened the folded edge and increased the count of OpenCV greyscale pixels at or above 250 from 6,319 to 12,018 in the rear close-up (x 290–662, y 420–477). Restoring the brushed projection and reducing glare brought that count to 4,661.

OpenCV differences in the six city views show the deck changes and an unrelated traffic colour variation behind the cab. The tracks close-up stayed at 7,738 draws. The rear close-up saved 14 and the rear quarter, tilted, night and front quarter views saved 20 each. Both ends of the bed were also inspected separately. The dark edge at the winch is beneath the headboard.

### Rendering cost

Compared the original import from 215311c2 to the revised import with the fasteners grouped. Isolated model, shadows on, same renderer and resolution. Move the camera sideways 1 mm per frame for six frames and return for six. Allow four settling frames before each block. Each view has 48 timed frames per version per run. Reverse the camera order in the second run. In both runs the entire rear quarter image had 21,969 → 5,824 pixels at greyscale 250 or higher.

| View | Draws A → B | ABBA BAAB mean ms A → B | BAAB ABBA mean ms A → B |
|---|---:|---:|---:|
| Traction close-up | 498 → 498 | 38.95 → 61.39 | 41.22 → 65.80 |
| Loading lip | 862 → 850 | 69.87 → 77.18 | 69.75 → 75.80 |
| Rear quarter | 1,375 → 1,355 | 61.35 → 65.65 | 59.70 → 58.27 |

The added texture cost dominates when the surface fills the screen on the software renderer. Standard mip filtering still cost 42.18 → 62.86 ms at the closest distance. Removing the bed normal and metallic maps as well still cost 37.10 → 60.78 ms in the first order. Keep the full finish for the visual improvement. No demonstrated city FPS, hardware GPU or Windows gain.

The graphical group test matched all eleven bolts including transforms, geometry, LODs and shadows. The closed surface test retained 402 culled and 125 double-sided surfaces. Toy recovery checked batch attachment against the parked model while tilted, material channels, winch and replay. The seed 2 winch-only scenario passed pickup in traffic, ramp ground contact, winching, save restoration and loaded fit. It stops before the delivery drive.

## Recovery deck tyre clearance

[Before on the left and after on the right](../verification/recovery-tyre-clearance.jpg), level to fully tilted. The [rollback carrier photograph](https://mcmahontrucks.com/why-get-a-rollback-tow-truck-from-us/) informed the placement of the supporting rails inboard of the rear wheels. Dimensions come from the game model.

The original lower rails extended 54 mm below the tyre crown at rest and crossed the tyre width. Moving their centres from ±1.04 m to ±0.73 m places them above the chassis, 173.5 mm inside the inner sidewalls. Only those two node translations changed in the GLB. The lift now preserves the perpendicular axle-to-deck distance as the deck rotates. This keeps 40 mm between the tyre crown and the underside, up from about 5 mm at full tilt. Wheel size, wheelbase, deck length and load point are unchanged.

Godot NG 26443087b on Linux, Compatibility with llvmpipe. Inspected five fixed-camera pairs at 960 × 760 including two rear angles. The toy recovery scenario checks both imported rear tyres and both rails at 56 angles from 0 to 0.275 radians and exercises the winch and replay. Recovery route seed 2 with --winch-only passed pickup in traffic, ramp ground contact, winching, save restoration and loaded fit. The delivery drive was outside this check.

## Recovery deck draw order

The Compatibility renderer has its depth prepass disabled. Drawing the opaque grip at priority −1 lets depth testing reject hidden enamel fragments. Keep the shared cab finish and the traction bars at their existing priorities. Removing the grip maps in the earlier software probe left the high cost largely intact.

Linux Godot NG 26443087b on the Ryzen 9 9950X3D integrated Radeon, Mesa 26.2.4, Compatibility at 960 × 760 without vsync. Used the imported truck from the tyre clearance fix with grouped fasteners and directional shadows. Compare priority 0 and −1 with a 1 mm camera step, reversing after six steps. Each block settled for ten frames and measured 36. Four blocks per variant per angle in ABBA BAAB order. Reverse the modes and view order for the second run. Mean wall time in ms per frame follows.

| View | Original | Grip first | Original reversed | Grip first reversed | Draws both |
|---|---:|---:|---:|---:|---:|
| Grip | 6.76 | 2.45 | 6.69 | 2.28 | 498 |
| Loading lip | 5.75 | 3.94 | 5.93 | 3.69 | 850 |
| Rear quarter | 3.93 | 3.19 | 3.51 | 2.91 | 1355 |
| Front quarter | 4.72 | 4.92 | 4.12 | 4.09 | 2500 |
| Underneath | 3.84 | 4.25 | 3.57 | 3.74 | 1255 |

All ten Radeon image pairs matched exactly. The underside costs more because the order favours views from above. The front result is inconclusive. The improvement applies to exposed deck views. Earlier software driving samples were mixed and the hardware city benchmark was interrupted for a player launch. No city-wide or Windows FPS claim.

Six additional city pairs in llvmpipe matched exactly in RGB and draw count, including the production full tilt of 0.275 radians and night lighting. A prior manual 0.30 radian pose beyond the operating limit changed two pixels at the ridges. Toy recovery checks ordering on the imported truck and parked grip. Toy recovery and seed 2 winch-only passed after reimport.

## City bus passenger seating

The [SL interior photograph from November 2024](https://commons.wikimedia.org/wiki/File:SL_buss_interi%C3%B6r_-_20241108_-_10.jpg) shows raised yellow grips over dark blue seats. It guides the design and colour. Dimensions below describe the game mesh.

The old straight tubes were buried inside the seat backs. Ten aisle-side grips now share a curved mesh with a 112 mm straight section, 32 mm tube diameter and 88 mm of clearance under the centre. Both ends enter the shell by 24 mm. Parked grips share an instance group. The woven upholstery retains its normal map and uses a darker navy tint.

A ray through the original bench hit the inner body wall at local Z −4.7001 m, ahead of the backrests. Moving the bench 360 mm forward clears that wall. Its four 540 mm sections previously overlapped by 60 mm on 480 mm centres. Each section now spans 468 mm, leaving 12 mm between neighbours. The resized plinth reaches the saloon floor and supports all four cushions.

![City bus aisle and rear bench before on the left and after on the right](../verification/city-bus-seating.jpg)

Linux Godot NG 26443087b, Radeon Compatibility, 960 × 760, seed 74. Compare four fixed cabin cameras and a side view in daylight and at night. In the drivable bus's daylight bench view, red pixels in the central area (x 150–809, y 355–494, R above 40 and above 1.6 times both G and B) fell from 56,053 to 723. The narrow gaps between seats still show the wall. Four views added one to five draw calls, six were unchanged. This check measures visibility, not frame rate.

The bus route scenario checks the two feet of each grip, clearance above the shell, shared mesh identity, parked instances, separation of the four sections and support contact. Detail rises from 75 to 77 and integration from 70 to 74. Material response remains the limiting score at 60. The fabric still lacks the reference's fine dotted pattern and the shell has a uniform finish.

The parked bus is hidden when selected. With the ambulance selected, repeat the seed 74 station drive and compare the grouped baseline in chase, two side and two cabin views by day and night. All ten grip transforms matched their source nodes. The OpenCV comparisons show the raised grips and clear rear backrests in both lighting conditions.

## City bus upholstery

The [SL interior photograph](https://commons.wikimedia.org/wiki/File:SL_buss_interi%C3%B6r_-_20241108_-_10.jpg) shows pairs of pale stitches offset on adjacent rows over a ribbed navy ground. The original game pattern repeated a plain check. The new 160 × 160 tile is drawn once per game instance, mipmapped and shared by the seats. Its 200 mm repeat is an artistic estimate. It replaces the existing detail colour sampler and keeps the wool normal map. The dark moulded shells receive fine grain and a roughness map.

![Earlier cloth, revised cloth and OpenCV difference heatmaps](../verification/city-bus-weave.jpg)

At 960 × 760 on Linux Radeon Compatibility with NG 26443087b and seed 74, the daylight bench crop (x 240–429, y 320–469) had a change in 99th percentile grayscale intensity from 46 to 70. The mean rose from 29.0 to 34.6. Pale threads resolve in the close view and blend into the navy at street distance. Draw counts in all ten drivable bus views matched the previous revision.

Material response rises from 60 to 63. The cloth now has visible stitch contrast and the shells reflect light differently from the padded inserts. The fabric repeat is still regular, the seat edges lack stitched piping and the exterior skirt seams still end abruptly. The score is a visual judgement.

The raised handles now have independent mounts, leaving ten childless shells eligible for parked instancing. Grouping by native mesh and finish preserves two variants (eight and two). With the same revised materials in both modes, the [parked bus test](../test-reviews/station-drive-draws-20261227.md#parked-bus-seats) compared ABBA outside and ABA inside after ten warmup frames, three settling frames and six measured frames per sample. Draw counts fell by 3–16 per view with zero differing pixels across all ten pairs. Timing varied in both directions. No FPS or Windows performance gain is established.
