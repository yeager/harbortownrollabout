# Stroller and rollator wheels

## Stroller

The [Emmaljunga SONIC](https://emmaljunga.com/products/sonic-stroller?variant=53061103714571) and [NXT Twin detail photographs](https://ombarnvagnar.com/2020/04/emmaljunga-nxt-twin/) informed the comparison of the hood, underbasket and wheel proportions. The game has a single carrycot, smaller front wheels, swept spokes and separate valves. The teal canopy is easy to distinguish from the dark tyres. The original hood looked rigid and scored 60 for material.

The [NXT carrycot side photograph](https://www.babyland.se/emmaljunga-nxt-liggdel-outdoor-olive) shows how fabric follows the bows and gathers toward the pivot. Keep the existing colour and ripstop finish. Raise each binding by 5 mm and shape the fabric on both sides of the hinge folds. Fewer sections on the flatter parts of the crown reduce the shell from 760 to 752 triangles. The full stroller now has 27,476 triangles. Only the two canopy primitives changed vertex positions or triangle indices. Bob reports separate cloth and binding boundaries. After welding coincident vertices at 1 µm, Blender 5.3.1 found a closed, consistently wound shell with no non-adjacent triangle intersections in both the editable source and reimported GLB.

[Six paired game views](../verification/stroller-hood.jpg) show the original, revision, amplified OpenCV difference and enlarged crops of the most changed teal area. Godot NG 26443087b on Linux used llvmpipe Compatibility at 960 × 760 and 48° vertical FOV. The final two views use a second sun angle. Draw counts matched in every pair. In the side panel at x 497–577 and y 338–417, the 5th to 95th percentile greyscale span widened from 10 to 18 levels. Teal mask IoU between versions ranges from 0.933 to 0.997. The mask includes other teal pixels and measures continuity only. The reference has a different camera and colour.

Material rises to 66 for visible tension and softer shading across the panels. Likeness still limits the rating to 65/100. The top corners remain angular and the weave is faint. The wheel scenario passed forward and reverse travel, crossing and kerb contact. The gait scenario matched 270 poses. Joint positions alone cannot verify finger contact at the ends of the bar.

## Rollator

Compare the [TOPRO Troja 5G](https://topromobility.com/en/product/topro-troja-5g-rollator/) and [backrest review](rollator-backrest-20261219.md). The open frame, shopping bag, brake hardware and solid tyres read clearly. Red rails separate the structure from the grey joints. The [revised canvas bag](#rollator-canvas-bag) has a tapered base and a raised pocket. Likeness limits the score to 65/100. Both scores assess generic designs without claiming exact manufacturer dimensions.

## Geometry and checks

Blender 5.3.1 retains each spoke as an editable object. The exporter combines the five spokes, hub casting and rim on each wheel into one surface. It uses 32 by 8 segments for the inner ring and two bevel segments on the rollator spokes. The outer tyres retain 40 by 10 segments. Existing caps and axle origins stay separate.

| Asset | Meshes before and after | Triangles before and after | Triangles per revised dish |
| --- | --- | --- | --- |
| Stroller | 112 → 88 | 28,636 → 27,484 | 896 |
| Rollator | 152 → 128 | 37,232 → 34,480 | 1,336 |

All four source and export checks passed the Blender game profile. Reviewed four views in random colors and wireframe. Planar cap polygons triangulate on export. Split normals and UV seams account for coincident export vertices. Stacked dish UVs are acceptable for the shared finishes but would need separation for a unique bake. Hidden contact faces remain at the rollator axle caps, frame joints, seat and bag, and zipper. These preserve closed components. Other meshes retained their positions, normals, indices, materials and transforms.

Run the pinned engine with the isolated scenario runner on pedestrian_aid_wheels, gait_grip_equivalence and quay_walkers. The wheel test casts rays around half tyre radius and counts five solid sectors on each of eight pivots. It also checks rolling in both directions, grip during turns, audio, crossing and dropped kerb contact.

## Local rendering comparison

![Original, revised and amplified difference for five locked views](../verification/walking-aid-wheels.jpg)

OpenCV absolute differences use three times the largest channel change for the heatmap. Mean absolute channel errors across the five frames were 0.044, 0.251, 0.269, 0.008 and 0.004 on a 0–255 scale. Changes concentrate around the inner rings and spoke bevels.

Godot NG 26443087b on Linux, Ryzen 9 9950X3D integrated Radeon, OpenGL Compatibility, 960 × 760, vsync off, fixed 60 Hz simulation. Both models shared one fixture. With directional shadows to 25 m, rotate each axle by 0.018 m of travel per frame divided by wheel radius. Alternate original A and revised B in ABBA BAAB blocks six times, then invert the order. Discard ten frames per block and time 90 frames at frame_post_draw.

| Moving pair | Mean ms before → after | Median block ms before → after | FPS from mean |
| --- | --- | --- | --- |
| A first | 1.813 → 1.791 | 1.839 → 1.839 | 551.7 → 558.4 |
| B first | 1.916 → 1.844 | 1.871 → 1.838 | 522.0 → 542.4 |

Overview draws fell from 1,012 to 851. Submitted primitives rose from 157,496 to 164,998 despite lower source counts. In a separate stationary comparison without shadows (three repeats, 60 timed frames), draws fell from 270 to 222 and mean times were mixed at 1.093 → 1.080 and 1.096 → 1.117 ms. These measurements cover the isolated pair only. City frame rate and Windows performance remain unverified.

The three headless scenarios passed. The rollator turn spanned 14 frames and the grip and wheel contact checks reported 0.000 m error to displayed precision. A separate llvmpipe scene used the game’s _equip_walker method to inspect the installed wheel assemblies and material overrides at five angles without pedestrians. The first full-city graphical kerb capture timed out under memory pressure. A separate 960 × 760 llvmpipe run with an 8,500 MiB memory limit completed the crossing and reported 0.000 m maximum contact error. The capture showed all four wheels and the walker holding the handlebar. This software render provides no hardware timing evidence.

## Initial hand contact

The [stroller](#stroller) and [rollator](#rollator) have different grip widths and angles. At startup both people had gripping hand meshes but kept their arms at rest until the first walking update. The initial local grip targets were 392 mm from the stroller palms and 393 mm from the rollator palms. Apply the existing two-hand pose after fitting the handles with zero elapsed time and distance, preserving each walker’s initial gait phase. All four palm origins then landed within 0.001 mm of their targets. This measures joint alignment only. Individual fingers still share a fixed grip mesh.

[Six fixed views with OpenCV differences](../verification/walking-aid-first-pose.jpg) show the original pose, corrected pose and amplified absolute difference. Godot NG 26443087b rendered the city on Linux using llvmpipe Compatibility at 960 × 760 before the first movement update. The fence obstructs the second stroller angle. Radio titles, traffic and shadows also vary between runs. The wheel scenario checks all four palms within 20 mm before stepping. The wheel, gait and quay scenarios passed, including 270 paired poses and the turning and kerb checks.

## Rejected zipper batching trial

On baseline 402d34e1, two MultiMeshes replaced 27 bag teeth and 31 pocket teeth. Twelve locked renders matched exactly. The review also consulted the [walker bag reference](https://www.myrmsstore.com/products/rms-walker-bag-walker-tote-for-walker-rollator-or-scooter). Moving the isolated aid headlessly reduced mean frame time from 12.97 to 10.78 microseconds. The isolated Radeon overview dropped from 426 to 314 draws but the local launcher averaged 1.164 → 1.184 ms across 17,280 timed frames.

In a fixed city view near the rollator, draw calls fell from 4,870 to 4,702. The test switched between individual and instanced teeth, translating the walker 10 mm per frame with gameplay updates disabled. Linux, integrated Radeon, local X3D launcher with separate rendering, 960 × 760, vsync off, fixed 60 Hz simulation. Four ABBA BAAB repeats in each order, ten warmup frames and 60 timed frames per block. Mean times were 22.604 → 22.336 ms and 22.050 → 22.634 ms. Pooled throughput was 44.79 → 44.47 FPS. Resampling the eight complete cycles 10,000 times with NumPy seed 945 gave a middle 95% interval of −0.314 to +0.570 ms for the change. The rendering benefit was inconclusive. Keep the original teeth.

## Stroller handle contact

The [ABC Design push bar photograph](https://www.abc-design.co.uk/double-stroller-zoom-2-coal) shows fingers over the front of a transverse handle. In the game the palms faced each other and the thumb missed the bar. Fit a 32 mm diameter to the existing hand curl in place of the 54 mm tube. This is a fit to the game mesh. The photograph provides no dimensions. Blender and Bob verified a closed 140-triangle bar. The editable and reimported models both measure 520 mm across.

[Before and after, heatmap and close-ups](../verification/stroller-push-bar.jpg) compare six fixed views at 960 × 760 with a 34° vertical field of view on Godot NG 26443087b, Linux llvmpipe Compatibility. Draw counts matched in each pair. The rear view is partially obscured by the sleeve. The last two views use a second sun angle. The [crossing view](../verification/stroller-hands-crossing.jpg) shows both wrists following the handle at 2.46° of pitch.

Given the game transforms and the 802 OBJ positions per hand, the deepest sampled overlap with the cylindrical envelope fell from 22.6 to 3.0 mm. The new scenario checks imported hand vertices against the bar in stroller space, including thumb and finger bands, at startup and every tenth step across two kerbs. A first pass with fixed wrists failed at the crossing. Applying the moving handle transform to both targets and palm orientations passed. This allows 4 mm of soft contact and does not check every point on a triangle. The wheel, player gait, grip equivalence and quay walker scenarios passed. Integration rises from 75 to 80. The overall estimate stays at 65 because reference likeness still limits it.

## Rollator hand contact

The [Arrex MR50 brake detail](https://bombaysurgical.com/products/mr50) shows fingers curling around a grip above the brake hardware. Use this as a shape reference. Dimensions fit the in-game hands.

The prior 80 mm wide palm swell hid most of the fingers. The new grip rises 11 mm over 150 mm and measures about 33 mm across the palm. Keep the four moulded finger channels and bring the upper edge of the brake housing down 20 mm. Reducing the grip ring resolution from 32 to 24 brings the rollator from 34,480 to 33,488 triangles. Bob and Blender 5.3.1 found closed grips and mounts. The height tubes intersect both parts on each side in the editable model and reimported GLB. No self-intersections were found on those six parts.

The grip now follows the centre of the finger curl. A first fitting exposed the wrist cap. Solving the elbow to the cuff and directing the forearm down into it keeps the sleeve over the wrist. Moving the rollator 110 mm forward and narrowing the elbow spread brought the hands and sleeves into better alignment in the [whole pose](../verification/rollator-reach.jpg). The turn test samples both imported grip sections, hand angles, sleeve distance, elbow spread and forearm direction on 14 turning frames.

[Six fixed camera comparisons](../verification/rollator-grips.jpg) show the original and revised game views, amplified absolute differences and local crops. The last two views use a second sun angle. The sleeve obscures most of the rear view. Godot NG 26443087b on Linux used llvmpipe Compatibility at 960 × 760 with a 34° vertical field of view. No frame rate claim follows from the triangle reduction.

Sample signed distance from 802 hand vertices per side using the game transforms and exported triangles. Both sides gave the same minima in millimetres. Negative values indicate overlap.

| Surface | Original | Revised |
| --- | ---: | ---: |
| Rubber grip | −26.35 | −3.25 |
| Brake lever mount | −29.55 | +2.14 |
| Inner tube | −12.46 | +0.55 |

The measurement covers the stated surfaces at rest. It cannot rule out every triangle crossing. The grip still allows slight soft contact. Shape rises to 74 and integration to 80. Before the bag revision, the fabric and cap finishes limited the overall rating to 60.

## Rollator canvas bag

The [Let's Fly rollator bag photograph](https://assistmobility.co.uk/products/trust-care-lets-fly-rollator-bag) informed the rounded corners, dark fabric and pale edge trim. Preserve the existing front pocket and rear opening. Taper the base, gather the sides under the lid and give the pocket a raised gusset. Woven colour and normal detail on the three fabric surfaces separates them from the smoother vinyl seat and metallic fasteners. The two knob caps have a matte rubber finish.

The earlier zipper experiment grouped the old teeth at runtime. This revision replaces the runtime CSG pocket, sixteen piping segments and individual zipper nodes with authored surfaces. The editable model keeps all 58 teeth separate. Each exported tooth uses twelve triangles and the two rows share one mesh. The GLB falls from 1,155,968 to 975,916 bytes and from 33,488 to 29,800 triangles. These counts exclude the old pocket generated during play.

Bob inspected the exported meshes. Blender checked the editable and reimported bag parts for contiguous edges, positive volume and self-intersection. The first rear tape barely touched the flap. Moving it 1.5 mm inward and 1 mm up made the surfaces intersect in both files. Both straps meet the bag. Each slider meets its tape and pull. The wheel scenario checks fabric normal maps and both tooth counts on the imported mesh.

[Six paired game views](../verification/rollator-canvas.jpg) show the original, revision, amplified OpenCV differences and enlarged local crops. The final two angles use a second sun direction. Linux Godot NG 26443087b rendered the frozen city with llvmpipe Compatibility at 960 × 760, 38° vertical FOV, seed 74 and adaptive resolution off. The front, oblique, side, rear and two alternate views recorded 1,569 → 1,429, 1,523 → 1,383, 2,368 → 2,228, 8,114 → 7,974, 1,819 → 1,679 and 1,239 → 1,099 draws respectively. Total submitted primitives fell by 4,516 to 8,840. These counters do not establish a frame rate gain.

The wheel and quay walker scenarios passed. Material rises to 67 for visible weave, normal relief and distinct trim. Likeness limits the overall score to 65. The bag still has regular folds and widely spaced teeth. Review those details and the raised elbows in motion.
