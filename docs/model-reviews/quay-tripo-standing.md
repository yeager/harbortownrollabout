# Standing Tripo residents on the east quay

For the current defaults, see the [bundled cast review](bundled-cast.md). The following notes describe the earlier local trials.

Three fictional adult candidates were inspected at the real route origins in the paused city. The production residents and their scores are unchanged. The review uses external GLBs and does not require the player to install them.

## Geometry and appearance

| Candidate | Height | Triangles | Bones | Maps | Main remaining defect |
| --- | ---: | ---: | ---: | ---: | --- |
| Blue | 1.682 m | 19,374 | 15 | 2K | Strong face highlights in sun and simplified fingers |
| Rust | 1.700 m | 23,656 | 65 | 1K | Mark at one eyebrow and soft features |
| Green | 1.810 m | 24,578 | 65 | 2K | Stiff hands and an uneven shoulder contour |

Blue is a new Tripo HD 3.5 text generation. The [Santino Tour jacket](https://cdm-bedrijfskleding.nl/santino-tour-softshell-jack-real-navy-royal-blue.html) informed the contrasting shoulder panel and pocket placement. Compare the gathered hair silhouette with [Zyelle Amor's low bun](https://zyelleamor.com/blogs/the-tales-of-a-curly-girly/how-to-protect-your-hair-from-sweat-before-workouts-amp-hot-days). No reference pixels were supplied to the generator. The compressed GLB was decoded and dequantized with glTF Transform. A meshoptimizer reduction left a non-manifold edge, so the 129,172-triangle source was reduced in Blender with extra weight on the head and hands. A local rig takes the arms down from the original A-pose.

Rust and Green reuse earlier Tripo exports. Compare [the source review](tripo-resident-pilot-20261226.md) and [standing reference](https://commons.wikimedia.org/wiki/File:Jookpub_pose_reference_-_Standing_136.jpg). Broken seams at the shoulder and neck became visible after lowering the arms. The repair welded coincident vertices, removed overused edges and filled gaps before baking a new rest pose. Three collinear triangles on Rust required a further 0.1 mm adjustment at the middle vertices.

Bob reported closed geometry without boundary or non-manifold edges on the three final GLBs. Independent array checks found finite data, normalized weights, valid joint indices and no zero-area triangles. Each has one skinned surface with color, normal and metallic-roughness textures. The lowest point of each shoe was within 0.14 mm of the local floor in the rest mesh. This does not test foot planting in motion.

## Reproduce the local review

Use the pinned Godot NG build and a fresh profile. Supply an absolute directory containing Blue-rest.glb, Rust-rest.glb and Green-rest.glb. The second directory must be new.

```sh
profile=$(mktemp -d)
XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache" \
  godot-4.8 --rendering-method gl_compatibility --audio-driver Dummy \
  --script res://tools/review_quay_residents.gd -- "$models" "$profile/views"
```

Rows 0–2 are blue, rust and green. Views 0–3 are daytime body, daytime face, nighttime body and nighttime face. The tool hides the originals only inside this review and exits without saving a checkpoint.

## Blue comparison

A separate harness toggled just the first resident between the production actor and the standing Blue rig. Godot NG 26443087b, Linux Compatibility, eight llvmpipe workers, 960 × 760, 39° field of view, 16 m far plane. The two runs used ABBA BAAB and BAAB ABBA. Times are median block means in milliseconds with four settling and eight measured frames. CPU contention varied. Draw counts include the city.

| Camera | Draws | First order | Reverse order |
| --- | ---: | ---: | ---: |
| Day body | 518 → 465 | 138.10 → 186.96 | 199.55 → 240.66 |
| Day face | 505 → 478 | 97.18 → 94.59 | 220.28 → 184.46 |
| Side | 559 → 506 | 119.11 → 114.64 | 150.01 → 130.93 |
| Rear | 661 → 608 | 127.68 → 114.11 | 148.50 → 119.85 |
| Night body | 360 → 307 | 190.66 → 265.29 | 132.86 → 142.05 |
| Night face | 468 → 431 | 131.23 → 125.57 | 138.16 → 116.60 |

Both face views, the side and rear improved in both orders. The full-body front views were slower in both orders despite fewer draws. Do not infer city-wide or Windows performance. The [route and integration checks](current-main-person-adapter-audit-20261227.md) still need to cover these rigs, including gait, turns, greetings and contact shadows. The fixed facial expressions lack blinks and speech.

## Straight walk preview

Append `--walk` after the two directories in the graphical command to capture four phases per resident from the land side of the quay. Run the numeric check with the same isolated profile and model directory.

```sh
XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache" \
  godot-4.8 --headless --script res://tools/check_quay_gait.gd -- "$models"
```

The preview solves the knees from hip and ankle positions over a 1.04 m stride. Each foot stays planted for 55% of the cycle. The test samples two cycles at 60 Hz at 1.15, 1.25 and 1.60 m/s. It skins vertices below 16 cm, adds forward travel and measures the maximum displacement from first contact for vertices within 3 cm of the rest floor.

| Model | Original weights | After shoe adjustment |
| --- | ---: | ---: |
| Blue | <0.001 mm | <0.001 mm |
| Rust | 20.14 mm | 0.026 mm |
| Green | 27.50 mm | 0.027 mm |

The preview transfers shin influence to the foot below 45 mm and fades the adjustment out at 120 mm. The three source files stay unchanged. All nine checks passed with forward knee bends, less than 0.14 mm floor error and at least 104 mm peak clearance per foot. The existing quay walkers scenario also passed separately. The preview keeps shoes level through swing and hands open. Transitions into turns, heel roll, stopping, greetings and frame cost in motion remain unverified for gameplay.

## Endpoint turns

The live quay route rotated the actor while moving it back along the path. On the first resident’s approach to z = −28 m, the 60 Hz check measured 286 mm of travel during rotation with one change of support phase. The route now holds its position and sends the yaw change to the existing gait solver at 2.5 rad/s. At both ends of that route, the actor stayed at the endpoint through four changes of support phase and resumed travel. This measures the actor origin. It does not measure live sole slip.

For the local Tripo candidates, use `--turn` instead of `--walk` in the graphical preview. Four poses per resident show a separate five-step pivot at the route origins. The numeric check samples both directions through 180° at 60 Hz over 1.5 s. All six pivots kept planted sole movement below 0.002 mm and left at least 32 mm of lateral separation between shoe vertices from the lowest 10 cm of the rest mesh. Neither knee moved more than 25 mm between samples. These are isolated pivots from a neutral stance. The local rigs still need a transition from arbitrary stride phases and back to walking.

## Continuous turnarounds

Use `--route` in the graphical preview for the last half step, two pivot samples and the first departing half step. All twelve captures were reviewed at the quay in Linux Compatibility at 1.25 m/s. Blue and Green turn in one direction and Rust in the other. The hands still look stiff, particularly in profile.

The preview plans the incoming walk backwards from a known endpoint. Over the final 26 cm the actor slows to a stop with one shoe fixed while the trailing foot catches up. The five-step pivot ends in the same stance, then the opposite foot advances. This assumes a planned approach on level ground. An unexpected interruption in mid-stride still needs separate handling.

The headless check now samples a second of walking on either side of the 1.5 s pivot at 60 Hz. All 18 turn sequences passed across three rigs, both directions and the three walking speeds. Maximum planted sole movement was below 0.026 mm, floor error below 0.137 mm and local knee displacement below 54 mm per sample. All bone orientations and positions were checked one microsecond either side of each of the four joins. Nine straight walks also passed. This is a local preview. Live route integration, greetings and frame cost in motion remain open.

## Moving residents and local bone rotations

A paused city comparison at 89ad75a9 advanced all three actors at 1.25 m/s in fixed 60 Hz steps. A used the production walking solver and B the Tripo preview. The camera faced across the quay, along it or away from it. Outside the view, A retained its off-camera simulation and B skipped posing because its solver takes absolute distance. This isolates walking without obstacle checks, greetings, mirrors or route management. The same 36-frame path repeats per block, with production gait phase continuing between blocks.

Linux Compatibility, llvmpipe with eight threads, 960 × 760, 39° field of view, 19 m far plane. Medians of four block means per version in ABBA BAAB order, each with 12 settling frames and 24 timed frames.

| Camera | Draw calls A → B | Frame ms A → B |
| --- | ---: | ---: |
| Near side | 215 → 162 | 108.09 → 106.42 |
| Wide side | 557 → 398 | 161.36 → 173.84 |
| Front | 551 → 445 | 142.62 → 163.60 |
| Facing away | 112 → 112 | 40.38 → 42.34 |

The draw savings did not translate into consistent frame savings. The off-camera path still moved the actor roots. Its timed script section averaged 250 versus 68 µs per frame at the median block, including transform changes, with no corresponding improvement in total frame time. These single-order timings are exploratory.

The revised preview caches rest transforms and converts model-space rotations into parent-relative joint rotations. Only the pelvis translates. The half step now follows the incoming lateral swing as it eases to rest. At the approach boundary the previous lateral velocity jumped by 0.151–0.210 m/s. The new check samples 1 ms either side of all four joins and requires a change below 0.01 m/s. All nine walks and 18 turn sequences passed on Godot NG 26443087b.

Separate headless CPU measurements compare the original Tripo solver to this revision. Each sample updated all three skeletons and forced bone transform evaluation after each pose. Each block covered 1,050 frames at 60 Hz and 1.25 m/s. Turn blocks repeated the 210-frame approach, pivot and departure five times. Each pass used ABBA BAAB BAAB ABBA or its inverse. Times are medians of eight block means in microseconds per three actors.

| Sequence | Original → local | Reverse order |
| --- | ---: | ---: |
| Walk | 17.57 → 12.89 | 14.94 → 11.57 |
| Turn | 16.66 → 13.63 | 15.93 → 12.00 |

This measures only skeleton updates. Twelve updated day and night poses were visually checked on the quay. Gameplay frame rate and Windows performance remain unverified for the revised solver. Keep the production residents unchanged pending a cheaper rendering path and live interactions.

## Street distance meshes

The three local Tripo rest rigs are the shape and clothing references. A [full-length jacket and footwear photograph](https://www.rawpixel.com/image/12016595/photo-image-white-background-face) informed the silhouette check at the sleeves, cuffs and shoes. No image content was copied into the meshes. Street geometry retains the low sole contacts and favours the head and hanging hands during reduction.

| Resident | Original triangles | Street triangles |
| --- | ---: | ---: |
| Blue | 19,374 | 3,486 |
| Rust | 23,656 | 4,258 |
| Green | 24,578 | 4,424 |

To reproduce with Blender 5.3.1, use the local Models directory with the three rest blends and GLBs. Choose a new street directory. Use the same isolated XDG profile setup as above.

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/build_quay_street.py -- "$models" "$street"
godot-4.8 --headless --script res://tools/check_quay_gait.gd -- "$street"
godot-4.8 --rendering-method gl_compatibility --audio-driver Dummy \
  --script res://tools/review_quay_residents.gd -- "$models" "$profile/street-views" --street "$street"
```

All three rebuilds matched the tested GLBs byte for byte. Bob reported watertight geometry without boundary or nonmanifold edges. Array checks found finite data, normalized weights, valid joints and no zero-area triangles. The reduced rigs passed the nine walks and 18 turn sequences. At runtime the preview checks bone names and rest transforms before sharing the near skeleton and material. Each mesh retains its own skin. A visibility parent switches at 9 m.

Twelve local city captures at 8.75 and 9.25 m cover day and night. A tree blocked Green in the first run, so the final camera faces inland for Green. The railing crosses the lower legs. Isolated front and rear comparisons also show the shoes. Jackets and gait remain legible across the switch, with some loss of finger separation and hair detail.

Pinned Godot NG 26443087b on Linux Compatibility, eight llvmpipe threads, 960 × 760, 39° vertical view. Three actors spaced 1.65 m apart walked towards negative Z at 1.25 m/s from z = 0.42 m, resetting each block. Camera height 1.3 m. A holds the full models and B switches at 9 m. Each timing is the median of four block means, eight settling frames and 32 measured frames per block at fixed 60 Hz simulation. The second pass reversed view and model order. The reverse pass overlapped city preview startup, so compare within each pass.

| Camera | Primitives A → B | ABBA BAAB ms | BAAB ABBA ms |
| --- | ---: | ---: | ---: |
| Front 10 m | 67,608 → 12,168 | 26.19 → 12.33 | 14.49 → 6.01 |
| Rear 16 m | 67,608 → 12,168 | 27.02 → 9.26 | 19.27 → 6.46 |
| Front 6 m | 67,608 → 67,608 | 28.22 → 28.93 | 27.03 → 27.29 |

Both near comparisons had identical final pixels and slightly slower timings. The distant timings cover only the moving rigs. Live city performance, interactions and Windows rendering still require separate checks. The production residents and ratings remain unchanged.

## Playable quay routes

A full lane sweep found a roadside obstruction at x = 90.75 m from z = −24.26 to −23.74 m and a building return at x = 89.65 m from z = −25.38 to −24.53 m. Two walkers reversed in mid-stride before their configured endpoints. Their routes now end at −25 and −23.8 m respectively. The standard quay scenario checks each route at intervals of at most 25 mm and passed alongside the mobility aid scenario.

The local play launcher accepts the parent directory containing Models and Street. It starts a game with the three skinned bodies on the existing actors. Normal startup uses the original bodies. From the project root, set an absolute resident directory and isolate the player profile.

```sh
profile=$(mktemp -d "$HOME/.cache/quay-play.XXXXXXXX")
export XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache"
godot-4.8 --script res://tools/review_quay_residents.gd -- --play "$residents"
```

For the automated check, use a fresh profile and run
`godot-4.8 --headless --script res://tools/check_quay_routes.gd -- --play "$residents"`.

The custom gait fits whole walk cycles between the two quarter-stride approaches. Each step still passes through the game's traffic, tram and walking checks. The production greeting and footstep systems retain their original actors. Over 1,600 fixed 60 Hz updates the three residents reversed 3, 3 and 4 times at their endpoints. Their origins stayed fixed during pivots. The player passed all three with at least 0.80 m between centres. Each greeting bubble followed its actor. A graphical run also showed the approach, stop and pivot. A lifesaver and post partly obscured some camera angles, so the review included views from both sides.

This checks the unobstructed route with the fixed scenery present. Emergency stops behind a moving obstacle, audio timing, the cost of retaining hidden original bodies and live frame rates still need separate evaluation. The local assets remain outside the repository.

## Single body per actor

The previous local launcher built the three procedural residents first, then hid 114 nodes when installing their skinned replacements. The launcher now provides the model builder before world construction. Both paths use the same actor registration, route limits and greeting logic. Ordinary startup still uses the procedural bodies. The private model files remain outside Git.

A same-process experiment on 0d0aeb18 compared A (originals, with Tripo hidden), B (Tripo with originals hidden) and C (Tripo with originals detached). Each block reset quay positions and advanced all pedestrians at 60 Hz with other city processing paused. The order was ABCCBA with six settling frames then 16 timed frames per block. Each cell reports the mean of two block means in milliseconds. Linux Godot NG 26443087b used Compatibility, eight llvmpipe threads, 960 × 760, 45° vertical field of view and 32 m far plane.

| View | A | B | C | Draws A / B / C |
| --- | ---: | ---: | ---: | ---: |
| Near side | 145.36 | 166.36 | 159.17 | 1041 / 965 / 965 |
| Wide side | 127.60 | 122.64 | 131.69 | 897 / 738 / 738 |
| Front | 179.46 | 177.28 | 169.59 | 1422 / 1316 / 1316 |

B and C produced identical final pixels and draw counts in each view. Timings were mixed and the near side remained slower than A. The experiment measures detachment, not startup savings or a general FPS improvement. A separate trial hiding the procedural eyelid rims beyond 16 m saved six draws across three residents. Only the 18 m sample improved, with two changed pixels. The 24 and 40 m samples were slower. The eyelid change was discarded.

The final build path passed the standard quay scenario and the 1,600-step local test with ten turns and three greetings. The local test also requires one skeleton, two mesh nodes and no procedural jacket or legacy gait per actor. Eight fresh graphical samples showed walking, deceleration and turning. The separate launches had background differences, so the exact pixel match applies only to the same-process B/C comparison. The opt-in bodies still use the clothing in their source textures and lack seasonal overlays.

## Local source menu

With no arguments, `tools/run_local_x3d.sh` now looks for a sibling directory called `Quay-residents`. Set `HARBORTOWN_QUAY_MODELS` to an absolute directory to override the location, or to an empty string to use standard pedestrians. Both `Models` and `Street` must contain Blue-rest.glb, Rust-rest.glb and Green-rest.glb. If any file is absent or empty the launcher keeps the standard cast. The private exports stay outside the source repository and game packages. The change applies to three east quay residents. Other people, avatars, explicit launcher arguments and editor launches keep their usual behaviour.

The menu path assigns the same resident factory as direct play before scene construction and leaves the vehicle selection screen open. To exercise either path, run pinned Godot NG from the game directory with `--headless --script res://tools/check_quay_routes.gd -- --menu /absolute/path/to/Quay-residents` or replace `--menu` with `--play`. Both paths passed 1,600 steps, ten reversals and three greetings. The menu test also selected vehicle 2 and checked it on start. Each resident uses one skeleton and two distance meshes with no duplicate procedural body.

The local Blue body uses a revised face material. A feathered UV mask over the front of the head increases roughness and suppresses metallic response. Exactly 97,302 of 4,194,304 packed texture pixels changed. All other GLB buffer views, including the colour and normal images, joint weights and geometry, matched the original. The updated route check passed on the revised file. Source model scores above remain separate from the standard cast.

The actual source wrapper launched the pinned engine on X11 with the separate render thread under Xvfb. Linux llvmpipe captures covered the menu, three full bodies and three faces. In the matched 960 × 760 close-up, the number of pixels with all three RGB channels above 220 in the forehead and cheek area (x 375–569, y 280–494) dropped from 1,089 to 48. This captures highlight intensity at one angle. The smile edge on Blue, eyebrow mark on Rust and stiff hands on Green still need work. No FPS or Windows claim.

## Closed walking meshes

The private Rust and Green exports enabled double-sided rendering on both detail levels. Blue already uses backface culling. Run `python3 tools/prepare_quay_surfaces.py INPUT NEW_OUTPUT` with NumPy to prepare the four files separately. The input folder contains Models and Street. Preserve the existing Blue files. The tool checks the original Blender layout, exact seam positions, matching skin influences, opposite directed edge pairs and positive volume per shell. It removes the double-sided flag from closed opaque bodies. It cannot certify arbitrary animated meshes or detect every self-intersection. Unit cases cover differing seam weights, transparency, open edges, a flipped face and an inward shell.

Pinned Godot NG 26443087b on Linux Compatibility with llvmpipe at 960 × 760. The same skinned character alternated between its original material and backface culling in ABBA BAAB order. Each block settled for five frames and timed 32 walking poses in 21 mm increments. The second pass reversed actor, view and material order. The table shows median block times in milliseconds per frame. The first four views use the near mesh, the last two the street mesh. The cameras look at the same target in each pair.

| View | Rust | Rust reversed | Green | Green reversed |
| --- | --- | --- | --- | --- |
| Front | 15.48 → 12.85 | 16.37 → 11.33 | 19.36 → 12.75 | 15.94 → 10.38 |
| Face | 17.50 → 13.25 | 16.92 → 11.27 | 19.33 → 11.31 | 21.60 → 15.48 |
| Back | 13.33 → 9.79 | 13.46 → 11.64 | 20.53 → 18.31 | 12.86 → 10.22 |
| Side | 9.81 → 5.95 | 12.69 → 9.38 | 21.03 → 15.58 | 28.05 → 17.44 |
| 10.5 m | 12.93 → 9.48 | 4.04 → 2.31 | 11.54 → 10.64 | 14.37 → 8.17 |
| 15 m | 11.77 → 12.16 | 2.73 → 2.23 | 13.67 → 9.27 | 10.85 → 8.67 |

Both orders showed lower frame times at 11 of 12 isolated viewpoints. Timing varied considerably between passes. Each pair of final isolated frames differed by one to six pixels. At the quay, separate launches with the original and revised GLBs changed two to six pixels in four matching full-body and face views, with no visible gaps. Both Blue controls matched exactly. The rigs passed the 1,600-step walking and greeting test.

The paused city alternated the same two materials on both actors in ABBA BAAB order with five settling and twelve timed frames per block. Median frame times changed from 95.14 to 89.28 ms near Rust's face, 78.04 to 73.94 ms facing Green, 102.15 to 98.43 ms with a tree obscuring much of Rust, and 99.39 to 106.03 ms at the distant side view. Draw counts remained 605, 494, 681 and 802 respectively. The mixed city results do not establish an overall FPS improvement or Windows performance. The four installed copies preserve the entire binary chunk and every JSON field except the material flag. The dated original set remains separate.

## Eye mapping

The local Rust and Green Tripo rigs now use a separate surface fit around each eye. Unlit views exposed a kink in the Rust eyebrow. Lowering normal strength alone left that kink visible. The offline pass fits UV coordinates and normals to the surrounding facial surface and attenuates the normal map locally. It updates 149 Rust and 209 Green UV coordinates. Positions, indices, joint assignments and weights stayed byte-identical. The street meshes still share the near materials.

The private model folder contains the reconstruction script (brows.py), checksums and Review/Eyes.jpg. Compare three matching views per person in pinned Godot NG 26443087b on Linux Compatibility with software GL. The broken eyebrow and heavy eyelid shading receded. The eyes still look soft at 40 cm and an angular shadow remains near the Rust hairline. The headless route passed with three, three and four reversals and minimum centre separation of 0.8000 m. No additional generation or export charges were incurred. No frame rate claim.

## Ferry deckhand

A separate local Tripo HD 3.5 text generation produced a fictional adult with swept silver hair and a short beard. The ochre jacket and reflective sleeve bands were compared with [workwear examples](https://www.onlineworkwear.com.au/brands/syzmik). No reference pixels were uploaded. Source and previews remain outside Git in the adjacent Ferry-deckhand-20261230 directory.

After decoding the compressed original, Blender reduced the mesh from 210,566 to 23,162 triangles while protecting the face. The 2K surface maps remain. Raising head roughness and suppressing metallic response reduced a distracting eyebrow highlight. Bob reported closed geometry. The GLB has 15 joints, normalized weights, at most four influences per vertex and no zero-area triangles. Both soles are within 1 mm of the floor.

The pinned Godot NG Compatibility renderer on Linux showed the full body, three head angles and a separate two-elbow flex. Blender reopened the packed project with all three maps. Fingers remain simplified and the face has no animation controls. This is a standalone candidate without city placement or measured frame-rate results.

## Lotten upper deck

The local source launcher can load Models/Deckhand.glb from the optional quay cast. The standing crew member rides on the promenade facing the pier. The shoulder adjustments bring both hands closer to the trousers. His head tilts toward the landing. The private mesh stays outside the packaged game. The optional Street/Deckhand.glb shares the close material and skeleton from 9 m. Both have a 36 m visibility limit with a 2 m margin. Without either file the standard ferry is unchanged. With only the near file the full model remains until the distance limit.

Bob found both surfaces closed. The reduced export has 4,168 triangles, 15 joints, four or fewer weights per vertex and no zero-area faces. It came from the welded Blender rig before the GLB round trip. Decimating the reimported mesh split the UV seams and produced open boundaries, so that version was discarded. Only the near body contributes a 12-triangle walking obstacle. The second render mesh adds no collision.

Run tools/check_quay_routes.gd with the same menu arguments as the local launcher to check boot contact, deck clearance, material sharing and greetings. The full walking scenario also ran with the crew factory installed before adding the main scene to the tree. Both helm directions, stair trips and recovery passed. The ordinary ferry passenger and full walking scenarios passed without private assets.

### Detail comparison

Godot NG 26443087b on Linux, Compatibility, llvmpipe with eight workers, 960 × 760, vertical field of view 39°. The same model used either the full mesh or the reduced mesh after four settling frames. Times are median block means in ms, four blocks per state in ABBA BAAB order. Isolated runs used 50 frames per block and repeated with reversed states and cameras. City blocks used ten frames each. Other local tests overlapped and absolute times varied.

| Range | Isolated | Isolated reversed | City |
| --- | ---: | ---: | ---: |
| 10 m | 14.62 → 9.51 | 25.15 → 19.13 | 140.78 → 160.51 |
| 16.6 m | 14.15 → 8.32 | 14.00 → 10.87 | 112.50 → 124.37 |
| 24.8 m | 13.42 → 6.97 | 7.91 → 4.78 | 141.00 → 126.08 |

The isolated model took one draw at both levels and showed 22–48% lower frame times. City views each submitted 37,988 fewer primitives at unchanged draw counts. Two city medians increased and one decreased. These comparisons do not establish an overall frame-rate improvement or Windows performance.

Local Review/Lotten.jpg shows the revised arm position, face, deck and pier views. Review/Lotten-distance.jpg includes night lighting, the 42 m cutoff and paired crops from all three ranges. The ochre waterproof fabric and bright sleeve bands read clearly, though sunlight still washes out the forehead. The provisional 60/100 minimum reflects the static pose and missing facial motion. Clothing fidelity is judged against the workwear reference above. The face is fictional.

## Teal resident

The optional local `Quay-teal/play.sh` selects Teal for Blue’s route through the existing `HARBORTOWN_QUAY_MODELS` override. The default cast and packaged game remain unchanged. The source is the private Tripo Studio 3.5 HD four-view adult resident in `Teal-resident-20261230/Review`. The comparison uses the original render and the corrected eye preview in that folder. No further generation or paid export was needed.

The revised 1.80 m body keeps the reviewed face normals, bends the fingers towards the palms and brings the fingertips closer together. Export both levels from one Blender rig. Mixing the original near skeleton with the re-exported street skeleton failed the route check. Bob reported zero boundary or non-manifold edges on both final meshes.

The Linux Godot NG Compatibility test used llvmpipe with an uncapped isolated walker. Each block sampled a full stride over 50 frames after four settling frames. Values are median milliseconds per frame across four blocks per detail level, alternating ABBA BAAB and then reversing the order. The street mesh uses 5,394 triangles instead of 29,968 at one draw from 9 m.

| Distance | Full → street | Reverse order, full → street |
| --- | ---: | ---: |
| 10.05 m | 13.33 → 5.73 | 11.06 → 5.79 |
| 16.55 m | 12.90 → 5.28 | 10.06 → 4.50 |
| 24.84 m | 11.03 → 4.14 | 6.48 → 2.45 |

These measurements cover one moving model. City frame rate and Windows performance remain unverified.

The pinned menu route test passed 1,600 steps with 3, 3 and 4 reversals, greetings and a closest centre distance of 0.80 m. The local Quay.jpg records the body, face, hand and distant view. Provisional 65/100. The teal jacket, hairline and eyes remain readable. The mouth corner still darkens in direct sunlight, the fingers remain spread and the face lacks animation.

## Street and portrait check

The local source menu loaded Blue, Rust and Green with the deckhand aboard Lotten. The pinned engine passed 1,600 route steps with 3, 3 and 4 reversals, greetings, 0.80 m closest centre distance and promenade clearance. The local review sheet `Quay-residents/Review/Street-and-faces.jpg` shows nine daylight captures from the game. Each column covers a portrait, a standing or walking figure and a side view at 9.4 m beyond the mesh switch. All three retain distinct clothing and hair at street distance. Blue still has strong shadow around the mouth, Rust has soft eye contours and Green has a dark lip line. Keep the existing scores. The private models and review sheet stay outside the repository.

## Greeting motion

Compare the [walking conversation reference](https://unsplash.com/photos/two-women-walking-down-a-sidewalk-talking-to-each-other-hf-kxslw7ok) with the local in-game sheet `Quay-residents/Review/Greeting.jpg`. The speaker turns their head toward the listener while the body continues along the path. The turn is limited to 0.66 radians and fades as the player passes. After 1.4 seconds the speaker looks ahead even if the speech bubble remains. There is no independent eye or mouth animation.

The [scorecard](../Modellbetyg.md) now distinguishes the local Tripo models from the bundled residents. Blue and alternate Teal score 65. Their jacket silhouettes and hair read clearly but bright skin highlights and stiff hands remain. Rust and Green score 60 for detail. Rust's eyes lack definition and Green has a pronounced lip line and abrupt shoulder contour. The scores use the clothing and pose references above. These fictional residents have no individual photographic likeness target.

On Linux NG 26443087b the local source menu and alternate Teal direct start each passed 1,600 steps with 3, 3 and 4 reversals and a minimum 0.80 m separation. The test exercises speaker selection, left and right head turns, angular speed, return to rest, rear exclusion and foot placement. The bundled pedestrian clearance and pivot scenario passed separately.

The three Linux Compatibility portraits at 960 × 760 retained 396, 393 and 298 draw calls respectively through neutral, turned and resting poses. The return images differed from the initial ones by at most three levels per RGB channel.

The leg solver now caches rest axes and squared lengths, and passes foot positions as vectors. Against ded4d03b, 2,160 sampled walking, half-step and pivot poses matched exactly at hips, arms and leg bones. In a headless comparison of three rigs, five blocks of 15,000 updates per version gave median per-trio times of 7.76 → 7.30 microseconds while walking. With one repeated simulated greeting and reversed order, times were 7.61 → 7.52 microseconds. The latter difference is small. This measures the pose loop alone and establishes no city frame-rate or Windows improvement.

## Promenade glance

The [Seatran boarding photograph](https://www.seatranferry.com/img/ferry/ferry-1.jpg) shows a crew member looking toward an approaching passenger with the feet planted. Previously the local deckhand looked at the pier even as a visitor passed directly in front. The shared skeleton now turns the head toward a passenger on the promenade within 2 m. The head lifts slightly and turns by at most 0.62 radians at up to 2 radians per second. It settles back after 1.6 seconds or when the passenger leaves. Moving behind him or more than 2.5 m away allows a fresh glance. Boat-local coordinates avoid following waves or ferry rotation. The first pass raised the chin too high for a shorter visitor, so the final pose retains 35% of the downward tilt.

Godot NG 26443087b on Linux passed the menu route check with both walkable approach points, lower-deck exclusion, pause, left and right limits, return and rear exclusion. A separate direct-play check advanced 35 frames at 60 Hz with the passenger ahead, then 35 off the ferry. The live head yaw reached −0.62 and returned to zero. Both runs completed 1,600 route steps with 3, 3 and 4 reversals and 0.80 m closest centre distance.

Private review sheet `Quay-residents/Review/Lotten-watch.jpg` contains neutral, left, right and amplified differences for five fixed Compatibility cameras on Linux Radeon at 960 × 760 and 39° vertical field of view. Three portraits, the full figure and the reduced mesh at 10 m all returned to the original RGB pixels exactly. Integration rises from 60 to 65. The sleeves and hands still hold one pose and there is no independent eye or mouth motion. No private model or photograph is included in the repository.
