# Telescopic handler model

The generic model uses the [540-140 technical drawing](https://www.nixonhire.co.uk/static/cms/catalogue/files/jcb-540-140-telehandler-specification-sheet.pdf#page=1) for the cab and boom arrangement, wheelbase and proportions. No manufacturer branding appears on the model.

The chassis has four steerable wheel pivots, treaded tires, a glazed cab, entry steps, a rear engine cover, a telescoping boom and a fork carriage. The engine cover is generated with Bob 1.2 from `tools/telehandler_hood.pipe`. Rebuild it with `bob eval --strict tools/telehandler_hood.pipe --out vehicles/telehandler_hood.glb`.

The pinned Godot NG test checks the imported cover and the steering, lift and extension rig. Three AMD OpenGL views were reviewed in the city scene. [Preview](../verification/telehandler-model-20261224.png).

The model is now a selectable workplace activity. Four-wheel steering, operator grips, hydraulic linkage motion and the telescoping fork carriage follow the controls. The pallet follows the forks when collected and can be placed in the marked bay. The pallet dimensions and board arrangement follow the [EPAL reference](https://www.epal-pallets.org/eu-en/load-carriers/epal-euro-pallet), without branded markings.

The pinned Godot NG tests cover boarding, steering, lift, extension, pickup, delivery, one-time rewards and save restoration. A driven route reaches the bay without teleportation. Workplace selection and a fresh-process resume also pass. The [AMD OpenGL yard view](../verification/telehandler-yard-20261226.png) was reviewed alongside the in-game thumbnail. Full-scene FPS, Windows performance and 99/100 likeness remain unverified.
