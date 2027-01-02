# Aviation museum exhibits

The [scorecard](../Modellbetyg.md) rates each assembled aircraft separately from the hangar. These are visual estimates for the game displays. Spans and lengths below are measured extrema across visible runtime vertices in metres, including propellers and tail surfaces. They are not measurements of the original aircraft.

For the comparison, start the city on Godot NG 26443087b in Compatibility on Linux. Duplicate each exhibit with its runtime scale, remove the display rotation and isolate it under the same daylight. Use orthographic cameras looking from the front quarter, above and the side. The views fit each exhibit individually. Compare proportions within each row. The [museum walkthrough](../test-reviews/aviation-walls.md#exhibit-clearance) checks the installed exhibits and visitor access separately.

## West and east aprons and front gallery

[First five exhibits](../verification/aviation-airframes-1.jpg), top to bottom. Dimensions give span × length.

- Original [Douglas DC-3](https://www.boeing.com/content/dam/boeing/v2/company/history/pdf/Boeing_Products.pdf#page=20), 29.22 × 18.54. The taper, two engines and window line read well. The blunt light nose needs a proper cockpit windscreen, the wheel struts are bare and the tail lacks rudder seams.
- Original [Viggen](https://www.aviodrome.nl/ontdek/wat-is-er-te-doen/collectie/saab-37-viggen), 9.90 × 9.10. The raised canards distinguish it from the other delta. Its body is very short for its span. Aviodrome lists 10.60 × 16.40. The plain olive finish lacks panel breaks. A proportion correction needs a new apron layout and fresh route checks.
- Original [Draken](https://www.flygmuseum.com/saabj35draken), 10.50 × 9.10. The change of sweep is visible overhead. The [Finnish Air Force Museum example](https://airforcemuseum.fi/museum%20objects/saab-35s-draken/) measures 9.42 × 15.34 m. The short pointed nose, small side intakes and generic tail keep the side view too close to the Viggen. The dark blue and yellow separate cleanly.
- Original [P-51 Mustang](https://www.nationalmuseum.af.mil/Visit/Museum-Exhibits/Fact-Sheets/Display/Article/196263/north-american-p-51d-mustang/), 11.28 × 9.09. The belly scoop, four blades and bubble canopy survive at gallery distance. The finish reads white in direct light and needs metal response. The nose lacks exhausts.
- Original [Mosquito](https://www.dehavillandmuseum.co.uk/aircraft/de-havilland-dh98-mosquito-prototype/), 12.12 × 8.90. This is the stock exhibit. The spinners and nacelles are distinct but the nose is too round, the glazing lacks frames and the main gear is too simple. See the [separate fitted twin](local-bodies.md#twin-engine-exhibit) for the larger optional airframe.

## Rear gallery and suspended aircraft

[Next five exhibits](../verification/aviation-airframes-2.jpg), top to bottom.

- [P-47 Thunderbolt](https://www.nationalmuseum.af.mil/Visit/Museum-Exhibits/Fact-Sheets/Display/Article/196277/republic-p-47d-razorback-version/), 11.06 × 9.09. See the [new radial engine and tailwheel check](#radial-fighter-in-the-rear-gallery).
- [Hawker Hurricane](https://www.rafmuseum.org.uk/london/exhibition-items/hawker-hurricane-mk-i/), 10.60 × 9.09. See the [landing gear and canopy review](#hurricane-in-the-rear-gallery).
- Original [Spitfire](https://www.rafmuseum.org.uk/london/exhibition-items/supermarine-spitfire-mk-ia/), 10.96 × 9.09. The plan view suggests the elliptical wing. Straight segments remain visible around the tips and the fuselage needs a longer engine cover and exhaust stacks.
- [Hawker Tempest](#suspended-tempest), 11.54 × 9.24 after the nose and canopy revision.
- [SK 60](#suspended-sk-60), 10.24 × 9.10. The raised wing, side pods and T-tail now read together. The red fin contrasts well with the pale wings.

## Wing fittings

[Before and after](../verification/aviation-jet-fittings.jpg) shows each jet before and after the fitting correction, prior to batching. The Viggen markings moved 0.58 m aft to clear the swept edges. [Peter Eliasson’s trainer photograph](https://www.e-pic.se/Aircraft/Best-of-the-Best/Best-of-the-best-2025/i-tgKwsPr) informed the high wing and paired engine pods. The SK 60 wing and both forward cable ends moved up 0.62 m. Extending the housings closed a 155 mm gap at each nozzle.

Each standard aircraft now draws both wing markings in one upward-facing mesh, replacing four solid cylinders. Each pair uses 144 triangles and casts no separate shadow. The painted face sits 4 mm above the plate. The scenario checks triangle orientation, coverage against the tapered outlines, the trainer exhaust seats and both wing suspension anchors.

## Rendering checks

Both stock and fitted variants passed the museum scenario, including exhibit separation, signed routes and overhead clearances. The fitted twin measured 16.51 × 12.55 m and retained its own markings. The stock comparison includes all ten procedural aircraft.

[Five Forward+ views](../verification/aviation-markings.jpg) show paired cylinders, then paint, then amplified absolute differences. Camera offsets relative to the museum and targets in metres:

| View | Camera | Target |
| --- | --- | --- |
| East apron | 26, 7, −10 | 28, 1.5, −2.4 |
| Doorway | 0, 3, −7.8 | 0, 4, 5 |
| Rear gallery | 0, 8.5, 15 | 0, 3, 1 |
| Below trainer | 13.5, 4, −3 | 8.8, 7.2, 3.1 |
| West apron | −30, 9, 16 | −32, 3, 3 |

The A/B test recreates the two stacked 24-segment cylinders on each wing at the corrected positions. Toggle visibility against the single painted surface, keeping pod shape, wing heights, hangar and camera identical. Use the [same Linux hardware and camera motion](aviation-windows.md#moving-camera-comparison) with 16 settling and 48 measured frames per block. The first pair is warm-up. Tables show median block means in milliseconds for the remaining eight blocks per view. GL is OpenGL Compatibility and VK is Vulkan Forward+. A is cylinders and B is paint.

The first run used ABBA BAAB. A separate aircraft capture overlapped the first Vulkan pass, so exclude its timings. Repeat in order BAAB ABBA. The last two views are visual checks only.

| View | Pass | Draws A → B | Wall ms A → B | GPU ms A → B |
| --- | --- | ---: | ---: | ---: |
| East apron | GL | 357.75 → 341.75 | 6.84 → 7.47 | 6.23 → 6.62 |
| Doorway | GL | 318.12 → 299.12 | 14.36 → 13.67 | 10.41 → 9.94 |
| Rear gallery | GL | 916.51 → 886.90 | 16.13 → 15.39 | 11.70 → 11.46 |
| East apron | GL repeat | 357.75 → 341.75 | 7.51 → 7.98 | 6.58 → 6.95 |
| Doorway | GL repeat | 318.12 → 299.12 | 10.21 → 11.03 | 8.99 → 9.52 |
| Rear gallery | GL repeat | 917.90 → 885.51 | 12.45 → 12.52 | 11.40 → 11.36 |
| East apron | VK repeat | 281.62 → 265.62 | 15.98 → 15.53 | 13.11 → 13.11 |
| Doorway | VK repeat | 280.12 → 261.12 | 16.76 → 17.32 | 14.84 → 15.17 |
| Rear gallery | VK repeat | 864.98 → 832.77 | 27.12 → 28.41 | 22.33 → 22.26 |
| East apron | GL long | 357.75 → 341.75 | 6.85 → 6.97 | 5.86 → 5.68 |
| Doorway | GL long | 318.12 → 299.12 | 13.46 → 13.00 | 10.17 → 9.93 |

The longer GL check alternated ABBA BAAB and BAAB ABBA twice after warm-up, giving 16 measured blocks per state per view. At the doorway the median wall time fell by 0.46 ms. On the east apron it rose by 0.12 ms. Draw counts fell consistently in the tested views, while time varied between passes. This establishes reduced submission counts on Linux. A citywide FPS gain and Windows performance remain unverified.

## East apron constraints before the rebuild

The two lowest estimates were 45/100 for the Viggen and Draken. Both measured just 9.10 m long. The two museum references above total 31.74 m in length. The 14 × 27.2 m pad cannot accommodate those lengths nose to tail in one straight row. An in-game query of driving surfaces found the raised rescue training apron beginning at local Z 19.5 m, only one metre beyond the current pad. Test opposite headings with staggered noses before expanding the site. Check each swept wing, landing gear, plaque, pedestrian access, the adjacent delivery area and the rescue route in the running city.

A preliminary 1 cm plan raster used the current tapered wings, canards and a coarse fuselage envelope scaled to the two reference spans and lengths. With the Viggen turned toward the rear at local (26.70, −0.28) and the Draken facing the entrance at (29.89, 10.60), the projected envelopes cleared by about 64 cm. Increasing each outer margin from 40 to 80 cm reduced the gap to about 2 cm. This is a feasibility estimate. It excludes gear, signage, pedestrian width and detailed new geometry. This trial retained the original positions.

## East apron delta jets

[Matched comparison](../verification/aviation-east-deltas.jpg). The rows show original and revised Viggen, then original and revised Draken. The original geometry is displayed at the revised positions with the same sign placement, camera offsets, daylight, 49° field of view and 960 × 760 Linux Compatibility viewport. Front quarter, side, top and rear quarter views use Godot NG 26443087b.

The apron and nearby roads stayed in place. A common 72% display scale preserves the reference length-to-span ratios and leaves space for the signs and east aisle. Heights and local sections are visual estimates.

| Exhibit | Reference span × length | Game span × length | Visual reference |
| --- | --- | --- | --- |
| Viggen | [10.60 × 16.40 m](https://www.aviodrome.nl/ontdek/wat-is-er-te-doen/collectie/saab-37-viggen) | 7.632 × 11.808 m | [Flygvapenmuseum photograph](https://digitaltmuseum.se/0210214691078/flygplan) |
| Draken | [9.42 × 15.34 m](https://airforcemuseum.fi/museum%20objects/saab-35s-draken/) | 6.7824 × 11.0448 m | [Flygvapenmuseum photograph](https://digitaltmuseum.se/011023011122/flygplan) |

Both move from 45 to 55 on the weakest axis. The larger forward canards and taller fin distinguish Viggen. Draken now has a long inner sweep, a sharper change of angle and a lower fin. The first pass partially obscured its intake. Moving the opening ahead of the wing root restored the dark inlet in the front quarter view. The dorsal spine, canopy hoop and paired intake fairings share the fuselage surface. Intake and nozzle faces share a second surface. No frame-rate gain established.

Shape 65 and reference fidelity 60 reflect the corrected planforms and distinctive side profiles. Detail 60 reflects the new radomes and engine fittings. The plain olive and blue schemes remain at 65 for color. Material response still scores 55 because the exhaust faces are flat and the skin lacks seams and surface variation. Gear struts and hubs remain generic. Integration stays at 70.

The aviation_museum scenario passed with stock aircraft and again with all four fitted models. It measures the two local bounding boxes, checks over 0.8 m of longitudinal separation between their world bounds, tests 97 walking positions along the east aisle at 25 cm intervals, and checks sign access, ground contacts, wing markings and routes from parking.

## Delta jet exhausts and landing gear

[Matched views](../verification/aviation-delta-metalwork.jpg) show the Viggen before and after, then the Draken before and after. The camera moves from just off the exhaust centerline to an oblique close-up, a rear quarter view and a front quarter view. The camera offsets, daylight, city seed 74 and 49° field of view match across each pair. The last row shows the revised main gear.

The [rear view of the Vienna Draken](https://i.postimg.cc/PJdHTfSK/IMG-20250718-WA0011.jpg) shows a dark circular duct recessed behind a narrow lip. The [Viggen reverser photograph](https://www.armedconflicts.com/attachments/4461/IMG_9064.JPG) shows an upper triangular bucket, which breaks that circular silhouette. The [Draken undercarriage detail](https://i0.wp.com/modeltalking.hobbyart.sk/wp-content/uploads/2012/07/IMG_0668_Left_undercarriage.jpg?w=540) informed the green outer strut and contrasting metal collars. These photographs guided the shapes and colors. The 70 cm duct depth, collar sizes and hub profiles are visual estimates at display scale.

The metal sleeves have recessed inner rings and separate shading across each bevel. The back plates now sit inside open fuselages. Only the Viggen carries the upper bucket. Both jets retain simplified three-wheel gear. Each hub has a contrasting dish, raised rim and axle cap on both sides. The struts and hubs share one mesh per plane.

| Aircraft | Mesh surfaces before → after | Triangles before → after |
| --- | ---: | ---: |
| Viggen | 21 → 16 | 2,340 → 3,428 |
| Draken | 19 → 14 | 2,276 → 3,354 |

Counts sum surfaces and triangles under each aircraft root, excluding the ground and signs. The new parts reduce the surface count at the expense of extra triangles. The two wide views per aircraft ended with 10 to 20 fewer draw calls each. The oblique Draken close-up ended with two more. These are individual frames. The local game was running during the revised captures and the motion sequences differed in duration, so frame times cannot be compared.

Godot NG 28e967b39 on AMD Linux passed the museum scenario with stock and fitted aircraft. The fitted run also passed on the pinned 26443087b build. The scenario checks hub centers against both sides of each tire, triangle winding against the normals, the metal finishes and the depth of the ducts using two probes per aircraft. The upper probe hits the Viggen bucket. The other three reach the back plates. Both display dimensions, all tire contacts, plaque access and the east aisle still pass.

For each jet, detail rises from 60 to 65 and material response from 55 to 60. Shape 65, color 65, reference fidelity 60 and integration 70 stay unchanged. The weakest axis is now 60/100. The skins still need panel joints, the bucket lacks pressed ribs and the gear needs aircraft-specific linkages and brakes.

## Radial fighter in the rear gallery

[Before and after](../verification/aviation-radial.jpg) from the visitor aisle, straight ahead, across the gallery and under the tail. The left column is the previous exhibit. The right uses the same camera transforms in the same game session. The [side view](https://janhermkens.nl/P-47%20Thunderbolt.htm), [cowling photograph](https://www.tapatalk.com/groups/hyperscale/replacement-cowling-for-the-tamiya-p-47-t546070.html) and [museum reference](https://www.nationalmuseum.af.mil/Visit/Museum-Exhibits/Fact-Sheets/Display/Article/196277/republic-p-47d-razorback-version/) informed the raised deck, framed cockpit, rounded fin and recessed radial engine. The red rim retains the gallery's color scheme.

The original tail strut ended in midair and the rudder floated above the taper. Both now enter the fuselage. The museum scenario checks all three leg contacts against triangles, the rudder root, nine cylinder heads and intervening recesses, four blade tips, cowling clearance and ground clearance. The revised propeller uses the twin's blade sections with a different scale, hub and blade count. Its front stays at the same longitudinal limit.

The weakest axis moves from 55 to 60. The new hardware and canopy make the profile more recognizable. The glossy fuselage still lacks panel seams, the cowling edge is faceted, and the cockpit needs seats, controls and transparent panes. The simplified cooling fins and generic markings are visible compromises.

### Rendering cost

Linux Compatibility on integrated Radeon, Godot NG 28e967b39, 960 × 760, seed 74, 55° camera. In each process both models were mounted in the same place with only one visible. After a warm-up pair, compare the median of four 48-frame moving blocks per model with 16 settling frames per block. The order alternated in groups of four and reversed between runs. The first run overlapped a headless check. The second ran separately after updating the unrelated graphics selection script.

| Run | View | Draw calls before → after | Frame ms before → after |
| --- | --- | ---: | ---: |
| 1 | Nose | 285 → 258 | 7.45 → 7.72 |
| 1 | Aisle | 290 → 266 | 7.67 → 7.88 |
| 2 | Nose | 285 → 258 | 8.55 → 8.77 |
| 2 | Aisle | 290 → 266 | 7.53 → 7.50 |

The model went from 26 to 14 surfaces and from 1,624 to 5,488 triangles. Grouping the struts, hubs, blade sections and cylinders reduced draw calls. The close nose view cost 0.22–0.27 ms more. This is a visual improvement with a measured local cost. Further work should compare simplified cylinder fins and blade cross sections at visitor distances.

## Hurricane in the rear gallery

[Six fixed camera pairs](../verification/aviation-hurricane.jpg) show the original on the left and the revised display on the right. These are isolated renders of the runtime geometry in Godot NG 28e967b39 on Radeon Linux with Compatibility at 960 × 760. [The R4118 photograph at Duxford](https://www.flickr.com/photos/chrism111/53998373905/) shows a dark spinner, cockpit framing, a rounded fin, a ventral radiator and a small tailwheel beneath a tapered rear fuselage.

The old leg ended below the rear skin and the rudder floated above it. The new legs reach into the wings and fuselage. The revised fin overlaps the tail. Three hood frames share the painted fuselage mesh. The tapered three-blade propeller replaces six rectangular blade pieces and a cylindrical hub. Rougher, less metallic paint reduces the broad highlight. The wing markings now use blue and red.

The museum scenario checks three blade tips, blade clearance, tyre height, leg endpoints, segment intersections with the airframe triangles and the height of the fin root relative to the fuselage. Stock layouts passed on 26443087b and 28e967b39. The fitted layout also passed on 28e967b39. Visitor routes, ten exhibits and separation checks passed.

The display uses 15 surfaces and 3,844 triangles against 27 and 1,960 before. In the first and third camera pairs the isolated draw counts fell from 59 to 35 and 64 to 38. Median GPU times rose from 0.45 to 0.47 ms and 0.44 to 0.63 ms respectively across four retained blocks per version with 16 settling frames followed by 48 samples. Treat these numbers as diagnostic. No city frame rate gain or Windows result is established.

The provisional score moves from 55 to 60. The uniform finish, missing exhaust stacks, opaque glazing, broad tailwheel and level stance still differ from the reference.

[Complete hangar comparison](../verification/aviation-hurricane-hangar.jpg) uses the fitted aircraft, a dedicated camera and test lighting. Only the museum was built for these captures. In the two repeated views the median frame times rose from 4.03 to 4.13 ms and from 4.34 to 4.59 ms. The full city run stopped under memory pressure before producing samples.

## Suspended Tempest

[The 486 Squadron photograph at Lübeck](https://www.destinationsjourney.com/historical-military-photographs/hawker-tempest-in-new-zealand-service/) shows the short windshield, bulged sliding hood, exhaust row and deep radiator below the propeller. [BAE Systems](https://www.baesystems.com/heritage/page/hawker-tempest) gives a 12.5 m span. The display retains its 11.54 m span to fit the hangar. The new spinner brings the displayed length to 9.24 m.

[Original on the left and revised on the right](../verification/aviation-tempest.jpg). Four twisted blades replace the rods. The rounded intake lip surrounds a recessed cooler and dark core. Six exhaust outlets per side follow the narrower cowling. The canopy sits farther aft and the fin blends into the fuselage. Paint is less metallic and less glossy. The simplified wing section, opaque glazing, undecorated green finish and missing panel seams still limit the rating.

The first blade angle entered the roof clearance margin. Parking the propeller diagonally preserved diameter. The aviation_museum scenario probes the lip, cooler and core, counts blade tips and exhaust positions and checks separation from the cowling. It passed on Linux with stock exhibits on 26443087b and fitted exhibits on 28e967b39. Minimum headroom across the gallery was 5.72 m and 5.58 m respectively. Both runs also checked suspension, visitor routes and shadow transitions.

The aircraft went from 19 surfaces and 1,256 triangles to 10 surfaces and 2,844 triangles. In the fitted hangar at 960 × 760 on Linux Compatibility, the first two visitor cameras used four measured 48-frame blocks per version after warmup. Median frame time changed from 5.71 to 5.15 ms and from 5.15 to 5.86 ms. Median GPU time changed from 4.70 to 4.70 ms and from 4.64 to 4.83 ms. Draw calls fell by about 17 in both views. No overall speedup established. An earlier capture timed out on shutdown. The repeat with an explicit rendering sync exited cleanly and reproduced all four gallery images used above byte for byte.

## Suspended SK 60

[Flygvapenmuseum](https://flygvapenmuseum.se/kalender/tacka-av-sk-60/fakta-flygplanet-sk-60/) shows several versions. The [front quarter](https://flygvapenmuseum.se/wp-content/uploads/sites/3/2024/02/SK_60_flygplan_flygvapenmuseum_02_puff-768x321.jpg) informed the blunt nose and intake lips. The [side view](https://flygvapenmuseum.se/wp-content/uploads/sites/3/2024/02/SK_60_flygplan_flygvapenmuseum_03_puff-768x321.jpg) shows the forward seating position, arched windshield and transition into the high wing. The display keeps its pale paint and red fin.

[Previous model at left, revised at right](../verification/aviation-trainer.jpg). The canopy moved forward and down over a broader nose. The glass remains opaque. Each nacelle now has a rolled intake lip, a recessed duct, a tapered housing and a lined exhaust. Moving each pod 76 mm outboard from the first trial cleared the inner lip. The two pods share one surface. The trainer went from 13 surfaces and 1,608 triangles to 8 surfaces and 2,540 triangles.

Two visitor positions used a 55 degree field of view, 960 × 760 Linux Compatibility on 28e967b39 with the fitted hangar. After warmup, four 48-frame blocks per version and camera gave median draw counts of 106.62 to 94.62 and 135 to 122. Median frame times were 5.02 to 4.97 ms and 4.99 to 5.00 ms respectively. The draw reduction is clear. Timing differences are too small to establish an FPS improvement.

The aviation_museum scenario passed on Linux with stock exhibits on 26443087b and fitted aircraft on 28e967b39. The checks cover forward cabin width, nose profile, clearance around each bore, twelve depth samples per opening, wing and fuselage attachment, cable ends and pedestrian routes. Minimum gallery headroom stayed at 5.72 m and 5.58 m respectively.

## Stock propellers and landing gear

The four original exhibits remain available when optional bodies are absent. The [DC-3 photograph](https://commons.wikimedia.org/wiki/File:Douglas_DC-3,_SE-CFP.jpg) and [Mosquito photograph](https://commons.wikimedia.org/wiki/File:De_Havilland_DH.98_Mosquito_B_Mk_IV_Series_2_(restoration).jpg) show the relative position of the engines, nose and cockpit. The [Mustang side view](https://commons.wikimedia.org/wiki/File:P-51-361.jpg) and [Spitfire photograph](https://commons.wikimedia.org/wiki/File:Spitfire_-_Season_Premiere_Airshow_2018_(cropped).jpg) informed the long cowling, exhaust rows, spinner and canopy. The museum keeps its own paint schemes. The four source photographs show aircraft in flight. They do not establish parked strut extension.

[Front views](../verification/aviation-props.jpg) and [wheel and cockpit details](../verification/aviation-supports.jpg) show the previous exhibits on the left. From the top down the rows show the DC-3, Mosquito, Mustang and Spitfire.

- DC-3. Both three-blade propellers now share one mesh. The wheel rims, tyres and rotating plane of the blades compensate for unequal display scales. The windows still need a separate flight deck windscreen and the engine faces are flat.
- Mosquito. The two main struts now reach their respective nacelles. The framed canopy sits farther forward. The rounded nose and plain blue paint still differ from the reference.
- Mustang. The four blades have pitched sections and yellow tips. The engine cover carries six exhausts per side. The metal finish still needs seams and variations in reflectivity.
- Spitfire. The three blades, framed windshield, raised spine and paired exhaust rows distinguish the fighter from below. The outer wing still has straight edges and the cockpit lacks an interior.

### Cost and verification

In the Linux Compatibility renderer on 28e967b39, alternate the original and revised stock museums at the same four front cameras at 960 × 760, 55 degree field of view, directional light rotation (-44, -36, 0) degrees and the normal indoor daylight shadow policy. Each camera used two warmup blocks then four adjacent pairs of 24 measured frames, with 16 settling frames per block. The second run inverted the order. The eight captures per version were byte-identical across those runs. The earlier dense trial hung after capture, so its timings are excluded.

| Exhibit | Surfaces | Triangles | Paired frame time change, first run | Inverted |
| --- | ---: | ---: | ---: | ---: |
| DC-3 | 37 → 20 | 3552 → 5196 | −1.70% | −0.94% |
| Mosquito | 21 → 16 | 3792 → 4032 | +5.40% | +5.84% |
| Mustang | 28 → 16 | 1836 → 3400 | +4.69% | +2.06% |
| Spitfire | 15 → 10 | 1004 → 2032 | +2.09% | +0.94% |

Median paired draw calls fell 9.45% in each run, but median paired frame time rose 3.03% and 1.25%. The Mosquito camera added 0.17 and 0.19 ms in median GPU time. A separate trial without the cabin frame caps and with changed tyre highlights also timed out on shutdown. Both completed runs used the lighter blades and retained the caps. Revisit the close views before adding detail. These are isolated stock museum measurements. No citywide, fitted fleet or Windows gain is established.

The aviation_museum scenario passed on the pinned 26443087b build with stock aircraft and on 28e967b39 with all four fitted. It checks propeller counts, blade clearances and circular sweep, tyre roundness, leg contact, fin roots, suspension, shadow switching and pedestrian routes. Minimum gallery headroom stayed at 5.72 m stock and 5.58 m fitted. The optional replacement models keep their separate review.

### Stock aircraft draw calls

The two engine housings of the Mosquito and the Mustang's lower scoop now share their respective fuselage surfaces. Seven stock airframes draw both halves of the horizontal stabilizer together, preserving separate normals at the centreline. The [restored Mosquito](https://www.1news.co.nz/2024/03/22/wooden-wonder-restored-world-war-ii-mosquito-flies-again/) and [Mustang intake detail](https://www.venturapublications.com/news/publish/P-51A-Mustang-detail-photos.shtml) provided visual checks of the features to retain. The latter shows an earlier variant. No proportions, materials or ratings changed. Fitted replacements bypass these stock meshes.

Compared with `127fb0c9` on pinned Godot NG `26443087b`, Linux Radeon Compatibility, 960 × 760, 55° vertical field of view, directional light rotated (−44, −36, 0) degrees, ambient white at 0.66 and no shadows. These new fixed local cameras isolate the exhibits and exclude the building. For the front and canopy, respectively, use (4, 2.4, −9) looking at (0, 1.8, −1.7) and (−2, 3.8, −4) looking at (0, 2.3, −1.2). For the Mosquito nacelle use (3.35, 1.2, −4.8) looking at (2.22, 1.75, −1.85). For the Mustang scoop use (1.45, 0.46, −1.5) looking at (0, 0.9, 1.1). Check the rear from (0.7, 1, 6) looking at (0, 1.7, 0).

After two warmup blocks, alternate eight adjacent pairs per timed view. Use ABBA BAAB BAAB ABBA then invert the display order on a fresh launch. Each block settled for 16 frames and took the upper median of 48 frames. The table gives median paired GPU time changes from the [384 measured blocks](../test-reviews/aviation-close.csv). The third launch built the candidate first, keeping the display sequence of the first launch. The control built two original copies.

| View | Draws | First | Inverted | Build order reversed | Original vs original |
| --- | ---: | ---: | ---: | ---: | ---: |
| Mosquito front | 16 → 13 | −5.9% | −6.1% | −5.6% | +0.4% |
| Mosquito canopy | 16 → 13 | −3.0% | −3.2% | −3.5% | +0.1% |
| Mosquito engine | 15 → 12 | +0.3% | −0.8% | +0.3% | +0.2% |
| Mustang front | 16 → 14 | −6.0% | −4.2% | −3.0% | +0.4% |
| Mustang canopy | 16 → 14 | +6.5% | +6.9% | −6.6% | +6.2% |
| Mustang scoop | 13 → 11 | −3.8% | −3.8% | +3.8% | −4.2% |

The two Mustang detail results follow construction order even with identical models. Only the two front views and Mosquito canopy consistently saved GPU time. Across the six views the median paired elapsed frame time changed by +1.1%, +1.6% and −2.1%, with −3.1% in the identical control. The busy host does not establish a general FPS improvement or full recovery against the earlier pre-detail baseline. The Mustang pairs and both rear views matched exactly. The Mosquito front, canopy and engine changed 10, 136 and 3 pixels respectively, by at most one channel level out of 255.

With all ten original aircraft at their museum placements, all four paired views in each order matched pixel for pixel. All 80 obstacle boxes and 14 walking outlines matched exactly. An overview from (0, 39, −40) aimed at (0, 2, 4) fell from 136 to 126 draws with 35,250 primitives. At visitor height the front aisle went from 53 to 50 draws but submitted 220 extra primitives due to the larger combined bounds. The back aisle went from 65 to 61 draws with no extra primitives. An earlier trial combining the main wings as well saved ten more overview draws, but submitted additional offscreen geometry in both aisles. Retain independent wing culling. Exclude early setup runs with missing lighting state and trials that stalled on Wayland shutdown from timing conclusions.

The aviation_museum scenario passed with both stock and fitted aircraft on Linux builds `26443087b` and `84f437b4b`. The test now verifies both tips and the complete triangle count of each paired stabilizer. Minimum walking clearance under suspended aircraft remained 5.72 m stock and 5.58 m fitted.

[Six in-game views](../verification/aviation-aisle.jpg) show the stock Mosquito above the Mustang. The isolated front camera sits behind the hangar wall in the game. For these visual checks only, move the front viewpoint into the aisle to (−3.4, 2.4, −5.7) and (3.4, 2.4, −5.7) respectively. Both models still have opaque canopies and simplified finishes.

## Stock Mustang canopy

The [side photograph](https://commons.wikimedia.org/wiki/File:P-51-361.jpg) and [Smithsonian exhibit](https://airandspace.si.edu/collection-objects/north-american-p-51d-30-na-mustang/nasm_A19600300000) guided the transition from a sloping windscreen to a rounded sliding hood. The previous pointed dome had no visible division. The new swept hoop and two sill strips share edges with the glazing and draw with the fuselage. Only the upper half of the profile is needed. Both ends terminate inside the fuselage. This change leaves fitted aircraft alone.

[Before on the left and after on the right](../verification/mustang-hood.jpg). The outline and modeled detail each move from 65 to 70. Color and materials still limit the overall estimate to 60/100. The glazing remains opaque and the aluminum lacks panel seams and variation in roughness.

The stock geometry uses 112 glass and 48 frame triangles in place of 196 glass triangles. The museum scenario checks the joins to the metal on both sides to millimetre precision. The isolated front, overhead, side and rear views retained 14, 14, 9 and 12 draws respectively.

On Radeon Linux with Compatibility at 960 × 760, compare the pinned build to itself with the exhibit from a0de6fbf and the revised exhibit, both at 55° FOV. The front, overhead and side cameras respectively sit at (4, 2.4, −9), (−2, 3.8, −4) and (2.4, 2.48, −0.62) relative to the exhibit. After a warm-up pair, alternate eight pairs per camera with 16 settling and 48 measured frames per block. Four completed runs cover both construction orders and both initial display orders. Two additional private Wayland tests stalled at shutdown and were excluded.

| View | GPU block median before (ms) | GPU block median after (ms) |
| --- | --- | --- |
| Front | 0.109–0.113 | 0.110–0.119 |
| Overhead | 0.388–0.394 | 0.390–0.397 |
| Close side | 0.538–0.548 | 0.555–0.567 |

The side view fills more pixels and costs 0.015–0.025 ms more. Median paired elapsed frame changes across all three views ranged from −5.3% to +17.6% under load. This is a visual improvement with a small close-up GPU cost. No overall FPS gain or Windows result is established.

Both stock and fitted museum scenarios passed on Linux with 26443087b and 84f437b4b. Minimum clearance below the suspended aircraft remained 5.72 m and 5.58 m respectively.

## Hurricane hood and wheel hubs

The [R4118 side view at Fairford](https://commons.wikimedia.org/wiki/File:Hawker_Hurricane_R4118_arrives_RIAT_Fairford_10thJuly2014_arp.jpg) shows the tall framed sides of the hood, the swept windscreen and the high decking behind the pilot. The previous hood had a round cross section and three closed elliptical discs for frames. A first revision left a sliver of glass behind the final bow. The new rear bow continues into the painted spine. The three glazed sections share their boundaries with the frame. The darker glass remains opaque. The simple paint, flat wing sections and missing exhausts still limit the resemblance.

[Close comparisons](../verification/hurricane-joins.png) show the original on the left, the revision in the centre and the absolute pixel difference on the right. The frame, glazing and spine together dropped from 580 to 180 triangles. Using 16 instead of 20 segments for the six wheel hubs saved another 168 triangles. The full Hurricane went from 3,844 to 3,276 triangles, down 14.8%. The outer tyres are unchanged. The two early isolated mock scenes reported cleanup errors, and one stalled after capture and was stopped. Only full game runs appear below.

Use pinned Godot NG 26443087b on Linux Radeon Compatibility, 960 × 760. Start the city with seed 74 and freeze daylight with adaptive resolution disabled. Swap only the Hurricane fuselage, canopy and landing gear meshes against f60df1f8. Use a 52° camera, far distance 64 m. In aircraft coordinates, aim from (3.2, 1.58, −2.7) towards (0, 2.35, −0.65) for the close view and from (−6, 1.7, −5.7) towards (0, 1.5, 0) for the aisle. Run ABBA BAAB twice for each view, with eight settling frames then 24 timed frames per block. Reverse the order for the layout with Tripo aircraft. FPS uses mean frame time.

| Surrounding aircraft | View | Submitted primitives | Median GPU ms | FPS | p95 frame ms |
| --- | --- | ---: | ---: | ---: | ---: |
| Stock | Close | 62,478 → 61,910 | 7.07 → 6.88 | 95.08 → 99.72 | 22.49 → 22.36 |
| Stock | Aisle | 47,424 → 46,856 | 7.76 → 7.74 | 77.93 → 76.92 | 35.37 → 35.83 |
| Tripo | Close | 126,418 → 125,850 | 7.60 → 7.43 | 123.38 → 126.38 | 10.00 → 9.88 |
| Tripo | Aisle | 47,424 → 46,856 | 7.96 → 7.95 | 119.79 → 121.02 | 10.05 → 9.55 |

[Eight paired views with Tripo aircraft](../verification/hurricane-gallery.jpg) show the original on the left of each pair. The Hurricane itself is procedural in both layouts. Pair adjacent blocks within each run. Resampling the eight pairs 10,000 times with replacement (NumPy seed 74) gives a central 95% interval for mean close-view frame time saved of 0.15–0.83 ms with stock neighbours and 0.10–0.29 ms with Tripo neighbours. Both aisle intervals include zero. Machine load varied between runs. Compare only within each row. This supports a close-view gain on this Linux workstation. Driving FPS and Windows performance remain unverified.

The new hood and rear deck improve detail to 70 and reference fidelity to 65. Material remains 60, keeping the provisional minimum at 60/100.

The museum test checks the actual render vertex arrays for all 45 shared pane boundaries. Rounded triangle collision coordinates gave a false mismatch near the middle bow. Both layouts passed the exact mesh check, all six wheel caps, ten exhibits and the walking route. An independent comparison found identical transforms and mesh arrays for the stock Mustang canopy, fuselage and landing gear before and after the shared code change.

The original two runs used a stale exterior siding import. The stock and Tripo layout tests above ran after a fresh import restored all eight ribs. A third graphical run with Tripo neighbours and the stock timing order reproduced all pixels in both timed views. Only the sixth of eight camera positions changed after the import, with the same pixels affected in each variant. Close FPS rose from 128.50 to 130.75 and aisle FPS from 116.48 to 117.56. Median close GPU time fell from 7.33 to 7.15 ms. The repeated close-view interval for mean GPU time saved was 0.08–0.29 ms. The corresponding frame time interval was −0.04 to +0.30 ms, so the GPU saving was more consistent than the FPS gain.

## Hurricane camouflage and exhausts

The [upper wing view](https://commons.wikimedia.org/wiki/File:Hurricane_in_planform_arp.jpg) and [R4118 at Fairford](https://commons.wikimedia.org/wiki/File:Hawker_Hurricane_R4118_arrives_RIAT_Fairford_10thJuly2014_arp.jpg) show the irregular earth and green pattern, red centres in dark blue discs, pale underside, yellow-edged fuselage roundel, tail flash and short row of exhaust outlets. The [Duxford view](https://www.flickr.com/photos/chrism111/53998373905/) also shows the taper towards the spinner. The new atlas is original vector artwork. The pattern approximates the reference without copying its registration or unit codes.

The model now uses a nonmetallic satin paint with roughness 0.68. All five painted surfaces share one mipmapped 1024 × 1024 texture. The wing markings follow the upper skin. The former discs floated 4 mm above it. The radiator fairing joins the fuselage mesh. Three pairs of exhaust stubs share the metalwork surface with the gear. That removes two surfaces and leaves 3,240 triangles against 3,276 at a4835898. The two wings still cull separately.

The first paint trial had a large side marking that wrapped over the curved flank. The revised marking sits lower and is smaller. Narrowing the cowling then exposed the bottom corners of the windshield. The new intersection check failed before lowering its foot 30 mm and passed afterwards. The six outlet axes pierce the cowling and the spinner overlaps its front. The wheel contacts, cockpit frame and visitor clearances still need independent checks on future revisions.

[Eight before and after comparisons](../verification/hurricane-paint.jpg) and [detail crops with absolute pixel differences](../verification/hurricane-paint-detail.png) show the previous model on the left. The flatter paint, narrower nose, equipment, markings and panel breaks bring the estimated minimum to 65/100. Shape 65, detail 75, colour 75, material 65, reference fidelity 70 and integration 75. The opaque cockpit, plate-like wing ends, level ground stance, lack of wear and simplified tail remain visible. The painted joints have no relief.

Use the same close and aisle camera coordinates and measurement settings as the hood test above. Compare a4835898 with the painted aircraft in the same frozen game scene, with Tripo neighbours. Alternate the visible exhibit and keep each at the same transform and lighting. Reverse the timing order on the second launch. The original paint-only trial reduced draws but slowed both views. The subsequent exhaust trial stalled after capture on exit and was stopped. Both were superseded by the version with a corrected windshield.

Both layouts passed the museum scenario on pinned Linux Godot NG 26443087b. The fitted layout retained at least 5.58 m of clearance under the suspended exhibits and stock retained 5.72 m. Both timed launches reproduced all 16 captures pixel for pixel in OpenCV. The two measured views consistently dropped from 229 to 227 draws and 112 to 110 draws respectively.

| Run | View | FPS | Median GPU ms | p95 frame ms |
| --- | --- | ---: | ---: | ---: |
| First | Close | 119.93 → 122.01 | 6.69 → 7.01 | 12.43 → 11.35 |
| First | Aisle | 116.32 → 117.51 | 6.90 → 6.89 | 11.88 → 12.39 |
| Reversed | Close | 122.73 → 124.73 | 6.92 → 7.02 | 11.74 → 12.05 |
| Reversed | Aisle | 128.05 → 110.94 | 7.03 → 7.07 | 10.74 → 11.95 |
| Extended | Close | 127.35 → 125.53 | 7.03 → 7.12 | 9.92 → 9.96 |
| Extended | Aisle | 121.79 → 122.52 | 7.36 → 7.34 | 10.07 → 10.13 |

Two long frames of 58.08 and 131.11 ms in the reversed aisle sample prompted the extended comparison. All frames were retained. Repeat 64 blocks per camera, reversing order every eight blocks for 768 measured frames per variant per view. Resample 32 adjacent block pairs 10,000 times with replacement using NumPy seed 74. Mean close frame time increased 0.113 ms (central 95% interval +0.014 to +0.213 ms). Mean aisle frame time changed by −0.049 ms (−0.112 to +0.010 ms). The finish costs about 1.4% in the extended close view. The aisle result is inconclusive. These frozen Linux museum measurements do not establish driving or Windows performance.
