# Venue whole-building review, 27 December 2026

This is a provisional review of the **placed building** on current main `e755d412`, not a new model. The owner's original night photograph was viewed privately and is not included here. Independent architectural context comes from the [Manchester City Council shopfront and signage guide, page 34](https://www.manchester.gov.uk/__data/assets/file/0021/125175/shopfront_and_signage_design_guide.pdf#page=34), which shows how large glazing, dark framing, timber-coloured panels and signage relate to the whole street frontage. That guide is a design reference, not a photograph of Venue. Earlier [Venue construction notes](venue-20261220.md) and [timber review](venue-timber-20261221.md) describe the asset and finish.

## Current-city visual evidence

The paired captures use the same positions and camera aim in daytime and fixed night mode: front near/far, rear near/far and stair side near/far. They are from the actual playable city in Godot NG `26443087b`, AMD OpenGL Compatibility at 1280 × 800. Each left image is day; each right image is night. The order is front near, front far, rear near, rear far, side near, side far. These captures are game imagery and contain none of the owner's photograph. Seasonal variants remain unreviewed.

![Venue in the current city from six paired day and night viewpoints](../verification/venue-whole-building-20261227.jpg)

The double-height glazed corner, narrow dark mullions, vertical sign, dark horizontal timber and stair are recognizable from the owner's reference. From the front at near range, the styling chairs and blonde worker are visible. At street distance the sign remains legible, but the salon occupies a small isolated pavilion in an open green lot. The owner's photograph shows a lower commercial volume joined to a much larger urban building mass and a hard paved forecourt. The detached massing, broad lawn, simplified neighboring buildings and exposed back wall therefore limit **whole-building likeness**. The rear is an unarticulated timber box; night lighting reveals the interior but gives less of the original warm storefront glow. The side stair and bright plinth are visible, although the stair's solid parapet looks heavy from the street side. No obvious clipping or floating foundation was seen in these twelve views.

## Provisional six-axis score

| Axis | Score | Basis |
| --- | ---: | --- |
| Silhouette and proportions (S) | 65 | Recognizable compact glass salon, but detached pavilion rather than the photographed integrated street frontage. |
| Modeled detail (D) | 62 | Mullions, sign, stair, chairs and worker read well near camera; back and roof are plain at equal distance. |
| Color (C) | 70 | Dark timber, pale plinth and white sign follow the reference; overall surrounding palette differs strongly. |
| Material response (M) | 55 | Day/night timber variation and transparent glazing are visible; glass and interior lighting remain stylized, and the rear finish is very uniform. No roughness/normal-map close review was completed. |
| Likeness (L) | 50 | Distinctive front cues survive, but the whole building's context and massing depart substantially from the private owner photograph. |
| In-game integration (I) | 70 | Placed beside Petal Power with street path, lit interior and tested exterior solids; broad empty apron and simplified rear lessen site fit. |

**Provisional overall: 50/100** (lowest axis, per [scorecard rubric](../Modellbetyg.md)). Gap to 99: 49 points. These are conservative visual judgments rather than measured geometric similarity; they should be revisited after whole-building geometry and surroundings change. The independent public guide supports storefront design assessment, while exact Venue likeness was judged against the private owner reference without reproducing it.

## Functional and technical checks

`tests/venue.gd` passed on pinned Godot NG `26443087b`: sign, corner glazing, stylist, two stations, two solid envelopes and 64 exterior approach points. `tests/city_infill_access.gd` passed: 39 existing destinations retained 2 m clearance, with 29 paths and four young trees accounted for. These checks cover path clearance and collision at sampled points; they do not prove every possible pedestrian route or night exposure setting. No frame-rate change, Windows result or new asset is claimed.

## Rejected attached-mass site pilot

