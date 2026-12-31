# Road IDs 66–76

The [six-axis register](../Modellbetyg.md) uses the weakest axis. These are daylight estimates from pinned Godot NG on Linux Compatibility with software rendering, a seated driver, a fixed intersection and two 43° camera views. The road markings are framing aids. The cars were positioned for inspection. This does not verify parking, moving traffic appearance, rain or night lighting.

The three main sheets and the thumbnails for IDs 71, 72 and 75 were recaptured after explicitly refreshing the seated pose on each model change. The historical body comparison sheets predate this change and should only be used to compare exteriors. The main sheets now show the revised estate, sedan and van.

The [everyday car reference table](everyday-cars.md) links the original photographs. Comparisons below use the table for IDs 66–69 and the additional references in that file for IDs 70–75. Source images stay outside the project.

![City, mini, hybrid and family hatchbacks from both sides](../verification/road-fleet-0.jpg)

- 66. The high square tail and rails match the tall Panda silhouette. The nose is too vertical, with an abrupt transition from the arches to the bumper.
- 67. The warm two-tone dome and circular lamps read well. The original Twingo photo shows a shorter nose and smaller lenses. Thick rear pillars interrupt the glass.
- 68. The swept lights and dark roof give good contrast. The shoulder and pillar junctions need smoothing and the lower intake lacks depth compared with the Yaris.
- 69. The Golf photograph has a lower belt and narrower window surrounds. The broad hatch works, but the rear glass and lamp corners look disconnected.

![Compact estate, large estate, family sedan and compact crossover](../verification/road-fleet-1.jpg)

- 70. Strong colour separation and long rear quarter glass. Rear lens bars project too far from the tail compared with the 308 SW.
- 71. See the estate revision below. The original liftback matched its old photo but contradicted the menu class.
- 72. Before revision, the S60 has a much clearer boot break and wraparound tail lights. The game car shares the liftback roofline and its pale finish loses the crease above the front wheel. Initial estimate 45. See the revision below.
- 73. Split lamps, bright paint and a rising waist distinguish the Juke-inspired crossover. The lamp pods are too cylindrical and the roof tapers too little.

![Compact SUV, passenger van and golf cart](../verification/road-fleet-2.jpg)

- 74. Upright glass and protective trim fit the Duster comparison. The grille dominates the face and the original arch ends stopped abruptly.
- 75. Before revision, correct tall roof and short nose for the Berlingo class. The white panels wash out in direct light and lack the reference's sliding-door tracks and side protection. Initial estimate 45. See the revision below.
- 76. The [cart photograph and specifications](golf-cart.md) support the cream canopy, green nose and open sides. The game bags add detail. The bumper and thin canopy posts lack the curved transitions of the reference.

## Large estate revision

![Liftback above and revised estate below](../verification/large-estate.jpg)

