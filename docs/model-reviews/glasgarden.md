# Glasgården arcade

[Original left and revised right](../verification/glasgarden.jpg). The rows show the street, rear, midnight approach and entrance. This arcade is separate from the larger shopping centre. [Atrium Ljungberg’s Sickla Galleria entrance](https://www.al.se/press/nyheter/2026/nya-butiksetableringar-starker-sicklas-utbud/) provided a local comparison for wide glazed shop bays, brick colour, projecting canopy and contrasting lettering. Glasgården is fictional.

The 3 cm horizontal opening under the upper storey exposed daylight along the rear and sides. The revised shell meets the walls at 3.25 m while keeping its roof height. Five rear windows now break up the blank wall. Four shopfronts and five upper front bays share their finish with the rear windows. Each bay has a continuous surround and evenly spaced divisions. The upper panes have stable blind heights and occupancy. The central sliding entrance remains independent.

Provisional **50/100**. Shape 60 for the recessed arcade and continuous canopy. Detail 55 for the glazing, downpipes, benches and lamps. Colour 65 for legible lettering and warm and cool contrasts. Material 50 because masonry is still flat and the opaque glazing lacks display depth. Likeness 55 for the broad entrance rhythm with simplified sides. In-game 65 for clear wayfinding and walkable entrances. The shopping test checks both automatic entrances, twelve parking spaces, all fourteen bays, front clearance and the wall joint.

## Rendering

The former 40 boxes become two fixed meshes with 14 panes and 42 mullions. Glass uses 28 triangles. The full window assemblies use 336 triangles, down from 480 even with five new rear bays. The front strips and four edge returns per bay omit the solid backing hidden by glass.

Linux Godot NG 26443087b Compatibility on eight llvmpipe workers at 960 × 760. The first version used solid frame boxes and apartment glass. Separate paused city launches with a 52 m far plane, six settling frames and twelve measured frames per camera were slower in all four views. A follow-up switched between the original window code from 50815644 and the new meshes in one paused city, keeping the repaired wall in both. Three ABBA rounds per view, four settling and eight measured frames per block.

The initial paired version cost an additional 1.24, 0.38, 0.56 and 3.22 ms per frame respectively. Moving the sky gradient to the vertices reduced the entrance penalty to 0.90 ms. This uses a fixed canopy shade and a time-dependent tint. Direct light and real reflections do not affect these opaque panes. A flat border trial left gaps at grazing angles, so the final version closes all four edges.

| Final paired views | Draws | Mean ms | Faster pairs |
| --- | --- | --- | --- |
| Front | 1225 → 1149 | 34.80 → 34.98 | 2/6 |
| Rear | 1728 → 1652 | 33.17 → 33.15 | 4/6 |
| Night approach | 632 → 594 | 41.09 → 41.08 | 4/6 |
| Night entrance | 712 → 645 | 43.44 → 41.67 | 5/6 |

Only the night entrance showed a sizeable mean improvement. The other three views were close. This does not establish a general frame rate improvement.
