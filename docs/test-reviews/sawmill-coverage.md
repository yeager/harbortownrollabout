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
