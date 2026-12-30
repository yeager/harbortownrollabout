# Road mill and space museum

Left images show the original. Right images show the revised models. Four matched cameras and lighting combinations per subject used Godot NG 26443087b on Linux with software OpenGL at 900 × 720. Draw counts include the whole scene and vary with background activity. No FPS or native GPU comparison was made.

## Space museum

[Original site review and architectural sources](space-museum-whole-building-20261227.md). The rear and side elevations had no visible relief. The shared material uses 36 cm repeating folds with distance filtering, rougher recesses and a dark blue protective base. The profile is simulated in shading. The outline remains straight. Color rises from 55 to 60 and material response from 30 to 45. The weakest axis now scores 45. The gable transition still looks abrupt and the rear inspection camera exposes the world boundary.

The entrance, glazing, threshold and walking checks passed in tests/space_museum.gd. Draw counts were 4749/4749, 2266/2266, 3649/3649 and 1681/1680.

![Museum before and after](../verification/hangqa.jpg)

## Road mill

[Original review and manufacturer brochure](road-mill-enclosure-20261227.md) and [side-view reference](https://www.mascus.fr/travaux-publics/fraiseuse-a-froid/wirtgen-w-100-fi/lkao6wjs.html). The contrasting intake on a pale enclosure inspired two banks of angled fins per side. The arrangement is original. Paint and brushed metal now respond separately. Detail rises from 65 to 70 and materials from 55 to 60. The weakest axis now scores 60. The undercarriage, conveyor and unbroken rear panel still look simple.

Rebuild with Blender 5.3.1 and Bob 1.3.1 using `blender -b --factory-startup -P tools/build_mill_louvers.py`. Blender QA passed after UV unwrapping. One 144-triangle mesh per side. The 145 duplicate positions follow split normals and UV seams. The local minimum of −18.7 mm is relative to the first blade center on an elevated mounting plate. Solid and wire views confirmed twelve distinct blades. UV overlap and zero-area UV faces were zero.

The full resurfacing and checkpoint test passed in tests/road_milling_resume.gd. Draw counts were 15118/15098, 6058/6038, 11175/11150 and 5925/5891.

![Mill before and after](../verification/millqa.jpg)

## Milling support truck grip

[Before left and after right](../verification/mill-truck-grip.jpg). The milling tipper uses the [two-spoke reference and hub from the work truck review](north-fleet.md#carrier-steering-wheel). Retain the 160 mm grip radius and opposite model orientation. The shared spindle now meets the lower shaft. The 40 × 10 rim and revised hub remove 3,196 triangles overall.

A first trial passed the palm position test but the sleeves still covered the knuckles. Orient each wrist toward the driver along the wheel axis and terminate the sleeve at the wrist. The steering rake scenario now checks the joint, rim budget, palm plane, radius and wrist clearance. The milling checkpoint scenario passed through paving, rolling, painting and reset. The exterior image still shows unsupported space behind the driver. This supporting vehicle is distinct from the rated milling machine.

Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 900 × 720. Isolated occupied tipper with matched occupant random state. Moving camera, ABBA BAAB, four settling and twelve measured frames per block. Mean milliseconds in image order changed from 56.23 to 52.39, 73.31 to 69.15, 57.96 to 57.47 and 75.13 to 75.13. Draw counts remained 110, 130, 91 and 243. These local close-ups do not establish city-wide performance.
