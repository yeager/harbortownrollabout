# Core police station whole-building audit, current main b8e5829d

This bounded audit scores the single core police station in the playable city. Independent architectural context comes from [Sweco's Kiruna Police Station project](https://www.swecogroup.com/portfolio/architecture/kiruna-police-station/), with a public entrance, police offices, garage and secured inner courtyard, and [the Swedish Public Art Agency's Malmö police-building programme, page 1](https://statenskonstrad.se/app/uploads/2022/03/Konstprogram-byggnadsanknuten-konst-fo%CC%88r-det-nya-polishuset-i-Malmo%CC%88-Statens-konstra%CC%8Ad-3.pdf#page=1), with a regular facade, marked entrance and paved approach. Neither is asserted to be the original of this fictional building. No external images were copied.

## Game-view evidence

The sheet contains game-only front, rear, side and yard-oblique near/far views, paired by day and night. Captures used current main, pinned Godot NG `26443087b`, AMD OpenGL Compatibility at 1280 × 800. The close public-front view is partially screened by fence and trees; the wider and oblique views preserve this actual city context rather than hiding it.

![Police station front, rear, side and yard in paired near and far day and night city views](../verification/police-station-whole-building-20261227.jpg)

The building reads as a three-level red-brick police station with a blue name fascia, regular glazed bays, flat roof and rooftop plant. A fenced vehicle yard, two gates, paved pedestrian entrance, lighting, bicycle parking, parked service vehicles and rear walk establish a working site. The blue canopy and entrance glass are hard to read from the close public-side camera because trees and fence screen them. The roof is a broad plain slab, and the rear and side elevations largely repeat rectangular windows without much facade hierarchy. At night, yard and entrance lights support access, while many window panes remain dark blue and visually flat.

The delivered [`polisstation.glb`](../../environment/polisstation.glb) contains 286 meshes, 287 primitives and 12 materials, with no image textures, normal maps or metallic-roughness maps. Its 3D brick relief and roughness values provide some surface structure, while [`main.gd`](../../scripts/main.gd) builds the canopy, yard, gates, lights and parking around it. The station subtree also contains vehicle models, so a whole-subtree mesh count would not isolate building render cost. No frame-time conclusion follows from the GLB inventory.

## Provisional six-axis score

| Axis | Score | Basis |
| --- | ---: | --- |
| Silhouette/proportions (S) | 65 | Coherent three-level civic block, but a simple rectangular mass and flat roof. |
| Modeled detail (D) | 55 | Entrance, yard, fence, lighting, brick relief and parking add site detail; broad elevations and roof remain repetitive. |
| Color (C) | 65 | Red brick and police blue identify the site, with a restrained grey yard. |
| Material response (M) | 45 | Brick relief helps, but broad glazing and roof appear flat; delivered GLB has no image-based PBR or normal maps. |
| Likeness to cited police-building class (L) | 60 | Public entrance and secured operational yard fit the class; complete facade and roof treatment is much simpler than the references. |
| In-game integration (I) | 70 | Gates, paved walking route, vehicle bays and patrol behavior work; foliage screens the public entrance in normal city views. |

**Provisional overall: 45/100** (lowest axis). The gap to the user's 99 target remains 54. This is a conservative visual judgment, not measured similarity to a real police station.

## Pinned verification and limits

`tests/police_station_gates.gd` passed on pinned Godot NG: station glazing rows, canopy and yard fixtures, pedestrian path and two-way gate clearance, vehicle gate access, patrol-car parking, minibus clearance and motorcycle mission flow. The matched captures establish day/night appearance at the sampled viewpoints, not wet/snow material quality or frame-rate performance. No active source was changed; Linux captures do not establish Windows performance.

## Public entrance sightline follow-up, current main `2ff6ca79`

The audit above found that a street tree screened the public canopy and pedestrian gate. The same [police-building references](#core-police-station-whole-building-audit-current-main-b8e5829d) support a clearly marked public entrance. In [`main.gd`](../../scripts/main.gd), the center frontage tree at world position `(-32, -8.6)` is now omitted; the two neighboring frontage trees remain. The skipped tree index is reserved so later street trees retain their species and rotation choices. No building mesh, material, route or gate geometry changed, and removing the trunk adds no new street obstruction.

![Baseline and integrated police entrance at near and far day and night views](../verification/police-entrance-tree-20261227.jpg)

The sheet pairs exact-main baseline and integrated actual-city views at the same near/far camera positions in daylight and night. The entrance canopy and pedestrian gate read more clearly at near distance, while the two remaining trees keep the frontage planted. Passing traffic differs between runs. On the pinned Godot NG `26443087b`, `tests/police_station_gates.gd` passed again on the integrated source, including walking access from both sides and patrol/minibus/motorcycle gate flows. A paused same-process A/B/A/B visibility toggle of the removed tree at the fixed near-day camera reported `6166/6158/6166/6158` draw calls and `1,195,226/1,081,466/1,195,226/1,081,466` primitives. This is draw ownership for one pose, not a measured frame-time or Windows FPS improvement.

The provisional six-axis **45/100** whole-building score remains unchanged: flat materials, repetitive elevations and the broad roof still limit the building. Further views, seasons and performance measurements remain open.

## Office glazing, 28 December 2026

The [White Arkitekter Halmstad project](https://whitearkitekter.com/se/projekt/halmstad-polishus/) describes external solar control on the newer police building and red brick on the older one. These informed the comparison of blind variation against masonry. This remains a fictional station. The imported wall already uses the brick shader through a surface override.

The 42 fixed office panes share the clinic glass shader, with edge darkening, variable blinds and some lit offices at night. Four batches keep separate wall bounds. Transparent entrance glazing remains independent. The shader approximates room lighting without modelling interiors. The roof and repeated elevations still limit detail.

The isolated police station gate test checks all four group sizes, the two profiles against the original rounded vertex positions, reception layers and shared material. It also passed the pedestrian, vehicle and patrol cases.

[Before and after from the front and rear by day and night](../verification/police-office-20261228.jpg). The new lighting breaks up the uniform blue grid. The shaded side reads quite dark and the front tree still screens several bays. Materials rise from 45 to 55, bringing the provisional minimum to 55. Check oblique rainy views next.

The first long-distance run ended under memory pressure before the last view. The complete comparison used a paused city, a 35 m far plane, Godot NG 26443087b, Linux llvmpipe Compatibility and 900 × 720 resolution. Each view alternated original, revised, revised, original with three settling and six measured frames per sample.

| View | Draws before → after | Mean ms/frame before → after |
| --- | ---: | ---: |
| Front day | 4460 → 4384 | 92.64 → 95.44 |
| Rear day | 8834 → 8758 | 117.67 → 116.39 |
| Front night | 2681 → 2611 | 91.43 → 87.64 |
| Rear night | 4612 → 4569 | 103.97 → 108.19 |

Draw calls fell throughout. Mixed timing under memory pressure does not establish an FPS improvement on the GPU or Windows.

## Roof plant and drainage

The [Systemair rooftop installation](https://www.systemair.com/en-us) informed the overhanging metal lids and modular service panels. The [Takbrunn A roof drain](https://rostfriabrunnar.se/anvandningsomraden/takbrunnar/takbrunn-a/) informed the recessed strainer and flange. The drain size, seven bars and short horizontal offset to each existing downpipe are design choices. There is no flow simulation. The exposed deck uses the mineral roof treatment from the [fire station](fire-station-whole-building-20261227.md#mineral-roof).

[Original left and revised right](../verification/police-roof-plant.jpg). The comparison shows the roof, louvres, wet drain, snow, street view and service hatch. Wetness and snow were set directly on the roof material to isolate the finish. In normal play the surface is registered for the city weather updates. The original slab keeps its 188 triangles and its imported material below the crown.

Bob inspected the two casings and 22 smaller parts in the imported police building. Each had 188 triangles. The casings retain their rounded edges. The 22 other parts had 4,136 full-detail triangles. Their replacements plus the coping, drain strainers, lid seals, catches and flashings use 672 triangles in two surfaces. Runtime checks covered the triangle normals, winding, drain alignment, deck height and registration with the weather system.

The paused city alternated the original and revised roof within one process in ABBA BAAB order. Four settling frames preceded ten measured frames per block. The camera far plane was 28 m. Separate scenarios ran on a different CPU set during part of this comparison. The isolated test showed only the roof and its fittings under a directional light, uncapped, with 60 measured frames per block. The second pass reversed camera and variant order. Values are median block averages in milliseconds on Linux Godot NG 26443087b Compatibility, eight llvmpipe workers at 960 × 760.

| Camera | City draws | City ms | Isolated ms | Reverse ms |
| --- | --- | --- | --- | --- |
| Dry roof | 2645 → 2607 | 140.69 → 134.68 | 17.96 → 9.02 | 18.76 → 10.78 |
| Intake | 3417 → 3392 | 209.29 → 163.84 | 31.87 → 19.54 | 33.63 → 19.84 |
| Wet drain | 2864 → 2849 | 163.60 → 161.29 | 21.82 → 19.25 | 21.00 → 20.13 |
| Snow | 3231 → 3193 | 197.43 → 195.79 | 24.25 → 20.02 | 22.06 → 18.12 |
| Street | 3399 → 3361 | 182.99 → 189.14 | 12.12 → 9.25 | 9.55 → 9.76 |
| Service hatch | 530 → 508 | 189.62 → 167.02 | 23.81 → 15.22 | 22.46 → 15.36 |

Both orders gave lower isolated frame times in the five elevated views. The street view was mixed in isolation and slower in the city. The strongest repeatable gains came at the intake and service hatch. Small changes in the wet and snowy city views are within the observed timing variation. No general city FPS or Windows claim follows.

The police gate scenario passed headless and graphically, including the patrol motorcycle and minibus. The fire engine scenario passed headless after moving the shared deck function. A separate game update verified wetness and snow cover on both roofs through rain, snow and return to dry conditions.

Provisional detail and material scores rise to 60 for the fitted strainers, casing hardware and textured roofing. The whole station now scores S65 D60 C65 M60 L60 I70, overall **60/100**. The repetitive facade, simplified service hatches and lack of snow accumulation on the lids remain visible limitations.
