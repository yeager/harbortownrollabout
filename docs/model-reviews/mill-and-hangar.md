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

## Milling support seat

[Original left and revised right](../verification/milling-seat.jpg). The existing driver backrest was 229 mm behind the jacket and the cushion top was 131 mm below the solid lower shell. A vertical ray through the seat hit the floor at 2.065 m. Use a low rounded pad on this floor and move the imported driver backrest forward. The [high-back seat reference](https://isri.eu/products/seats-is202340) informed the support height and rounded cushion edges. Leave the opposite seat untouched.

The driver and steering assembly rise together by 171 mm. The steering rake scenario checks cushion contact with floor and hips, torso support, more than 50 mm hair clearance, both palm positions, cuff clearance and the spindle joint. The solid shell encloses the hidden boots. The face and jacket retain shadows while small attached details skip separate shadow passes.

The milling resume and steering scenarios passed on Godot NG 26443087b. The first seat trial increased exterior draws from 206 to 212. After removing buried boots and redundant shadow passes, a reverse-order BAAB ABBA trial using the preceding grip review settings gave 103 → 97, 109 → 100, 109 → 95 and 206 → 197 draws in image order. Mean ms changed from 67.88 to 68.09, 73.33 to 73.50, 75.29 to 68.67 and 75.07 to 80.69. The exterior remained slower despite fewer draws. No overall FPS claim. The cushion adds 80 triangles.

## Tipper glass

[Exterior](../verification/tipper-glass.jpg) and [playable cab](../verification/tipper-glass-inside.jpg), original left, revised right. The [tipper reference](https://www.olx.pl/motoryzacja/q-actros-kiper/) informed the check for visible occupants through tinted windows. The closed pane meshes from tools/truck_cab_glazing.py have separate interior and exterior surfaces. Both previously blended at once. Cull the far face only on the tipper scene and retain the original tint values for each truck. The playable view uses an 80 m far plane for inspection.

Pinned Linux Godot NG 26443087b, Compatibility, eight llvmpipe workers at 900 × 720, moving camera, four settling and twelve measured frames per block. Mean ms in exterior image order. Each comparison kept the same draw counts. The second pass reversed both orders and aimed 17 cm lower to reproduce the earlier seat check.

| Target height and order | Driver side | Front | Passenger side | Three-quarter |
| --- | --- | --- | --- | --- |
| 2.57 m ABBA BAAB | 70.53 → 60.35 | 102.30 → 93.28 | 62.78 → 55.06 | 89.20 → 93.12 |
| 2.40 m BAAB ABBA | 63.25 → 51.01 | 101.88 → 92.64 | 66.40 → 50.11 | 84.46 → 81.11 |

The side and front views improved in both trials. The wider view was mixed. Other checks overlapped some measurements. No full-city or Windows performance inference. The wiper test now checks the nearest face from both directions through each pane on both trucks. All 129 wiper poses, parking, construction truck seating, heavy recovery glazing and milling checkpoint scenarios passed.
