# Forestry harvester model

The [manufacturer's machine page](https://ponsse.jp/harvester/harvester-scorpion/) and [dimension drawing](https://ponsse.jp/wp-content/uploads/2025/04/scorpion_catalog.pdf#page=7) informed the eight-wheel layout, central cab and articulated crane. The generic model has no manufacturer markings.

The rear enclosure was generated with Bob 1.2 from `tools/forestry_harvester_hood.pipe`. Rebuild it with `bob eval --strict tools/forestry_harvester_hood.pipe --out vehicles/forestry_harvester_hood.glb`. The runtime model adds independently rotating wheels, bogies, a frame articulation joint, cab details, hydraulic hoses and an articulated harvesting head.

The pinned Godot NG model test passed. Three AMD OpenGL views were reviewed in the city scene. [Preview](../verification/forestry-harvester-model-20261226.png).

The forestry plot, operator and harvesting activity were subsequently integrated and verified in the [workplace review](../test-reviews/forestry-harvester-workplace-20261226.md). Comparative frame cost remains unmeasured. No 99/100 likeness or FPS claim is established.

## Tandem wheel guards, Bob 1.3.1

The [official Ponsse Scorpion dimension drawing](https://ponsse.jp/wp-content/uploads/2025/04/scorpion_catalog.pdf#page=7) shows formed guards over each tandem wheel pair. The generic in-game machine previously used a straight rectangular strip with separate angled end blocks. `tools/forestry_harvester_tandem_guard.pipe` produces one shared two-hump guard mesh for each of the four bogies. Rebuild with `bob eval --strict tools/forestry_harvester_tandem_guard.pipe --out vehicles/forestry_harvester_tandem_guard.glb`. Bob 1.3.1 reported one watertight 50-face part; runtime paint and position are unchanged.

The replacement removes each guard's three boxes (36 triangles) and uses one 100-triangle mesh. Four guards add 256 source triangles in total and no draw calls. In matched 1280 × 800 actual-city AMD OpenGL captures, day side view was 170/170 draws and 151,478/151,990 frame primitives before/after; day oblique was 227/227 draws and 131,850/132,362 primitives. Night side was 160/160 draws and 145,570/146,082 primitives; night oblique was 171/171 draws and 152,322/152,706 primitives. Primitive differences include renderer visibility and passes; these are not frame-time measurements. Analytically sampled full tire circumferences at both ±0.18 rad bogie articulations, with a conservative 0.61 m tread radius, cleared the guard underside by at least 0.055 m. The existing pinned model, harvesting job and workplace-selection tests passed with the locked Godot NG 4.8 build.

[Day baseline](../verification/forestry-guard-baseline-day.png) · [Day formed guard](../verification/forestry-guard-candidate-day.png) · [Night baseline](../verification/forestry-guard-baseline-night.png) · [Night formed guard](../verification/forestry-guard-candidate-night.png). The revised silhouette is clearer, but the guard and tires remain generic and weathering, exact reference proportions and physical suspension behavior remain open.

## Serrated feed rollers

[Moipu steel feed roller](https://www.moipu.com/steel1.html) and its [product illustration](https://www.moipu.com/uploads/8/6/6/1/86616400/moipu-steel-800px-3d_orig.png) informed the open rows of teeth. The tooth count and dimensions are adaptations for the game. The former rubber drums and smooth bands intersected the side plates. Both sides now share a serrated steel mesh between end flanges, with dark axles and painted bearing carriers. The revised plates clear the tooth envelope. Ten rows of five teeth give the worn metal a distinct silhouette against the recessed axle.

Rebuild with Bob 1.3.1 using `bob eval --strict tools/forestry_feed_teeth.pipe --out vehicles/forestry_feed_teeth.glb`. Bob inspection reported ten watertight pieces, 920 exported triangles and zero boundary or non-manifold edges. The assembly follows the boom. Individual rollers do not spin and the knife arms are still angular. Detail rises from 60 to 65, material from 50 to 55 and the provisional overall score from 50 to 55. The finish lacks wear maps and the hydraulic lines still need work.

[Cab and two close-ups, original left and revision right](../verification/forestry-feed.jpg). The cab view mainly shows the boom. The initial prototype added two close-up draws and 1.14 ms in the front view. Grouping the head cylinders by vertex tint and keeping shadow casting on the axles and flanges instead of the teeth reduced that cost.

Godot NG 26443087b on Linux llvmpipe Compatibility at 960 × 760, paused forestry activity, seed 74, far plane 45 m, ABBA BAAB, four warmup frames and ten measured per block. The two heads shared the same stick transform and alternated visibility. The final comparison gives mixed timings and establishes no overall speedup.

| View | Mean ms before → after | Draws before → after | Additional rendered primitives |
|---|---|---|---|
| Cab | 80.19 → 80.31 | 313 → 311 | 256 |
| Front | 24.01 → 24.21 | 287 → 286 | 784 |
| Oblique | 87.26 → 86.75 | 277 → 276 | 784 |

Forestry model, harvesting job and workplace selection passed. The model test checks both roller envelopes against both side plates and confirms mesh sharing. The gallery checker covered 96 identities and 59 assembled subjects.
