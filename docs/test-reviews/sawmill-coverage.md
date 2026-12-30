# Sawmill visibility and timber stack

The [earlier trial](brewery-coverage.md#sawmill-experiment) varied near the pile and over the amphibious training pool. In the new isolated probe at (−342, 6.28, 48), hold the pool shader clock at one second and settle for 16 frames per pass. Disabled, enabled and restored PNGs were identical with the original pile. The revised pile also matched across the three passes. This does not isolate the cause of the three original log pixels. Only the graphical test substitutes a fixed shader time. Gameplay retains animated water.

The 15 × 4.7 × 14 m opaque hall uses a box inset 18 cm on every face, with camera entry protection. The headless check covered 139 occluders. On Linux Godot NG 26443087b Compatibility with Xvfb and eight llvmpipe workers, run tests/building_occlusion.gd with `-- --sawmill-views` in a fresh profile. Six daylight views with 55° vertical FOV and a 95 m far plane matched byte for byte after 16 settling frames per view. Combined draws changed from 13,872 to 7,894 and back to 13,872.

## Stockpile

[Before left and after right](../verification/sawmill-stock.jpg). The [spruce stack reference](https://commons.wikimedia.org/wiki/File:Stack_of_spruce_logs_near_Wernigerode,_Germany_%E2%80%93_side_view.jpg) and [timber truck review](../model-reviews/north-fleet.md#timber-grain) informed the bark and exposed end grain. All nine logs reuse the truck shader with distinct grain offsets. The 58 cm diameter cylinders formerly intersected at 57 cm spacing and 47 cm layer height. Equilateral packing brings the rise to 50.23 cm and retains the original base height. The assisted work test checks all 36 pairs, 16 contacts, both sleepers, lane clearance and actual timber delivery. The cache restoration test passed.

## Side approach

Using the [brewery camera protocol](brewery-coverage.md#west-wall-timing) at offset (−19, 0, 2) from the sawmill center, toggle only sawmill occlusion. Keep the new stack throughout. All eight return PNGs matched exactly, with the regular water shader.

| Coverage | Block means in ms | Mean ms | Mean draws |
| --- | --- | ---: | ---: |
| Disabled | 164.48, 147.05, 83.08, 137.88 | 133.12 | 4,832.94 |
| Enabled | 57.03, 54.85, 38.98, 56.42 | 51.82 | 1,147.22 |

Frame time varied substantially but every enabled block was faster than every disabled block. The 61.1% mean reduction applies only to this short software-rendered path with simulation paused. The run did not measure the independent cost of the new wood material or Windows performance.

## Sawmill doors and cladding

[Before left and after right](../verification/sawmill-panels.jpg). The grey horizontal sections and dark seals in the [industrial door gallery](https://www.tuerundtorsysteme.de/bildergalerie/) informed the two closed doors. The three tinted panels per door are opaque shading. There is no modeled interior. Lowering the doors 8 cm covers the previous strip of wall at the threshold. The original red wall now shares the brewery cladding shader using the sawmill box dimensions for panel placement and ground weathering. No triangles were added.

Linux Godot NG 26443087b Compatibility, eight llvmpipe workers. A single frozen scene alternated original and revised wall and door materials and door positions in BAAB ABBA order. Four settling frames and eight timed frames per block. An initial darker door trial left the threshold exposed and lost detail in shade. Its side view averaged 95.97 → 110.09 ms.

| Final comparison | Draws in both | Mean ms |
| --- | ---: | --- |
| Door | 320 | 40.82 → 36.36 |
| Front | 498 | 49.05 → 46.93 |
| Stack and side | 4,349 | 101.56 → 104.03 |
| Night | 426 | 50.04 → 46.85 |

The side view stayed slower. No general FPS gain is inferred. The headless tests checked the shared door finish, panel dimensions, threshold, cladding, timber delivery and barley delivery.

After the finish change, disabled, enabled and restored visibility matched exactly in all six sawmill views (14,044 → 8,005 → 14,044 draws) and six brewery views (8,373 → 4,278 → 8,373).
