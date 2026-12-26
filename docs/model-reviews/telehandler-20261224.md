# Telescopic handler model

The generic model uses the [540-140 technical drawing](https://www.nixonhire.co.uk/static/cms/catalogue/files/jcb-540-140-telehandler-specification-sheet.pdf#page=1) for the cab and boom arrangement, wheelbase and proportions. No manufacturer branding appears on the model.

The chassis has four steerable wheel pivots, treaded tires, a glazed cab, entry steps, a rear engine cover, a telescoping boom and a fork carriage. The engine cover is generated with Bob 1.2 from `tools/telehandler_hood.pipe`. Rebuild it with `bob eval --strict tools/telehandler_hood.pipe --out vehicles/telehandler_hood.glb`.

The pinned Godot NG test checks the imported cover and the steering, lift and extension rig. Three AMD OpenGL views were reviewed in the city scene. [Preview](../verification/telehandler-model-20261224.png).

The model is not yet a selectable workplace activity. Operator seating, hydraulic linkage motion, a work site, pallet handling, localization and gameplay checks remain. No full-scene FPS or 99/100 likeness rating is established.
