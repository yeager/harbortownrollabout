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
