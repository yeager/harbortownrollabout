# Shopping centre

The [Sickla Galleria entrance photograph from Atrium Ljungberg](https://www.al.se/press/nyheter/2026/nya-butiksetableringar-starker-sicklas-utbud/) provides the brick, glazing, canopy and sign reference. The game uses a fictional symmetrical plan. The repeated display bays and continuous brick band read well at street distance. The blank end wall, shallow entrance treatment and uniform glass limit resemblance and material quality to 55/100.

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