An isolated copy of current main `55c11d21` tested a 12.5 m tall adjoining volume behind the salon and a broader hard paved front apron. The candidate kept the original Venue and Petal Power entrances and two path segments. Its procedural addition had five batched mesh surfaces and 756 triangles; no timed frame-rate measurement was made. This was a **site-layout experiment**, not an active model revision. The independent [Manchester shopfront guide](https://www.manchester.gov.uk/__data/assets/file/0021/125175/shopfront_and_signage_design_guide.pdf#page=34) remained the public architectural context; the owner's original photo stayed private.

The paired actual-city captures place current main on the **left** and the scratch candidate on the **right** at matching front near/far, rear near and stair-side near camera poses. Both day and night use pinned Godot NG `26443087b`, AMD OpenGL Compatibility at 1280 × 800. The composites contain game captures only.

![Current Venue at left and rejected attached-mass candidate at right, daytime](../verification/venue-attached-mass-pilot-day-20261227.jpg)

![Current Venue at left and rejected attached-mass candidate at right, night](../verification/venue-attached-mass-pilot-night-20261227.jpg)

`tests/city_infill_access.gd` passed in the scratch copy: 39 destinations retained 2 m clearance, with 29 paths and four young trees. A separate scratch check passed 32 Venue approach samples, 32 Petal Power approach samples and a blocked point inside the new mass. The **unmodified** `tests/venue.gd` failed at line 52 because it requires exactly two building collision envelopes; the candidate added a third. Any future integration needs an explicit collision-test revision and renewed gameplay checks.

The taller front silhouette and immediate paving help, but the near side and rear become a large blank wall, and the upper windows glow too brightly at night. Most of the lot remains lawn, so the dense paved setting in the owner's reference is still absent. **Reject the pilot:** no source integration and no change to the provisional 50/100 score. Further site work should use a narrower articulated upper mass, controlled window lighting and a measured paved forecourt, then recheck the Venue and Petal Power approaches, collisions, day/night graphics and render cost.

## Rejected stepped-annex site pilot

A second isolated copy from current main `f178f210` tested a narrower 10.5 m rear extension with a set-back upper floor, side/rear windows, subdued window emission and a 12 × 5.2 m paved apron. The [Manchester City Council shopfront guide](https://www.manchester.gov.uk/__data/assets/file/0021/125175/shopfront_and_signage_design_guide.pdf#page=34) remained the independent architectural reference. The owner's original photograph was only inspected privately. The Venue GLB and Petal Power were untouched.

The paired actual-city captures show main at **left** and the scratch candidate at **right**, at matching front, rear and stair-side near/far poses in day and night. Pinned Godot NG `26443087b` rendered both at 1280 × 800 on AMD OpenGL Compatibility. The composites contain game imagery only.

![Current Venue at left and rejected stepped-annex candidate at right, daytime](../verification/venue-stepped-annex-pilot-day-20261227.jpg)

![Current Venue at left and rejected stepped-annex candidate at right, night](../verification/venue-stepped-annex-pilot-night-20261227.jpg)

In the scratch copy, the **unmodified** `tests/venue.gd` and `tests/city_infill_access.gd` passed, retaining Venue's 64 exterior approach points, 39 existing destinations with 2 m clearance, 29 paths and four young trees. A separate scratch check passed 32 Venue and 32 Petal Power route samples plus a blocked point inside the annex. The annex was classified as a generic roadside solid to keep Venue's existing exactly-two-building-envelope test unchanged; that collision classification would require architectural review before integration.

The annex added five batched material surfaces and 564 triangles. In matched held front views, daytime draws/primitives changed from **1422/125008** to **1432/126136**, and night from **1341/95640** to **1346/96204**. This is a local render-counter comparison, **not** a timed frame-rate result. Rear/side draw reductions came from occluding distant scenery and are not an FPS claim.

**Reject this pilot as well.** The wider paving and stepped front silhouette help, but the side/rear still read as a box tower that dominates the stair view, and the front adds 5–10 draws without a guarded frame-time result. No active source change or rating increase followed; Venue remains provisionally **50/100**, with the 99/100 goal open. Further work needs a more convincing side/rear building composition and a measured layout/performance review.

## Integrated forecourt paving, 27 December 2026

On main `46c9ef69`, a bounded site correction replaced Venue's short front slab and narrow door path with one continuous slab of the existing sidewalk material. The slab spans local x −5.82…4.20 and z 2.50…9.20, joining the established sidewalk at world z −55.60. It retains the imported salon, stair, doors, collision envelopes and neighboring Petal Power building. The owner's night photograph was consulted privately for the hard-paved setting; it is not included in the repository. The independent [Manchester shopfront guide](https://www.manchester.gov.uk/__data/assets/file/0021/125175/shopfront_and_signage_design_guide.pdf#page=34) remains the public context for the storefront and its street-facing apron.

The following captures are from the **integrated playable city**, pinned Godot NG `26443087b`, AMD OpenGL Compatibility at 1280 × 800. The scratch baseline/candidate used matching front and stair near/far camera positions in both day and night. These four retained images show the integrated near views and contain game imagery only.

![Integrated Venue front and paved forecourt by day](../verification/venue-forecourt-front-day-20261227.png)

![Integrated Venue front and paved forecourt at night](../verification/venue-forecourt-front-night-20261227.png)

![Integrated Venue stair and paved forecourt by day](../verification/venue-forecourt-stair-day-20261227.png)

![Integrated Venue stair and paved forecourt at night](../verification/venue-forecourt-stair-night-20261227.png)

The stair's first tread ends at local z 2.4725, leaving about 0.0275 m before the paving starts; its x span lies inside the slab. The new paving ends at the existing sidewalk, without extending into the road or the neighboring Petal Power lot. A normal `_walk` route from local (3.24, 9.15) reached the salon door at z 2.81 and returned to the sidewalk at z 9.30; sampled sidewalk-join foot heights stayed at 0.065 m. On the active source, `tests/venue.gd` passed its 64 approach points, and `tests/city_infill_access.gd` passed 39 destinations with 2 m clearance, 28 paths and four young trees.

The material, mesh type and collision registration are unchanged; the site now has **one fewer paving mesh**. In the fixed front-near view, day draws/primitives changed from 1854/168324 to 1853/168312; night changed from 1693/117784 to 1692/117772. Other camera views had unrelated culling differences between runs, so they are visual checks rather than isolated cost measurements. No guarded frame-time or Windows performance result is claimed. The broader apron improves site integration but does not resolve Venue's detached massing, rear wall or lighting; the conservative whole-building score remains **50/100**, with 99/100 still open.

## Stair lighting

The owner's private night photograph shows warm pools across the steps beside the glass corner. The imported staircase shared the handle's polished nickel. A surface override now gives the treads a matte finish, lighter leading edges and local spill from the four opal lamps. The handle retains its metal response. This approximation affects only the stair surface and does not illuminate passing people. The detached massing, solid stair side and open lawn still limit likeness to **50/100**.

[Original left and revised right, day and night from the street and near the first tread](../verification/venue-steps.jpg). The Venue test checked the four lamp positions against the imported geometry, both obstacles, 64 approach points, salon displays and worker. Pinned Godot NG on Linux llvmpipe Compatibility at 960 × 760 with a 56 m camera far plane and paused city. ABBA BAAB swapped only the surface override with six settling and twelve timed frames per block. Draw counts matched. The close night view improved but these views do not establish citywide performance.

| View | Draws | Original ms/frame | Revised ms/frame |
|---|---:|---:|---:|
| Street day | 190 | 20.15 | 20.23 |
| Street night | 109 | 19.44 | 19.16 |
| Close day | 181 | 27.45 | 27.00 |
| Close night | 109 | 26.29 | 25.00 |

## Forecourt stone and window light

The owner's private night photograph shows broad paving joints and warm light falling on the damp approach. The 10.02 × 6.7 m forecourt now uses twelve flags across and ten courses deep, fitted to the existing mesh. The pattern and dimensions are an interpretation. Light fades from the glazed frontage using the same night transition as the neighboring displays. This is a material approximation without moving shadows. The shared quay shader remains unchanged.

![Original left and revised right, dry street and wet close views in day and night lighting](../verification/venue-court.jpg)

Paused Linux llvmpipe Compatibility on the pinned engine at 960 × 760, far plane 56. Alternate sidewalk and stone in ABBA BAAB order with six settling frames and twelve timed frames per block. The street camera at local (-11,5,12) targets (-1,2.4,1). The close camera at (3,2,9) targets (-1,.35,3.8). Set wet to one on both finishes for the close views.

| View | Draws in both | Mean ms sidewalk → stone |
| --- | ---: | ---: |
| Dry street day | 190 | 24.53 → 23.84 |
| Dry street night | 109 | 24.14 → 22.93 |
| Wet close day | 515 | 34.50 → 35.91 |
| Wet close night | 390 | 35.94 → 36.96 |

Keep the close-view cost open. This comparison measures neither first-use shader compilation nor Windows gameplay. Venue passed 64 walking and scooter checks, the surrounding 39 destinations retained clearance and the weather transition test passed. The detached building and open lawn still limit likeness to 50/100.

## Wet paving shader trials

Keep the shader from d2b9dd78. Two candidates preserved all sampled RGB pairs but neither gave a reliable win. Both used the same close camera, engine, renderer and six-frame settling period as the forecourt comparison. For winter, set material snow cover to 0.86 and use the real ground work map to plough and grit a two-metre strip from local (0,3) to (0,8). The captures showed the exposed flags and grit inside the strip and snow outside it.

| Mean frame time in ms | Wet day | Wet night | Snow day | Snow night |
| --- | ---: | ---: | ---: | ---: |
| Combined changes, 48 frames each | 32.15 → 31.67 | 30.80 → 30.56 | — | — |
| Reversed order, 48 frames each | 31.43 → 30.97 | 30.94 → 30.97 | 29.93 → 31.61 | 30.10 → 29.96 |
| Joint only, 96 frames each | 35.62 → 36.20 | 30.38 → 31.86 | 29.74 → 29.80 | 29.41 → 29.13 |

The combined trial skipped inactive grit and lighting calculations and applied one smoothstep to the nearer normalized edge. The joint-only trial retained the original grit and light paths. Compare within each pair because the software renderer varied between launches. The winter regression test now checks the uploaded texture and its world bounds, inside and outside samples, and thaw cleanup. It does not measure FPS.

## Continuous stair landing

The owner’s night photograph shows an uninterrupted stair flight next to the salon. In the previous model the last tread stopped 86.5 mm short of the landing and 8 mm below it. A single closed profile now runs up to the door. The first comparison revealed a second painted edge on the flat landing, so the step shader now stops the stripes after the final riser. The existing solid gameplay footprint remains unchanged. The detached building and surroundings still limit the overall score to 50/100.

Blender 5.3.1 and Bob 1.3.1 rebuilt the salon with 10,598 triangles, down from 10,666. The generator checks manifold edges and winding. The Venue scene test casts 18 rays against the imported triangles across the tread, seam and landing.

[Day and night comparison, original on the left](../verification/venue-landing.jpg). Linux llvmpipe Compatibility at 960 × 760, paused city, ABBA BAAB, six settling frames then twelve measured frames per block. Mean frame time changed from 19.48 to 19.67 ms and 18.93 to 18.73 ms from the street, then 32.26 to 31.49 ms and 31.76 to 31.51 ms at the landing. The small differences do not establish a gameplay FPS improvement.

## Stair lights at dusk

[Matched views with the original on the left](../verification/venue-dusk.jpg). The owner's night photograph shows distinct warm stripes across the lower steps. The imported shell's opal fixtures now fade with the forecourt, including the upper gallery lights. The styling stations retain the imported material. Full daylight skips the four spill calculations and night increases the light on horizontal treads. These are local material effects. They do not cast light on people.

At 960 × 760 the close stair crop (453, 380) to (554, 591) changed from 134.04 to 130.22 in daylight and 42.69 to 46.86 at night on the 0–255 grayscale scale. The adjacent shopfront crop (680, 240) to (900, 520) matched pixel for pixel in both conditions. The Venue test covers half intensity, night, day and isolation from the original material.

Pinned Godot NG on Linux llvmpipe Compatibility, paused city, 56 m far plane, six settling frames per block. The first run used ABBA BAAB with twelve timed frames per block. The repeat reversed order and doubled the measured frames. Mean frame times in milliseconds follow.

| View | Original → revised | Reversed order |
|---|---:|---:|
| Street day | 23.47 → 23.04 | 20.43 → 20.11 |
| Street night | 23.10 → 22.32 | 18.87 → 19.01 |
| Steps day | 32.61 → 33.13 | 27.35 → 26.73 |
| Steps night | 29.51 → 30.62 | 25.40 → 25.54 |

Draw counts did not change. Both runs were slower at night near the stairs, by 1.11 and 0.14 ms. Retain the change for lighting quality. These results do not establish a general speedup or change the overall likeness rating.

## Rejected stair projection

A trial expanded four squared distances from the first fixture using the common rise and run. The quadratic expansion shared one projection across the four lamps. With 96 timed frames per variant in the same Linux setup, the close night view went from 25.53 to 25.20 ms. Moving closer and reversing the block order gave 27.89 to 28.03 ms. The nighttime street view went from 19.19 to 19.37 ms and then 18.95 to 18.55 ms. Only three and two RGB pixels respectively differed near the stairs, by at most two channel values. Keep the simpler direct offsets. A baked light field would need to distinguish treads from vertical risers at the same horizontal coordinates.

## Stair-side terrace

[Street, lobby, back and landing by day and night, earlier model at left](../verification/venue-terrace.jpg). The private owner photograph shows a doorway with a lit sidelight under a bicycle terrace next to the salon stair. The game now joins the terrace to the top landing, sets the door back from the stair cheek and extends the stone paving by four courses. The [salon site](https://www.thevenue.se/) identifies its Sjöstaden location. Its direct slideshow image did not load in the reference browser. The owner's photo remains the architectural reference. The [city bicycle side profile](https://schmidt-cykler.dk/vare/batavus-old-dutch/) informed the step-through frame, upright bar and rack. The cast wall joints, rear louvres and terrace dimensions are original interpretations.

The low addition fits under the salon eaves. The street view keeps the glass corner and vertical sign clear. The lobby is closed and the bicycle is scenery. The terrace shares the landing visually. The stair and terrace remain solid obstacles. The setting still lacks the surrounding apartment block and canal edge.

Rebuild with Blender 5.3.1 and Bob 1.3.1 via `blender -b --factory-startup --python-exit-code 1 -P tools/build_venue.py`. The Bob blank has a recessed opening. The stair cheeks use explicit triangle fans from the rear foot to prevent zero-area triangles on the exported pitch line. Different rail and post widths avoid coplanar faces at intersections.

[Source and reimported mesh sheets](../verification/venue-terrace-qa.jpg) cover front, side, top and oblique views. Both geometry audits passed with 13,122 instantiated triangles including both chairs. The register counts the shared chair once. Eight source and ten export warnings remain. The facade's 98.21% UV overlap includes repeated timber mapping and untextured parts. These coordinates cannot serve as a unique lightmap. Separate components and export splits account for duplicate vertices. Closed stair sections and movable chair feet retain hidden contact faces. No flickering was apparent in the sampled views.

The pinned Linux build passed the salon and infill checks, including 96 approach samples and clearance at 39 destinations. The door recess, fittings and bicycle raise detail from 62 to 65. The stair now joins an adjoining occupied frontage as in the reference, raising likeness from 50 to 55. Current provisional scores are S65, D65, C70, M55, L55 and I70. Materials and likeness set the minimum at **55/100**.

Linux llvmpipe Compatibility at 960 × 760, paused city, 56 m far plane, six settling frames then twelve measured per block, ABBA BAAB per view. Mean frame times in milliseconds and draws compare the earlier building and paving with the added terrace. These close views regressed. They do not measure Windows performance.

| View | Day ms | Night ms | Day draws | Night draws |
|---|---|---|---|---|
| Street | 19.63 → 20.58 | 19.16 → 20.82 | 181 → 183 | 103 → 105 |
| Door | 25.12 → 27.68 | 24.55 → 28.62 | 380 → 383 | 100 → 102 |
| Rear | 24.68 → 25.09 | 22.40 → 23.45 | 510 → 512 | 222 → 233 |
| Landing | 29.28 → 34.52 | 24.63 → 32.62 | 810 → 813 | 119 → 122 |

Two follow-up trials used the same cameras and sampling order with the terrace present in both variants. Compare within each run only because system load changed. A solid occluder inside the recessed block saved six draws from the rear and none elsewhere. All eight median times increased, so the occluder was discarded.

The second trial enabled backface culling on seven opaque facade finishes, including shared fittings. The stair shader and two-sided glazing stayed unchanged. Median block times fell in six views. At most eight pixels per 960 × 760 pair differed by at least 12 levels of absolute RGB difference converted to luminance. Reviewing the frames showed no missing surfaces. The final Blender export sets the flags directly. Reimport checks verify all seven active finishes and the glass. The rebuilt mesh retains identical vertex buffers and oriented triangles, with some stylist triangles reordered.

| View | Day ms, two-sided → culled | Night ms, two-sided → culled |
|---|---|---|
| Street | 31.84 → 29.21 | 28.85 → 29.84 |
| Door | 37.42 → 34.30 | 40.04 → 32.80 |
| Rear | 34.20 → 36.06 | 38.64 → 37.31 |
| Landing | 65.58 → 61.28 | 53.24 → 48.69 |

This reduces some of the terrace cost. A net improvement over the original smaller building remains unproven.

## Terrace finishes

The private street photograph shows a darker stair-side block than the previous almost white terrace. [Doka formwork imagery](https://www.doka.com/hu/news/news/framax-Xlife-plus-video) informed the restrained variation in the concrete. The shader uses the existing mineral texture. No source pixels were copied.

[Street, entrance and rear views](../verification/venue-finishes.jpg) compare the imported finish on the left with the new one on the right, by day and night. The shared mesh includes 40 concrete triangles, 72 rear vent triangles and 192 bicycle spoke triangles. Vertex positions distinguish the fittings above the deck and behind the wall. The Venue scenario checks all three corners of every triangle against those ranges. Recheck them when editing the terrace. The concrete has a darker foot and grain-dependent roughness. The slats and spokes use a satin metal response.

An initial three-texture trial made the doorway surround too dark and increased median frame time in five of six views. The second trial uses one mineral sample. The following table compares the original with that second trial in one paused drive on pinned Godot NG 26443087b under Linux Compatibility with llvmpipe. Each ABBA BAAB block settled for five frames and timed twelve. Values are median block means in milliseconds.

| Camera | Original | Revised | Draws in both |
| --- | ---: | ---: | ---: |
| Street day | 48.63 | 49.75 | 192 |
| Street night | 50.08 | 48.38 | 111 |
| Entrance day | 58.42 | 56.55 | 161 |
| Entrance night | 40.63 | 41.04 | 113 |
| Rear day | 64.71 | 63.74 | 717 |
| Rear night | 60.01 | 54.71 | 237 |

Results are mixed. No general FPS or Windows conclusion follows. The whole building stays at 55/100 because the standalone silhouette and simplified surroundings still differ from the street photograph.

## Residential wing

The private night photograph shows apartments rising above the timber salon. Its staircase now reaches a glazed door. Two stacked balconies with dark rails overlook the salon roof. The four-storey wing uses mapped terracotta plaster, pale window trim, a stone base and forty windows with day and night glazing. The [Sickla Udde study](https://bth.diva-portal.org/smash/get/diva2%3A833276/FULLTEXT04.pdf#page=20) gives neighbourhood context. The rear elevation, floor count and dimensions are estimates.

[Before and after](../verification/venue-apartments.jpg) shows the street, stair, elevated view, rear and night approach. The revised silhouette and plaster improve the provisional score from 55 to **60/100**. Shape scores 70, detail 65, colour 70, materials 60, likeness 60 and integration 70. The repeated rear windows, missing canal edge and simplified balcony railings remain visible differences.

Linux Godot NG 26443087b ran in Compatibility mode with llvmpipe at 960 × 760. For each paused view the test settled four frames and timed six per block in ABBA BAAB order. Medians of the block means follow. The first comparison toggled the wing and its occluder. The second kept the wing visible and toggled only its occluder.

| View | Original ms | Wing ms | Original → wing draws | Wing without → with occluder draws | Without → with occluder ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| Street | 62.70 | 69.95 | 136 → 148 | 148 → 148 | 58.79 → 59.53 |
| Landing | 58.70 | 62.44 | 102 → 113 | 113 → 113 | 70.25 → 69.18 |
| Rear | 60.13 | 70.21 | 203 → 193 | 215 → 193 | 82.96 → 72.08 |
| Elevated | 67.45 | 74.90 | 118 → 130 | 130 → 130 | 70.22 → 75.01 |
| Rear corner | 79.35 | 103.39 | 813 → 726 | 830 → 726 | 103.01 → 102.29 |
| Street at night | 64.50 | 75.39 | 93 → 101 | — | — |

The five daytime occlusion pairs were pixel-identical. The opaque core removed 22 and 104 draws in the rear views. The added building still cost time in all six views. Timings varied between runs and other local checks overlapped some samples. These measurements do not establish Windows or hardware GPU performance.

A discarded trial replaced the two solid layers of each window surround with open strips. It added 320 triangles without reducing draw calls. Median frame times improved in three views and regressed in three. The retained version uses six material batches and 2,534 triangles for the wing, excluding seasonal decorations.

The Venue test checks those batches, four registered building solids, separation from adjacent properties and props, all 96 approach points and winter work reset. The city infill and occlusion scenarios passed with 39 destinations clear and 153 occluders inside their shells.

## Glazed balcony guards

The supplied night photograph shows dark-framed glass balconies above the salon. The [Lyngdal glass railing examples](https://www.lyngdalglassrekkverk.no/copy-of-toppmontert-med-stolper) informed the slender posts and clear returns. The model approximates the tint and panel sizes. Each slab carries three front panes and two side panes. The panes extend 5 mm into the frame, and the corner posts now sit fully on the slab. Winter lights follow the revised rail.

[Six fixed camera comparisons](../verification/venue-balcony-glass.jpg) show the original, the revision and the OpenCV absolute difference at four times intensity. The daytime and night views retain the visible doors and salon. An additional winter inspection showed the bulbs along the outside edge of the rail.

Godot NG 26443087b on Linux with llvmpipe Compatibility at 960 × 760 recorded 127 → 128, 99 → 100, 91 → 92, 114 → 115, 79 → 80 and 51 → 52 draws. The ten double-sided panes share one transparent batch with shadows disabled. The wing now uses seven batches and 2,530 triangles excluding decorations. These counts establish no frame rate improvement. The Venue scenario checks the 20 glass triangles against the ten openings, the channels, posts, materials and approach paths.

Detail rises to 70 and likeness to 65. Shape 70, colour 70, materials 60 and integration 70 keep the provisional rating at **60/100**. The glass still lacks reflections of the surrounding street and the repeated rear windows remain simplified.

## Residential window lighting

In the supplied night photograph, warm window light breaks up the dark storeys behind the salon. [Mikael Olsson's HG7 photographs](https://divisare.com/projects/496568-dinelljohansson-mikael-olsson-hg7) show residential glazing behind deep balconies. The [Årstid floor lamp](https://www.ikea.co.id/en/products/luminaires/floor-lamps/arstid-art-00321317) informed the tapered shade and thin stem. The room layouts are invented.

The apartment pane shader now projects a wall behind the near curtain and blind. Light colour and lamp position vary with the existing blind layout. The first pass left the shades suspended. The retained revision adds stems that fade below pixel scale. Only the Venue residential batch enables this effect. Of 43 glazed openings, 21 have warm interiors at night. These are shallow shader interiors with no new room geometry, dynamic lights or street reflections.

[Six comparisons](../verification/venue-residential-light.jpg) show the original, revised view and OpenCV absolute difference. Six fixed cameras ran by day and night on Godot NG 26443087b, Linux Compatibility with llvmpipe at 960 × 760. All twelve draw counts matched, with seven wing batches and 2,530 triangles. The additional fragment work has no measured GPU timing yet.

From local (−3, 10, 7) looking at (0.4, 8, −2) with 48° vertical field of view, a lit pane at night changed from mean RGB (95, 78, 91) to (185, 151, 113) in the 33 × 25 pixel patch starting at (215, 426). The unlit pane above stayed blue at (18, 50, 85) in the 50 × 60 patch starting at (145, 80). The Venue test checks occupancy, dusk, day and night settings and all 96 approach points. The infill access test retained clearance for 39 destinations.

Materials rise from 60 to 65 for improved depth, fabric response and warm illumination. Shape 70, detail 70, colour 70, likeness 65 and integration 70 give **65/100** overall. The repeated room layouts and missing street reflections remain visible.
