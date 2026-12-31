# Stroller and rollator wheels

## Stroller

The [Emmaljunga SONIC](https://emmaljunga.com/products/sonic-stroller?variant=53061103714571) and [NXT Twin detail photographs](https://ombarnvagnar.com/2020/04/emmaljunga-nxt-twin/) informed the comparison of the hood, underbasket and wheel proportions. The game has a single carrycot, smaller front wheels, swept spokes and separate valves. The teal canopy is easy to distinguish from the dark tyres. The even finish on the hood and basket needs more visible fabric grain and folds along the seams. Material limits the score to 60/100.

## Rollator

Compare the [TOPRO Troja 5G](https://topromobility.com/en/product/topro-troja-5g-rollator/) and [backrest review](rollator-backrest-20261219.md). The open frame, shopping bag, brake hardware and solid tyres read clearly. Red rails separate the structure from the grey joints. The caps and frame still look similarly smooth, and the bag needs softer edges and more cloth texture. Material limits the score to 60/100. Both scores assess generic designs without claiming exact manufacturer dimensions.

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
