# Separate car-wash building whole-site audit, current main 971f8ad4

This bounded audit scores the relocated drive-through car wash as a whole site. Independent references are [Beckmann's car-wash facility brochure, cover](https://www.beckmann-gmbh.de/fileadmin/user_upload/pdfs/broschueren/Brochure_Cleaning.pdf#page=1), showing an enclosed automatic wash with a visible portal and paved approach, and [Pseco's brush drive-through system description](https://www.psecoinc.com/brush-drive-through-systems/systems.html), documenting guide rails, side brushes, roof mop and rinse arch. Neither is asserted to be this fictional model's exact original. The user's reference photographs remain private; no external images were copied.

## Game-view evidence

The first sheet pairs north and south portals and the glazed long side at near/far distances, by day and night. The second pairs day/night actual-city overviews showing the separate fuel station and wash, plus two day views of a dirty car stopped inside with red entry signals. All images are game-only captures on current main with pinned Godot NG `26443087b`, AMD OpenGL Compatibility at 1280 × 800.

![Separate car-wash building north and south portals and side in paired near and far day and night city views](../verification/car-wash-whole-building-20261227.jpg)

![Actual-city fuel station and separate car wash by day and night, plus a stopped dirty car in the wash](../verification/car-wash-site-and-active-20261227.jpg)

The hall stands at `(-111.6, -24)` on its own parcel and apron, across a street from the fuel station centered near `(-130, 17)`, about 45 m apart. The former petrol-forecourt wash position is over 43 m from the hall. Both portals have a large wash sign, red/green signals, yellow guide lines and an open drive-through lane. The glazed sides reveal the striped brushes. The separate building and uninterrupted approaches are clear in the wide city views, resolving the user's placement complaint. At night the sign and signals remain legible, but the dark side glazing obscures most equipment. In the stopped-car stills, the signal is red and the runtime mist flag was active; individual spray droplets and roller motion cannot be established from those stills alone.

The delivered [`wash_hall.glb`](../../environment/wash_hall.glb) has four meshes/primitives and three materials: textile, powder coat and glass. The vertical brush mesh is reused twice at runtime, yielding five visible GLB surfaces. It has no image textures, normal maps or metallic-roughness maps. [`wash_hall.gd`](../../scripts/wash_hall.gd) places the hall, signals, chevrons, labels and mist; [`main.gd`](../../scripts/main.gd) adds the two spray towers and apron. The enclosure is coherent, but roof/panel materials, planting and ground transition are simpler than the references. The source and runtime counts are not frame-time measurements.

## Provisional six-axis site score

| Axis | Score | Basis |
| --- | ---: | --- |
| Silhouette/proportions (S) | 70 | Clear enclosed drive-through volume and portals; simple rectangular roof and side mass. |
| Modeled detail (D) | 65 | Brushes, guide rails, drains, signals, glazing and spray towers establish the mechanism; facade and surroundings remain spare. |
| Color (C) | 75 | Blue signs, pale shell, dark glazing and striped brushes are legible in day/night views. |
| Material response (M) | 45 | Delivered materials have no PBR image/normal maps; panels and dark night glazing look relatively flat. |
| Likeness to cited wash class (L) | 70 | Enclosed two-ended lane, visible brushes and paved approach fit the cited class; enclosure and equipment detail are simplified. |
| In-game integration (I) | 80 | Separate parcel, both road crossings, map routing, size guard and dirt removal function in the pinned wash test. |

**Provisional overall: 45/100** (lowest axis). The gap to the user's 99 target remains 54. This is a conservative visual judgment, not measured similarity to a real wash facility.

## Pinned verification and limits

`tests/wash_hall.gd` passed on pinned Godot NG with **zero failures**. It checks the hall is more than 30 m from the former petrol wash, old-site non-trigger, clean driving through both directions, the lane height/foot clearance, map routes, stopping and cleaning, oversized-vehicle protection, and steering through both road approaches. The earlier [wash-hall construction review](wash-hall.md) records broader audio and graphical QA. The new captures verify current placement and sampled appearance, not a timed frame-rate improvement, detailed moving-brush animation or Windows rendering. No active source was changed.

## Wider apron follow-up, 2026-12-27

The paved apron is now 12.8 m wide rather than 10 m; its 32.8 m length, level, material, hall position and wash mechanics are unchanged. This follows the broad paved approach in the [Beckmann facility reference](https://www.beckmann-gmbh.de/fileadmin/user_upload/pdfs/broschueren/Brochure_Cleaning.pdf#page=1). Paired actual-city north and south portal, side and overview views by day and night show that the extra paving grounds the separate building without covering the street or adjacent building fronts. The user's reference images remain private.

![Wider car-wash apron in actual-city north, south and side day and night views](../verification/car-wash-apron-20261227.jpg)

The new apron bounds are x `-118` to `-105.2` and z `-40.4` to `-7.6`. Scratch probes found no tree trunks inside, no new building overlap beyond the wash's own side beams, and walking clearance at both new outer edges. The pinned wash test again passed with zero failures on the integrated source. This remains one existing BoxMesh with the same 12 triangles, material and nominal draw owner; near fixed-view and city-overview counters were unchanged. Some far-view counters varied from unrelated visibility changes between runs, so these captures do not establish an FPS improvement. The conservative whole-site score remains **45/100**; material response and detail still need work toward 99.

## Panel and glass revision

The facade now uses the existing UVs and vertex colours with fine-grain normal and roughness maps. Both long walls are closed glass boxes. Drawing one interface per wall avoids stacking two layers of tint. Opacity varies with viewing angle. The blue brush equipment remains visible from the side as in the supplied glazed wash reference. The textile is still smooth at close range. Provisional S70, D65, C75, M55, L70, I80 give **55/100**.

The pinned Linux wash test passed both directions, the size guard, washing, vehicle routing and the new material and pane checks. The two shell meshes had no unpaired directed edges after merging identical positions for inspection. No GLB, collision or wash timing changed.

### Rendering checks

Linux Compatibility on llvmpipe at 900 × 720, paused city, camera far plane 64 m. Each view alternated original, revised, revised, original. Each block used five warm-up frames followed by nine timed frames. An earlier triplanar coating increased portal times from 37.16 to 46.22 ms and 38.64 to 50.40 ms by day and was discarded. Distant side angles behind other buildings were excluded. One close-run baseline at the negative-Z portal took 8.642 s for nine frames. That run cannot support a speedup claim there.

Repeat with seed 74, camera offsets relative to the site plus 3.1 m vertically. Both portals use 52 degrees and the west windows use 70 degrees. Times are mean milliseconds per frame over 18 frames per material at each camera.

| Offset | Day original | Day revised | Night original | Night revised |
| --- | ---: | ---: | ---: | ---: |
| (3,1,18) | 37.17 | 37.56 | 34.78 | 34.83 |
| (-4,1,-17) | 38.03 | 37.05 | 31.24 | 29.78 |
| (-9,0,3), partly behind leaves | 51.13 | 46.94 | 49.82 | 46.32 |
| (-9,0,-1), clear glass view | 49.25 | 42.90 | 44.98 | 39.12 |

![Original on left and revised on right, both portals and unobstructed west glazing in daylight and at night](../verification/wash-coating.jpg)

The close side views improved while portal results varied. These short software-rendered Linux observations cannot predict city driving, GPU or Windows performance.

## Textile rollers

[City comparison](../verification/wash-roller-city.jpg) and [isolated rollers](../verification/wash-roller-study.jpg) put the previous finish on the left. The supplied striped tunnel photographs and [Carwash Point tunnel](https://www.carwashpoint-iserlohn.de/waschstrase/) informed the visible fabric bands. The existing weave tile follows each rotating brush through its UVs. One sample controls fiber shade and roughness. The grey spindle receives a separate metallic response within the same surface. All three rollers share one material. No new geometry or texture asset was introduced.

All three imported roller meshes have closed, consistently paired edges, positive signed volume and no inward vertex normals relative to their faces. The opaque finish now culls back faces. Linux Godot NG Compatibility on llvmpipe, 960 × 760, four alternating eight-frame samples per variant per view. Mean frame times in ms changed from 36.34 to 25.41 at the side brush, 16.54 to 16.68 at middle distance, 27.28 to 16.44 below the overhead brush and 16.65 to 16.75 across the assembly. Draw counts remained 6, 8, 4 and 10 respectively.

The material estimate rises from 55 to 60, making the provisional site score 60/100. The coarse stepped profile still lacks overlapping fabric strips and visible bending against a vehicle.

In the full city scene the camera approached a stationary fire truck through the portal from 11 to 3 m while the retracted brushes rotated. Four 60-frame passes per variant in ABBA BAAB order averaged 116.24 to 115.47 ms with a 64 m far plane. Individual passes varied from 107.81 to 126.26 ms. This setup isolates an approach without mist or moving traffic and establishes no reliable game-wide FPS gain.

The pinned wash hall test passed with zero failures, including topology checks on both unique drum meshes. The audio test passed at −17.95 dBFS peak.
