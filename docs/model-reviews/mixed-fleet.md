# Gallery slots 12 and 14–20

The [snowmobile through convertible](../verification/mixed-fleet-0.jpg) and [moped through cruiser](../verification/mixed-fleet-1.jpg) sheets show road IDs in daylight. The track coupe row shows the fault before repair. The snowmobile is staged on the same road to inspect its running gear. This gives no snow contact evidence.

| Road ID | Reference | Findings |
| --- | --- | --- |
| 11 | [Snowmobiles](<https://commons.wikimedia.org/wiki/File%3ASnowmobiles_on_Svalbard.jpg>) | Springs and track rollers read well, but the cowl is a large uninterrupted blue surface. The upright rider lacks a helmet and the feet need a closer running board check. |
| 13 | [White track coupe](<https://commons.wikimedia.org/wiki/File%3A2008_white_Porsche_997_GT3_RS.jpg>) | Strong wing, red wheels, recessed ducts and contrasting graphics. Model year differs. The white panels lose separation in direct light. The four detached indicators required new mounts. |
| 14 | [Freezer van](<https://commons.wikimedia.org/wiki/File%3AHemglass_september_2016_bild_2.jpg>) | The blue panels, speakers and menu communicate its role. The grille and front lamps project beyond the flat bonnet and the cab transitions are abrupt. |
| 15 | [Compact convertible](<https://commons.wikimedia.org/wiki/File%3AMini_F57_LCI_Convertible_Cooper_S_Pepper_White_%2813%29.jpg>) | Short stance, circular front lamps and bright surrounds. The rear upper edge looks thin with little folded fabric. The reference shows the roof raised. |
| 16 | [Step-through moped](<https://commons.wikimedia.org/wiki/File%3AHFH808N_1975_Puch_MV50_Moped.jpg>) | Well separated spokes, engine and luggage rack. Rider elbows look stiff and the helmet lacks trim. The reference has different storage equipment. |
| 17 | [Horned monster truck](<https://commons.wikimedia.org/wiki/File%3AEl_Toro_Loco_Monster_Truck_2026.jpg>) | Suspension, side art and chevron tyres give a strong silhouette. Horns and arches look thin and the rubber has little colour variation. |
| 18 | [Converted pickup](<https://commons.wikimedia.org/wiki/File%3AVolvo_740_A-traktor.jpg>) | Credible bed and warning triangle. The cab rear remains long. See the [revised panel fit and paint](#a-tractor-bodywork). |
| 19 | [Cruiser](<https://commons.wikimedia.org/wiki/File%3ACadillac_Series_62_Convertible%2C_1960_%286980080238%29.jpg>) and [fin detail](<https://commons.wikimedia.org/wiki/File%3A1960_Cadillac_Convertible.jpg>) | Recognisable long body and paired lights. The game car has slab sides, a thin canopy and little definition between fins and tail panel. |

## Coupe indicator correction

The general bounds included the wing and put the signals outside the nose and tail. The model now uses the local slopes of the moulded apron and smoked rear housing. The gallery test selects each side and tests nine points per housing against the corresponding imported triangles. The Linux gallery run passed all 77 road selections and three special launches.

[Corrected daylight views](../verification/coupe-indicators.jpg) show the right signal active. The bright patch inside the near front duct needs a separate inspection.

## Snowmobile rider revision

The [visor reference](<https://commons.wikimedia.org/wiki/File%3AFixing_the_helmet.jpg>) informed the dark shell and curved screen. The [rider reference](<https://commons.wikimedia.org/wiki/File%3ASnowmobileSkippingCloseupAugust2009WatercrossAtUnion.jpg>) shows the helmet in use. These are visual references only. The game reuses the moped shell with a blue finish and adds a 48-triangle visor on first selection. The wardrobe suppresses ordinary headwear while riding.

[Axel and Alma in the city](../verification/snowmobile-riders.jpg) use the same knee and boot targets in vehicle coordinates. An earlier low knee position let the side panel cut through the trousers despite valid boot and hand positions. The final boot centres are 50 mm farther forward and 31 mm farther out than in the original pose.

The Linux gallery test checks crown clearance and visor visibility after returning from the cockpit. Both boots must overlap a traction bar and reach its height within 5 mm. Both palms must be within 5 mm of the grip targets. The integration estimate rises to 60. The overall estimate stays at 45 because the large blue cowl still has little surface variation. Snow, night and optional private avatars need separate checks.

## Classic cruiser revision

The existing paired bullet lamps are closer to the [1959 rear assembly](<https://commons.wikimedia.org/wiki/File%3A1959_Cadillac_Series_63_Coupe_deVille_%2830783335997%29.jpg>) than the earlier 1960 comparison. The [fin close-up](<https://commons.wikimedia.org/wiki/File%3ACadillac1001.jpg>) shows the tapered surrounds and the way the tip projects behind the lights. The game car remains a generic hardtop. [Matched Godot views](../verification/cruiser-rear.jpg) show the original on the left and the revised geometry before export batching on the right.

The rear now has swept tips, longer lamp surrounds, a folded metal centre panel, and recessed round bumper ends. The handle mounts reach the doors. The Blender game profile passed with warnings including unused slots and wheel n-gons. Both trial and final exports were reimported. Combining fixed trim reduced mesh objects from 163 in the trial to 147 in the final export, compared with 155 originally. All 147 have UVs and no triangle measured below 1e-12 square metres. Geometry grew from 41,262 to 44,324 triangles. Four matched Compatibility views differed by less than 0.004 mean absolute levels per RGB channel on a 0–255 scale after batching. Frame rate impact remains unmeasured.

Provisional likeness rises to 60, shape and detail to 65. The roof remains thin and the flat enamel keeps the overall score at 45. The gallery test checks all four brake lenses against the active brake material.

## Snowmobile fairing

The [Sidewinder trail reference](https://www.yamahamotorsports.com/models/sidewinder-l-tx-gt-eps-24) shows how contrasting side graphics and dark inlets break up a large molded panel. The game keeps its cobalt color and uses an original tapered stripe and graphite vent pattern. The shader varies roughness and suppresses clearcoat over the grille. Both sides use the same local coordinates. No new mesh or decal pass.

[Matched views](../verification/snowmobile-fairing-20261228.jpg) show the original on the left and revised finish on the right. The upper pair uses Axel on dry ground, the lower pair Alma with the ground snow uniform set to one. The vent slats remain visible in shade. The side profile still shows a hard crease in the shoulder and the inlet has no physical depth. Material response rises from 45 to 50. Modeled detail stays at 55.

The targeted vehicle_gallery_drive test selected Snowmobile, checked both parked and player finishes, drove, steered, braked and reversed. The static visual comparison does not establish snow traction or moving highlight quality.

Linux Godot NG 26443087b, Compatibility, llvmpipe with eight workers at 960 × 760. The city was paused for the comparison. A restored the previous clearcoat material on the player fairing. B used the revised shader. The two fresh profiles used ABBA and BAAB. Each block settled for three frames and measured eight consecutive frames. Values are mean milliseconds per frame, with 32 measured frames per finish per view across both runs.

| View | ABBA A | ABBA B | BAAB A | BAAB B | Draws A and B |
| --- | ---: | ---: | ---: | ---: | ---: |
| Dry quarter | 55.85 | 52.26 | 53.82 | 55.43 | 3192 |
| Dry side | 47.89 | 44.54 | 49.18 | 45.08 | 1468 |
| Snow quarter | 53.37 | 52.21 | 54.07 | 52.88 | 3202 |
| Snow side | 47.87 | 44.21 | 48.12 | 44.74 | 1477 |

Both side views and the snowy quarter were faster in both orders. The dry quarter reversed direction. These short software-rendered samples cannot establish a general GPU or Windows speedup.

## Enamel and whitewalls

The [1959 front quarter](<https://commons.wikimedia.org/wiki/File%3A1959_Cadillac_Series_63_Coupe_deVille_%2826326647690%29.jpg>) and [rear quarter](<https://commons.wikimedia.org/wiki/File%3A1959_Cadillac_Series_6300_Coupe_deVille_%2824191431072%29.jpg>) show pale sidewalls and bright reflective trim. The game retains seafoam paint and five-spoke rims. Both enamel finishes are now dielectric. The trim reflects the sky more sharply while the wheel faces keep a satin finish. The white band shares the tyre mesh. Its width is estimated. The slab sides and opaque studio glass still limit realism. Provisional material score rises from 45 to 55, setting overall quality at **55/100**.

![Previous left and revised right under the same procedural sky](../verification/cruiser-enamel.jpg)

Blender 5.3.1 game profile passed with warnings including unused body slots and n-gons. The GLB grew from 44,324 to 45,092 triangles. Joining each set of spokes to its own rim and grouping grille blades reduced studio draws from 148 to 128 in every view. The wheel test checks four quarter turns and relative rim transforms. The traffic regression passed 6,720 checks.

Linux Godot NG 26443087b Compatibility, eight llvmpipe workers, uncapped 960 × 760, isolated GLBs in ABBA order. Each block settled for ten frames before timing thirty. The final comparison used separate immutable inputs after discarding a run in which the baseline file changed. Side timing improved in both orders. Rear quarter timing regressed in both. The other views were mixed. City and Windows performance remain unverified.

| View | Original ms/frame A1, A2 | Revised ms/frame B1, B2 |
|---|---|---|
| Front quarter | 8.53, 7.89 | 7.15, 8.59 |
| Side | 8.58, 6.95 | 5.94, 6.41 |
| Tail | 11.14, 9.70 | 11.26, 10.53 |
| Rear quarter | 8.73, 8.27 | 10.21, 10.61 |

The full GLB reimport exposed 192 collapsed UV triangles per tyre after the inset. Unwrapping the finished tyres corrected them. Full Blender game checks passed on 163 editable meshes and 123 reimported meshes. Four matched Godot views differed by less than 0.002 mean absolute levels per RGB channel on a 0–255 scale. Shared UVs on joined alloy parts remain unsuitable for unique baked wear.

## Snowmobile tread

[Three track views](../verification/snowmobile-tread.jpg), original on the left. The [trail track reference](https://snowmobiletrackwarehouse.com/products/9968h144) informed a segmented rubber pattern. Each crossbar now has a raised centre block and swept shoulders with tapered tips. The three-block layout and dimensions are artistic choices. The matte compound replaces the reflective grey finish. Raise detail from 55 to 60 and material response from 50 to 55. Overall provisional 55. Roller faces remain plain and tread edges look sharp up close.

The [runtime belt](../../vehicles/bulldozer_tracks.gd) uses 36 triangles per repeating shoe instead of 188. Player and parked sleds share geometry with independent transforms. The original GLB remains unchanged. The gallery test passed the parked and moving checks, rider fit, steering, forward travel and reverse. Headless rendering returned identity transforms, so run [the clearance test](../../tests/snowmobile_tread.gd) with graphics enabled. An early tip crossed the ground by 0.19 mm near the front curve. Shortening the tips by 1 mm passed 4,096 sampled positions with zero permitted penetration. The test checks the model ground plane and radial belt envelope. Snow traction and collision behavior are unchanged.

Godot NG 26443087b on Linux llvmpipe with shadows, isolated moving camera, ABBA BAAB, 144 measured frames per variant per view. The moving belt advanced 41 mm per frame. Times include the belt update. These results cover the isolated model only.

| View | Mean ms before → after | p95 ms before → after | Final frame draws |
| --- | --- | --- | --- |
| Moving 1.6 m | 40.66 → 38.95 | 43.13 → 41.00 | 132 → 132 |
| Moving 6 m | 14.65 → 13.45 | 15.44 → 14.11 | 298 → 298 |
| Parked 3 m | 26.14 → 24.91 | 28.03 → 26.84 | 330 → 236 |
| Parked 14 m | 8.29 → 7.99 | 8.86 → 8.63 | 392 → 298 |


## Ice cream van front

The [freezer van photograph](<https://commons.wikimedia.org/wiki/File%3AHemglass_september_2016_bild_2.jpg>) shows a tapered dark grille with two crossbars, swept lamps and a bumper ahead of the grille. [Matched captures](../verification/ice-cream-front.jpg) show the original on the left and the revision on the right. The slide-out window, roof equipment and branding differ from the photograph. The bumper still lacks lower intake detail. The reflector facets and simplified blue bodywork are visible at close range.

The [front trim](../../scripts/freezer_van_front.gd) follows the exported cab triangles. The GLB is unchanged. The old grille frame reached 3.094 m along local Z against the bumper at 3.055 m. The new trim sits behind the bumper. The gallery test checks every distinct trim vertex against the bonnet from 15 mm below to 47 mm above its surface, on both active and parked vans. This checks vertices only. The new projector lenses provide beam positions and follow the day/night switch. Two independent front indicators replace the combined prototype that failed the left/right check. Three customer orders, payouts, chime, snowman service and replay passed.

The revised front uses seven shared meshes in place of 41 separate pieces. The isolated model falls from 142,460 to 135,265 triangles. The updated provisional ratings are 65 for silhouette, 70 for detail, 75 for colour, 55 for material response, 65 for likeness and 75 for integration. The grille and reflector finishes improve separation between surfaces. A fully modelled reflector bowl, lens texture and bumper treatment remain outstanding.

### Isolated van measurements

Godot NG 26443087b on Linux llvmpipe Compatibility, 960 × 760 captures with directional shadows. The camera moves sideways. ABBA BAAB, six warm-up frames then 36 measured per block, 144 measured frames per variant per view. The baseline uses the imported van, the revision adds the front fitting. These figures exclude the active driver, gameplay lights and city. They do not establish Windows or GPU performance.

| View | Mean ms | p95 ms | Final draws |
| --- | --- | --- | --- |
| Front | 45.18 → 43.49 | 49.80 → 48.05 | 1134 → 1066 |
| Oblique | 23.52 → 19.24 | 25.94 → 20.70 | 247 → 179 |
| Whole van | 38.27 → 35.66 | 41.60 → 38.69 | 1614 → 1512 |
| Dim lamp close-up | 35.52 → 31.84 | 37.82 → 34.57 | 548 → 480 |

An earlier pass with default material priority regressed front mean time from 41.76 to 43.71 ms. The final Compatibility version draws opaque trim ahead of the cab.

[Active city views by day and night](../verification/ice-cream-city.jpg) show the assembled van with the grille behind the bumper. The projector emission multiplier changed from 0 to 3. The camera and sun direction were fixed for the check.

## Snowmobile rollers

[GoSnow's bogie wheel photograph](https://www.gosnow.se/snoskoter/guide-boggiehjul) shows five broad spokes, a dark rim and a metal centre. The [Bob 1.3.1 model](../../tools/snowmobile_bogie.pipe) uses tapered webs, chamfered shoulders and the original separate axle caps. Rebuild with `bob eval --out vehicles/snowmobile_bogie.glb tools/snowmobile_bogie.pipe`. All eight rollers share one mesh across parked and driven sleds. Each replaces 760 triangles of tyre and solid disc with 612. The rails now meet the hubs from behind the spokes. Increasing radius from 163 to 169 mm leaves 1 mm nominal clearance on the straight belt and over 0.17 mm at the narrowest end chord.

[Original and revised rollers above, city views below](../verification/snowmobile-rollers.jpg). The graphical test passed 4,096 belt positions, the radial envelope and five spoke openings. Vehicle gallery driving passed for Snowmobile with eight rolling pivots and shared parked geometry. The straight rails and uniform graphite finish remain simplified. Keep the overall rating at 55.

Isolated Godot NG 26443087b on Linux llvmpipe Compatibility at 960 × 760 with shadows. Sweep the camera 32 mm per frame, ABBA BAAB with four settling and 24 timed frames per block, 96 per variant per view. Moving runs advance the tread 41 mm per frame. The first run overlapped other checks and showed a parked 3 m regression from 51.37 to 53.02 ms. The repeat below ran without concurrent project tests. These are model timings only.

| View | Mean ms before → after | p95 ms before → after | Final draws |
| --- | ---: | ---: | ---: |
| Moving 1.35 m lateral | 59.39 → 49.15 | 67.93 → 54.72 | 184 → 168 |
| Moving 6 m lateral | 20.71 → 18.20 | 25.08 → 23.52 | 425 → 401 |
| Parked 3 m lateral | 35.85 → 30.55 | 42.26 → 35.06 | 318 → 302 |
| Parked 14 m lateral | 12.16 → 11.72 | 15.38 → 14.23 | 447 → 423 |

## Small convertible soft top

The raised-roof reference in row 15 does not show how the fabric sits when open. The [Auto Bild rear view](https://www.autobild.de/artikel/mini-cooper-cabrio-gebrauchtwagen-test-22806231.html) supplied a search preview describing a black fabric top folded behind the passengers. The folds and dimensions are an interpretation. The game car retains its silver paint, four seats and registration.

The previous model used four rolls, pale upholstery strips and a separate flag motif. The strips overhung the shorter rear rolls. The replacement uses a single closed canvas shell with two continuous returns, a bowed top and compressed corners. The lower surface follows the boot curvature. A Blender triangle intersection check found contact with the rear bulkhead and boot lid, clear of the seats, door caps and weather seals. The first prototype intersected both door caps and seals and buried the lower fold.

Build with Bob 1.3.1 on PATH and Blender 5.3.1 using `blender -b --factory-startup --python-exit-code 1 -P tools/build_mini_cabriolet.py`. The [loft](../../tools/convertible_roof.pipe) has 13 sections. The Blender game audit passed 388 source meshes and 47 exported meshes. The roof has two source end caps with more than four sides and 177 duplicate vertex positions in the reimported GLB. The source has one closed island and the export has 620 roof triangles with no degenerates. The whole car went from 223,844 to 222,616 triangles. The unchanged mesh groups retained their vertex positions.

![Left shows the old rolls and right shows the folded canvas](../verification/convertible-folds.jpg)

The original cloth had no weave maps. A triplanar test increased mean frame times in all three views. The final material uses the roof UVs for a woven normal and fine roughness texture. The material score rises from 55 to 60. The corners still need more irregular compression. See the [subsequent edge binding review](#convertible-roof-binding).

Linux Godot NG 26443087b Compatibility on llvmpipe at 960 × 760. The paused game swapped only the roof, flag and upholstery groups in ABBA BAAB order. Each block used four settling and ten measured frames. These are 40 samples per variant per view. The whole car view slowed down despite two fewer draw calls. The comparison does not establish a gameplay speedup.

| View | Original mean ms | Revised mean ms | Draws before → after |
|---|---:|---:|---|
| Rear quarter | 103.96 | 100.08 | 1295 → 1292 |
| Low across boot | 99.48 | 97.03 | 1558 → 1556 |
| Whole car | 85.29 | 91.47 | 908 → 906 |

The [rear-quarter menu capture](../verification/convertible-city.png) changed only tile 15. The gallery drive checked the new canvas on the playable and parked models and passed starting, steering, braking and reversing.

## Convertible roof binding

[Robbins' guide to top bindings](https://robbinsautotop.com/bindings) describes matching cloth tape on the exposed edges. The [open-car brochure view](https://live.minicdn.ca/Public/pdf/MINI_F57_CA_EN.pdf#page=4) provides a silhouette reference. A [rear photograph](https://commons.wikimedia.org/wiki/File:The_rearview_of_BMW_MINI_COOPER_S_CONVERTIBLE_%28F57%29.jpg) shows the roof raised. The two rows of thread and the stitch spacing are design choices for the game.

Bob 1.3.1 evaluated the [folded shell](../../tools/convertible_roof.pipe) as watertight. The new [importer](../../tools/convertible_import.gd) follows the outer 713–744 mm sections with a mipmapped 16 × 128 tape pattern. The second UV set uses an 8 mm repeat along the car's length. Stitches stretch around steep returns. The existing normal and roughness maps keep their original UV channel. This adds texture sampling without a new geometry pass.

The first version changed position encoding and lost the roof shadow on the boot. Restoring compressed attributes brought the shadow back. Comparing the 47 imported meshes with c2fb8b2a showed identical transforms, full-detail indices, reduced indices and shadow geometry. Repacking the roof changed vertex positions by at most 0.025 mm, with small rounding differences in normals, tangents and weave UVs. The roof retains 620 triangles and four reduced levels of 310, 154, 76 and 52 triangles. The gallery drive checked both the parked and driven roof, including compression, shadow mesh, weave, binding and fit.

![Original and bound roof, rear and close views with the driving camera crop below](../verification/convertible-binding.jpg)

### Driving distance

Use the [station replay](../test-reviews/sedan-station-route.md#controlled-replay) with road ID 15 and segments ending at 250 and 310. The first experiment reduced the original roof's detail bias from 1 to 0.35. All six captures differed by 657–717 pixels, including 98–103 pixels with a channel change over 10 and peaks up to 198/255. Keep the original bias. The second experiment swaps only the plain and bound canvas meshes, reversing the sequence in a fresh process. See the [measured blocks](../test-reviews/convertible-binding.csv). Each arrow reads plain → bound.

| Order | End step | Mean wall ms | Median block ms | Mean GPU ms | Mean draws |
| --- | ---: | ---: | ---: | ---: | ---: |
| Forward | 250 | 33.635 → 31.922 | 35.115 → 31.363 | 22.384 → 20.989 | 9,708.3 → 9,710.6 |
| Forward | 310 | 34.149 → 32.124 | 34.254 → 32.019 | 18.443 → 19.616 | 8,616.8 → 8,620.1 |
| Forward | all | 33.892 → 32.023 | 34.754 → 32.019 | 20.414 → 20.303 | 9,162.6 → 9,165.3 |
| Reverse | 250 | 29.859 → 27.046 | 31.690 → 26.541 | 16.136 → 15.169 | 9,710.6 → 9,708.3 |
| Reverse | 310 | 30.203 → 29.036 | 31.646 → 29.362 | 14.517 → 14.472 | 8,620.1 → 8,616.8 |
| Reverse | all | 30.031 → 28.041 | 31.646 → 27.969 | 15.326 → 14.820 | 9,165.3 → 9,162.6 |
| Both | all | 31.961 → 30.032 | 33.003 → 29.468 | 17.870 → 17.561 | 9,163.9 → 9,163.9 |

Both orders retained focus across 1,024 measured frames in total and matched the original transform digest. The revised mesh was faster in 11 of 16 adjacent comparisons. At matching warmup offsets all changes stayed within the 84 × 14 roof region. The maximum difference per colour channel was 3/255. The isolated whole-car Radeon median was 1.282 → 1.285 ms. The two close corners measured 12.398 → 12.421 and 5.763 → 7.210 ms. Each isolated view retained its draw and primitive counts. The extra sampling has a possible close-up cost. The route figures include unrelated city work and variable system load. Keep the visual change without attributing a general speedup or raising the 60/100 minimum.

## Convertible rear reflectors

The [rear bumper assembly listing](https://globalparts.com.pl/zderzaki-i-wzmocnienia/7380020-STB/mini-f56-f57-zderzak-tylny-cooper-s-kompletny-stratus-blue-niebieski-z5b) gives bumper context. The rib count and spacing follow the game design. The old centre rib reached exactly the lens surface while the outside ribs stood much farther out. Each rib now follows its local elliptical section, projects 1 mm and shortens towards the rim.

![Old left and new right, straight, oblique and whole-car crops](../verification/convertible-reflectors.jpg)

Blender 5.3.1 game checks passed on source and reimported GLB with existing split-vertex and n-gon warnings. Triangle intersection checks found each of the 18 ribs seated in exactly one insert. Only the passive reflector group changed vertex positions. The two inserts and ribs fell from 30,400 to 6,064 triangles and the complete car from 222,616 to 198,280. The GLB shrank from 6,533,116 to 5,937,428 bytes. The gallery test checks all 18 tip positions and the mesh budget on both parked and player models. Steering, braking and reversing passed.

The first export submitted 568 more primitives in the whole-car view because automatic simplification chose a denser level. A sweep of 1.0, 0.65, 0.45, 0.32 and 0.20 selected 0.65 for these inserts alone. This was the only reduced setting with identical straight-on close-up pixels to the revised full-detail version.

Final Linux Godot NG 26443087b Compatibility comparison at 960 × 760 under llvmpipe. The paused city swapped only the reflector group in BAAB ABBA order with four settling and ten measured frames per block, 40 samples per variant per view. Lower geometry counts did not produce a consistent frame-time gain. The overall rating stays at 60.

| View | Original mean ms | Revised mean ms | Draws both | Primitives saved |
|---|---:|---:|---:|---:|
| Straight close | 76.96 | 83.65 | 808 | 18272 |
| Oblique close | 60.21 | 55.85 | 1421 | 9136 |
| Whole car | 62.34 | 66.61 | 741 | 192 |

## Monster truck tyres

Road ID 17 retains the horned truck silhouette from the reference above. The [stadium photograph](https://www.truckstar.nl/win-vier-tickets-voor-monster-jam/) shows dusty chevron crowns against dark grooves. The new vertex colours fade toward the shoulders. The rubber uses local normal and roughness maps instead of triplanar detail. The seat keeps its original material. [Before on the left and after on the right](../verification/monster-tread.jpg). The paint still clips in bright light and the horns look thin. The material score rises from 55 to a provisional 60.

Build with Blender 5.3.1 using `blender -b --factory-startup --python-exit-code 1 -P tools/build_monster_truck.py`. The wheelhouse lips now meet folded liners. Body sections no longer cross over the axles. Reduced bevels keep thin lamps and handles intact. Flat lettering and smaller flame decals sit on the door instead of spanning the open arch. The game audit passed the editable source and reimported GLB with warnings for split vertices, n-gons and deliberately stacked tile UVs. The GLB grew from 2,734,792 to 2,994,060 bytes with the new attributes. Triangle count fell from 104,616 to 81,600.

Pinned Godot NG on Linux llvmpipe Compatibility at 960 × 760 with shadows. Each isolated view used ABBA BAAB against the imported b43e71df mesh with four settling and twelve measured frames per block. The intermediate UV detail pass still cost 48.67 ms against 46.23 ms at the wheel. The final direct normal map reduced cost in all three views. These measurements do not establish city-wide FPS or Windows performance.

| View | Mean ms before → after | Primitives before → after | Draws both |
| --- | --- | --- | --- |
| Front quarter | 25.96 → 22.53 | 214428 → 185340 | 800 |
| Tyre | 46.63 → 44.69 | 260794 → 231940 | 826 |
| Rear quarter | 31.57 → 24.07 | 183836 → 160000 | 655 |

Reversing the block order to BAAB ABBA reproduced the improvement. The same three mean times changed from 28.16 to 24.02 ms, 47.76 to 46.26 ms and 31.50 to 24.14 ms. The tyre test checks that all four imported wheels retain a dark base, varying vertex colours, UVs and direct normal and roughness textures. The monster course passed forward and reverse travel, jumps, twelve checkpoints and saved prize restoration.

The [street capture](../verification/monster-city.png) keeps both horns and the tyres inside the 2:1 crop. Only atlas slot 17 changed. The picture menu test passed starting, steering, braking and reversing.

## A-tractor bodywork

The [white conversion](https://commons.wikimedia.org/wiki/File%3AVolvo_740_A-traktor.jpg) guides the finish. The [red Klaravik conversion](https://www.klaravik.se/auktion/produkt/1242240-a-traktor-volvo-740/) shows how the dark side strip separates the door from the sill. The [paired views](../verification/tractor-bodywork.jpg) show the original on the left and the revision on the right. The [street capture](../verification/tractor-city.png) supplies menu tile 18.

Four upper door seams now follow the shoulder. The locks reach the curved panels, and the rear warning plate sits on a thicker rubber pad. The earlier satin paint used linear RGB (0.57, 0.59, 0.56), zero metallic and 0.36 roughness. The shaded door and roof transition is clearer. That version still clipped the bonnet under direct light. Its material rating was 60/100. See the [subsequent daylight review](#satin-white-in-direct-sun).

Blender game QA found no errors in the rebuilt source or GLB. Split vertices and n-gon warnings remain. Closing and simplifying the bonnet outline leaves 732 triangles in that seam. The GLB drops from 129,478 to 118,218 triangles with the same 523 node names and 38 material names.

Godot NG 26443087b, Linux Compatibility, eight llvmpipe workers, 960 × 760 with directional shadows. Each view alternated original and revised models in ABBA BAAB order. Each block used four warm-up frames and twelve timed frames, giving 48 timed frames per model per view.

| Mean frame time | Original (ms) | Revised (ms) |
| --- | ---: | ---: |
| Front | 27.61 | 26.34 |
| Rear | 24.02 | 24.28 |
| Door | 27.32 | 26.46 |
| Dim front | 28.27 | 27.49 |

Draw counts were unchanged. A separate normal and roughness map trial cost an extra 1.57–3.56 ms across these views, so that version retained scalar parameters. These isolated results cannot establish city driving FPS or Windows performance.

The focused gallery drive passed movement, steering, braking, reverse and imported body checks. Two early exits reported an audio resource leak. Verbose output identified star_pickup.wav playback. The final normal run exited cleanly, but the intermittent shutdown issue remains open. A pixel comparison against the previous atlas confined changes to the 256 × 128 tile at (0, 384).

### Satin white in direct sun

The [white conversion on Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Volvo_740_A-traktor.jpg) shows a pale roof and bonnet with visible transitions into the side panels. The [in-game comparisons](../verification/tractor-satin.jpg) put the previous finish on the left. The revised finish preserves the bonnet crease, the curve above the rear window and the pressed door edge. The factory colour is now sRGB `#9d9f9c` before lighting, with roughness 0.42, specular 0.32 and zero metallic. The menu uses a fresh capture at the same location. Only tile 18 changed in the source atlas. The imported texture matched the source after the configured alpha border fix, and the tile matched the 256 × 128 capture exactly.

The [previous trial](#a-tractor-bodywork) identified a cost for surface maps. A new trial paired the lower reflectance with gentler normals and the standard mip filter. This also cost time in every isolated view. The shipped finish uses scalar parameters. The two timing pairs had separate baseline runs. Both used the same imported car, Linux Godot NG 26443087b, Compatibility, eight llvmpipe workers, 960 × 760, directional shadows and ABBA BAAB BAAB ABBA. Each block settled for four frames and measured twelve with a lateral camera movement of 6 mm per frame. The table shows median block means in milliseconds. Draw and primitive counts matched within each pair.

| View | Original | Mapped trial | Original repeat | Final |
| --- | ---: | ---: | ---: | ---: |
| Front | 69.60 | 77.26 | 69.82 | 65.09 |
| Rear | 58.40 | 65.21 | 72.62 | 73.74 |
| Door | 60.16 | 68.35 | 71.51 | 66.39 |
| Dim front | 81.27 | 90.81 | 92.92 | 95.73 |

Separate city captures at the same resolution counted pixels with all three RGB channels at 255 across the full frame. This includes bright lights and road markings.

| City camera | Before | After |
| --- | ---: | ---: |
| Front | 32,287 | 7,337 |
| Rear | 18,761 | 7,508 |
| Door | 25,561 | 237 |
| Night | 2,513 | 2,499 |

The front and door views improved in the repeat timing run. The rear and dim views slowed down. There is no consistent frame rate improvement or Windows measurement. The yellow star visible through the windscreen is a world marker.

The import comparison against c4f51a98 matched local transforms for 521 mesh nodes, all 530 surface arrays and the native levels of detail. Ten surfaces share the revised finish. Bob reported open boundaries on the separate cab and body material surfaces, so both faces remain visible. Blender checks passed for the source and GLB with existing unused-slot, n-gon and split-vertex warnings. The workshop test checks the parked, player and mud finishes, a blue repaint and unaffected traffic. The gallery test drove, turned, braked and reversed the A-tractor.

Material response rises from 60 to 65 because the shoulder and roof curvature remain legible under direct light. The provisional minimum is **65/100**. The finish is still uniform, some roof highlights clip and the rear of the cab looks long.

## Classic cruiser dashboard

The [1959 Series 62 interior](https://www.automotiverestorations.com/1959-cadillac-series-62-convertible) pairs the dashboard with the upholstery and uses bright trim across the instruments. The game hardtop now uses its own saddle door vinyl on the padded dashboard, leaving the painted lower panel and polished fascia in place. The [comparison sheet](../verification/cruiser-dashboard.jpg) shows original left and revised right. The first row isolates the dial so the wheel cannot hide any graduations. The remaining rows show the running city.

At Godot import, replace 13 bevelled bars ending 1 mm away from the face with one printed scale at a 0.4 mm depth offset. Keep all five major and eight minor marks. The scale uses 26 triangles instead of 2,444 and casts no separate shadows. The full import drops from 45,092 to 42,674 base triangles and from 1,445,159 to 1,346,720 bytes locally. The source GLB and Blender generator are unchanged. The paint workshop test checks the vinyl after a blue repaint on both parked and active cars, the dial gap and the triangle count. The gallery drive and driver clearance checks passed.

On pinned NG 26443087b Linux llvmpipe Compatibility at 960 × 760, restore the original bars and dashboard material in the same paused city car. Alternate ABBA BAAB with three settling and five measured frames per block. The temporary probe reported ownership warnings reparenting the old scene's bars. They were present in the baseline renders. The production gallery drive had no such warnings.

View | Draw calls | Mean ms
--- | --- | ---
Instrument close-up behind wheel | 1,418 → 1,396 | 69.83 → 68.21
Driver | 1,312 → 1,286 | 93.42 → 89.42
Rear bench | 1,480 → 1,455 | 98.68 → 91.73
Front quarter | 4,111 → 4,086 | 84.93 → 84.67

These held views do not establish moving FPS. Material response rises provisionally from 55 to 60, giving an overall 60/100. The instrument still lacks lettering and a moving needle. The flat sides and bright headlamp faces remain visible.

## Ice cream van enamel

The [Swedish freezer van photograph](https://www.svd.se/a/95e3668f-7e83-3ab0-87cc-9edb1600684a/hemglass-i-sverige-far-ny-agare) informed the deeper blue and dark rubber. A dielectric finish softens the bright cyan highlights. The porthole artwork, gaskets and wipers retain their original finishes. Materials rise from 55 to 60, limiting the overall score to 60/100. The follow-up below addresses the diagonal reflections on the hatch faces.

![Original left and revised right under matching lights](../verification/ice-cream-enamel.jpg)

Blender 5.3.1 found positive volumes and no nonmanifold edges after a one-micron weld on the cab, freezer body, six hatches and four tyres in both the editable source and delivered GLB. Only those closed surfaces gained backface culling. Triplanar detail remains because exported hatches lack UVs.

Pinned Godot NG 26443087b on Linux, Compatibility llvmpipe, eight workers at 960 × 760. Original and revised imports with front trim alternated ABBA BAAB per view, four warmup and twelve timed frames per block. Mean milliseconds in image order fell from 40.21 to 34.74, 36.20 to 26.52, 40.20 to 37.09, 65.15 to 56.59 and 45.96 to 39.60. Draw and primitive counts matched. Other tests overlapped part of the run. These isolated software timings do not establish gameplay or Windows performance.

Checked the spawned van in daylight. The filtered vehicle gallery drive passed with hatch and tyre material checks. The continuous ice cream route verified all three customers, payouts and chime.

## Freezer door normals

Following the [side panel reference](https://commons.wikimedia.org/wiki/File%3AHemglass_september_2016_bild_2.jpg), the six flat door faces now shade independently of their curved edges. Rim smoothing had tilted corner normals by about 46 degrees. The stored Blender source uses different topology and already has flat centre faces. The procedural builder now keeps both end caps flat. Only the six regenerated door meshes went into the GLB to avoid unrelated UV and index changes. The other 484 mesh streams match byte for byte. All six sets of triangle positions match before and after.

![Same daylight camera before above and after below](../verification/freezer-door-normals.jpg)

Blender 5.3.1 found six closed positive-volume doors in each asset after welding at one micron. The gallery test now checks both normal directions and rejects tilted rim normals. Driving and all three delivery stops passed. Repeating the five isolated views above gave mean frame times within 0.4 ms of the previous version in every view. No speedup claimed. Keep 60/100 pending work on visible repeating paint grain and the abrupt cab transition.

## Freezer enamel mapping

The [fleet photographs](https://www.mercedes-benz.se/vans/technology/e-mobility/foretag-och-kunder/hemglass.html) informed the continuous light blue finish. Removing the repeating colour layer brightens the panels. The normal and roughness maps now use UVs directly. In the daylight JPEG at x 349–379 and y 350–420, green channel standard deviation fell from 3.65 to 0.58. The finish is still quite uniform and the cab transition abrupt. Keep the provisional rating at 60/100.

![Daylight crop before above and after below](../verification/freezer-enamel-uv.jpg)

Blender 5.3.1 checked the editable source and reimport. Only the six door streams changed in the GLB and triangle positions match. All 840 door triangles and 316 freezer body triangles have nonzero UV area. The existing cab unwrap has 32 triangles with UV area near zero, the largest under 0.8 cm² in model space. Check those cuts before increasing normal strength. Gallery driving with UV and normal map assertions and the continuous three-stop route passed.

Linux Godot NG 26443087b Compatibility, llvmpipe eight workers, 960 × 760, daylight seed 74. Swapped old and new meshes and finishes at 72 identical chase camera driving positions with four simulated steps between positions, alternating AB BA BA AB, one settling frame and one timed frame. Mean render time went from 98.26 to 99.12 ms and p95 from 118.72 to 126.86 ms. Median draw and primitive deltas were zero. Four-frame block bootstrap 95% interval for mean time saved was −2.10 to +0.41 ms. No demonstrated driving speedup. Inspected frames 0, 24, 48 and 71.

## Snowmobile skis

The [C&A Pro trail ski photograph](https://www.kimpex.com/en-us/products/snowmobile/skis-accessories/skis/ca-pro-ski-xpt-ski-xtreme-performance-trail) informed the raised nose and curved loop. The original cobalt design retains the 170 mm width and steering pivots. A tapered keel reaches the model ground plane under each spindle. The old straight section sat 32 mm above it. The continuous polymer shell and dark oval grip replace four blue blocks and four bright metal cylinders per side. [Original left, revised right](../verification/snowmobile-skis.jpg). Raise provisional material response and class likeness to 60. The shoulder crease, shallow grille and simple suspension mounts still limit realism.

[Axel and Alma at opposite steering locks](../verification/snowmobile-ski-locks.jpg) show the player model at ±33° with the ground snow parameter set to zero and one. The graphical snowmobile_tread test covered 67 steering angles per ski with a 0.1 mm ground tolerance, centreline clearance and 4,096 belt positions. The Snowmobile gallery drive passed. These checks cover model coordinates and steering, without measuring grip in snow.

Rebuilt with Blender 5.3.1 from tools/build_snowmobile.py. The previous editable file lacked some later generator work. Bob measured 3,008 → 1,944 ski and loop triangles, 16 → 4 closed meshes and unchanged measurements elsewhere in the GLB. The Blender game profile passed on all meshes in the rebuilt source and reimported export with 97 and 191 warnings respectively. The source retains polygonal end caps and the GLB has split vertices.

### Ski rendering cost

Godot NG 26443087b on Linux, llvmpipe Compatibility at 960 × 760 with shadows. The isolated camera advanced 32 mm per frame. Moving cases also advanced the belt 41 mm and oscillated steering. Both variants used the same roller radius and tread. Each view used four settling and 24 timed frames per block, 96 timed frames per variant. Original A and revision B ran in ABBA BAAB order and then BAAB ABBA. Distances below are lateral camera offsets.

| View | First mean ms A → B | Reverse mean ms A → B | Reverse p95 ms A → B | Last frame draws A → B |
|---|---:|---:|---:|---:|
| Steering 1.35 m | 101.94 → 95.33 | 64.14 → 58.69 | 76.14 → 71.70 | 392 → 376 |
| Steering 6 m | 60.35 → 49.77 | 33.51 → 32.16 | 40.36 → 40.81 | 564 → 516 |
| Parked 3 m | 48.56 → 40.66 | 45.85 → 43.58 | 55.56 → 50.89 | 416 → 387 |
| Parked 14 m | 15.95 → 18.88 | 25.25 → 22.64 | 32.14 → 29.28 | 564 → 516 |

Mean frame time improved in both steering views in both orders. The distant parked result reversed. Load varied and the close view included a 497 ms original frame and a 284 ms revised frame across the two runs. These are isolated software timings, with no inference about city FPS, hardware graphics or Windows.

## Monster truck axles and paint

[Original on the left, revision on the right](../verification/monster-hardware.jpg). The [event photographs](https://www.monsterjam.com/en-us/truck/el-toro-loco/) informed the contrast between the bright body, exposed springs, dark axle and metal hubs. The model keeps its own red finish. Red paint now has a less reflective base and fine grain. The graphite parts have machined normal, roughness and metallic maps. Brushed parts sample the mesh UVs in place of three projected texture directions. Material response rises to 65 for the stock truck. The horns are still thin and the windows are simplified.

The Blender 5.3.1 generator joins each housing to its axle and both spring seats to their piston rod. Each wheel retains its own rotating hub and fasteners. The ten differential bolts per end remain a separate mesh so the fitted blue pickup can hide them. A single bevel segment retains the small hex heads. The export drops from 244 mesh objects to 184 and from 81,600 to 70,464 triangles. The spring and piston groups now contain nine moving meshes per axle with the original five pairs of mounts.

Blender game QA found zero-area UVs on the first joined housings. Remapping the axle assemblies in local metres corrected them. Both the editable model and reimported GLB passed with no floating parts or z-fighting. Reviewed the separate object and wireframe sheets. Retained split vertices at shading and UV seams, overlapping tile UVs for repeatable finishes and planar cap polygons triangulated by the exporter. Contact faces under the hinge fasteners, indicators and straps stay closed for the separate parts. The unloaded tread extends 9.9 mm below the asset origin. The game places the wheels using their rolling radius.

Godot NG 26443087b on Linux, Compatibility, 960 × 760 with shadows and eight llvmpipe workers. Compared the imported scene from 59e4306f and the rebuilt scene at six fixed cameras. The count of pixels with the red channel at 255 fell from 18,578 to 2,847 at the front quarter and from 16,655 to 5,744 at the side. This counts the whole image, including white lamps. Draws fell in every view. Each timed block used four settling frames and twelve measured frames. The first run used ABBA BAAB BAAB ABBA with headless tests on separate cores. The second reversed that order after the tests finished.

| View | Draws before → after | First median block ms/frame | Reversed median block ms/frame |
|---|---:|---:|---:|
| Front quarter | 800 → 616 | 50.28 → 51.25 | 46.20 → 46.58 |
| Wheel | 826 → 653 | 81.42 → 84.06 | 72.11 → 74.86 |
| Rear quarter | 655 → 505 | 46.88 → 50.16 | 48.06 → 44.24 |

Front and wheel close-ups took longer in both orders. The rear quarter result reversed. A separate trial suppressing small hardware shadows changed the close-up and side views with mixed timings, so the shadows remain. The benefit here is reduced geometry and draw submission. The software renderer gives no evidence of an FPS improvement on the GPU or Windows.

Nine usable matched views on the course with the fitted blue pickup showed 10–140 fewer scene draws. One further view was obscured by the rival. The elevated side view includes that stock rival and dropped from 885 to 745 draws. The front close-up dropped from 260 to 240 but submitted 396 more primitives because the housing now stays visible with the axle at the frame edge. Checked the cockpit, crossed axles, day and night views using paired renders and OpenCV differences. The tread test and both course scenarios passed, including two jumps, twelve ordered checkpoints and the saved prize after reload.
