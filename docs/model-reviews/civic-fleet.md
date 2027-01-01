# Gallery slots 29–36

The [first sheet](../verification/civic-fleet-0.jpg) and [second sheet](../verification/civic-fleet-1.jpg) are daylight game captures in road ID order before the paver repair. The photographs establish vehicle class and design proportions. The model years, paint schemes and axle counts vary. The tipper and mixer share a very similar cab, so their front lighting and grille deserve a joint review.

| Road ID | Reference | Assessment |
| --- | --- | --- |
| 28 | [Compact MPV](<https://commons.wikimedia.org/wiki/File%3AFiat_Multipla_1998.JPG>) | Distinct raised lamps, high glass line and broad cabin. The front bumper appears thick and the rear uprights blend into the windows. |
| 29 | [Classic saloon](<https://commons.wikimedia.org/wiki/File%3AVolvo_343_%286380200313%29.jpg>) | Close rear hatch angle and short overhang. The tail clusters appear small and the orange body has little separation around the wheel openings. The reference has an accessory rear louvre. |
| 30 | [Family estate](<https://commons.wikimedia.org/wiki/File%3A2017_Volkswagen_Passat_Estate.jpg>) | Strong roof rails and long side window shape. The rear lights are shallower than in the photograph. White upper panels lose definition in direct sun. |
| 31 | [Tipper](<https://commons.wikimedia.org/wiki/File%3A224-365_Scania_R440_8X4_Tipper.jpg>) | Good bed depth and headboard. The cab has a slab front, a simple horizontal grille and very little contrast between lamp tiers. The reference carries an extra axle. |
| 32 | [Blade and tracks](<https://commons.wikimedia.org/wiki/File%3ACaterpillar_D6_bulldozer_VA1.jpg>) and [side mechanism](<https://commons.wikimedia.org/wiki/File%3ACaterpillar_D6D_Bulldozer.jpg>) | Convincing blade wear, bolts and rollers. The dark rectangular cab and plain rear panel lack the depth of the exposed mechanical assemblies. Compare the working gear separately from the enclosed game cab. |
| 33 | [Silver coupe](<https://commons.wikimedia.org/wiki/File%3AMercedes-AMG_SLS.jpg>) and [side profile](<https://commons.wikimedia.org/wiki/File%3ASLS_AMG.jpg>) | Long bonnet and short tail are recognisable. The roof shoulders and glass corners are angular, the doors show a strong rectangular recess and the satin finish looks flat over the wings. |
| 34 | [Side view](<https://commons.wikimedia.org/wiki/File%3AVOGELE_Road_Paver_SUPER_1603-2_owned_by_van_Gelder_pic1.JPG>) and [hopper](<https://commons.wikimedia.org/wiki/File%3AV%C3%B6gele_SUPER_1800-3i%2C..jpg>) | Detailed conveyor, work platform and handrails. The hopper wings have flat top edges and relatively little liner wear. The side reference uses wheels. |
| 35 | [Concrete mixer](<https://commons.wikimedia.org/wiki/File%3AClean_concrete_mixer_truck.jpg>) | Drum rings, chute and ladder give a clear silhouette. The drum looks clean and uniformly glossy around its seams and the cab lamps need more definition. |

## Asphalt paver signals

[Corrected right signal in the city](../verification/paver-indicators.jpg). The previous generic front indicators missed the angled wings. The new front flashes use the imported amber hopper marker meshes. The rear signals sit on the screed face, leaving the red end reflectors intact. The pinned Linux paving test checked each direction, laid 25 metres, completed the roller passes and restored the finished road, reward and receipt.

## Gullwing diffuser

The [rear photograph](https://cdn.rmsothebys.com/6/a/9/2/9/5/6a929512d1473880ab7c4d4c9be005f6b91fe394.webp) from [RM Sotheby's](https://rmsothebys.com/auctions/pa26/lots/r0006-2013-mercedesbenz-sls-amg-coupe/) shows two outlets integrated into the lower bumper. In the [five comparisons](../verification/gullwing-diffuser.jpg), the new right column shows a continuous satin graphite panel, a separate plate surround and bright exhaust rims. The four strakes are a design choice. Across the wheel, trim and diffuser revisions, the exposed brakes, machined spokes and distinct painted, metal and graphite surfaces raise detail to 65, material response and likeness to 60 and the provisional minimum to 60/100. The angular rear corners, plain deck and door recess still need work.

Grouping fixed trim by finish reduced mesh objects from 152 to 115. Separate UV tiles avoid stacking. Triangles increased from 40,828 to 41,008 and file size fell from 1,190,888 to 1,177,656 bytes. Blender 5.3.1 game checks passed on source and reimport with 83 and 125 warnings respectively, including duplicate vertices and hidden faces. Wire and random views were reviewed for both. Split edges still obscure the exported wire view. The gallery drive passed door, wheel, steering, braking and reverse checks.

Pinned Linux Godot NG Compatibility on llvmpipe with shadows, 960 × 760. Each view alternated ABBA BAAB with four settling and twelve measured frames per sample. Draw calls include shadow passes. Concurrent CPU load varied and two views slowed down, so the consistent result is fewer draw calls. City FPS and Windows performance remain unverified.

| View | Draw calls before → after | Mean ms before → after |
|---|---:|---:|
| Rear | 404 → 301 | 40.67 → 42.52 |
| Exhaust | 272 → 202 | 51.04 → 47.01 |
| Rear quarter | 361 → 278 | 44.70 → 43.01 |
| Elevated rear | 614 → 474 | 44.63 → 46.84 |
| Front quarter | 744 → 562 | 47.18 → 43.72 |

## Gullwing trim

The [Driving Emotions coupe gallery](https://www.drivingemotions.com/2011-mercedes-benz-sls-amg-gullwing-coupe-c-375.htm) provides a side and bumper reference. [Paired Godot views](../verification/gullwing-trim.jpg) show the previous car on the left. The fender vents now extend into the body, the front plate meets the bumper, and both plates have embossed lettering. Sensor faces and the centre brake lamp sit clear of their surrounds. Limiting bevels on the sills, handles and mirrors prevents collapsed faces. The main body and capped trim receive UVs after bevel construction.

Blender 5.3.1 game checks went from 96 errors on the previous GLB to zero on the new source and reimport. Warnings remain on both (124 and 169 respectively), including coincident vertices and complex polygons. Source and reimport random material and wire views were reviewed. Exported wire edges remain difficult to distinguish. File size grew from 1,048,912 to 1,190,888 bytes. The pinned gallery drive passed door, wheel, steering, braking and reverse checks.

Five matching Linux llvmpipe Compatibility close-ups used shadows at 960 × 760, ABBA BAAB with four settling and twelve measured frames per sample. Draw calls were unchanged. Mean milliseconds per frame changed from 40.62 to 39.42 at the vent, 39.98 to 40.95 at the mirror, 43.56 to 38.32 at the grille, 26.23 to 24.30 at the rear and 29.66 to 27.67 at the brake lamp. One run cannot establish a general performance improvement. The plain rear panel and shallow side recess still limit the 55/100 rating.

## Gullwing wheels

The [wheel photographs from RM Sotheby's](https://rmsothebys.com/auctions/pa26/lots/r0006-2013-mercedesbenz-sls-amg-coupe/) show the bright spoke faces and visible brakes. The [before and after views](../verification/gullwing-wheels.jpg) show the revised coupe on the right. Open tyre and rim profiles expose the rotor and fixed red caliper. The fictional design retains paired spokes and a plain rotor. The wheels still lack lug recesses and drilled discs. Road ID 33 stays at 55/100 pending work on the doors, pillars and rear fascia.

Bob generated the axial sections and slotted caliper. Blender joined ten tapered branches per wheel. The GLB shrank from 1,335,236 to 1,048,912 bytes. Blender 5.3.1 game checks reported 40 source errors and 96 on reimport, down from 140 on the previous GLB under the same checks. None named the new road wheel components. Body UVs and degenerate trim remain. Random material and wire views were reviewed for both files, though split edges obscure the exported wire view. Triangle intersection checks on the GLB found no contact between the caliper and spinning hub, spokes, barrel or disc at five-degree intervals on all four wheels. The gallery drive checked wheel and knuckle attachments, door poses, steering, braking and reverse.

Pinned Godot NG on Linux llvmpipe, Compatibility, 960 × 760 with shadows. Each run alternated models in ABBA BAAB order or its inverse, with four settling frames and twelve timed frames per sample. Draw calls fell by 36 to 97 per view. Mean frame times in milliseconds follow. Close views can cost more despite fewer submissions. These isolated views establish no city-wide or Windows FPS gain.

| View | Original A | Revised A | Original B | Revised B |
|---|---:|---:|---:|---:|
| Wheel | 16.91 | 16.10 | 15.53 | 19.95 |
| Angled wheel | 17.71 | 19.05 | 19.29 | 21.59 |
| Side | 13.43 | 13.34 | 8.61 | 8.99 |
| Front quarter | 24.74 | 21.27 | 12.99 | 12.74 |
| Rear quarter | 19.44 | 18.20 | 9.28 | 8.93 |

## Gullwing roof

Road ID 33 rose provisionally from 45 to 55/100 against the two side photographs above. The [paired views](../verification/gullwing-roof.jpg) show the original on the left and revision on the right under identical directional light. The hinged panels now follow the central crown at ten stations. Sharper normals at the return edges remove dark wedges from the roof and the side view. The [daylight drive](../verification/gullwing-city.jpg) shows a more neutral silver with stronger reflections. The lower door recess, angular pillars and plain rear fascia still limit likeness.

Blender 5.3.1 reimport counted 188 meshes in both versions, with 173 carrying UV maps versus 158 previously. Triangle count increased from 43,246 to 43,906. The game QA profile still reports 44 errors including zero-area body UVs. The two rear glass and pillar overlap reports cleared. Both exports contain 48 faces below 1e-12 square metres. These checks do not establish a frame rate change.

The pinned Linux gallery test passed all 77 road vehicles and three special launches, including parked and driving hinge angles, steering and wheel rotation for this coupe.

## Family estate finishes

The [white estate rear view](https://jammer.ie/vehicle/691812-volkswagen-passat-2018) shows distinct creases above the rear wheel and dark red lens surrounds. The [studio comparison](../verification/estate-finishes.jpg) shows the original on the left. The import adjusts the enamel reflectance and roughness and deepens the red of all nine lenses. Fully white pixels in the final sunlit rear view fell from 102,288 to 50,175. The roof still clips and the rear lamp shape remains shallow. Material response rises from 50 to 55 for a provisional **55/100**. Wet paint and nighttime comparison remain open.

Only the four tyre meshes cull back faces. Wheelhouse liners and window seals retain the shared two-sided rubber. The estate wheel test checked the imported finishes, moving wheels and dirt response. The paint workshop regression also passed.

Linux Godot NG 26443087b Compatibility on llvmpipe with eight workers, isolated GLB with and without the post-import script, ABBA BAAB per view, four settling and twelve timed frames per block. In picture order mean ms/frame changed from 30.52 to 29.73, 22.24 to 20.10, 25.94 to 25.14, 25.90 to 24.22 and 27.82 to 27.27. Draw counts remained unchanged. This measures the isolated car only.

## Construction truck wheel hardware

[Front and tandem comparison](../verification/construction-rims.jpg), original left, revision right. The tipper photo above and the [hooklift reference](south-fleet.md) show darker ventilation holes and dusty hardware. The mixer reference uses a different wheel pattern and the heavy recovery photo is nearly head-on. The ten-lug layout follows the four game chassis. The shared mesh adds a rolled vent lip around a dark inset, a muted metal chamfer on each nut, washers and exposed stud ends. Vent holes are simulated. The small parts receive light without casting separate shadows. The tyres and flat hub covers still need work.

Raise the provisional material score from 50 to 55 for the tipper, mixer and high-cab hooklift. The heavy recovery truck stays at 55 pending work on its lifting gear. The other hooklift at ID 63 uses a separate model.

The six-wheel chassis uses six two-surface instances instead of 120 individual meshes. Hardware triangles drop from 18,240 to 8,640. The first driving test exposed stationary hardware when the game reparents the rims. The assembly now uses the wheel lug nut prefix for the pivot lookup. Gallery driving passed for IDs 24, 31, 35, 55 and 59 with parked and active mesh sharing, steering, braking and reverse. The test samples all washer and vent perimeters against the rotating rims, 220 points per construction wheel.

### Isolated tipper measurements

Pinned Godot NG 26443087b on Linux llvmpipe, Compatibility, 960 × 760 captured (900 × 720 requested), moving camera, shadows enabled, ABBA BAAB, 144 measured frames per variant per view. Values are original → revision. These checks cover one isolated chassis. City performance, hardware GPU performance and Windows remain unmeasured.

| View | Mean ms | p95 ms | Final draws |
| --- | --- | --- | --- |
| Front wheel, shade | 25.36 → 24.91 | 28.80 → 28.29 | 249 → 173 |
| 6 m offset | 28.49 → 25.91 | 32.25 → 30.10 | 728 → 542 |
| 18 m offset | 15.71 → 14.33 | 19.91 → 17.59 | 1253 → 965 |
| Rear tandem, dim | 28.99 → 30.58 | 31.11 → 32.58 | 428 → 276 |
| Front wheel, sunlit | 32.68 → 29.96 | 39.83 → 35.84 | 1350 → 1148 |
| Rear tandem, sunlit | 44.11 → 44.21 | 47.72 → 49.23 | 2231 → 1696 |

The dim rear close-up was also slower with individual hardware shadows enabled (28.66 → 30.44 ms). Removing those shadows reduced draws but did not resolve that regression. The sunlit tandem mean was nearly unchanged and its p95 increased.

### Wheel draw order

Compatibility now draws the outer tyres, pressed wheel faces and hub covers early with shared opaque material copies. This leaves the original finishes on the chassis and inner twins. The separate low-poly shadow caster experiment was discarded. It barely changed the dim rear mean (30.67 → 30.46 ms) and increased p95 (33.09 → 36.17 ms).

Same rig and sample counts as above, comparing 325373f5 to the draw-order change within each run. Both versions use the detailed hardware. The front and rear camera offsets are 0.95 and 2.4 m beyond the side of the truck. Draw counts were identical within every pair.

| View | Mean ms | p95 ms |
| --- | --- | --- |
| Front wheel, shade | 21.80 → 21.23 | 23.07 → 23.87 |
| 6 m offset | 22.63 → 21.81 | 24.11 → 24.06 |
| 18 m offset | 13.89 → 13.85 | 15.19 → 15.00 |
| Rear tandem, dim | 30.06 → 27.05 | 32.17 → 28.63 |
| Front wheel, sunlit | 26.70 → 25.75 | 29.90 → 29.75 |
| Rear tandem, sunlit | 42.58 → 39.57 | 45.35 → 42.69 |

The shaded front p95 increased. The distant mean difference is negligible. The largest gains were at the tandem. Matched final frames differed by more than five grayscale levels at two to nine pixels per view. Direct visual comparison retained the vent lips, raised nuts, tyre shoulders and wheel shading. The driving checks passed for all five trucks and cover material sharing between active and parked instances.

## Cab grilles and mixer projectors

The [MSM front quarter photograph](https://msmcommercials.com/products/2012-scania-r440-8x4-tipper) and road ID 31 reference above informed the dark radiator face and horizontal layers. The original five silver bars now share a single graphite mesh with folded lips and tapered ends. [Tipper comparison](../verification/tipper-vanes.jpg), original left. The tipper gains detail and material response but remains at 55 for likeness because of its flat nose and different axle layout. The recovery cab also uses these vanes at its own depth. Its lifting gear still needs review.

[City day and night views](../verification/construction-grilles.jpg), tipper, mixer and heavy recovery from top to bottom. The mixer previously hid the curved upper lenses and built separate lamps behind the imported rims. The existing fitted projectors now serve both the player and construction traffic. Each traffic beam starts 35 mm ahead of the transformed lens centre. The two lower optics stay passive. [Mixer comparison](../verification/mixer-projectors.jpg) shows the former obstruction on the left with powered traffic lenses in both versions. The mixer reaches 60 provisionally. The cab finish and grille backing still lack surface variation.

Rebuild using Bob 1.3.1 on PATH and Blender 5.3.1 with `blender -b --factory-startup --python-exit-code 1 -P tools/build_tipper_grille.py`. The [loft source](../../tools/tipper_grille.pipe) produces five watertight components. Blender UV mapping and reimported game mesh QA passed with split vertex and off-ground warnings for this mounted part. The exported 340 triangles replace 540 on the tipper and 420 on heavy recovery. The construction grille test checks contact at each of five heights, both backing depths, reuse and repeat fitting. Mixer hardware tests check the 117 remaining instanced parts in 32 groups on each site mixer, the six rotating assemblies and actual traffic beam positions. Concrete plant, tipper delivery, tipper headlamp optics and recovery cab glazing passed on pinned Godot NG.

Linux llvmpipe Compatibility at 960 × 760 with shadows. ABBA BAAB against 3d845fae, four settling and twelve measured frames per block. Mean ms per frame and draw counts follow. The front views use the same camera at two sun intensities. An initial mixer fixture leaked resources at shutdown and was discarded. These mixer results use a fully initialized game with its city hidden and an isolated camera. The two reused curved lenses add a net 72–152 submitted primitives to the mixer views. Mixer times were mixed and these runs establish no city-wide FPS change.

| View | Tipper ms | Tipper draws | Mixer ms | Mixer draws |
| --- | --- | --- | --- | --- |
| Front | 35.17 → 34.33 | 867 → 859 | 37.65 → 38.85 | 1314 → 1292 |
| Oblique | 29.36 → 28.67 | 747 → 739 | 36.45 → 36.43 | 1145 → 1123 |
| Whole vehicle | 22.50 → 22.39 | 944 → 932 | 25.56 → 25.92 | 1233 → 1205 |
| Front in low sun intensity | 31.47 → 30.71 | 867 → 859 | 37.62 → 37.55 | 1314 → 1292 |

## Classic saloon headlamp glass

[Volvo’s 343 archive](https://www.volvocars.com/pt/cars/legacy-models/343/) and the [three-door reference](https://commons.wikimedia.org/wiki/File%3AVolvo_343_%286380200313%29.jpg) informed the orange body, rectangular lamp proportions and pale face beside the amber corner. The rib profile is an approximation. [Original left, revised right](../verification/saloon-headlamps.jpg).

The previous lamps used 38 independent bevelled bars that remained dark across the lit glass. At Godot import each lens now carries 19 shallow prisms in the same emitting surface. Each prism starts 0.2 mm inside the lens and rises 1.2 mm above it. A uniform material washed out the rib detail. Two small colour and emission gradients now distinguish the face from the ridges. The projected light keeps the same colour and power. The optical ring still looks dark at night. Wheel arch contrast and small tail clusters remain open issues. Material response rises provisionally from 55 to 60, setting the minimum at 60/100.

Base geometry falls from 165,663 to 158,747 triangles. Lenses and ribs account for 7,520 → 604. At the coarsest level the same parts fall from 480 to 24. Verified all four original distance thresholds and corresponding indexed lens positions within 0.01 mm for both lamps. The local imported scene shrank from 4,980,848 to 4,700,489 bytes. Source GLB and Blender generator unchanged. The gallery drive checked both lenses, shared lighting, geometry budget, driver clearance, steering, braking and reversing.

Pinned NG 26443087b on Linux Compatibility, llvmpipe 960 × 760. In the paused city compare the original lens meshes, separate bars and original emission with the combined glass. After 14 settling frames per view, alternate ABBA BAAB with three settling and five measured frames per block. The following times cover rendering at fixed cameras, excluding the swaps.

View | Draw calls | Mean ms
--- | --- | ---
Lens, day | 3,251 → 3,213 | 93.45 → 86.74
Lens, night | 1,877 → 1,839 | 97.19 → 94.91
Front, day | 2,812 → 2,736 | 78.27 → 77.57
Front, night | 2,440 → 2,364 | 80.38 → 80.04
Quarter, day | 2,502 → 2,407 | 67.79 → 65.58
Quarter, night | 1,930 → 1,854 | 75.46 → 71.54
Across road, day | 1,903 → 1,827 | 48.62 → 48.27
Across road, night | 1,094 → 1,056 | 47.98 → 45.41

Draw counts were stable in every block. The smallest timing differences may be noise. This does not measure moving FPS or Windows performance.

### Saloon driving comparison

Pinned Linux NG 26443087b on llvmpipe Compatibility, 960 × 760, eight workers, isolated XDG paths and a warm shader cache. Seed 74, daylight, adaptive resolution disabled, hidden UI and normal chase camera. Apply throttle for 200 simulation updates at 60 Hz. After 18 rendered frames, sample 72 positions spaced four simulation steps apart. Alternate the original and revised player lamps at each position in AB, BA, BA, AB order, leaving other vehicles unchanged. Allow one draw to settle then time one draw. Exclude simulation and swaps. The car brakes and accelerates among traffic at a junction, starting near X −4.89 and ending at 5.51 m.

Position and speed matched within all pairs. Draws fell by 69–79 (median 76), primitives by 1,080–2,036 (median 1,672). Original and revised mean render times were 159.74 and 162.31 ms, p95 188.62 and 185.41 ms. Only 39 pairs were faster. The first two captured pairs differed in one or two pixels, the last two matched. Unrelated local work overlapped some samples. The draw reduction holds during movement but a frame rate gain remains unproven.

## Compact MPV headlamp glass

The [front view in The Autopian](https://www.theautopian.com/how-driving-the-ugliest-car-in-the-world-helped-me-discover-the-masterpieces-real-flaws/) shows a pale circular lamp with a defined rim beside the amber indicator. The five flute positions follow the game asset. Sampling the old tube vertices against the lens triangles found the outermost tubes entirely ahead of the glass at the sampled points, by 0.11–3.83 mm.

The [comparison sheet](../verification/compact-mpv-lamps.jpg) shows original left and revised right. The lower pair now shares two 128 × 128 mipmapped textures projected onto the existing domes at Godot import. One tints the daylight glass. The other softens the transition from the lit centre to the darker rim. The upper and fog lamps retain their authored materials. The textures approximate the flutes without reproducing optical refraction.

Both maps resolve five dark bands across the centre. The original lens triangles and all five distance index streams matched exactly. Removing ten tubes reduces the lower pair from 2,552 to 792 base triangles and from 144 to 24 at the coarsest level. The complete car drops from 127,322 to 125,562 triangles. The local imported scene shrank by 19,437 bytes. The gallery test passed including lighting, steering and braking. The thick front bumper and plain rear pillars remain. Material response rises provisionally from 55 to 60, setting the minimum at 60/100.

Using the same stationary setup and ABBA BAAB timing method as for the saloon, the MPV gave these results.

View | Draw calls | Mean ms
--- | --- | ---
Lens, day | 3,373 → 3,363 | 112.11 → 131.28
Lens, night | 1,845 → 1,835 | 104.36 → 107.53
Front, day | 2,727 → 2,707 | 88.70 → 89.50
Front, night | 2,373 → 2,353 | 105.50 → 99.90
Quarter, day | 2,653 → 2,630 | 82.75 → 80.60
Quarter, night | 2,000 → 1,980 | 91.04 → 89.88
Across road, day | 1,996 → 1,976 | 64.98 → 71.92
Across road, night | 1,138 → 1,128 | 67.43 → 66.71

Four views were faster and four slower. The daylight close-up was the largest regression. The first movement probe inherited the photo setup at X −218 and stopped near Z −15.06. Exclude that run from driving comparisons.

From the normal start, repeat the saloon comparison method with only the MPV lower lamps switched. Matched speed and position within each of 72 pairs as the MPV travelled from X −4.90 to 4.33 m. All four chase-camera screenshot pairs matched exactly. Draws fell by 14–25 (median 20), with 360 fewer median primitives per pair. Mean time was 198.95 → 198.68 ms, p95 241.30 → 238.26 ms. Only 34 of 72 pairs were faster. The rendering work decreased without a reliable frame rate gain.

A longer daylight lens close-up with reversed starting order, BAAB ABBA then ABBA BAAB, ten timed frames per block, produced 112.25 → 116.22 ms and 3,416 → 3,406 draws. The close-up cost remains a tradeoff for the improved glass appearance. No Windows measurements were made.

## Family estate rear lights

The [outer lamp assembly photograph](https://www.ebay.de/itm/165656049869) shows a ruby outer shell around separate optical bands. In Blender the four inner and outer housings used graphite trim in both FamilyEstate.blend and the exported family_estate.glb. Each side has 3,230 inner and 876 outer triangles. The import now assigns a single nonmetallic dark red finish with 0.19 roughness to those four housings. The shell stays unlit when the brake strips illuminate. The liftgate gap, clear reverse strips and amber indicators remain distinct.

![Original at left and revised at right in daylight, close daylight, low light and braking](../verification/estate-rear-lights.jpg)

Godot NG 26443087b on Linux llvmpipe at 960 × 760 used the game's rear light functions in an isolated comparison with reduced sun and ambient energy for the night simulation. Draws and primitives matched within each pair (1,500 and 295,060 wide, 1,152 and 282,100 close). This does not establish an FPS gain. The estate wheel test checks all four housings share the unlit finish under braking alongside the existing nine lens and wheel checks.

Material response rises from 55 to 60 for a provisional **60/100**. The shallow housing, limited internal reflector detail and clipped white paint highlights still need work.

## Bulldozer cab and enamel

The [D5 reference](https://thompsontractor.com/new-equipment/machines/dozers/d5-dozer-2/) informed the contrast between the ochre panels and cool cab glazing. Blender 5.3.1 inspection used the procedural build before export and a separate import of the delivered GLB. The bonnet, top panel, counterweight and sampled windows had one UV layer each, with 54 source faces and 108 delivered triangles per part.

The closed window solids now use back-face culling and alpha blending without a depth prepass. That keeps the seat visible from outside and reduces the green cast from inside. The two enamel finishes use dielectric reflectance and the project's grain normal and roughness textures. The worn blade and tracks retain their own materials.

![Original at left and revised at right, including a view from inside](../verification/dozer-finishes.jpg)

![Construction bay, occupied cab and forward view from a manually placed camera](../verification/dozer-town.jpg)

The construction site test checks the four active panes and three enamel panels, track movement, pallet pushing, blade clearance and re-entry. Material response rises from 55 to 60 for a provisional **60/100**. The boxy frame and broad rear panel remain visible. Night reflections and wet glass are unverified.

### Rear handrails and work lights

The [D5 side reference](https://www.williamadams.com.au/products/d5/) shows a projecting rear lamp cluster and a grab rail behind the cab. The game model now has a bent 42 mm tube at each rear pillar and two pairs of warm lenses sharing the existing headlamp finish. The lenses are emissive with no additional dynamic light sources. The rails start at 1.77 m above the ground and stay inboard of the belts.

Blender 5.3.1 generated the new parts. The full re-export also changed unrelated mesh bytes, so only the two new meshes were added to the shared GLB. The 261 existing mesh instances retained their geometry, materials and poses. Bob inspection found closed meshes with 688 housing and rail triangles and 432 lens triangles. Future full builds run mesh sharing after export.

The images below show the original, revision and OpenCV absolute difference from four fixed cameras. The rear window stays clear. The side view shows the rail ends meeting the pillar above the sprocket. With the same track steps and lighting in each pair, the four Forward+ views used 4–8 extra draws and 62,816 additional renderer buffer bytes on AMD Linux. The track transform and construction scenarios passed. Detail rises to 75 and likeness to 65. Material response still limits the rating to **60/100**. The squared rear body and simplified glazing need more work.

![Rear, quarter, side and front views with difference maps](../verification/dozer-rear-hardware.jpg)

Godot NG 26443087b on Linux llvmpipe with eight workers, isolated models at 960 × 760, ABBA BAAB per view, four settling and twelve timed frames per block. In picture order draws fell by 12, 13, 8, 4 and 1 with unchanged primitive counts. Mean ms/frame changed from 41.11 to 39.35, 43.40 to 45.66, 41.81 to 43.24, 48.31 to 46.21 and 35.16 to 33.40. Timing was mixed and establishes no gameplay speedup.

### Drawbar and exposed steel

The original pin entered a solid block. The [D5 fixed drawbar illustration](https://www.tractorparts.com/PDFs/CAT_D5_TRACTOR_95J357-95J420_96J3588_96J5261_PARTS.pdf#page=132) and [drawbar pin reference](https://parts.cat.com/en/catcorp/product/135-8564) informed the fork and pin arrangement. The compact mount fits the existing rear envelope. Its dimensions are design choices for this model. The hitch is visual only.

Blender 5.3.1 produced the two replacement meshes. Bob found two closed, manifold assemblies with 908 and 648 triangles. The construction scenario probes both bores and the space between the jaws on the imported mesh. A 74 mm pin runs through 84 mm bores with 176 mm between jaw faces. The four mounting bolts share the pin finish. Machined normal, roughness and metallic maps break up highlights on exposed steel, with a smoother finish for cutting edges. The first material check caught an old import and passed after a fresh import. Construction access, pallet pushing, re-entry and the 86-vehicle high beam scenario passed.

![Original, revision and OpenCV difference for six views](../verification/dozer-drawbar.jpg)

Linux AMD integrated graphics, Godot NG 26443087b Forward+, 960 × 760. Fixed 33° cameras and matching track steps. The final two angles use a second light direction. Silhouette IoU against the previous mesh was 0.9995 from the side and 1.0 elsewhere using a five-level tolerance against the uniform background. The rear close-ups show the cleared opening and projecting pin shoulder. This comparison checks unintended changes, not accuracy against a photograph.

All six draw counts stayed unchanged. Buffer use increased from 4,726,632 to 4,786,512 bytes. For a separate animated comparison, discard one warm-up pair and alternate ABBA BAAB, then invert the order in a fresh process. Each block settles for 12 frames and measures 60. Median block times in ms/frame were 5.86 → 5.55 and 5.72 → 5.43 from behind, 5.97 → 5.90 and 8.25 → 7.57 from the front quarter. The first run overlapped the tail of headless tests. These isolated results do not establish gameplay FPS or Windows performance.

Detail rises to 77 and material response to 63 for a provisional **63/100**. The boxy cab, uniform enamel wear and simplified glazing still limit realism.

## Asphalt paver hopper

The [tracked paver photographs](https://www.bossmachinery.nl/en/vehicles/asphalt-paver/2463/vogelesuper-1900-3i) guided the contrast between painted wings and exposed feed equipment. The wear distribution is an interpretation. Blender inspection of the procedural source before export and the delivered GLB confirmed four separate liner plates with matching UV layouts. In Godot the upper faces occupy U 0.628–0.872 and V 0.252–0.498.

At import, seed 3407 produces a shared 256 × 256 colour map and a packed roughness and metallic map with mipmaps. Longitudinal scuffs follow the conveyor. The darker edge residue reflects less light than the worn steel in the centre. The teal panels use fine grain normals and roughness with a nonmetallic enamel finish. Both materials are confined to closed solids. The generated maps add about 0.31 MiB to the imported scene.

![Original at left and revised at right, including overhead and low-angle hopper details](../verification/paver-finishes.jpg)

The same wear pattern repeats on all four plates and the wing rims still need a more convincing rolled profile. Material response rises from 55 to 60 for a provisional **60/100**.

Linux Godot NG 26443087b Compatibility on llvmpipe with eight workers, isolated model at 960 × 760, ABBA BAAB per view, four settling and twelve timed frames per block. Original to final mean ms/frame in picture order was 29.89 to 29.02, 32.72 to 32.50, 55.88 to 52.00, 31.62 to 31.98 and 42.48 to 41.08. Draw and primitive counts matched. These results do not establish gameplay FPS. Back-face culling on the new finishes changed 3, 0, 0, 1 and 2 pixels respectively against the two-sided trial.

The paving job checked the shared liner material, packed channels, mipmaps, centre and rim response and wing enamel. It completed 25 m, both roller passes and save restoration. The graphical track transform test also passed.

## Paving instructions

The world marker started inside the paver canopy at a height of 2.1 m and displayed the entire translated instruction on one line. The exterior marker now wraps above the canopy at 4.65 m with fixed screen sizing at a given field of view. The arrival ring stays on the ground. The floating instruction can leave the frame when inspecting the hopper close up. The upper-left HUD still carries the task.

![Cropped chase views for both stages in German, English, Spanish, Finnish, French, Norwegian Bokmål and Swedish](../verification/paving-prompts.jpg)

Linux Godot NG 26443087b Compatibility at 960 × 760. The second column stages the roller prompt by advancing the laid length to 25 m and moving the camera and vehicle to the next marker. Both instructions fit above the canopy in all seven languages. Switching the marker to the bus restored world sizing, 0.012 pixel size, 500 width, wrapping off and 2.1 m height. The separate paving job test drove the route, checked both instructions and verified the cockpit and checkpoint behaviour.

## Tipper wipers

The [2012 tipper front quarter](https://msmcommercials.com/products/2012-scania-r440-8x4-tipper) informed the paired dark wipers low on the windscreen. [Three game views](../verification/tipper-wipers.jpg) show the player truck’s parked blades at left and full sweep at right. The captures use the precipitation input to the wiper controller in daylight with clear visibility.

The delivered pane differs from the analytic Blender profile. At selection, sample 33 positions for each of seven points per blade against the actual pane. Six rubber sections follow that curvature. Interpolate the samples during precipitation, then park the arms and skip dry updates. This adds 16 mesh instances to the selected tipper. Traffic and unselected trucks are unchanged. No frame rate gain is claimed.

The first four-section trial intersected the glass. On pinned Godot NG 26443087b the final tests/tipper_wipers.gd sampled triangle vertices and centres in 129 poses. All blade samples stayed over the glass with no sampled penetration. Each section had a sample within 5 mm of the pane. Both arms and blades swept and returned to rest. The tipper gallery drive passed. Detail rises from 65 to 70. The flat cab and different axle configuration still limit reference likeness and the minimum to 55/100.

## Tipper cab corners

The [three-axle 6×4 tipper](https://www.ceneo.pl/139807741) provides a closer wheel layout than the four-axle reference. Its cab front has deeper layered corners beside the grille. [In-game comparison](../verification/tipper-corners.jpg) shows the original flat strip on the left and the folded panels on the right. The inner edge seats in the lower shell, leaving a slot behind the curved outer lip. The rectangular lamp housings and simple bumper still differ considerably. With the more representative axle layout and the revised corners, provisional likeness moves from 55 to 60 and the minimum to 60/100.

Rebuild with Bob 1.3.1 on PATH and Blender 5.3.1 using `blender -b --factory-startup --python-exit-code 1 -P tools/build_tipper_corner.py`. Bob found two closed components in a single 352-triangle mesh. The isolated Blender source check flagged the separate left piece. Both pieces attach to the same cab. Blender intersection tests found 29 and 31 triangle pairs with the pressed shell and none with other truck parts. Mounted source and reimported GLB checks passed with two and three split-vertex or ground warnings respectively. Reviewed wire and random-color views of both.

Godot NG 26443087b passed construction_grille, tipper_headlamp_optics and the tipper gallery drive. Both corners share one mesh and use the shell finish. The isolated Linux llvmpipe trial at 960 × 760 with directional shadows added two to four draws across five views. Mean milliseconds changed from 50.43 to 51.73 head-on, 33.40 to 35.71 at the front corner, 28.88 to 29.24 on approach, 18.39 to 17.99 side-on and 20.04 to 19.00 distant. No speedup established. The final city run verified the shared mesh attachment after fixing a scene ownership warning.

## Tipper headlamp housings

The [P-series housing](https://www.swedishtruckpartsshop.co.uk/s9558-headlamp-housing-rh-p-series-1214-p.asp) and [CF fog lamp frame](https://lamiro24.com/en/spare-parts-for-daf-cf-trucks-spares-body-parts-accessories/6047-daf-cf-2006-rh-fog-lamp-frame-1650261-1660612-1683724.html) are component references. The game keeps its own vertical twin-round layout. [Isolated comparison](../verification/tipper-pods.jpg) shows the former rectangular housings at left and the tapered profile at right. The upper shoulders still show facets close up. Keep the 60/100 minimum.

Run `blender -b --factory-startup --python-exit-code 1 -P tools/build_tipper_lamp.py` with Bob 1.3.1 on PATH. The shared housing uses 428 triangles per side instead of 832. Blender 5.3.1 game QA returned zero errors and three source and two delivery warnings including n-gons, split vertices and placement above ground. Reviewed wire and random-color views of both. The first design showed triangular shading across the face. The revised mesh uses flat front normals and 4 mm deeper wells. Both reimported housings intersected only the cab and retaining rims. The former housings also intersected the reflector backs.

Pinned Godot NG 26443087b passed tipper_headlamp_optics with 32 aperture rays per lens radius and both truck lighting cycles. The tipper gallery drive passed. The replacement is fitted to the tipper chassis only. The original GLB remains unchanged.

Linux Compatibility llvmpipe, eight workers at 960 × 760 with directional shadows. Both trucks used the same grille and deflectors. Each of eight blocks settled four frames and timed twelve. Compare ABBA BAAB and BAAB ABBA. Mean milliseconds follow.

| View | Old | New | Old reversed | New reversed | Draws saved |
|---|---:|---:|---:|---:|---:|
| Lens | 42.05 | 42.80 | 52.97 | 44.60 | 3 |
| Corner | 33.18 | 36.04 | 27.15 | 29.21 | 4 |
| Approach | 39.50 | 40.52 | 31.56 | 31.15 | 7 |
| Side | 36.88 | 36.98 | 31.91 | 29.95 | 4 |
| Distant | 58.88 | 60.42 | 58.20 | 59.21 | 6 |

The corner and distant views were slower in both orders. The other three changed direction. Retain the visual and clearance correction without claiming an FPS improvement.

## Tipper cab access steps

The [door step insert](https://www.lojadr3.com.br/estribo-porta-scania-ntg-p-medio-2648023-cl543-original/p/16551) informed the dark perforated surface over a metal carrier. The [folding grille step](https://www.truckinwithkermie.com/blog/scania-p-280-ignore-consider-shortlist-or-buy) serves maintenance access. It would need a separate hinge and clearance check. The front bumper remains unchanged.

[Step comparison](../verification/tipper-treads.jpg) shows four strips per step on the left and one perforated insert on the right. The original upper strips extended 70 mm into the carrier width. The new inner edges clear it by 23 mm on the upper step and 53 mm on the lower step. The insert overlaps the deck by 2.5 mm. Keep the overall rating at 60/100.

Build with Bob 1.3.1 on PATH and Blender 5.3.1 using `blender -b --factory-startup --python-exit-code 1 -P tools/build_tipper_tread.py`. The initial ten-opening design cost 420 triangles per insert. The delivered eight-opening design uses 268. Across four steps this replaces 1,728 triangles with 1,072. Blender game checks found no errors, one source warning and two delivery warnings for vertical placement and split vertices. Wire and random-color views showed all eight openings. Intersection tests on the reimported mesh found only the matching deck at each mount. Both front tyres cleared all four pads at every degree from −33 to +33.

Pinned Godot NG 26443087b passed tipper_delivery including four deck fit checks, steering, saving, reopening and a single delivery reward. Linux Compatibility llvmpipe with eight workers, directional shadows and 960 × 760 compared the same two trucks with the previous and revised grips. Each block settled four frames and timed twelve. Run A used ABBA BAAB. Run B reversed the order and used low side light except in the fourth view. Compare times within each run only.

| View | A old → new ms | B old → new ms | Draws saved A / B |
|---|---:|---:|---:|
| Side | 19.85 → 19.52 | 35.85 → 35.94 | 24 / 60 |
| Rear quarter | 19.85 → 20.70 | 21.37 → 20.91 | 24 / 24 |
| Front quarter | 33.19 → 32.59 | 47.63 → 47.11 | 24 / 60 |
| Wide | 34.20 → 37.38 | 32.58 → 32.95 | 48 / 48 |
| Distant | 22.09 → 20.45 | 40.21 → 39.98 | 24 / 48 |

The wide view was slower in both runs. Distant primitives rose by 416 and 832 despite the lower full-detail count. No consistent FPS gain.

## Closed cab glass

[In-game views before and after](../verification/construction-glass.jpg). Use the [hooklift reference](https://www.degrootetrucks.com/en/trucks/hooklift-system/scania-p420-6x2-24050596) to compare visibility through door and front glass. Both trucks have separate inward and outward surfaces like the tipper. Cull the far face while preserving the original 0.24 opacity. The ladder truck has different panes. The hooklift still needs cab detailing and remains at 55.

The sheet shows hooklift cockpit and exterior, then recovery chase and exterior. The camera far plane was shortened to 45 m. The recovery camera remained in chase view, so its third row does not verify the playable interior. The construction seating scenario now checks the near face from both sides of all three panes on each of four truck instances. Both driver profiles, heavy recovery seals, hooklift drive and tipper wipers passed.

Linux Godot NG 26443087b Compatibility, eight llvmpipe workers at 900 × 720. Isolated imported trucks, moving camera, four settling and twelve measured frames per block. Toggle culling only. Each cell gives mean ms for 48 frames per variant. Both runs retained 117, 17, 157 and 11 draw calls respectively. These close-ups do not establish city-wide FPS. Other checks overlapped some measurements.

| Order | Hooklift side | Hooklift inside | Recovery side | Recovery inside |
| --- | --- | --- | --- | --- |
| ABBA BAAB | 46.40 → 34.93 | 28.00 → 18.89 | 57.01 → 46.83 | 28.97 → 19.89 |
| BAAB ABBA, reversed views | 53.20 → 41.56 | 30.05 → 20.88 | 52.22 → 45.88 | 27.44 → 19.47 |

## Hooklift outer tyres

[Six inspection views](../verification/hooklift-outer-tyres.jpg) of the imported truck with wheel hardware. The six outer casings have outward winding and matched edge counts in both directions. The four inside twins, wheel inserts, cables and seals retain their previous finishes. The hooklift driving scenario checks the six closed surfaces and their active culling mode. The shared closure check also passed on the armoured vehicle. Construction seating passed for both drivers.

Pinned Godot NG 26443087b on Linux Compatibility with llvmpipe, directional shadows and small camera movements. Each view alternated original and revised rendering in ABBA BAAB order with four warmup frames per block. The second pass reversed the order and doubled the measured frames from 12 to 24. Values are median block times in ms per frame.

| View | Original | Revised | Original reversed order | Revised reversed order |
|---|---:|---:|---:|---:|
| Rear | 48.71 | 44.98 | 42.13 | 41.74 |
| Low rear | 42.87 | 52.36 | 57.97 | 56.56 |
| Side | 39.27 | 37.91 | 46.97 | 52.11 |
| Front | 56.25 | 50.61 | 47.74 | 43.41 |
| Rear wheels | 59.71 | 49.33 | 52.92 | 45.94 |
| Front wheel | 35.49 | 31.62 | 31.99 | 27.71 |

All twelve pairs matched pixel for pixel. Both wheel close-ups improved consistently. Low rear and side changed direction between passes. These isolated results cannot establish city FPS or Windows performance. The material score stays unchanged.

[In-game comparison](../verification/hooklift-yard-tyres.jpg) with the original on the left. Both wide views matched exactly. Each wheel close-up changed one pixel.

## High cab hooklift enamel

[Day and night comparison](../verification/hooklift-enamel.jpg), original left, revision right. The [blue 6×2 hooklift photograph](https://www.trucksnl.com/de/scania-p-360-6x2-palfinger-abroll-tipper-steering-axle-8266161-vd) shows broad highlights on the painted cab and darker exposed running gear. Use it for finish and contrast only. The game retains its own blue and orange livery. Eight sealed panels share a dielectric finish with mapped roughness and fine normal variation. The door now shows subtle grain and the roof highlight spreads across the curve. The mesh check covers both edge directions on every panel.

Raise road ID 59 materials from 55 to 60. The door still lacks a distinct lower seam and the chassis finish remains uniform. Raise integration from 55 to 65 based on both seated drivers, yard exit, steering, obstacle clearance, two deliveries, failed-write recovery, saved receipts and a loaded restart with a single payout. Overall 60/100. A loaded run through city traffic and wet paint inspection remain open.

All four yard pairs retained draw and primitive counts. An isolated Linux llvmpipe Compatibility check on pinned 26443087b used directional shadows, moving camera, ABBA BAAB, four warmup frames and twelve measured per block. Median ms/frame before and after for rear, low rear, side, front, door and roof were 40.75 → 40.04, 55.68 → 54.45, 28.25 → 27.29, 38.78 → 37.22, 50.17 → 44.08 and 79.65 → 78.90. One pass with concurrent headless tests is a regression screen only. Small differences may be noise.

## Classic saloon trim

The [1976 side photograph and clearance audit](vehicle-dimensions.md#reference-checks) informed the side view. Road 29 keeps the same model rating of 60/100. The orange body and tapering rear window remain recognizable. The bumper projections, track and roof dimensions still need work.

The player car now draws 74 cowl slots, grille pieces, quarter vents and side strips in four surfaces grouped by material. This uses the existing local-space mesh builder after rigging. Original nodes remain available with their render layers cleared. The gallery drive verifies triangle totals per finish and checks steering, wheels, wipers, lamps, pedals and headroom.

### Fixed views

Godot NG 26443087b on Linux Compatibility with Mesa llvmpipe, eight workers, 960 × 760, seed 74. Select Classic saloon, pause simulation and hide the UI. Set vertical FOV to 46 degrees and clip distances to 0.03 and 18 m. Aim 0.78 m above the vehicle origin. Compare original layers restored and batch hidden (A) with the grouped parts (B). The first run used the merge helper directly, the repeat used the installed player path. Sample BAAB ABBA then ABBA BAAB, five settling frames and twelve timed frames per block.

| Camera offset (m) | Draws A → B, repeat | Median ms A → B | Repeat ms A → B |
| --- | ---: | ---: | ---: |
| Front (0, 1, −4) | 1098 → 958 | 112.8 → 94.9 | 141.7 → 155.2 |
| Quarter (−3.3, 1.5, −4.5) | 1152 → 1012 | 122.5 → 117.7 | 136.6 → 114.2 |
| Rear (0, 1.8, 7.3) | 1113 → 973 | 113.4 → 108.3 | 101.6 → 105.0 |

The quarter view improved twice. Timing varied elsewhere under concurrent CPU load. No general FPS gain or Windows result is established. The three timed views each saved 140 draws, with 396 to 3704 more primitives as grouped parts change distance levels together. A tightly cropped front view added 19,024 primitives and saved 147 draws. Check hardware performance before extending this to more cars.

Also inspected the side, rear quarter and close windscreen under changed sunlight. Across all six views OpenCV found at most 24 pixels per pair with an absolute channel change above 10 in either run. No visible trim gaps or duplicate reflections appeared.