The [estate photograph](https://commons.wikimedia.org/wiki/File:Skoda_Octavia_IV_Combi_IMG_4248.jpg) shows long roof rails, a separate cargo window, slender spokes and an upright tail. The previous roof fell away immediately after the centre pillar. The replacement extends the roof, adds rails, a rear quarter divider and spoiler and uses ten thinner spokes. Provisional likeness rises from 40 to 65. Pale paint and simple glass still limit the overall estimate to 50. The 2.916 m wheelbase, road ID and checkpoint key are unchanged.

Rebuild with Bob 1.3.1 on PATH and Blender 5.3.1 using `blender -b --factory-startup --python-exit-code 1 -P tools/build_everyday.py -- Otta`. The unmodified generator first reproduced the original GLB byte for byte. Blender game-profile QA passed with the existing warning for 11 hidden back-to-back fitting pairs. Random-colour and wire views were inspected. The steering clearance sweep found zero tyre intersections. The revised mesh has 12,368 triangles, up from 11,988, with six materials. No FPS gain is claimed.

The reviewed thumbnail for road ID 71 was recaptured at a wider field of view to keep both bumpers inside the menu crop. The everyday car test reported zero fit failures and the golf cart passed both driving modes. The revised 2,400-sample traffic test recorded ten paint colours and all ten cars steering and travelling more than 490 m each, with zero measured moving or parked overlap. Worst bridge contact error was below 0.000014 m over 16,000 samples.
The gallery test launched and drove all 77 road entries, and all three extras launched their activities.

## Sedan and passenger van revision

![Original and revised family sedan followed by original and revised passenger van](../verification/sedan-van.jpg)

The [sedan rear photograph](https://commons.wikimedia.org/wiki/File:2019_Volvo_S60_R-Design_Edition_T5_Automatic_2.0_Rear.jpg)
shows the boot break, two-part rear light profile, lower bumper outlets and paired alloy spokes. The revision moves the base of the rear glass forward 123 mm and darkens the blue-grey enamel. The two-part light now follows the edge of the boot. The rear quarter still lacks the reference's fine crease and the outer lamp stops short of the side panel.

The [passenger van photograph](https://commons.wikimedia.org/wiki/File:2019_Citro%C3%ABn_Berlingo_XL_%28front%29.jpg)
informed the segmented sill protection, sliding door track and inset trim. Warmer, darker paint retains more of the hood shape in daylight. Glare still flattens the roof and the side windows lack the reference's rounded corners.

Both estimates rise from 45 to 50. Paint and dark trim are easier to distinguish at these angles. Both still use the same simplified material setup with six materials per car. Neither has a verified night or wet-road comparison.

Bob 1.3.1 and Blender 5.3.1 reproduced both original GLBs byte for byte before revision. Rebuild with `blender -b --factory-startup --python-exit-code 1 -P tools/build_everyday.py -- Sal Brygga`. The first sedan candidate failed a coplanar overlap check. The revised roof passed. Both final models passed game-profile geometry QA and tyre clearance sweeps. Random-colour and wireframe checks covered four views each. The baseline warnings for 11 and 20 hidden back-to-back fitting pairs respectively remain. Source triangle counts rose from 12,112 to 12,596 and from 13,224 to 13,516. No FPS gain is claimed.

Both revised cars passed the seated-driver tests. The smallest measured crown clearance was 119 mm in the sedan and 465 mm in the van. In the 2,400-frame traffic test all ten cars steered with zero measured parked or moving overlap. The worst of 16,000 bridge contact errors remained below 0.000014 m. After updating the two thumbnails, all 77 road entries passed the gallery driving test and all three extras launched.

## Indicator fit

The original marker centres ranged from 47 mm inside the visible surface to 34 mm outside it. For slots 86–95, sample the imported triangles along the longitudinal axis on a 4 mm grid around each left mount. Fit a plane to a 120 × 40 mm patch, favouring low maximum error and small displacements. Mirror the result and store the offsets and slopes in TurnIndicators. Traffic needs no runtime triangle queries.

The pinned Linux everyday car test passed with both drivers and checked all 40 mounts at the centre and four inset corners against the outermost visible surface. [Isolated Compatibility views](../verification/everyday-indicators.jpg) show the front and rear in slot order, two cars per row. Two city capture attempts timed out. These views establish fit only. Blocky lamp details and uneven visual integration remain, so the reference scores stand.

## Everyday wheel materials

[Daylight wheel pairs](../verification/everyday-wheel-materials.jpg) read left to right, then down by road ID 66–75. Each pair starts with the original. The [Norfolk alloy wheel](https://premiumwheels.de/en/Original-16-Zoll-Sommerraeder-VW-Golf-VIII-8-Norfolk-Alufelge/169474943) and [existing references](everyday-cars.md) informed the contrast between rubber, dark recesses and metal. The five bolt positions and 94 mm pitch circle are generic artistic choices. The bolts are shaded surface marks. They fade with distance and rotate with the hub.

The earlier [texture pilot](../test-reviews/everyday-wheel-pbr-pilot-amd-20261222.md) had uneven results. The new shader reads the original packed vertex colours at import-defined boundaries. There are no texture fetches, extra surfaces or new geometry. All four wheels still share one mesh per car. Only the wheel mesh gets the new material. Enamel, windows, cabin and lights remain separate. The game now recognises this material as a tyre for the dirt overlay.

The material estimate rises from 50 to 55 on each of the ten cars. Dark spokes remain distinct from the barrel on 68, 73 and 74. The narrower ten-spoke rims on 71 and 72 keep their openings. The lighter five to eight spokes on 66, 67, 69, 70 and 75 show less white clipping. The original arches showed gaps, especially on 66 and 73. See the [liner revision](#wheel-arch-liners). The flat barrels still lack brake hardware. See the [tread revision](#rolling-tyre-tread). Body and silhouette scores are unchanged.

The everyday car test checked four shared wheels, a single surface, the shader and all four colour codes on each traffic and player model. Both drivers completed the existing fit and driving checks. The side-on culling comparison changed at most two luminance pixels per wheel capture.

### Frame cost

Linux Compatibility, Godot NG 26443087b, eight llvmpipe workers at 960 × 760. The [moving camera test](../../tools/everyday_wheel_cost.gd) places all ten models in a row, rotating the wheels as the camera passes. It alternates the original fittings material with the imported shader in ABBA BAAB order. Six settling frames and 36 measured frames per block give 144 samples per state per view. The camera distances are lateral offsets. Daylight at 2.5, 11 and 27 metres and low light at 6 metres used 55, 152, 252 and 94 final-frame draw calls respectively in both states.

[City comparison](../verification/everyday-wheel-city.jpg) with the player hatchback and ten traffic cars loaded, traffic simulation held and the camera and wheel rotations advanced along a 2.64 m measured path. A and B alternate as above with 100 measured frames per state per view. The side-on 11 m view was occluded by a tree, so the two distant views were repeated from behind along the road with the far plane shortened from 55 to 42 m. No cross-view comparison is valid. Timing includes loading spikes and small changes in background draw counts. The 27 m difference is effectively flat with a slightly higher p95. These runs do not establish native GPU or Windows gains.

| City camera | Mean ms before | Mean ms after | p95 ms before | p95 ms after |
| --- | ---: | ---: | ---: | ---: |
| Day side close | 117.91 | 108.50 | 136.09 | 118.47 |
| Day following 11 m | 86.38 | 84.26 | 91.62 | 89.90 |
| Day following 27 m | 78.09 | 77.81 | 81.44 | 81.89 |
| Night side | 128.83 | 121.77 | 144.52 | 143.31 |

| Isolated camera | Mean ms before | Mean ms after | p95 ms before | p95 ms after |
| --- | ---: | ---: | ---: | ---: |
| Day 2.5 m | 22.64 | 20.95 | 25.94 | 22.87 |
| Day 11 m | 20.15 | 19.04 | 21.51 | 19.91 |
| Day 27 m | 16.09 | 15.19 | 17.05 | 16.24 |
| Low light 6 m | 20.22 | 19.39 | 21.45 | 20.85 |

In a separate first run with the same cameras, mean frame times changed from 22.87 to 21.64, 20.19 to 18.67, 15.84 to 14.86 and 19.57 to 18.63 ms respectively.

## Wheel arch liners

[Original and revised wheel wells](../verification/everyday-arches.jpg) and [front wheels at both steering limits](../verification/everyday-arch-lock.jpg) follow road ID order 66–75. The [front splashguard reference](https://www.ebay.co.uk/itm/225790401381) informed the continuous curved coverage. Dimensions follow the game tyre envelope.

The old circular plate stopped 86 mm inside the tread radius. A curved panel now extends down to the sill behind each wheel. A 14 mm return on the arch lip covers the exposed painted edges between the curved liner and the pressed body. A separate correction to the hybrid nose prevents the lower edge folding over the shoulder in the exported mesh. The upper gaps are closed. Small side openings near the bumper are still visible at some steering angles. The provisional scores remain unchanged.

Bob 1.3.1 and Blender 5.3.1 reproduced all ten baseline GLBs byte for byte before editing. The Blender game profile passed on all ten revised sources and ten reimported exports. Random-colour and wire views covered the front, right, underside and three-quarter angle. Accepted warnings cover split vertices at export seams, 11–22 hidden opposing fitting pairs per car and four contact pairs between glass and enamel on the compact estate. These closed components retain their contact surfaces.

Run Blender in background mode with factory settings and Python exit code 1 on `tools/everyday_clearance.py`, then repeat with `-- --glb`. Each pass checked 4,880 rays at 12 and 32 mm beyond the tyre and 1,360 poses including every whole degree from −33 to +33 for both front wheels. The original city hatchback failed the first ray. Both revised passes found zero misses and no tyre intersections. The everyday car gameplay test passed with both drivers.

The revised backing uses 20 fewer triangles per wheel, saving 800 across ten cars. In the moving camera fixture above, switching only Fittings and Everyday enamel meshes between builds kept draw counts unchanged. Mean ms/frame changed from 21.53 to 21.03, 18.94 to 18.81, 15.13 to 15.40 and 19.23 to 19.02. Corresponding p95 changed from 23.95 to 23.07, 19.71 to 19.88, 16.06 to 16.47 and 20.75 to 20.25. Mixed results on Linux software rendering give no general speedup claim.

## Rolling tyre tread

[Day and low-light comparison](../verification/everyday-tread.jpg) for the city hatchback and compact crossover. The first column is the smooth tyre. The next three show the revised surface at 0, 15 and 30 degrees of wheel rotation. [Continental's tread guide](https://www.continental-tires.com/tire-knowledge/tire-tread/) informed the use of ribs, grooves and blocks. Three channels and 44 staggered shoulder cuts are an artistic choice shared by road IDs 66–75. Normal and reflectance changes give the grooves depth. The silhouette, collision and grip stay unchanged.

The [graphical test](../../tests/everyday_tread.gd) checks groove contrast, motion after 15 degrees and return after a full turn. All ten old surfaces failed the criteria and all ten new ones passed. The gameplay test also passed. Separate 640 × 640 crops at 15-degree intervals on the two cars above showed at most nine changed pixels versus the smooth tyre at the two distant settings. The shader fades the grooves as the pixel footprint grows. This sampled check does not rule out flicker at all speeds.

The moving-camera fixture compared the previous shader with this version in ABBA BAAB order under the Linux software setup above. Mean ms/frame changed from 20.73 to 21.08, 18.41 to 18.52, 14.72 to 14.74 and 18.68 to 18.76. Corresponding p95 changed from 23.14 to 23.89, 19.58 to 19.56, 15.56 to 15.43 and 19.83 to 20.05. The close-up improvement costs some frame time. No extra textures or draw calls. Vehicle ratings remain provisional at 55.

## Everyday hub clearance

[Before and after](../verification/everyday-hubs.jpg) in pairs, two cars per row from road ID 66 through 75. Compare the uninterrupted bolt seats in the [alloy reference](https://www.carid.com/mcgard/). On 66–70 and 73–75, thick spokes reached 116.50–116.89 mm along the axle through the hub face at 116 mm. Moving the root centre from 88 to 82 mm keeps the inner vertices within 110.88 mm. The two ten-spoke rims already cleared the hub and stayed unchanged.

Bob 1.3.1 and Blender 5.3.1 rebuilt the eight affected cars. Reopening the editable models confirmed four wheels sharing one mesh per car. Only wheel position sets changed in the GLB comparison and triangle counts stayed constant. The [graphical hub test](../../tests/everyday_hubs.gd) samples 180 points at 24 mm radius at 0 and 15 degrees. Peak-to-peak luminance ranged from 0.483 to 0.826 for the eight affected originals. All ten now measure below 0.009. Tread contrast and rotation passed. Material scores stay at 55.

An experimental [brake disc](https://www.carid.com/centric/product-mpn-120-40036.html) effect increased mean frame times across all four views in the second shader trial. A vertex-only trial gave inconsistent timings. Both were discarded. The shipped correction changes the mesh and keeps the original shader.

The moving comparison switched the 40 wheel meshes between the c92e8694 imports and current imports on the same cars. Linux llvmpipe Compatibility, Godot NG 26443087b, eight workers, 960 × 760. ABBA BAAB, six settling frames then 36 samples per block. At camera offsets 2.5, 11, 27 and 6 m (last in low light), draws held at 55, 152, 252 and 94. Mean ms changed from 41.12 to 38.20, 41.85 to 42.52, 46.95 to 42.30 and 33.36 to 32.21. P95 changed from 52.28 to 49.19, 49.59 to 51.58, 68.69 to 52.15 and 41.35 to 46.72. Mixed results and high variability preclude a general performance claim.

## Everyday footwell clearance

[Low-angle comparison](../verification/everyday-footwell.png), old pose on the left. The [Motor-Fan pedal photograph](https://car.motor-fan.jp/article/10009332) illustrates shoe placement inside the footwell. Dimensions come from the game mesh generator, not the photograph. The floor is 1.185 m wide and 377 mm below the seat. The original full-scale soles sat 30 mm below it, and the outer shoe crossed the lateral edge. Raising the feet alone still left a visible shoe under the sill. The new ankles use the trainer mesh bounds and driver scale, with 190 mm between centres. The knees and hip remain fixed.

Bob 1.3.1 and Blender 5.3.1 rebuilt road IDs 66–75 with closed footwell sides and toe boards. Only the Fittings mesh buffers changed, adding 36 triangles per car without a new surface. The pinned engine passed everyday_cars for both player poses and everyday_traffic for all ten drivers, including sole height and lateral clearance checks. The traffic run recorded zero moving and parked overlap and 16,000 bridge contacts. Three low-angle crops show the previously exposed shoe and the corrected enclosure. No rating increase from this isolated fix.

The performance investigation used ten occupied cars at 5, 11, 27 and 14 m lateral offsets, the last in low light. Pinned Linux Compatibility, Mesa llvmpipe, 960 × 760, directional shadows, moving camera, 10 warmup and 24 timed frames per pass, ABBA BAAB. Each cell gives baseline and candidate mean milliseconds per frame over 96 samples each.

| Experiment | 5 m | 11 m | 27 m | 14 m |
| --- | --- | --- | --- | --- |
| Limit lower body to 8 m | 30.34 / 27.64 | 37.19 / 37.67 | 36.83 / 37.55 | 30.71 / 33.00 |
| Disable occupant shadows | 34.33 / 34.37 | 34.35 / 33.70 | 39.12 / 42.42 | 34.46 / 32.68 |

Neither experiment shipped. Lower draw counts did not yield consistent frame time gains. The 5 m range control had identical draw counts and pixels, so its timing difference illustrates noise. No Windows or GPU performance claim.

## Everyday trim materials

The [Panda Cross press photo](https://www.media.stellantis.com/fr-fr/fiat/press/fiat-panda-cross-la-premiere-de-son-espece) shows the contrast between protective plastic, bright inserts and painted panels. Compare the individual body references in [everyday cars](everyday-cars.md). [All ten imports](../verification/everyday-trim.jpg) in road ID order, old on the left of each pair. The previous fittings material assigned metallic 0.11 and roughness 0.46 to everything. Keep the original albedo and one surface. Read the five packed palette colours from the existing geometry in the vertex shader. Use roughness 0.79 for rubber, 0.62 for dark mouldings, 0.32 for satin metal and 0.26 for bright trim. These are artistic estimates. Some interior parts share exterior colours. This pass does not add surface grain or change geometry.

Use fresh imports of the ten everyday GLBs after changing the shared post-import script. The original mesh material remains available to the wheel benchmark. Verify the active override and all five colour tags before and after the mud test in everyday_cars. With pinned Godot NG 26443087b the two driver selections passed. The everyday_traffic scenario recorded all ten steering, zero moving and parked overlap, and 16,000 bridge contact samples.

Run tools/everyday_wheel_cost.gd with -- --trim and repeat with -- --trim --reverse. Ten occupied cars, a moving camera, wheels turning, shadows, Linux Compatibility under Xvfb with eight llvmpipe workers. A uses the original mesh material and B the imported trim. ABBA BAAB then BAAB ABBA. Eight warmup frames and 24 timed frames per batch. Each entry gives mean milliseconds per frame over 96 samples for each version.

| Camera offset | Draws A and B | A / B | Reverse A / B |
| --- | ---: | ---: | ---: |
| 5 m | 87 | 31.12 / 26.70 | 35.93 / 32.10 |
| 11 m | 245 | 32.61 / 29.92 | 31.74 / 29.31 |
| 27 m | 401 | 35.68 / 35.31 | 26.91 / 23.60 |
| 14 m low light | 232 | 26.18 / 24.74 | 28.82 / 27.89 |

The first run used a temporary standalone version of the same trim loop. The reverse run used the checked-in tool. Earlier material override trials had one slight regression at 27 m in reverse order (27.13 to 27.26 ms), so distant gains remain uncertain. These are isolated Linux measurements without evidence of higher city or Windows FPS.

[Daylight street comparison](../verification/everyday-trim-city.jpg), original left, revised right, road IDs 70, 72, 74 and 75. The grille slats lose the uniform bright stripe and the sill protection has a softer highlight. Material estimates for these four rise from 55 to 60. ID 74 remains limited by detail and likeness. Keep the estimates for the other six pending street close-ups. The blue strip appears on the right of these four front plates. The generator currently corrects only ID 66.

## Everyday registration plates

Road IDs 67–75 now use continuous raised characters with the blue strip on the viewer’s left at both ends. The fictional registrations follow the spacing and contrast of the [Swedish plate photo](https://commons.wikimedia.org/wiki/File:Swedish_license_plate_2019.jpg) and [European plate examples](https://www.plaques24.fr/blog/plaque-immatriculation-par-pays-tableau/). The characters are stylized.

[Both ends of all ten cars](../verification/everyday-plates.jpg) were checked in pinned Godot NG on Linux software OpenGL, with ID 66 as the unchanged control. Plate lettering and strip triangles passed area and paired-edge checks. Other fittings retained their positions, normals and colors. The nine exports use 728 fewer triangles combined. No frame rate or overall score change is claimed.

The everyday car and traffic tests passed with zero moving or parked overlap and 16,000 bridge contact samples.

## Remaining street trim checks

[Street pairs](../verification/everyday-trim-six.jpg) and [grille crops](../verification/everyday-grille-six.jpg) show 66, 67, 68, 69, 71 and 73 from top to bottom. Left uses the uniform fittings finish, right the current imported material. Only that override changes. The [Panda Cross photos](https://motorgiga.com/fiat/panda/fotos/fotos-fiat-panda-cross-suv-todocamino-2014/367164) and [class references](everyday-cars.md) informed the review.

The grille inserts have more subdued highlights than the bright badge and lens surrounds. The difference is slight on the four hatchbacks. The estate's slats and the crossover's dark arch trim read more clearly as separate finishes. This completes the earlier trim review. Material estimates move to 60 on the same basis as 70, 72, 74 and 75. Only 71 and 73 rise overall. The hatchbacks still lack modeled detail. Small triangular marks remain near the front fender seams across both versions. See the [subsequent panel correction](hood-joins.md).

Pinned Linux Godot NG 26443087b passed everyday_cars, everyday_traffic, everyday_hubs and everyday_tread on the retained version. Both drivers passed fit checks. Traffic reported zero moving and parked overlap and 16,000 bridge contact samples.

### Rejected brake track

A procedural annulus behind the spokes used the [wheel photo](https://www.motor-talk.de/forum/bremskloetze-falsch-montiert-t8292465.html) as reference. The first shader included scoring. The second used squared radii of 81 and 138 mm, a single filtered edge distance and no scoring. Both kept the original geometry. The moving camera setup above compared the current shader against each candidate using the same ten cars and 144 timed samples per state per view. Each pair below gives mean ms/frame for current and candidate.

| View | Scored | Simplified | Simplified reversed order | Draws |
| --- | --- | --- | --- | --- |
| 2.5 m | 40.54 / 42.65 | 43.62 / 45.24 | 41.07 / 40.33 | 55 |
| 11 m | 51.68 / 54.83 | 44.70 / 50.41 | 46.49 / 48.07 | 152 |
| 27 m | 47.83 / 55.12 | 42.56 / 45.43 | 58.54 / 53.69 | 252 |
| 6 m low light | 41.37 / 37.91 | 44.02 / 45.50 | 39.96 / 39.02 | 94 |

Draw counts matched but all three 11 m comparisons regressed on llvmpipe. Neither shader shipped. A future trial should avoid adding per-fragment work across all wheels or supply new native GPU evidence.

## Everyday car glazing

[Before and after from both sides](../verification/everyday-glass.jpg) in table order. Each pair shows double-sided then culled glass. The closed lofts already provide the inward and outward faces. Preserve the blue tint and 0.26 alpha with the depth prepass. The [fleet references](everyday-cars.md) and [estate side view](https://commons.wikimedia.org/wiki/File:Skoda_Octavia_IV_Combi_IMG_4248.jpg) informed checks of window contrast and visible pillars. Ratings unchanged.

Bob 1.3.1 and Blender 5.3.1 regenerated the ten cars. Binary mesh buffers matched the originals byte for byte. Removing doubleSided from Safety glazing was the only decoded GLB change. All ten sources and reimported exports passed the Blender game profile. [Random colour and wireframe checks](../verification/everyday-glass-qa.jpg) cover four angles. Retain split vertices for surface attributes and defer the existing hidden opposing fitting faces to a separate geometry pass to preserve the measured baseline.

Export triangles per object, with wheel counts per wheel.

| Model | Enamel | Fittings | Headlight | Reverse | Wheel | Glass | Steering rim | Tail lamp |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| citron_brygga | 2444 | 8620 | 216 | 40 | 880 | 512 | 416 | 64 |
| dassa_dunge | 2444 | 7816 | 104 | 40 | 860 | 512 | 416 | 104 |
| fait_pinna | 2444 | 9032 | 232 | 88 | 860 | 512 | 416 | 136 |
| nissla_juni | 1960 | 8688 | 216 | 40 | 920 | 512 | 416 | 88 |
| pejo_tour | 3028 | 7076 | 104 | 40 | 860 | 512 | 416 | 184 |
| renaud_tindra | 2544 | 7988 | 152 | 40 | 880 | 512 | 416 | 88 |
| skova_otta | 3028 | 6992 | 64 | 40 | 960 | 512 | 416 | 64 |
| toya_ylva | 2680 | 7368 | 88 | 40 | 900 | 512 | 416 | 88 |
| voksmark_glimt | 3028 | 7088 | 88 | 112 | 920 | 512 | 416 | 112 |
| volva_sal | 3028 | 7036 | 104 | 40 | 960 | 512 | 416 | 176 |

Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 900 × 720, isolated imports with a moving camera. Each block settled for three frames and measured six. Toggle only the glazing culling mode. ABBA means across ten vehicles fell from 37.53 to 33.07 ms and 34.99 to 29.58 ms by angle. BAAB with reversed model order gave 37.56 to 33.23 and 34.67 to 30.36 ms. All twenty view pairs improved in each run, with unchanged draw counts. These close-ups do not predict full-city or Windows FPS.

The everyday car scenario checks the two faces on four sides for both traffic and player instances. Both driver fits passed. The traffic scenario reported zero moving and parked overlap with 16,000 bridge contact samples.

## Family hatchback rear window

Road ID 69 uses the [rear photograph](https://www.cocarscanada.ca/inventory/2015-volkswagen-golf-trendline/176/) for the pillar taper, lower glass seal and parked wiper. The [four Linux Compatibility views](../verification/family-hatch.jpg) compare the original GLB on the left with the revision on the right. The projecting corners are gone. The separate rectangular reverse lights and abrupt lamp edges still need work, so the provisional rating stays at 55/100.

Bob and Blender now tuck the side pressing into the tail, taper the pillar and keep the inner shoulder inside the outer contour. The curved seal clears the glass end caps. The stationary wiper and seal add 144 triangles to Fittings without another material. The complete model has 14,868 triangles including four wheels.

Blender 5.3.1 game QA passed on source and reimported GLB. Four random-colour and wire views were reviewed. Retain the 19 opposing fitting contacts and two enamel contacts to keep the mating parts closed. Split export vertices preserve shading and UV seams. All ten source and ten GLB wheel sweeps were clear. Godot NG 26443087b verified 244 imports, both driver fits and moving traffic with zero overlap. No frame rate improvement is claimed.

## Family hatchback rear lamps

[Four matched views](../verification/family-lamps.jpg) compare 8ebfce4a on the left with the new lenses on the right in Godot NG 26443087b, Linux Compatibility. Following the [rear photograph](https://www.cocarscanada.ca/inventory/2015-volkswagen-golf-trendline/176/), a tapered clear strip now sits inside each red lens outline. Combined with the preceding pillar and wiper work, this raises the detail estimate from 55 to 60. The broad, uniform lens finish and missing internal optics still limit realism.

The first game check found both rear indicators buried by up to 10.39 mm at a corner. Moving their mounts outward 4 mm passed the unchanged five samples per lens with a 9 mm limit. Everyday cars and traffic passed with both driver sizes and zero moving or parked overlap. All 244 imports verified. All ten source and ten GLB wheel sweeps were clear.

Blender game QA passed for the source and reimported GLB with four random-colour and wire views. Retained closed component contacts account for 19 opposing fitting pairs and two enamel contacts (four after export). Split export vertices carry UV and shading seams. The assembled car gained 168 triangles to 15,036, with no additional materials. No performance gain is claimed.

## City hatchback dimensions

Road ID 66 uses the [2014 Cross specification, page 2](https://www.media.stellantis.com/uploads/em/2014/schede_tecniche/140714_Fiat-Panda-Cross_ENG.pdf#page=2). Bob and Blender rebuilt the arch openings, roof, glazing, interior and running gear. The imported body measures 3705 × 1882 × 1657 mm including mirrors, down from 4098 × 2318 × 2111 mm. Wheelbase is 2300 mm, front and rear tracks are 1403 and 1406 mm, and the 185/65 R15 tyre radius is 310.75 mm. The [Cross photos](https://newatlas.com/fiat-off-road-panda-cross-suv/33127/) informed the steel skid plate, paired recovery eyes, lamp pods and two-tone side guards.

[Fixed views and outline comparison](../verification/city-hatch-fit.jpg) show the former car on the left and the new one on the right. The last row compares projected GLB triangles with a hand trace of the [side photograph](https://s1.cdn.autoevolution.com/images/gallery/FIAT-Panda-Cross-5335_67.jpg). Both use the same axle midpoint, road plane and 302 pixels per metre derived from the wheelbase. OpenCV silhouette IoU rose from 61.1% to 84.1%. Blue marks agreement, red excess and teal missing area. The photo has perspective and the trace omits the antenna. The windscreen is still steep, the rear shoulder square and the vent inserts shallow. Material response limits the provisional rating to 65/100. The new guards separate metallic edges from dark polymer but still lack wear and surface texture.

The first steering sweep found contact with the bench and dash. Narrowing both and moving the front seats inward cleared all 136 poses in both the source and GLB using the larger standard test tyre envelope. Both drivers keep their existing scale. The headliner clears the sampled crown by 33 mm for Axel and 150 mm for Alma. The floor is 260 mm below the seat anchor for player and traffic. The backlight now uses the shared blade profile. Compression measured 0.326–0.327 mm at 101 stations in each format. The compact SUV test also needed its sample height updated after its earlier roof change.

On Linux with Godot NG 26443087b, the everyday car and traffic tests, rendered hub and tread checks passed. The hatchback travelled 551 m and the fleet recorded no parked or moving overlap. The near traffic assembly retained 46 surfaces and rose from 64,006 to 64,784 triangles. No FPS conclusion follows from those counts. The GLB validator reported zero errors and warnings. Blender reported four internal face pairs in the fittings and split vertices after import.

## City hatchback tailgate

The [rear view from Trull Car Sales](https://www.trullcarsales.co.uk/product/fiat-panda-lounge-12-5-door-445.htm) informed the parked blade and the tall corner lights. Road ID 66 now has a tapered arm, pivot, lower window seal and rounded red lenses with inset reversing strips. The amber signals sit inside the lamp outlines. Detail rises from 55 to 60 and the provisional minimum becomes 60/100. The blade is stationary and the simplified hatch and lens surfaces still lack the reference's fine contours and optical detail.

[Four matched views](../verification/city-hatch-wiper.jpg) show the original on the left and the revised GLB on the right. [Street captures](../verification/city-hatch-street.jpg) show the player above and traffic below with runtime indicators fitted. Godot NG 26443087b ran in Linux Compatibility mode with llvmpipe.

Blender and GLB wheel sweeps passed for all ten everyday cars. The city wiper check measured 0.348–0.549 mm of contact at 101 stations on both versions. The everyday car scenario checks the centre and four corners of each rear indicator against the tail lamp mesh. Everyday traffic and turn indicator scenarios passed.

The revised mesh register adds 386 triangles and no material. Fittings use 8,398 triangles, enamel 2,444, glazing 512, steering rim 416, tail lamps 136, reversing lamps 88, headlamps 88 and four wheels 860 each. The total is 12,942 unique triangles or 15,522 with wheel instances. Blender checks passed for all eleven objects. We kept the 24 existing pairs of opposing faces at closed fittings and the GLB split vertices at shading and UV seams.

## Rear window fittings

[Original left and revised right](../verification/rear-window-fittings.jpg), top to bottom. Reference photos informed the rear glass, parked blades and lamp shapes.

* 67. [Mini hatchback](https://www.cars.ie/listing-2018-renault-twingo-dynamique-900cc-petrol-automatic-5dr-9-950-852180) has narrower black pillars and a short reversing strip inside each rounded lens. The front lamp rings remain large.
* 68. [Hybrid hatchback](https://yeecar.com.au/Car/24732) has a slimmer rear corner and swept reversing strips. The lower intake still lacks depth.
* 74. [Compact SUV](https://www.caradisiac.com/presentation-video-dacia-duster-2024-impossible-de-ne-pas-craquer-205572.htm) has a longer blade and reversing strips integrated above the vertical lamp branches. See the later [cladding review](#compact-suv-cladding).

Detail and likeness rise from 55 to 60 on each vehicle. The wipers are static. All three keep six materials and eleven instanced mesh primitives each. Each adds 224 triangles, including the seal and working reverse lenses. No frame rate gain is claimed.

Blender QA passed on all three sources and reimported GLBs with existing internal joint faces and export seam splits. In each format tools/check_city_wiper.py sampled 101 points per blade at about 0.40 mm compression and 50 points along each new arm. An intermediate build with missing arms passed the blade check and failed the new arm check. The original city hatchback blade remains covered.

[Street views](../verification/rear-window-street.jpg) from pinned Godot NG 26443087b on Linux Compatibility. Both drivers and indicator fit checks passed. The ten-car traffic run measured zero moving and parked overlap and a worst bridge contact error below 0.014 mm across 16,000 samples.

## Compact SUV cladding

Road ID 74 previously had open ends below the wheel arch trim and a thin strip across the doors. I compared the [Duster side photograph](https://img.autrado.de/1085/65342060_1024.jpg) from [Autohaus Kleinfeld](https://www.kleinfeld-selent.de/dacia-duster-extreme-140-hybrid-winter-plus-x__1138509.php) with [Dacia’s description of the protective belt](https://media.dacia.com/more-duster-still-duster-2/?lang=fra). The revised profile connects both bumper corners through the arches and sill. Squared outer shoulders surround circular tyre openings. Each front arch ends in a raised three-rib guard.

![Original at left and revised at right, showing the profile and both wheel openings in town](../verification/compact-suv-cladding.jpg)

The stronger arch outline, guard detail, separation of graphite plastic from the rubber insert and closer reference match bring silhouette, detail, materials and likeness to a provisional 65 each. Colour remains 70 and integration 75. The grille is still oversized, the cabin unusually tall and the plastic lacks the fine surface variation visible in the reference.

- Bob reported closed fittings with 7,968 triangles, down from 7,992. Blender source and exported GLB each cleared 136 tyre poses. The 22 lower trim probes missed the required depth on the previous body and passed on both player and traffic versions after the change.
- Everyday car and traffic tests passed, including driver fit. The gallery test drove, steered, braked and reversed the SUV. Four city views were compared in dry and wet conditions by day and night.
- Linux Radeon, Godot NG 26443087b Compatibility, 960 × 760 with shadows. Each isolated view alternated original A and revised B in BAAB ABBA ABBA BAAB order with 12 settling and 32 measured frames per block. Median block times per frame changed from 2.494 to 2.577 ms at the front arch, 2.499 to 2.538 at the rear, 1.788 to 1.790 at the front quarter and 1.813 to 1.670 in profile. Draw counts stayed at 17, 24, 55 and 33. Submitted primitives fell by 72 to 120 per view. Timings were mixed and give no evidence of a general frame rate gain.

## Compact SUV roof

The [side reference](https://img.autrado.de/1085/65342060_1024.jpg) from [Autohaus Kleinfeld](https://www.kleinfeld-selent.de/dacia-duster-extreme-140-hybrid-winter-plus-x__1138509.php) shows a lower roof, more inclined glass and tapered rail feet. In the 1,000 × 750 photo the axle centres are approximately (200, 500) and (760, 500). Map their separation to the unchanged 2.874 m game wheelbase. The reference lacks camera and exposure metadata. Use an orthographic side view and diffuse fill as approximations. Add 50 blank pixels on each side of the photo and extend the render canvas equally to keep the front plate in frame. No model-specific rescaling or registration follows.

[OpenCV workflow](../../tools/visual_qa/README.md) with the same configuration for each imported model, Godot NG 26443087b Compatibility on Linux, OpenCV 5.1.0. Distances are symmetric contour errors in pixels.

| Shape | IoU | Mean | p95 | Missing pixels | Excess pixels |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1ee13558 | 0.7101 | 38.21 | 74.70 | 930 | 84,996 |
| Lower roof and tapered rails | 0.7878 | 22.95 | 49.00 | 1,588 | 54,922 |
| Additional 81 mm rear extension | 0.7870 | 23.06 | 49.00 | 1,129 | 55,783 |

Keep the first revision. The second recovered some rear coverage but increased the mean error and reduced overlap. The original greenhouse was too tall. Lowering its crest by 205 mm, shortening the roof and narrowing the top of the glass improved the front and quarter views. The two reserved opposite-side views under lower light showed no obvious regression. Bumpers still project too far, the sill sits low and the grille remains simplified. Silhouette rises to a provisional 70. Overall quality remains 65, limited by detail, material and likeness.

![Original at left and revised at right under identical lighting](../verification/compact-suv-roof.jpg)

Bob reported closed body and fittings. Source and GLB steering sweeps cleared 136 poses each. The 64 extra unique triangles bring the model to 12,560. The everyday car test measured 76 mm of overhead clearance for Axel and 192 mm for Alma. Traffic and picture-menu driving passed. The updated menu card uses the same road site at (-106, 2.35). No frame rate claim follows from the profile measurement.

## Passenger van dimensions

The [2019 passenger XL drawing, page 12](https://www.sueverkruep.de/citroen/wp-content/uploads/sites/6/2019/11/Preisliste_Berlingo.326550.pdf#page=12) shows the extended rear in pale grey. The short and long bodies share the front. I used the XL length and axle spacing.

| Measurement in mm | Original | Revised | Drawing |
|---|---:|---:|---:|
| Length | 5062 | 4753 | 4753 |
| Width including mirrors | 2514 | 2107 | 2107 |
| Height including rails | 2370 | 1849 | 1849 |
| Wheelbase | 3048 | 2975 | 2975 |

The exported mesh spans 1848 mm excluding the mirror assemblies. The wheel centres are 1553 mm apart at the front and 1567 mm at the rear. The revised arches, pillars, rail mounts, sill panels and lamp housings follow the narrower pressing. Lowering the seat, wheel and floor together by 90 mm kept the original driver scales. The first prototype missed eight lens contact samples. The revised mounts passed all five samples per lamp.

![Six fixed views with the earlier van above each revised view](../verification/passenger-van-fit.jpg)

The same six camera positions cover both revisions, including two night views. An approximate OpenCV side silhouette check rose from 73.45% to 90.95% intersection over union. I traced the extended outline on a 3400 px rendering of page 12, filled external contours of the projected GLB triangles and used the same ground, axle midpoint and 1344 pixels per 4753 mm for both meshes. The drawing combines two variants. Treat this as a side profile estimate. The windscreen slope and underfloor still differ. The overall rating remains 60 because direct light washes out the warm grey paint.

Bob 1.3.1 and Blender 5.3.1 rebuilt the van with `tools/build_everyday.py -- Brygga`. Both source and GLB passed 136 tyre sweep poses each and game mesh QA. Four random-colour and wireframe views covered the source. Total triangles remain 15,832 including all four wheel instances. The enamel uses 2,444, fittings 8,620, each wheel 880, glass 512, steering rim 416, headlights 216, tail lamps 64 and reversing lights 40. Retained coincident export vertices preserve face, colour and UV seams. Hidden opposing faces remain at closed fitting joints (25 pairs) and the tail lamp contact (two source pairs, one on export). They keep the assemblies closed and showed no visible flicker in the reviewed views.

Pinned Godot NG on Linux measured 60 mm of minimum overhead clearance for Axel and 178 mm for Alma. Both passed seat, foot, steering grip and camera checks. The 2,400-step traffic run recorded zero parked and moving overlap, with maximum bridge error below 0.011 mm across 16,000 samples. These checks do not establish an FPS improvement.
