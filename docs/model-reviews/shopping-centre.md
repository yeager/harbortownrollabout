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

The west wall reduced draws from 2,144 to 1,032 but mean frame time rose from 23.63 to 26.86 ms. Inside looking east, draws fell from 205 to 90 and mean time fell from 30.99 to 21.04 ms. Looking through the high windows kept all 152 draws. The evidence supports less hidden geometry submission. See the subsequent moving comparison below. No art rating change.

## Avenue and storefront comparison

The five panels are now limited to the benchmark. In both storefront pairs they saved 45.5 draws per frame but took longer. They saved almost nothing on the normal drive. Timing drift between repeats is material, so the trial does not establish a general slowdown or speedup.

| Camera | Mean frame ms A1 / B1 / B2 / A2 | Average draws off → on |
|---|---|---|
| [Driving](../test-reviews/mall-panels.csv) | 69.77 / 69.55 / 69.37 / 68.79 | 3918.45 → 3918.34 |
| [Storefront](../test-reviews/shop-side.csv) | 47.27 / 48.78 / 55.13 / 53.93 | 2117.76 → 2072.26 |

Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 960 × 600. Each 150-frame drive advanced 26.25 m. Player checksum 2657388991 and traffic checksum 2178687816 matched across all eight runs. Each camera produced identical final images within its group. The storefront camera matched all 150 poses by checksum 2719875099. These measurements preceded the sign relocation. A hid the five panels and B enabled them. The final tool omits the panels entirely in A.

Use `tools/station_frame_times.gd` with `--vehicle=45 --shopping-center --drive --frames=150 --daylight --no-radio --fixed-traffic-paint --view-130 --no-adaptive-graphics --warm-equipment --engine-times --draw-scheduler --update-scheduler --min-drive-progress=15`. Add `--shopping-side` for the pavement camera and `--shopping-panels` for B.

A separate instrumented drive traced the first frame 5 stall to the refuse truck hopper liner (195 ms of draw time). The food truck vent screen took 186 ms at frame 112 and the bicycle brake track took 189 ms at frame 135. Check startup costs before adding more shader preparation.

## Entrance lettering

The old canopy obscured the localized name from the pavement. The two boards now sit flush on the outer canopy edge. Their light arms overlap the top of each board and both beams still land near its centre. The placement is an original adaptation informed by [commercial canopy designs](https://dcisigns.com/news/post/4-trends-popularizing-aluminum-canopies-for-commercial-use) and the Sickla reference above.

[Six paired views](../verification/shopping-signs.jpg) show the old placement on the left of each pair. The neighbouring wall still blocks the lower rear entrance from beyond the path. On the frozen scene with the experimental panels enabled, draw counts fell by two to six. Timing changes ranged from −0.15 to +0.95 ms per view. No new geometry, translation or rating change.
