# Tracked rescue carrier

Open Sickla Udde and press **6** to replay the steering demonstration. Drag to orbit and scroll to zoom. The red rescue livery is an original interpretation. The model uses the [BV 206 rescue exercise photographs](https://www.hasicovo.cz/cs/zpravy/hasici-cvicili-se-specialnim-pasovym-vozidlem) for the twin cabin layout and [published dimensions](https://hagglunds.bv206.co.uk/hagglunds-bv206-specifications/) for approximate scale. The mirrors and roof light extend beyond the nominal body envelope.

[Four Godot views](../verification/tracked-carrier.jpg) show the split windscreen, four belts, rear access and articulated chassis. Bob 1.3.1 generated the roof with `bob eval --out vehicles/tracked_roof.obj tools/tracked_carrier.pipe`. Blender 5.3.1 measured 1.84 × 2.92 × 0.16 m with no non-manifold edges. Godot assembles and caches two independent meshes with distance LODs. Two telescoping cylinders follow the rear unit. The viewer loads the model on demand. No driving, moving belts, interior or rescue mission yet.

Pinned Godot NG 26443087b on Linux llvmpipe recorded 93, 93, 93 and 158 draw calls including the district and interface. The district menu test passed twice, checking ground height, cylinder continuity at −18°, 0° and +18°, reuse and visibility. Six localization catalogs passed.

Provisional 55/100. Shape 65, detail 65, color 70, material 55, likeness 60 and integration 55. The glazing is opaque and the suspension and cabin profiles are simplified.
