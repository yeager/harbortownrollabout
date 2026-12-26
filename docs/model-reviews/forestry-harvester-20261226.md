# Forestry harvester model

The [manufacturer's machine page](https://ponsse.jp/harvester/harvester-scorpion/) and [dimension drawing](https://ponsse.jp/wp-content/uploads/2025/04/scorpion_catalog.pdf#page=7) informed the eight-wheel layout, central cab and articulated crane. The generic model has no manufacturer markings.

The rear enclosure was generated with Bob 1.2 from `tools/forestry_harvester_hood.pipe`. Rebuild it with `bob eval --strict tools/forestry_harvester_hood.pipe --out vehicles/forestry_harvester_hood.glb`. The runtime model adds independently rotating wheels, bogies, a frame articulation joint, cab details, hydraulic hoses and an articulated harvesting head.

The pinned Godot NG model test passed. Three AMD OpenGL views were reviewed in the city scene. [Preview](../verification/forestry-harvester-model-20261226.png).

The model is not yet a playable workplace activity. A suitable forestry site, operator, tree harvesting, controls, localization, save restoration and measured frame cost remain to be verified. No 99/100 likeness or FPS claim is established.
