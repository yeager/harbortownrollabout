# North pavilion and young oaks

[Original left and revised right](../verification/north-pavilion.jpg). Front and rear daylight, summer night and winter night. The open sides, rear glazing, applied graphics and timber seating take cues from [mmcité Geomere](https://www.mmcite.com/en/geomere). The footprint, timber support frame and opaque flat roof remain original park designs.

The previous 7.8 m windscreen was an opaque glowing slab. Three clear panels now meet at mullions between a sill and a beam. Two bands of dots make the screen visible from both approaches. A second beam supports the front joist ends. The rear collision wall and open front remain in place. The service courtyard still uses its separate illuminated entrance glass. A first trial broke that shared dependency and was discarded.

A mirrored one-panel test against white with no lighting exposed different transmission at normal incidence. The front and rear centre pixels measured 196 and 64 out of 255. Using the absolute view angle yielded 196 from both directions in the lit trial. The unshaded trial produced matching RGB (218, 232, 236) from both sides. The visual approximation lacks reflected scenery. The initial 55/100 review identified missing roof edge and post hardware. See the [revised joints](#post-and-roof-joints).

## Young oak

The four small trees share a model. The [Woodland Trust oak reference](https://www.woodlandtrust.org.uk/trees-woods-and-wildlife/british-trees/a-z-of-british-trees/english-oak) guides leaf shape and branching comparisons. The lobed leaves read well against the sky. Equal branch spacing, oversized leaves and identical crowns weaken the silhouette. Initial **50/100**.

Each tree reuses a tapered six-sided branch for eight limbs and 32 shoots. The root cap is omitted at the junction. The two bark meshes each use 1,504 triangles for a pair of trees. Each corresponding foliage mesh retains 1,536 triangles. The headless access test passed for 39 destinations, 28 paths, four registered trunks, the glazing geometry and the rear obstruction.

## Local measurements

Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers, Xvfb 960 × 760, isolated XDG paths. The isolated scenes compare c1c4317c against the revision in four ABBA rounds per view, five settling frames and 24 measured frames per block. One directional light. Camera offsets (4, 1, 10), (−4, 2, −10) and (−2, .4, 8) from local (0, 1.55, 0), with dim light for the third view. The isolated scenes exclude external terrain and paths.

The rain garden isolates the oak change. The lot fell from 13,544 to 11,784 triangles. Mean ms per frame were 9.99 → 9.62, 13.69 → 13.13 and 12.69 → 12.29. The revision was faster in 22 of 24 paired blocks.

The initial lit glass trial on the pavilion lot fell from 7,292 to 5,562 triangles. Isolated frame times were 8.60 → 8.55, 7.68 → 7.45 and 8.16 → 8.31 ms. In separate full-city launches with six settling and twelve timed frames, the four pictured views took 18.28 → 19.14, 23.44 → 25.33, 16.99 → 17.17 and 27.52 → 28.83 ms. Each lost one draw call but all four ran slower in that comparison.

To control for launch variation, a temporary probe swapped only the pavilion lot in a paused city. Three ABBA rounds per view, four settling and twelve timed frames per block. The fourth view uses offset (3, 1, −9). The lit version took 24.53 → 25.55, 26.57 → 26.81, 17.03 → 17.39 and 29.93 → 31.03 ms. Reject per-pixel lighting on this screen.

An unshaded screen with a daylight tint uniform took 18.55 → 18.89, 24.53 → 24.93, 17.17 → 17.19 and 28.31 → 28.97 ms against the original. The final candidate also maps wood and roof detail via box UVs to reduce texture sampling. The bench origins were lowered by 115 mm to put the steel feet on the paving.

Final same-city results in image order were 18.44 → 17.72, 23.74 → 24.32, 17.26 → 16.64 and 27.84 → 28.62 ms. Both front views improved. The rear views still cost 0.58 and 0.78 ms more. These are local static views only. The final access test also checked bench contact and the screen tint at both ends of a day/night cycle.

## Leaf attachment

[City comparison, original left](../verification/oak-stems.jpg). The Woodland Trust reference above guided the revised crown and alternate leaves. The mask runs horizontally from the stem at UV2 (0.07, 0.50). The old vertical cards floated off the twig. The revised indexed cards crop transparent margins, share four vertices per blade and weight wind displacement toward the free end. Only the four infill oaks opt into that wind setting. Each crown uses repeatable local variation in branch length, angle, shoot placement and leaf size. Provisional shape rises to 60 and reference fit to 55, setting 55/100 overall. Blades remain enlarged for distance readability and secondary twigs are sparse.

Godot NG 26443087b passed city_infill_access. The test reconstructs 1,536 stem positions in the two foliage batches, checks their alignment along each shoot and verifies all 128 terminal stems against bark geometry. It checks the wind flag without measuring displacement during animation. All 39 destinations stayed clear.

Linux llvmpipe Compatibility at 960 × 760 against 0dd25176. The original geometry used the updated shader with pinning disabled. Four ABBA passes with five settling and 24 timed frames per block on the isolated rain lot gave mean frame times of 5.36 → 4.31 ms for one crown, 16.00 → 12.16 ms close and 13.69 → 12.75 ms for the dim pair. The city used three ABBA passes with four settling and twelve timed frames per block. Overview averaged 45.74 → 45.35 ms and close-up 41.50 → 36.67 ms with unchanged draw counts. These stationary views do not establish citywide driving or Windows performance.

## Young oak bark

The previous angular coordinates followed the whole plot after batching, leaving the stems almost smooth. Each tapered cylinder now uses its own UV wrap for interrupted grooves, normal relief and roughness. The Woodland Trust reference above informs the grey brown colour and fissures. Material rises from 55 to 60. The regular spacing of branches and grooves still limits detail and likeness. Overall **55/100**.

![West rain garden in daylight, original left and revised right](../verification/young-oak-bark.jpg)

Pinned Linux Compatibility on llvmpipe at 960 × 760. Median block means in milliseconds, original then revised. The isolated plot retained 7,864 triangles. Four ABBA cycles of 24 measured frames after five settling frames gave 7.85 to 7.75 at walking distance, 2.59 to 2.55 close and 14.71 to 14.87 in the dim wide view. In the paused city, three ABBA cycles of 12 measured frames after four settling frames gave 45.04 to 45.23 and 34.03 to 34.13. Draw counts stayed at 2,375 and 2,478 respectively. No demonstrated frame rate improvement. The city access test checked the base seams, tangents, leaf attachment and geometry budgets across both parks.

## Oak crown

The central shoot now rises from just below the trunk cap. Staggered branch collars and alternating side shoots break up the repeating fan. Smaller terminal leaves expose more of the branching structure. The [Woodland Trust reference](https://www.woodlandtrust.org.uk/trees-woods-and-wildlife/british-trees/a-z-of-british-trees/english-oak) describes clustered leaves about 10 cm long. The previous cards reached 35 cm. New cards reach 27.6 cm and terminal cards stay under 20 cm, compared with the [1.8 m bench in the isolated rain garden](../verification/oak-bench.jpg). The access test checks both limits on four trees and verifies twig attachment. Detail rises to 60. The sparse crown and remaining scale difference keep likeness and overall quality at **55/100**.

![Daylight city views, original left and revised right](../verification/oak-crown.jpg)

Same Linux software renderer and block sampling as the bark review, now aimed at the canopy. Isolated median block means in ms moved from 5.95 to 6.01, 16.87 to 15.52 close and 12.67 to 12.51 wide in dim light. The first isolated view overlapped the tail of the earlier trial. Both plots had 7,864 triangles. Paused city measurements moved from 45.02 to 45.34 at 2,070 draws and 41.65 to 40.17 close at 2,415 draws. The close view improved in both settings. Wider views were mixed.

## Oak leaf sprays

The four young oaks now use five lobed leaves on each shared stem. The existing oak mask supplied the outlines and veins. The [Woodland Trust description](https://www.woodlandtrust.org.uk/trees-woods-and-wildlife/british-trees/a-z-of-british-trees/english-oak) informed the clustered arrangement and target blade length. At full size the 0.22–0.31 m scale times 0.87 of the source outline times 0.41–0.47 yields about 8–13 cm per blade. Tip leaves taper further. The trunk, twig positions and mature oak material are unchanged. The access test checks the imported mask, cropped bounds, stem opacity and mipmap presence. Eight mip levels were verified after reimport.

![Previous left and grouped leaves right, west rain garden](../verification/oak-sprays.jpg)

In daylight, the finer leaf clusters and broken shadow read at walking distance. Some gaps remain and the five blades share a plane. Likeness and minimum score rise to **60/100**. A ten-card trial left larger gaps and failed to improve any of the three isolated views versus the previous single leaves. It also changed subsequent seeded branching. Keep twelve cards per shoot.

Same Linux software renderer, views and sampling as the crown review. Isolated median block means in ms changed from 3.79 to 3.92, 11.96 to 12.78 close and 11.88 to 12.16 wide. The paused city changed from 44.67 to 43.80 at walking distance and 32.67 to 33.17 close. Draw counts remained 2,070 and 2,415. This visual change adds no geometry and demonstrates no general speed gain.

## Post and roof joints

The [Geomere shelter photograph](https://www.mmcite.com/upload/2248-ge-geomere-steel-glass-bus-shelter-07-gallery-large-1024x0.jpg) from [mmcité](https://www.mmcite.com/en/geomere) shows a thin projecting roof edge and narrow steel framing around the glass. The [in-game comparison](../verification/north-pavilion-joints.jpg) pairs the previous lot on the left with the new one on the right, from the front and back by day, then on summer and winter nights.

The timber soffit sits below a 40 mm roof cap with a 50 mm projection. Each post sits in a graphite shoe on a 260 mm square plate. The beam saddles meet the front and rear beams. The glazing bars now meet the sill at 350 mm above the lot origin. An initial steelwork check caught the old lower ends extending 65 mm beneath the paving. After correction the access test verified all four plate and saddle locations, the glass wall and the open entrance. All 39 existing destinations retained two metres of clearance.

Detail and reference likeness rise from 55 to 60. The slim cap and steel screen frame bring the shelter closer to the reference, while the exposed timber beams, opaque roof and simplified unreflective glass limit the comparison. The provisional overall rating is **60/100**. The design adds 204 triangles to the procedural lot (5,562 to 5,766). The steel hardware shares the bench batch. Box surfaces reuse the residential materials and UVs.

Godot NG 26443087b on Linux Compatibility with eight llvmpipe workers at 960 × 760. The paused city swapped only the pavilion lot against 98e0f7a3. Three ABBA rounds per view, four settling and twelve timed frames per block gave 72 timed frames per version per view.

| View | Original ms | Revised ms | Draws in both |
| --- | ---: | ---: | ---: |
| Front daylight | 29.70 | 28.91 | 101 |
| Rear daylight | 41.30 | 39.28 | 605 |
| Summer night | 22.98 | 25.00 | 36 |
| Winter night | 37.70 | 38.50 | 304 |

Night views cost more time and day views cost less. No general FPS gain is established.
