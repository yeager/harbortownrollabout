# City rendering checks, 2026-12-27

Godot NG 26443087b on Linux. All four graphics options start off. Imported material detail applies independently of these switches.

## Visual checks

- Compared the canal in Compatibility and Forward+ using software rendering. The tower, quay and vessels appear in the ripple-distorted reflection. One reflected camera covers both water surfaces. The view is capped at half resolution, 480 pixels wide and 20 updates per second. It skips the water layer and stops updating outside the viewing area. There is no custom underwater clipping plane, so submerged geometry can still appear.
- Depth fog blends distant surfaces towards blue and darkens at night. Forward+ volumetric scattering relies on sun shadows. Compared energy 3.2, 9 and 18 at two sun angles. Kept 3.2 to avoid washing out the waterfront. Scattering through the tree canopy was subtle. Distinct shafts depend on the sun angle and foliage shadows.
- Compared Alma and Axel with and without Forward+ far blur. The ambulance softened behind both faces. Focus follows the face rig's eye depth when the subject faces the camera. Rear views drop the blur.

## Surface coverage

The [Poly Haven metal plate](https://polyhaven.com/a/metal_plate) informed the variation in metal wear. The small tileable maps are generated locally by tools/build_surface_grain.gd. Existing authored maps take priority. Roughness and metallic variation use the model's base UVs, so surfaces without useful UVs can show uniform values.

A clean import and the active checkout both loaded 49 eligible scenes with 280 distinct mapped materials. Of these, 117 use the metallic channel and 163 use the fine grain finish. This audit covers the model finish importer only.

## Verification

Passed city_optics, graphics_quality, camera_height, water_exit, weather_transition, tablet_controls with the tablet flag and graphical equipment_warmup in Compatibility. All six translation catalogs passed. Graphical checks used llvmpipe and lavapipe with isolated user directories.

The pre-change warehouse test on e1ff6837 triggered an AMD graphics timeout and driver reset. Hardware tests stopped there. Software checks establish rendering behaviour only. Hardware frame times and Windows remain unverified.
