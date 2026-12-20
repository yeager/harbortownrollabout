# Ambulance intake ceiling lights

The [Halco LVPT product photograph](https://images.thdstatic.com/productImages/c127dd9b-1b3d-4bb5-936a-7350ac7e8abd/svn/white-halco-lighting-technologies-strip-light-fixtures-lvpt-4-ls-cs-u-28111-4f_600.jpg) shows a flanged housing, frosted lens and five steel clips along the visible side. [Halco's product page](https://www.halcolighting.com/p/halco-controls-ready-4ft-selectable-linear-vaportight-5600-8172lum-product-id-28111.html) confirms the steel clips and surface-mount option. The game model repeats the clips on both sides, simplifies the lens ends and adapts the proportions to fit the existing 1.26 m length. No source pixels are included.

Build with Bob and Blender 5.3.1 using `blender -b --factory-startup --python-exit-code 1 -P tools/build_intake_light.py`. The profile in tools/intake_light.pipe produces source_blender/IntakeLight.blend and environment/intake_light.glb. After seating the lower clip returns in the rim, Blender game QA passed with no warnings on Housing. Its 13 closed islands use 516 triangles, three materials and one UV set. Solid and wire sheets showed a continuous housing and seated clips.

In an isolated archive of 6ff0e5bf with fresh absolute XDG data, cache and config paths, pinned Godot NG a1e61e917 passed headless import and `godot-ng --headless --script res://tests/hospital_handoff.gd`, including shutter clearance, ambulance handover and the three doctor stops. Set LIGHT_OUT to an existing absolute output directory and run `godot-ng --display-driver x11 --rendering-method gl_compatibility --resolution 1152x720 --windowed --script res://tools/review_intake_light.gd`.

![Close and approach views by day and night](images/intake-light.png)

The AMD OpenGL review checked ceiling contact within 1 mm and one emissive surface on each of four fixtures sharing one mesh. The existing warm emission washes out much of the lens shading. Clips resolve best at close range. No new lights or collisions. Each fitting now has three material surfaces in place of two boxes. Frame cost and Windows rendering remain untested.
