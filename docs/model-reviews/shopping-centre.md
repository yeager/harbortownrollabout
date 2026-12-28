# Shopping centre

The [Sickla Galleria entrance photograph from Atrium Ljungberg](https://www.al.se/press/nyheter/2026/nya-butiksetableringar-starker-sicklas-utbud/) provides the brick, glazing, canopy and sign reference. The game uses a fictional symmetrical plan. The repeated display bays and continuous brick band read well at street distance. The simplified entrance treatment and uniform glass limit resemblance and material quality to 55/100.

Three timber beams now reach the end walls and ceiling, closing 140 mm end gaps and a 105 mm gap overhead. The test measures these contacts. Each elevation combines 165 fixed parts into four meshes while keeping glass, collision and automatic doors independent.

![Original left and revised right, front and rear by day, front and entrance by night](../verification/shopping-centre.jpg)

The Linux comparison uses Godot NG 26443087b Compatibility, Mesa llvmpipe with eight workers, 960 × 760, a 52 m far plane and paused city simulation. Each view settles for six frames before twelve timed frames. The rear view includes the neighbouring wall. The close view checks the doorway, with beam contact verified separately by geometry.

| View | Draws before → after | Mean ms before → after |
|---|---:|---:|
| Front day | 3252 → 2689 | 26.81 → 25.27 |
| Rear day | 3568 → 2995 | 25.39 → 24.13 |
| Front night | 1797 → 1475 | 23.07 → 21.38 |
| Entrance night | 889 → 809 | 41.04 → 37.55 |

One paired run indicates lower rendering cost in these views. Gameplay, hardware GPU and Windows performance remain unmeasured.

## End walls

The reference shows tall divided glazing beside brick. It does not show both ends. The high windows are a design choice that keeps the shop walls usable below 3.08 m. Four openings on each side leave solid piers where the roof beams meet the wall. Each side uses three meshes and retains its full collision envelope. The canopy already projects 2.35 m from the wall centreline with recessed lights and a timber lining. I retained it because the photograph gives no reliable depth measurement.

![Before at left and after at right, east and west by day, corner and entrance at night](../verification/endwalls.jpg)

Grouping the 33 roof seams into one mesh reduced total draws even with the new glazing. Under the same Linux protocol as above, timings were mixed. This pass improves detail without demonstrating a frame rate gain.

| View | Draws before → after | Mean ms before → after |
|---|---:|---:|
| East | 2678 → 2620 | 26.30 → 27.07 |
| West | 2796 → 2738 | 24.57 → 25.20 |
| Corner | 1473 → 1445 | 22.16 → 21.32 |
| Entrance | 1379 → 1335 | 26.73 → 27.15 |

## Opaque panels

Five inset boxes cover the roof, both brick bases below the upper windows and both horizontal bands above the entrances. The building occlusion test independently checks their fit and counted 61 building occluders. Glass and doorways remain clear.

[Ten paired crops](../verification/shopping-panels.jpg) show the control on the left of each pair. The full 960 × 760 captures matched exactly. Linux llvmpipe Compatibility, frozen scene, 95 m far plane, six daylight and four darker views. Each view alternated on/off in BAAB ABBA order with B enabled, four settling and six measured frames per block.

The west wall reduced draws from 2,144 to 1,032 but mean frame time rose from 23.63 to 26.86 ms. Inside looking east, draws fell from 205 to 90 and mean time fell from 30.99 to 21.04 ms. Looking through the high windows kept all 152 draws. The evidence supports less hidden geometry submission. Moving gameplay FPS remains unverified. No art rating change.
