# Tower lobby

[Before and after](../verification/lobby-stone.jpg) shows the partly obscured rear, the glazed return and two entrance views. The continuous service wall now has six courses of pale stone, a darker plinth, filtered joints and grain from the existing mineral, normal and roughness textures. The same box still supports the occluder.

[Orgelpipan 6](https://www.dbz.de/artikel/dbz_Stockholm_Orgelpipan_6_mit_Naturstein-Fassade-2883203.html) informed the pale stone courses. [Sthlm New](https://www.betong.heidelbergmaterials.se/sv/nyhet-sthlm-new) provided local architectural context. Likeness remains at 55 because this is an interpretation and the rear service detailing is incomplete.

Godot NG 26443087b on Linux llvmpipe, frozen city, ABBA BAAB with four settling and eight measured frames per block. Mean milliseconds before and after were 64.55/64.81, 81.24/77.07, 69.11/65.71 and 69.62/75.34. Draw counts stayed at 263, 291, 206 and 176 respectively. Mixed timings including a slower night sample warrant a hardware retest. No FPS gain claimed.

## Lift bank and reception

[Day and night city views](../verification/tower-lifts.jpg) show the former lobby on the left. The two office wings now have four closed lift portals on the service wall. The stone joints set their centers. Satin bronze leaves meet low thresholds, with darker reveals, side controls and overhead indicator lights. [Morgan Ellis at Dawson Place](https://www.morganellis.co.uk/case-studies/dawson-place.html) informed the bronze metal finish. The [145 Wellington West office lobby photographs](https://www.loopnet.com/Listing/145-Wellington-St-W-Toronto-ON/21700484/) provided a comparison for the office setting. The portals are scenery. The solid service block and walking boundaries remain in place.

The 18 mullions and 13 reception slats now use two instanced groups. Three additional groups carry the lift parts. All five groups remain inside the lobby node. The four repeated assemblies, simple rectangular controls and sparse rear service wall limit the score. The recognizable office circulation layout brings likeness to 60 and detail to 65, with 60 overall.

### Lobby comparison

Pinned Linux Godot NG 26443087b Compatibility at 960 × 760 with eight llvmpipe workers. With the new tower glazing fixed throughout, compare individual slats and mullions reconstructed from the same transforms against the grouped fittings plus lifts. Each camera used ABBA BAAB and its inverse, four settling and eight measured frames per block. Values are median block means in milliseconds.

| Camera | Draws | First order | Reverse order |
| --- | ---: | ---: | ---: |
| Near east lift | 83 → 75 | 74.20 → 73.61 | 62.37 → 57.44 |
| Side glazing | 291 → 242 | 76.06 → 66.73 | 79.62 → 90.78 |
| Entrance | 220 → 194 | 71.90 → 69.48 | 72.69 → 72.97 |
| Night entrance | 180 → 157 | 81.04 → 87.23 | 81.15 → 81.39 |
| Night outer west lift | 70 → 73 | 70.38 → 71.03 | 71.12 → 79.40 |
| Night inner west lift | 68 → 59 | 83.52 → 84.04 | 79.68 → 89.35 |

Five views saved draws. The outer lift close-up added three. Only the east lift view rendered faster in both orders. All three night poses cost more before the lighting review.

### Lobby lighting

The overhead slab separates three lobby lamps from the offices. Layer 17 limits the lamps to geometry under the lobby node. This retains the normal camera and water reflection layer on the lobby itself. The entrance downlights remain separate and continue to light the outside. This also removes the indoor contribution to passersby and pavement beyond the glazing.

A diagnostic run toggled only the lamp masks on the new geometry. The night rear, distant street and above views were pixel-identical. The side view lost a small reflection above the ceiling. At the entrance the largest channel difference was 5/255. The single-order median block means in ms were 76.18 → 68.75 at the rear, 88.97 → 83.75 at the corner, 78.44 → 95.77 from the street, 71.61 → 67.00 from above, 75.94 → 86.41 at the entrance and 98.71 → 98.95 at the side. The individual mask results varied too much for a general performance claim.

### Combined comparison

The final comparison toggles the [glass treatment and frame order](tower-curtain-wall.md#office-roller-shades), lobby geometry and light masks together against the reconstructed cc886f7e state. The earlier component runs isolate their separate contributions. Camera field of view 55°, far plane 95 m. Relative to the tower center, rear, corner and street cameras look at (−8,7,8), (−10,28,−7) and (0,37,0) from offsets (−2,−5,5), (−4,3,−4) and (−41,−31,−46). The lobby cameras look at the center of the service wall facing reception from offsets (0,−0.55,−11), (3,−0.55,−10) and (−15,−0.55,−3). Each pose settles for sixteen frames before the same two block orders as above.

First combined trial before adjusting lobby draw order. The night street and all three lobby views regressed in both orders despite fewer lobby draws.

| Camera | Draws | First order | Reverse order |
| --- | ---: | ---: | ---: |
| Night rear | 33 → 33 | 67.05 → 70.39 | 57.29 → 53.73 |
| Night corner | 49 → 47 | 87.46 → 78.90 | 94.44 → 87.61 |
| Night street | 89 → 89 | 84.96 → 92.01 | 88.83 → 94.60 |
| Day entrance | 220 → 194 | 53.92 → 55.92 | 59.95 → 68.60 |
| Night entrance | 180 → 157 | 76.67 → 83.47 | 78.28 → 86.84 |
| Day side glazing | 291 → 242 | 80.79 → 84.83 | 80.27 → 88.60 |

[Final paired views, original left](../verification/tower-combined.jpg). The graphical scenario identified a 2 mm gap above the floor under both the new thresholds and the existing desk. The jambs and sills now reach the floor at 72 mm and the desk sits 2 mm lower. The final control shares the corrected desk height. In Compatibility the grouped fittings, floor and ceiling draw before the textured service block, which draws before the upper facade. The comparisons use the same poses with the lobby sampled first.

| Camera | Draws | First order | Reverse order |
| --- | ---: | ---: | ---: |
| Night rear | 33 → 33 | 70.76 → 68.86 | 62.12 → 60.38 |
| Night corner | 49 → 47 | 97.63 → 86.40 | 91.25 → 86.74 |
| Night street | 89 → 89 | 78.95 → 79.73 | 82.90 → 85.80 |
| Day entrance | 220 → 194 | 58.24 → 57.63 | 73.26 → 62.87 |
| Night entrance | 180 → 157 | 79.96 → 88.21 | 70.38 → 66.34 |
| Day side glazing | 291 → 242 | 77.87 → 79.34 | 66.73 → 70.99 |

The rear, corner and daytime entrance improved in both orders. The night street and side glazing slowed in both orders. The night entrance results changed direction. Draw savings do not imply a proportional frame time gain. These frozen Linux software views do not establish city-wide, hardware GPU or Windows results.

The pinned Godot NG build passed south_quay headlessly and graphically. The graphical run checked all four lift doors and indicators, threshold and desk contact with the floor, and the lobby light mask. The headless building_occlusion scenario confirmed that 152 occluders fit inside their visible shells.
