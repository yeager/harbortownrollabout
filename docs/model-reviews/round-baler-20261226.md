# Tractor and round baler

The generic model uses a compact cab tractor, a PTO-driven drawbar, a front pickup reel, a closed bale chamber and a hinged rear gate. The references informed the overall proportions and component placement. The model does not reproduce a specific manufacturer's machine.

## References

- [KRONE Bellima round baler](https://www.krone-agriculture.com/en/products/round-balers/bellima) — chamber, pickup and drawbar layout.
- [KRONE Fortima round baler](https://www.krone-agriculture.com/en/products/round-balers/fortima) — pickup and rear gate arrangement.

## Sources and integration

Bob 1.2 generates the rounded bonnet and chamber enclosure from `tools/baler_tractor_hood.pipe` and `tools/round_baler_cover.pipe`. Rebuild them with:

```sh
bob eval --strict tools/baler_tractor_hood.pipe --out vehicles/baler_tractor_hood.glb
bob eval --strict tools/round_baler_cover.pipe --out vehicles/round_baler_cover.glb
```

`environment/round_baler_model.gd` adds the cab, wheels, steering, pickup and gate. The tractor faces local -Z. The model returns seat and boarding markers, a steering wheel, two steering knuckles, six wheel pivots with radius metadata, a pickup pivot and a rear gate pivot. Rotate the pickup around X and the gate around negative X to open it. Fixed opaque parts are merged by finish within each moving assembly.

## Verification

Bob strict evaluation succeeded for both source files. A Godot 4.8 headless probe instantiated the model, checked the six wheel pivots and two steering knuckles, and rotated the pickup and gate without errors. Imported mesh bounds matched the expected dimensions. In-game visual and interaction checks remain dependent on the mission integration.

## Crop press roller — 2026-12-27

The [KRONE Bellima pickup reference](https://www.krone-agriculture.com/en/products/round-balers/bellima/page) shows and describes a crosswise crop press roller above the pickup tines. The generic game baler had only the lower reel. `tools/baler_press_roller.pipe` adds a 1.66 m wide, 0.27 m diameter Bob 1.3.1 roller. The fixed steel part joins the existing baler steel material batch; the pickup pivot, tines, gate, road envelope and collision bounds are unchanged. This represents the roller's visible form, without a separate rotation or height adjustment.

Bob strict evaluation passed: one watertight genus-zero surface, 68 triangles. The fixed roller's centre at local (0, 1.05, 3.62) is about 0.63 m from the pickup pivot in the vertical/longitudinal plane. The maximum existing tine reach is 0.41 m and roller radius is 0.135 m, leaving approximately 0.08 m swept clearance. Pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` imported the GLB and passed `tests/round_baler_job.gd` and `tests/workplace_selection.gd`.

Matched AMD OpenGL Compatibility city views show the crosswise roller while retaining pickup access: [front control](../verification/baler-press-roller-control-front-day.png) · [front candidate](../verification/baler-press-roller-candidate-front-day.png) · [angle control](../verification/baler-press-roller-control-angle-day.png) · [angle candidate](../verification/baler-press-roller-candidate-angle-day.png) · [night control](../verification/baler-press-roller-control-angle-night.png) · [night candidate](../verification/baler-press-roller-candidate-angle-night.png). Draws matched in all four paired views: front day 103, angle day 114, front night 181, angle night 110. Submitted primitives rose by 204 in each, corresponding to the 68 source triangles in three render passes. These counts do not measure gameplay FPS or Windows rendering. Roller mount geometry, operation and full 99/100 model quality remain open.

## Tractor rear fenders — 2026-12-27

The [official CLAAS ARION product photo](https://www.claas.com/caas/claas/media/1345156/data/a1227269924bdef6c1f03f86d57467ff#page=1) and [rear fender options](https://www.claas.com/caas/claas/media/66064/data/d7a65506e1ef855fd29b88f953ba2ec2#page=83) show formed guards above the large rear tires. The generic tractor previously had two straight boxes whose lower faces cut through the tire crowns. `tools/baler_tractor_rear_fender.pipe` makes one shared pressed arch for the two rear wheels. Rebuild with `bob eval --strict tools/baler_tractor_rear_fender.pipe --out vehicles/baler_tractor_rear_fender.glb`. The original green runtime paint and wheel pivots are retained. The existing rear lamps were moved up 0.15 m to remain visible above the rear lip.

Bob 1.3.1 strict evaluation passed: one watertight 34-face mesh. Each arch replaces a 12-triangle box with 68 triangles, adding 112 source triangles across both fenders while keeping the draw count unchanged. A sampled full wheel revolution using a conservative 0.90 m tread radius cleared the arch underside by at least 0.055 m. Steering uses the separate front knuckles, so rear tire clearance does not vary with steering. The pinned Godot NG 4.8 round-baler driving/job and workplace-selection tests passed, including leaving and reboarding.

Matched 1280 × 800 actual-city AMD OpenGL Compatibility views show the correction: [side baseline](../verification/baler-fender-baseline-side-day.png) · [side candidate](../verification/baler-fender-candidate-side-day.png) · [oblique baseline](../verification/baler-fender-baseline-oblique-day.png) · [oblique candidate](../verification/baler-fender-candidate-oblique-day.png) · [night baseline](../verification/baler-fender-baseline-oblique-night.png) · [night candidate](../verification/baler-fender-candidate-oblique-night.png). Draws before/after matched: day side 325/325, day oblique 1,414/1,414, night side 237/237 and night oblique 859/859. Submitted primitives increased by 224 in each view, corresponding to the 112 source triangles across two passes. These are geometry and visibility checks, not a frame-time or Windows result. Fine fender fasteners, accurate lamp clusters and exact reference likeness remain open.

## Tractor axles and hubs

The tractor wheels previously ended at flat discs with open space between the inner rims and chassis. Front and rear axle housings now connect the wheel centres. A wider differential housing meets the chassis. A cradle spans the 90 mm vertical gap under the bonnet. A dark grille, six slats and smaller inset lamp surrounds break up the green nose.

The [tractor wheel close-up](https://assets.machinerypete.com/uploads/image/processed_image/30079032/img_2_.axd), [front differential housing](https://www.ebay.com/itm/375627721033) and [front grille and headlamp layout](https://minnesotaequipment.com/wp-content/uploads/2023/10/Download-Asset_55422.jpg) informed the design. The generic tractor retains its original green finish. The bolt count, proportions and six slats are artistic choices.

Rebuild using Bob 1.3.1 with `bob eval --strict tools/baler_tractor_hub.pipe --out vehicles/baler_tractor_hub.glb`. Bob inspection reported one watertight 512-triangle mesh with no boundary or non-manifold edges. Four wheels share the stepped cap with six hex heads and a satin steel finish. The mesh rotates with the wheel and receives shadows without casting a separate shadow. The job test checks seating against each rim, outward orientation and centre stability during rotation at steering angles of −0.5, 0 and +0.5 radians.

Detail rises from 55 to 65, material from 50 to 55 and the provisional minimum from 50 to 55. Rim dishes, agricultural tyre profiles and chamber panels remain simplified.

### Pickup geometry and cost

Before simplifying the pickup, the two wheel close-ups were slower despite fewer draws. The reel has 90 narrow fingers with their roots inside the transverse bars. Their shared mesh now uses eight sides instead of 24 and omits the buried bottom cap. Radius, reach, spacing and rotation are unchanged. The rest of the yard still uses the original cylinder cache.

The round baler job passed steering, collection, ejection, reward, restore and reset checks. Workplace selection passed. [Matched captures](../verification/baler-tractor-hubs.jpg) show the original on the left. Godot NG 26443087b on Linux llvmpipe Compatibility at 960 × 760, paused farm scene, seed 74, 45 m far plane, operator hidden in both versions, ABBA BAAB, four warmup frames and ten measured per block. The comparison covers the complete tractor and implement.

| Camera | Mean ms original → revised | Draws | Rendered primitives |
|---|---|---|---|
| Front | 66.69 → 66.19 | 341 → 336 | 1,697,290 → 1,681,038 |
| Front hub | 87.28 → 79.96 | 249 → 242 | 1,663,044 → 1,652,280 |
| Rear hub | 19.02 → 18.06 | 115 → 113 | 55,058 → 38,250 |
| Pickup | 19.03 → 18.02 | 87 → 87 | 52,074 → 39,114 |

All four short samples had lower mean frame times. Timing varies with background load. These measurements do not establish Windows or hardware GPU performance.

## Rear gate reflectors

The [HELLA 002 020 trailer reflector](https://www.hella.com/soe/en/Products/Product-detail-4957/?pid=3431) informed the upright triangle, dark backing and red lens. The game uses a glossy opaque finish without optical retroreflection. Keep the 55/100 material score for the full assembly.

Run `bob eval --strict tools/baler_reflector.pipe --out vehicles/baler_reflector.glb` with Bob 1.3.1. Inspection of the exported mesh found 50 triangles, no open edges and no non-manifold edges. The original 116-triangle trial used more corner segments. Both plates share the rib finish, and both lenses share a second finish. Each lens seats 1 mm into its plate. The rear face lies 315.5 mm behind the hinge along local Z. Moving the ribs from 340 to 331.5 mm closes the previous 7 mm gap and seats them by 1.5 mm. Shorter ribs clear the new plates and the top rib stays below the curved shoulder.

The first temporary motion probe compared transformed positions with Godot's default tolerance. At this map location the world-to-gate round trip introduced up to 0.0123 mm of position error. The regression uses a 0.1 mm tolerance and checks orientation separately at 61 hinge angles from 0 to −0.6 radians.

[Inspection views, original left](../verification/baler-rear-gate.jpg) on Linux Godot NG 26443087b with llvmpipe at 960 × 760. Alternate the old and new implementations in one scene, four warmup frames and ten measured frames per block, four blocks per implementation and camera. With the far plane at 45 m the original and revised gate used the same draw counts (183 closed, 191 close, 187 open). Mean frame times in ms were 26.27 → 26.39, 28.73 → 34.22 and 23.99 → 24.74. The close inspection view places the camera 0.67 m from one reflector. Disabling lens shadows reduced draw calls but the close view still took 33.97 ms against 29.62. Moving the cover to the end of the scene tree also failed to recover the difference. Discard both trials.

Using the regular 58° driving camera at (0, 4.2, 8) looking toward (0, 1.3, −1) with the normal far plane, the lower gate falls mostly outside the image. Closed, orbit at 0.55 radians and raised views measured 37.17 → 36.62, 31.15 → 32.08 and 36.10 → 37.02 ms respectively. Draw counts remained 485, 310 and 485. These fixed views show no consistent performance gain and do not measure Windows performance. The round baler job passed driving, steering, collection, ejection, reward, restore and reset checks.

## Chevron tread and shared wheel meshes

Compare the [BKT TR 135 agricultural tread](https://commercial.bkt-tires.com/pattern/tr-135/) and the [tractor wheel photograph](https://assets.machinerypete.com/uploads/image/processed_image/30079032/img_2_.axd). The four powered tyres now carry 16 forward-pointing chevrons each. The two implement tyres retain 18 straight blocks. All six casings use matte rubber with roughness 0.82. The cylinders still have square shoulders, and the chamber lacks the panel finish of the reference. Keep the 55/100 material rating.

Rebuild with `bob eval --strict tools/baler_tractor_tread.pipe --out vehicles/baler_tractor_tread.glb`. Bob 1.3.1 found 12 vertices, 20 triangles and no open or non-manifold edges. The three cross sections set each outer corner on the unit circle. Use uniform scaling to preserve the face normals when merging. Each tractor tyre gains 104 triangles. Building one surface for each axle pair replaces 108 temporary tread nodes and six separate tread batches. The hubs and steering pivots remain independent.

### Rolling and construction checks

On pinned Linux Godot NG 26443087b the first flat chevron trial left gaps of up to 4.41 mm at the front and 7.92 mm at the rear. Projecting the final imported wheel vertices onto the ground normal every half degree gave maximum gaps of 1.03 and 1.85 mm respectively. These are geometric measurements on level ground. The two straight-block implement tyres retain their existing maximum projection of 4.22 mm beyond the nominal radius. The round baler regression checks both tractor sizes over 720 positions, the forward edge, three shared meshes, steering, the moving gate and the job cycle.

For the headless assembly test compare 34068a4f with the revision in one active round baler scene. Alternate ABBA BAAB, discard the first block and run 12 more. Time only a fresh model builder and its build call under a hidden fixture, freeing the fixture outside the timer. Across 48 builds per version median time fell from 3.077 to 2.516 ms and p95 from 4.167 to 3.529 ms. This measures construction during setup.

### Paired wheel rendering

Use Godot NG 26443087b on Linux with software OpenGL, eight llvmpipe threads, 960 × 760. Place the old and revised assemblies at the same transform in the round baler activity. Alternate visibility with the simulation held still. Render four warmup frames and time ten frames per block. Repeat ABBA BAAB, then invert the order in a fresh process. Times are mean ms per frame across four blocks per implementation. The last two views use the 58° driving camera at zero and 0.55 radians of orbit.

The first version rendered the full tread in shadow passes. Draw counts fell, but the normal driving view was slower in both orders.

| Camera | First ms | First draws | Reverse ms | Reverse draws |
| --- | ---: | ---: | ---: | ---: |
| Front | 78.13 → 78.40 | 406 → 392 | 76.03 → 76.26 | 405 → 391 |
| Front wheel | 111.70 → 116.54 | 317 → 302 | 112.45 → 112.73 | 316 → 301 |
| Rear wheel | 28.42 → 27.80 | 161 → 154 | 29.27 → 28.53 | 161 → 154 |
| Driving camera | 26.27 → 27.54 | 172 → 158 | 28.94 → 31.21 | 172 → 158 |
| Orbit | 25.85 → 25.31 | 173 → 159 | 28.12 → 28.48 | 172 → 158 |

The [final assembly](../verification/baler-chevron-tread.jpg) uses a shadow-only cylinder at 98.5% of the rolling radius. This retains the tyre silhouette while omitting individual grooves from its cast shadow. The original appears on the left in each view. Repeat the paired comparison against 34068a4f with this shadow in both test orders.

| Camera | First ms | First draws | Reverse ms | Reverse draws |
| --- | ---: | ---: | ---: | ---: |
| Rear wheel | 27.78 → 27.82 | 160 → 153 | 27.28 → 26.18 | 160 → 153 |
| Driving camera | 26.19 → 26.62 | 172 → 158 | 25.17 → 23.87 | 172 → 158 |
| Orbit | 21.14 → 20.22 | 171 → 157 | 22.03 → 22.81 | 170 → 156 |

The driving camera used 1,312 fewer rendered primitives in both orders. Frame times varied with order. No overall FPS or Windows conclusion follows. Repeating the construction test with shadow proxies gave 2.821 → 2.286 ms median and 3.064 → 2.417 ms p95. The prior 3.077 → 2.516 ms comparison used full tread shadows.

The final round baler and workplace selection regressions passed, including profile resume and returning to road vehicles. Single extra front and front-wheel inspection samples measured 78.71 → 75.83 and 111.20 → 116.22 ms. The latter close-up remains a performance concern.

## Sealed beam headlamps

The previous flat cream rectangles had no housing or curved lens. The [164089AS tractor sealed beam assembly](https://www.disenparts.com/12-volt-sealed-beam-headlight-assembly-164089as.html) informed the circular lens and dark perimeter. The generic tractor retains its own grille layout. Bob 1.3.1 checked the bonnet source in strict mode. The game keeps the existing bonnet asset. The paired lamp geometry is procedural in the tractor script.

[Before and after, old on the left](../verification/baler-sealed-beams.jpg). The 198 mm housings overlap the front panel by 4.5 mm and share one 160-triangle surface with vertex colours. The grille casts the nose shadow. The lenses have no independent shadow or beam projection. The close view still shows faceting around the perimeter and lacks fluted glass. Keep the overall rating provisional.

On pinned Godot NG 26443087b with Linux llvmpipe at 960 × 760, switch between 6a4afa96 and the new tractor in the same round baler session, seed 74, new/old/old/new. Warm four frames and measure ten per block.

| View | Draws old → new | Additional primitives | Mean ms old → new |
| --- | ---: | ---: | ---: |
| Front | 271 → 270 | 112 | 31.46 → 30.09 |
| Close | 283 → 282 | 112 | 46.90 → 48.62 |
| Oblique | 156 → 154 | 88 | 31.06 → 30.37 |

These short samples show mixed frame times. No overall speedup or Windows result is established.

The round baler job and workplace selection tests passed, including lamp bounds, steering, collection, ejection, restore and reset.

## Fluted glass and grille louvers

The [replacement tractor glass lens](https://www.bb-customcircuits.com/product-page/cha-1513b-01-new-replacement-glass-headlight-fluted-lens-models-using-5-lens) describes fluted glass. The [Sparex S.75936 grille](https://farmingparts.com/products/front-grille-s-75936) illustrates horizontal louvers. The flute spacing and slat angle are artistic choices for this generic tractor.

[Front, close and oblique views with 2ad07583 on the left](../verification/baler-fluted-glass.jpg). Each rim now has 32 segments. A shared 128 × 128 normal map fades the ribs at the bezel and uses mipmaps for distant views. The six slats have a thinner edge and tilt down towards the front. The grille still uses the original solid backing.

Repeat the preceding test in both orders. Each comparison kept the same draw count and added 160 rendered primitives. Timings are mean milliseconds per frame on Linux software OpenGL.

| View | New first, old → new | Old first, old → new |
| --- | ---: | ---: |
| Front | 38.78 → 42.39 | 43.07 → 41.95 |
| Close | 74.86 → 74.95 | 56.46 → 57.87 |
| Oblique | 51.15 → 52.53 | 34.27 → 38.16 |

The oblique inspection slowed in both orders. These results do not establish hardware or Windows performance.

Rear and orbit views used 145 draws per frame throughout. The first comparison (40 timed frames per version per view) gave 31.01 → 34.16 and 24.03 → 25.87 ms. The two rear image pairs were pixel-identical. Reversing the starting order and doubling to 80 timed frames per version gave 28.56 → 28.56 and 29.99 → 30.14 ms. The round baler job, workplace selection and rating register checks passed. The test now checks the normal map, tangent and UV counts and paired mesh triangle budget.
