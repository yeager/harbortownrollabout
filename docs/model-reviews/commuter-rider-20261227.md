# Commuter and café courier

Both traffic cyclists now use the second fictional adult from the [Tripo resident pilot](tripo-resident-pilot-20261226.md). The café courier uses the same rig standing beside the bicycle. No photos, private player avatars or additional generation credits were used. The existing hand-painted-looking olive pullover, dark trousers and hair come from the generated texture.

The [commuting posture reference](https://www.lecyclo.com/es-es/blogs/conseils/s-habiller-pour-aller-au-travail-a-velo-astuces-pour-le-velotaf), [Gazelle city bikes](https://www.gazellebikes.com/en-gb/bikes/retro-bikes) and [Selle Royal Vivo Moderate](https://www.selleroyal.com/nl-nl/products/zadels-vivo-moderate-zwart-84f2hr0a08x14) informed the riding position, frame and flared seat. No reference artwork is embedded.

## Geometry and fitting

Tripo H3.5 text generation, P2 retopology and Mixamo preset rig. Source GLB SHA-256 `d495f5aee2d3196729b8705099e55ec703314d70e2bef5daa742cc950477dbcc`. The shipped derivative retains the 65 bones, skin weights and 24,472 rider triangles. It uses generic material names and 1024-pixel maps resized with Lanczos. Bob 1.3.1 found 284 open and 28 non-manifold edges on the original and the derivative. Blender 5.3.1 reimported both. The auxiliary bone display sphere is excluded from the rider count.

The [generator](../../tools/build_environment.py) builds the bicycle and helmet without the old round figure. The saddle now has a narrow nose, rear padding and support rails. Triangulating both folded guard caps across the sheet thickness removed a zero-area triangle on the rear guard. Blender reimport counted 125 bicycle meshes with UVs, 25,064 triangles and zero faces under 1e-12 square units. Bob found closed saddle, stays and guards with no non-manifold edges.

The [rider script](../../scripts/bicycle_pedals.gd) bends the hips and spine, keeps the gaze ahead and fits the wrists, knuckles and fingers to the grips. The first render left both wrists short of the handlebar. A second fit corrected the reach. Keeping the original two-sided material covered a shoulder gap visible in the single-sided trial. The seated riders use a shared 128-interval leg rotation table indexed by road distance. The stationary courier keeps both feet on the pavement, holds the bike with one hand and looks toward the street.

![Traffic cyclists and stationary café courier in daylight](../verification/commuter-rider-20261227.jpg)

## Runtime and review limits

Godot NG 26443087b on AMD Linux. Captured six 960 × 760 daylight views under software OpenGL with a 105 m camera far plane. The front and rear views include a 0.67 m pedal advance. The courier wears a yellow helmet and turns toward the street. The two moving riders still look alike. The torso stays fixed as the legs cycle, the helmet has simple vents and the shoulder fold remains sharp in close-up. The overall estimate is 65/100 using the weakest axis. Night, rain and crowded views need a separate review.

| Axis | Estimate | Evidence |
| --- | ---: | --- |
| Silhouette | 80 | Human waist and shoulders, bent elbows and visible saddle support |
| Detail | 75 | Individual fingers, facial features, rails and chin straps, simple helmet |
| Colour | 70 | Legible against asphalt, repeated olive jersey |
| Materials | 65 | Textured clothing and skin, strong highlights on hair and helmet |
| Likeness | 75 | Recognisable commuter posture, limited upper-body movement |
| Integration | 70 | Seated grip and crank motion, planted courier, repeated identity |

The original scene at 6de6547d used 166 mesh instances with pedals. The replacement uses 130. The new rider adds net geometry, with 49,536 bicycle and rider triangles before runtime fittings versus 38,548 originally. Six alternating 2,000-call blocks at 0.045 m per advance measured 2.31–2.36 µs per original call and 1.78–1.84 µs for the new version. Solving inverse kinematics every call had cost 4.43–4.57 µs. This isolated script timer excludes initialization, skinning, rendering and frame scheduling. No overall FPS or Windows claim follows.

The final export passed traffic_turn_indicators, vehicle_occupancy, junction_queue, carton_audio and vehicle_gallery_drive. Each cyclist ran through a full forward and reverse turn with 256 intervals per direction and two stopped samples. The test checks ankle targets to 1 mm in model space, segment lengths, crank endpoints and middle knuckle proximity. It does not measure skin penetration or guarantee hand contact at every fingertip.

## Upper body motion

The original 58° spine rotation placed the left wrist about 5 mm short of its intended position. With the commuting posture reference above, increasing the forward lean by 3° leaves room for elbow flexion. The spine now twists up to 3° around the line from spine to neck. The neck counter-rotates to keep the gaze and helmet steady. The hands are solved against the grips for each baked sample. The 129 samples hold 14 rotations each instead of six. The standing courier has no cycling joints in the playback list.

The [traffic test](../../tests/traffic_turn_indicators.gd) passed both cyclists through 256 steps each way and two stationary samples. Wrists stayed within 0.1 mm of their targets and the head stayed within 0.1 mm of its starting point. The left shoulder moved up to 9.55 mm vertically from neutral in a separate forward sweep. The carton audio and delivery scenario also passed.

![Opposite pedal phases, side view and six in-game views](../verification/commuter-motion-20261227.jpg)

The first version cost 2.08–2.10 µs per advance against 1.74–1.77 µs at cefeff6b. Direct typed crank and tread references removed repeated dictionary lookups. A fresh isolated Linux headless run of six alternating blocks of 2,000 advances at 0.045 m per call measured 1.70–1.79 µs updated and 1.82–1.84 µs original. Both had 130 meshes. Timing excludes baking, skinning and rendering. The daylight captures use pinned Godot NG 26443087b with software OpenGL. The shoulder fabric still pinches and the shared identity remains obvious. Keep the previous quality estimate pending wider review.

## Grip contact and clothing

The old wrist target and 75 mm knuckle tolerance allowed an open hand to pass. Close views showed fingers curving in front of the rubber and thumbs missing its rear face. Each imported grip measures 97 mm along the handlebar and 50 mm across. Use its transformed bounds, place the middle knuckle above the rubber and work back along each hand's own palm length. Curl each finger around the bar based on bone length and bring the thumb underneath from the opposite side. The standing courier uses the right hand on the near grip and keeps the other arm relaxed. The per-frame update still interpolates the shared motion table.

![Original, updated and updated underside. Rows show the right hand, left hand and standing courier.](../verification/commuter-grips-20261227.jpg)

The [traffic test](../../tests/traffic_turn_indicators.gd) checks all fingertips underneath the grip, thumb opposition, knuckle drift and pedal alignment on both traffic riders in both directions. The carton scenario also passed. A separate software OpenGL check sampled the deformed rider mesh at eight equally spaced pedal phases. Count vertices within the axial length of the grip and within 27 mm of its axis, splitting the cross section into four quadrants. Counts stayed at 15/28/6/22 for the right hand and 26/23/6/43 for the left. The courier had the same right-hand counts and no contact with the opposite grip. This confirms surrounding contact but cannot guarantee perfect finger surfaces. Peak sampled penetration into the rubber was 5.4 mm right and 8.0 mm left in model space. A small patch of skin shows at the right elbow from behind.

The [Rapha long-sleeve jersey](https://www.rapha.cc/us/en/product/CLL05XX) provided a blue clothing reference. The second traffic rider has a blue pullover and orange helmet. The courier has a rust pullover and yellow helmet. The olive and white rider keeps the imported materials. Both new outfits select the olive yarn by colour and reuse the original albedo, normal and packed surface textures. They still share the same face and build.

![Day, night and rain setting across the two commuters and the courier](../verification/commuter-clothing-20261227.jpg)

An isolated clothing toggle on pinned Godot NG 26443087b with Linux llvmpipe kept 130 draw calls and 35,086 primitives in four alternating blocks. Frame times stayed near the 60 Hz limit. No frame rate gain is established.

## Bridge indicator attachment

The indicator bars and four lenses were attached to the traffic actor. The bicycle pitches independently on bridge ramps. This left the bars floating up to 0.405 m from their intended position in model space. The new mount inherits the model transform and visibility. It cancels the initial model scaling and half-turn so existing left and right signal assignments still use actor coordinates.

The old front bar also overlapped the gripping fingers. Moving the bar and front lenses forward 20 mm in model space clears the fingers without separating the bar from the headlamp housing. At eight crank angles, 65 deformed hand vertices inside the old bar became zero inside the new bar. The most forward vertex in the bar's width and height range reached z = 0.64623 m against a new near face of 0.658 m. These are vertex samples, not a continuous triangle intersection proof. The rubber grip overlap described above is separate.

![Original actor attachment on the left and corrected mounting on the right, front and rear on each ramp](../verification/bicycle-bridge-indicators-20261227.jpg)

On Linux with Godot NG 26443087b and llvmpipe, position the eastbound bicycle at z = 4.18 m and x = 58, 88 and 32 m. Apply the game bridge alignment to its real wheels. Hold the right signal steady. Compare the original parent and offset with the updated mount. Front and rear centres stayed within 0.02 mm of the new model-space targets on both slopes and level ground. The [traffic indicator test](../../tests/traffic_turn_indicators.gd) checks both bicycles with positive and negative pitch, attachment of the four flashes and hidden-model visibility.

## Blender source audit and visual review

The [scene audit helper](https://github.com/digitalkeed/blender-agent-skills/blob/98ce7f7d4d5b9eea79782736cf08e671e0a7e87c/shared/blender-scripts/scene_audit.py) ran with Blender 5.3.1 in a fresh background process with factory settings and automatic script execution disabled. Import environment/cyklist.glb and characters/commuter.glb into an empty scene. The helper reported 127 mesh objects including the auxiliary 80-face sphere, three image entries, no missing external images and no loose vertices. An asset-only scene has no active camera.

Raw imported boundaries count split vertices. To distinguish coincident seams from remaining open edges, copy each mesh into a separate temporary BMesh and run remove_doubles at 0.000001 and 0.00001 local units. Both tolerances gave the same results. Discard these copies without writing back to the source assets.

| Mesh set | Raw boundary edges | Boundary edges after merge | Edges with more than two faces after merge |
| --- | ---: | ---: | ---: |
| 125 bicycle parts | 39,296 | 0 | 0 |
| Commuter skin | 4,346 | 284 | 25 |

The last column counts face incidence only and is narrower than a general non-manifold test. The totals do not identify the cause of the elbow artifact. Inspect the deformed sleeve from behind before attempting mesh repair. Keep UVs, hard edges and skin weights intact.

The [Dream Loop workflow](https://github.com/achimala/dream-loop) suggests independent comparison of target and live captures. For the commuter, use the existing posture references and actual Godot views for that comparison. Require the grip and pedal checks alongside visual review. A successful source audit alone does not establish a visual score.

## Sleeve inspection and hidden riders

With the same right-hand inspection camera and stationary pose, reducing the orthographic near plane from 50 to 25 to 10 mm progressively removes the apparent hole. Backing the camera away independently gave the same result. The earlier patch was a clipped cross section. Do not repair the sleeve based on that image. The topology counts above remain valid and the shoulder fold is still visible.

![Same right sleeve with three inspection near planes](../verification/commuter-sleeve-20261227.jpg)

The traffic visibility pass now suspends the crank and skeleton pose only when it culls a bicycle. The travel angle continues to drive the chain sound. Reapply the current pose before showing the model, including when a rider has stopped out of sight. Wheel roll, collision logic and route simulation are unchanged.

Two fresh headless runs compared 27a5b242 with the updated script on Linux Godot NG 26443087b. Each used eight alternating pairs of 4,096 calls per visibility state at 0.045 m per call. Include the catch-up pose at the end of each hidden block. Phase and all global bone poses matched after each pair.

| Mean µs per advance | Original | Updated |
| --- | ---: | ---: |
| Hidden run 1 | 1.687 | 0.132 |
| Hidden run 2 | 1.691 | 0.131 |
| Visible run 1 | 1.691 | 1.694 |
| Visible run 2 | 1.686 | 1.698 |

This saves about 1.56 µs per hidden moving rider. No whole-frame speedup is established. The [camera test](../../tests/traffic_camera_range.gd) exercises both riders with forward and reverse travel and no movement on return. Traffic indicators and vehicle audio also passed.

With llvmpipe Compatibility, compare the first and second rendered frames after each rider returns from 0.61 m forward and 0.42 m reverse travel against a separate run forcing pose updates while hidden. All four blue-rider frames were identical. The olive-rider frames each differed only at 71 pixels on a background vehicle. Comparing the first frame directly to the second within one run had shown a 535-pixel difference on initial scene display. That same difference occurred with continuous animation.

## Avenue approach

The original trace identified the plain commuter and the bicycle brake track at frames 133 and 135 on the [shopping avenue drive](shopping-centre.md#parked-vehicle-stalls). The existing Compatibility warmup viewport now samples one rider mesh with the imported material and one rim with its live brake track shader. The blue knit rider uses a different shader. The samples share meshes, leave the live rig alone and disappear before menu handoff.

The first four runs overlapped disk maintenance. On that set, the mean frame time increased from 73.47 to 80.62 ms while both target frames improved. Repeat the same ABBA protocol after maintenance with independent profiles, a common Mesa cache seed and unchanged local sweeper edits. A uses the warmup from 958076b8 and B adds the two samples. [Full repeat data](../test-reviews/cycle-warmup.csv) covers 150 measured frames per run under Linux llvmpipe Compatibility at 960 × 600. All times below are milliseconds.

| Run | Equipment preparation | Mean frame | Median | p95 | Rider 133 | Rim 135 |
|---|---:|---:|---:|---:|---:|---:|
| A1 | 4107.49 | 65.86 | 60.08 | 75.80 | 214.16 | 249.28 |
| B1 | 4338.56 | 62.19 | 57.61 | 70.88 | 91.82 | 53.62 |
| B2 | 4413.15 | 64.84 | 59.89 | 74.94 | 92.79 | 56.93 |
| A2 | 4036.89 | 65.23 | 58.61 | 75.30 | 215.85 | 251.21 |

Across the repeat, 12 frames above 150 ms became eight. Average equipment preparation rose by 304 ms and average measured driving time fell by 304 ms. The two phases together were essentially unchanged. The pooled rate rose from 15.26 to 15.74 FPS on this route. The remaining stalls include frames 11, 106, 109 and 110. Every measured frame exceeded 33.33 ms on this software renderer. Hardware and Windows performance remain unverified.

All four runs matched player checksum 2657388991 and traffic checksum 2178687816. Positions, draw counts and primitive counts matched at each step. Final RGB captures were identical. The splash test verified one sample each for the plain rider and the correct brake track shader, no remaining warmup viewports and an unchanged 1280 × 720 menu image. The visual rating remains unchanged.

## Finger clearance

The [grip reference](https://www.fixcb.ca/ergon-gp1-grips.html) shows the palm above the handlebar and the thumb wrapping from the opposite side. The game retains its cylindrical rubber grips. The revised hand pose opens the first two joints of the longer fingers and moves the thumb pad away from the bar. The little fingers, wrists, grip geometry and pedal playback stay unchanged.

[Paired close views](../verification/commuter-clearance.jpg) show the left hand in the first two columns and the right hand in the last two. The previous pose is first in each pair. The forearms obscure part of the underside in the bottom row.

The [traffic test](../../tests/traffic_turn_indicators.gd) accepts `--grip-surfaces` in a graphical session. For each rider it samples 16 phases halfway between baked poses. Within the grip length, each quadrant must have skin vertices reaching within 2 mm of the cylinder or closer. The test also bounds the deepest vertex. This approximates the rubber as a cylinder and does not check every triangle intersection.

| Maximum sampled penetration in model mm | Previous | Revised |
|---|---:|---:|
| Right hand | 5.38 | 2.65 |
| Left hand | 7.96 | 4.68 |
| Standing courier right hand | 5.38 | 2.65 |

The isolated before/after comparison used the same loaded bicycle and character assets. Both traffic riders also passed the full city check on pinned Linux Compatibility. The courier retained contact in all quadrants on one grip only. The parcel test passed. Four alternating blocks per pose of 8,192 visible advances at 0.045 m per call gave 1.76–2.12 µs before and 1.75–1.89 µs after. This excludes rendering and initial pose construction. No FPS or rating change claimed. Further work remains on finger intersections and the shoulder fold.

## Distant fittings

The [traffic inventory](../test-reviews/traffic-small-detail-inventory-x3d-amd-20261219.md) flagged small brake and axle parts. The current commuter has no battery cover. Both moving bicycles now limit 33 small fittings per bike to 25 m with 3 m hysteresis. Wheels, rider, lamps, grips, pedals and parked bicycles retain their existing settings.

[Enlarged crops, original left](../verification/commuter-distance.jpg). A frozen blue-shirt traffic rider was isolated after startup. The same 33 meshes alternated between unrestricted and limited range. Pinned Linux Godot NG 26443087b Compatibility, eight llvmpipe workers, directional shadows, 960 × 760 captures, ABBA BAAB, four settling and twelve measured frames per block with lateral camera motion.

| View | Draws before → after | Mean ms before → after | Changed pixels |
| --- | --- | --- | --- |
| Close, 2.9 m | 297 → 297 | 53.00 → 48.79 | 0 |
| Front, 31 m | 297 → 231 | 21.33 → 19.47 | 5 |
| Side, 31 m | 297 → 231 | 17.83 → 18.40 | 13 |
| Rear oblique, 33 m | 297 → 231 | 13.59 → 12.46 | 8 |

Distant submissions fell 22%. The side timing regressed slightly and even the unchanged control view varied. No city or Windows FPS gain claimed. Camera range, turn indicators and wheel motion passed.
The graphical grip test passed for both riders. Peak finger penetration remains 2.65 mm right and 4.68 mm left.

## Finger joint adjustments

The [GP1 reference](https://burkescycles.co.nz/products/grip-tour-gp1-blkgry-large-ergon19) and earlier grip study informed the thumb opposition check. [Three paired views per hand](../verification/commuter-fingers.jpg) show the old pose first. An initial wrist shift failed the right index fingertip test. The accepted pose retains both wrist anchors and adjusts the left thumb, left index base, right index tip and both middle fingers.

Pinned Linux Godot NG Compatibility sampled both riders at 16 intermediate phases each. Peak vertex penetration against the cylindrical approximation dropped from 2.65 to 1.40 model mm on the right and 4.68 to 2.99 on the left. All four sectors retained contact. The regression thresholds are now 1.5 and 3.2 mm. The independent fingertip, knuckle and pedal motion checks passed unchanged. The isolated standing courier retained one grip with 1.40 mm peak overlap. Finger intersections and the shoulder fold still limit realism.

Four alternating blocks per pose of 8,192 advances at 0.045 m took 1.72–1.75 µs per call before and 1.73–1.75 µs after. Finger placement runs during setup. No playback speedup or score increase claimed.
