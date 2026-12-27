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

## West bank reflection visibility, 2026-12-27

The previous combined bounds extended the southern basin's 7 m strip along 174 m of dry bank. Testing the two water boxes separately avoids unnecessary reflection draws. The vertical bounds now span the actual mesh from −1.11 to −0.99 m.

Compared 50a8a1f1 and the new check in the same frozen daytime scene on Godot NG 26443087b, Compatibility, Xvfb, Mesa llvmpipe, 640 × 400, vsync off. The camera looked from (54, 3, 0) towards (46, −3, 0). Planar reflections were on and the reflection timer advanced 50 ms per frame so every frame was eligible. After one warm-up block per variant, each block skipped three frames then timed twelve frame_post_draw intervals. A is the original and B the split bounds.

| Order | Block times in microseconds |
| --- | --- |
| ABBA | 2759117, 1659306, 1655636, 2630622 |
| BAAB | 1606444, 2684355, 2886219, 1650478 |

The median block average fell from 226.81 to 137.75 ms per frame (39.3%). Draw calls fell from 6,608 to 2,674. This is a fixed-view software rendering result. The option defaults off. No hardware, general driving or Windows gain is established.

Five paired PNGs matched byte for byte, including the open canal with reflected boats and architecture. The isolated timing pair also matched. The first shallow camera angle missed both water meshes at the southern site, so the regression test uses a steeper angle that intersects the basin extension. The headless city_optics test passed and verifies that the inland view skips viewport allocation while the southern view still updates it.

## Oblique canal views

At 9649e52e each frustum plane could admit a different end of the long water box. The revised check intersects the Z intervals admitted by all six planes. Each plane gets its most favourable X and Y across the entire water volume. Nearly flat Z slopes do not constrain the interval, and each cut includes a millimetre of slack in plane distance. This keeps the test conservative.

The headless city optics test retained 3,075 visible point samples across 648 views. The graphical comparison used the original and revised tests in the same scene on Godot NG 26443087b, 640 × 400 Xvfb, OpenGL Compatibility, llvmpipe with ten workers, CPUs 0–7 and 16–23, seed 74 and fixed traffic paint. Daylight, frozen simulation, 74° field of view, 130 m range, planar reflections enabled. Camera at (x, 6, 0), direction (1, −0.5, 0) rotated about Y. All six pairs matched pixel for pixel after nine draws per view. The extra pass stopped at (x, yaw°) = (45, 155), (93, 25), (54, 195) and (35, 205). Both implementations reflected the canal at (54, 0) and (93, 180).

Timed the first inland view at the normal 20 Hz reflection cadence using 1/60 s simulation steps. Warmed both modes, then ABBA BAAB with three settling draws and 15 measured update-to-post-draw intervals per block. No image readback during timing.

| Mode | Block durations in µs | Draws per block | Median block average |
| --- | --- | ---: | ---: |
| A original | 3113912, 3076624, 3076085, 3160366 | 293500 | 206.35 ms |
| B interval | 2493346, 2524451, 2388865, 2504774 | 183750 | 166.60 ms |

Frame time fell 19.3% in this held software-rendered view. The feature defaults off. No result for live driving, physical GPU or Windows.
