# Fält winter hood

[Thomas Nordström’s installation notes](https://tno.nu/portfolio/hammarby-sjostad-2003/) describe winter lighting through white polycarbonate. His [night photograph](https://media.tno.nu/2015/10/hammarby5.jpg) shows small white crowns with black stone visible around them. His [summer view](https://media.tno.nu/2015/10/hammarby2.jpg) shows the uncovered outlets. No reference pixels are included.

The 470 mm diameter and 181 mm rise are estimates for the existing 918 mm stone. The hollow cap rests on the 398 mm shoulder above the slab. One shared opaque mesh with a warm emissive finish approximates scattered light. The existing cyan base ring remains visible, and the hood casts no additional light on the surroundings. The reference does not establish exact dimensions, luminance or fastening details.

![Spring outlet, summer spray and summer square above winter day, winter night and winter square](images/field-hood.png)

## Verification

Built on an isolated archive of 8d0101dc. Run `blender -b --factory-startup --python-exit-code 1 -P tools/build_field_hood.py` with Bob 0.1.5. Blender 5.3.1 reads `tools/field_hood.pipe` and writes `source_blender/FieldHood.blend` and `environment/field_hood.glb`. Blender game QA passed with no warnings. The single closed mesh has 1,196 triangles, one material and one UV map. Solid and wireframe checks showed a continuous round profile.

Use fresh absolute XDG data, config and cache paths. Run `godot-ng --headless --import`, then run each test via `godot-ng --headless --script res://tests/field_nozzle.gd` and `godot-ng --headless --script res://tests/weather_transition.gd`. Both passed on a1e61e917. All 16 covers share one mesh and the imported rim matches the stone within 1 mm. Spray and audio resumed in summer.

Set NOZZLE_OUT to an existing absolute directory outside the game. Run `godot-ng --display-driver x11 --rendering-method gl_compatibility --resolution 1152x720 --windowed --script res://tools/review_field_nozzle.gd`. The AMD OpenGL captures use the game’s seasons. The white crown leaves the black shoulder exposed. The sunlit top is very bright and shows less shading than the night view. Spray still uses separate drops. Collision, performance and Windows rendering were outside this review.
