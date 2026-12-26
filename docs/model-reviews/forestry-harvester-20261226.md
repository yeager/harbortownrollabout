# Forestry harvester model

The [manufacturer's machine page](https://ponsse.jp/harvester/harvester-scorpion/) and [dimension drawing](https://ponsse.jp/wp-content/uploads/2025/04/scorpion_catalog.pdf#page=7) informed the eight-wheel layout, central cab and articulated crane. The generic model has no manufacturer markings.

The rear enclosure was generated with Bob 1.2 from `tools/forestry_harvester_hood.pipe`. Rebuild it with `bob eval --strict tools/forestry_harvester_hood.pipe --out vehicles/forestry_harvester_hood.glb`. The runtime model adds independently rotating wheels, bogies, a frame articulation joint, cab details, hydraulic hoses and an articulated harvesting head.

The pinned Godot NG model test passed. Three AMD OpenGL views were reviewed in the city scene. [Preview](../verification/forestry-harvester-model-20261226.png).

The forestry plot, operator and harvesting activity were subsequently integrated and verified in the [workplace review](../test-reviews/forestry-harvester-workplace-20261226.md). Comparative frame cost remains unmeasured. No 99/100 likeness or FPS claim is established.

## Tandem wheel guards, Bob 1.3.1

The [official Ponsse Scorpion dimension drawing](https://ponsse.jp/wp-content/uploads/2025/04/scorpion_catalog.pdf#page=7) shows formed guards over each tandem wheel pair. The generic in-game machine previously used a straight rectangular strip with separate angled end blocks. `tools/forestry_harvester_tandem_guard.pipe` produces one shared two-hump guard mesh for each of the four bogies. Rebuild with `bob eval --strict tools/forestry_harvester_tandem_guard.pipe --out vehicles/forestry_harvester_tandem_guard.glb`. Bob 1.3.1 reported one watertight 50-face part; runtime paint and position are unchanged.

The replacement removes each guard's three boxes (36 triangles) and uses one 100-triangle mesh. Four guards add 256 source triangles in total and no draw calls. In matched 1280 × 800 actual-city AMD OpenGL captures, day side view was 170/170 draws and 151,478/151,990 frame primitives before/after; day oblique was 227/227 draws and 131,850/132,362 primitives. Night side was 160/160 draws and 145,570/146,082 primitives; night oblique was 171/171 draws and 152,322/152,706 primitives. Primitive differences include renderer visibility and passes; these are not frame-time measurements. Analytically sampled full tire circumferences at both ±0.18 rad bogie articulations, with a conservative 0.61 m tread radius, cleared the guard underside by at least 0.055 m. The existing pinned model, harvesting job and workplace-selection tests passed with the locked Godot NG 4.8 build.

[Day baseline](../verification/forestry-guard-baseline-day.png) · [Day formed guard](../verification/forestry-guard-candidate-day.png) · [Night baseline](../verification/forestry-guard-baseline-night.png) · [Night formed guard](../verification/forestry-guard-candidate-night.png). The revised silhouette is clearer, but the guard and tires remain generic and weathering, exact reference proportions and physical suspension behavior remain open.
