# Road grader model review · 23 December 2026

The new generic **Road grader** is an original stylised six-wheel machine with one front axle, rear tandem pairs, a tapered gooseneck frame with an articulation pin, tapered curved rear engine cover, raked-glass operator cab, drawbar and circle gear, hydraulic lift pins, and a curved central moldboard. Its central cutting edge lowers for earth, sand and snow passes. A broad curved front plow remains visible but raised in warm seasons and lowers during winter snow work. A small rear ripper, cooling slots, exhaust, work lights and mirrors establish the working-machine silhouette. There are no manufacturer names or badges on the runtime model.

Two user-supplied photographs of an older yellow grader were inspected for the broad front plow, tandem wheel spacing, cab shape and rear ripper. Those photos remain outside the repository.

## Independent visual references

- [Volvo G930 motor grader archive and photos](https://www.volvoce.com/global/en/products-and-services/past-products/motor-graders/volvo/g930/) — six-wheel proportions, cab position and central blade.
- [Volvo G930B series brochure, cover](https://www.volvoce.com/-/media/volvoce/global-site/products-and-services/past-products/documents/10-motor-graders/07-volvo/v-g930b-960b/productbrochure_g930btog960b_en_21_20025150-c.pdf?v=_q0_Pw#page=1) — three-quarter view on a gravel road.
- [John Deere G-series motor grader brochure](https://www.deere.com/assets/pdfs/common/products/motor-graders/motor-graders-6wd-gseries-dkaggdr6.pdf#page=19) — front wheel, circle and moldboard layout.
- [John Deere 770A-H side elevation](https://www.deere.ca/assets/pdfs/common/products/motor-graders/motor-grader-770ah.pdf#page=4) — measured rear tandem wheel center spacing of 1.54 m.
- [Caterpillar 140 grader specification](https://www.cat.com/en_AU/products/new/equipment/motor-graders/motor-graders/130280.html) — about 1.50 m tandem axle spacing.
- [Caterpillar snow-grading attachment guide](https://www.cat.com/en_US/articles/for-owners/motor-grader-attachments-for-snow-plowing.html) — winter use of the grader platform.

## Runtime geometry and review

The curved moldboard was prototyped with Bob 0.1.5 using [the retained script](../../tools/road_grader_moldboard.bob); its 450-vertex, 448-face thick sheet was watertight and measured 3.46 m wide. The gameplay surface is authored in Godot using the same profile, not loaded from the Bob export. Astra 6.3 was unavailable locally.

The delivered `environment/road_grader_model.gd` builder keeps semantic nodes for steering, blade and boarding. In the final isolated build it has 96 visible `MeshInstance3D` nodes plus six wheel-lug instance groups; source nodes hidden by fixed-body batching remain inspectable. The central moldboard is a 24-column, eight-row curved surface. `Moldboard blade` and `Front snowplow pivot` carry cutting-edge endpoint metadata. At rest the central cutting edge is around 0.44 m above ground; gameplay lowers its pivot about 0.35 m to a working edge near 0.09 m. The front plow moves from pivot y=0.80 m to y=0.42 m in snow, placing its edge near 0.05 m. The builder also exposes the front steering knuckles, steering wheel, seat and left-side boarding point.

The first rear-wheel placement overlapped by 0.16 m: 1.04 m centre spacing versus 1.20 m tyre diameter. The delivered spacing is 1.52 m, leaving 0.32 m between tyre envelopes. The cab roof, trapezoid lower doors, side windows and raked windscreen, tapered curved hood and rounded gooseneck frame were checked from close front, side and rear views. Alpha glazing makes the seated operator visible in the actual game. The in-game summer and winter worksite captures show the raised and lowered front plow and ground contact. The 256×128 menu tile uses the actual summer worksite; the Swedish Work vehicles menu shows all 13 cards in two rows at 1280×663, with no gallery scrollbar (`max_value = page = 196`).

### Frame-cost limit

An isolated 1280×720 AMD OpenGL front-quarter visible/hidden/hidden/visible inventory measured 232 versus 4 draw calls and 24,542 versus 48 visible scene primitives with the finished grader shown versus hidden. The same geometry without fixed-body and wheel-lug batching drew 325 calls and 23,018 scene primitives: batching saved 93 calls while increasing visible primitives by 1,524 because larger groups cull together. Batched and unbatched captures changed 4, 4 and 48 of 921,600 pixels in front, side and rear views; the largest rear difference was a small shaded region. An uncapped, shader-warm same-process A/B/B/A held-view check gave unbatched medians 6.433 and 6.407 ms and batched medians 6.411 and 6.428 ms over 120 post-draw intervals per block. The paired results do not show a repeatable frame-time gain or regression in this isolated Linux scene; full-city and Windows frame cost remain unmeasured.

Pinned Godot NG parsed and instantiated the model without error. The current model is intentionally stylised and remains below the long-term 99/100 likeness and material goal.

![Front-quarter model view](../verification/road-grader-front-20261223.png)
![Side model view](../verification/road-grader-side-20261223.png)
![Rear-quarter model view](../verification/road-grader-rear-20261223.png)

![Summer grader at the soil and sand worksite](../verification/road-grader-site-summer-20261223.png)
![Winter grader with front plow lowered](../verification/road-grader-site-winter-20261223.png)
![Work vehicles menu with 13 cards](../verification/road-grader-menu-work-20261223.png)
