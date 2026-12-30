# Vehicle lettering and police minibus doors

[Nordic Vehicle's police van photographs](https://www.nordicvehicle.se/produkt/vw-caravell-polis/) provide a reference for the white body, blue side lettering and reflective bands. The clearances come from the game mesh. The handle pocket starts at local Z +0.0025 m and the rear seam reaches −0.931 m. Both lettering origins moved from −0.31 to −0.46 m. The localization test checks 10 cm of clearance at each end in all seven languages.

Blender 5.3.1 also changed unrelated parts on export. Only the two new node translations were transferred to the existing GLB. Bob inspected the asset. After isolated reimport all 368 meshes retained their surface arrays, LODs, material names and base colors. The van still has 77,302 triangles.

Each pair shows the same door before and after the move. Rows show Swedish, English, German, Finnish, Norwegian Bokmål, Spanish and French. The old handle obscured part of the German and Finnish final I.

![Left and right door comparisons](../verification/minibus-door-clearance.jpg)

## Translated paint

Removing the 1 mm extrusion while retaining the front plane preserved the XY triangle coordinates and order for all 49 distinct affected translations. Total triangles across one copy of each fell from 259,804 to 64,620. The taxi city and clipped recovery markings were already flat and retain their original offset.

![Ten close views after the change](../verification/flat-vehicle-markings.jpg)

## City measurements

Before moving the van lettering, alternate extruded and flat text on the same paused German scene. Godot NG 26443087b on Linux with Compatibility, Xvfb, llvmpipe, eight workers, 960 × 760, daylight, seed 74, zero traffic and 45 m camera range. Across 57 enabled translated labels the scene held 183,812 versus 45,611 triangles, including off-camera instances.

After two warmups run ABBA BAAB per view, five settling frames and eight moving steps per block. A uses the original extrusion. Each variant has 32 timed frames per view.

| Sweep | Mean ms before → after | Median block ms before → after | Approximate primitives saved per frame |
| --- | --- | --- | --- |
| Police yard | 237.84 → 242.33 | 256.47 → 249.87 | 30,150 |
| Ambulance side | 136.23 → 126.10 | 138.35 → 129.37 | 8,792 |

Six paired frames at steps 0, 4 and 7 differed by 28–118 pixels each around the lettering. The yard mean increased. These mixed software-renderer timings establish no general FPS gain or Windows result.
