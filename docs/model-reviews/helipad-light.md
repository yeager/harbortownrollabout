# Hospital rooftop lights

[Shallow base photograph](https://heliportlighting.com/app/uploads/2017/06/shallow-base-mounted.jpg) shows a bolted yellow mounting plate and a tapering green lens. [Signalight’s flat perimeter fixture](https://www.signalight.com/flat-tlof/) informed the lower profile. The game adaptation compresses the neck, omits the clips and keeps the original 290 mm footprint. Dimensions and fastener spacing are artistic estimates. No source pixels are included.

Run `blender -b --factory-startup --python-exit-code 1 -P tools/build_helipad_light.py` with Bob 0.1.5 and Blender 5.3.1. The editable profile in tools/helipad_light.pipe produces source_blender/HelipadLight.blend and environment/helipad_light.glb. Game QA passed without warnings on Base, 1,128 triangles, six closed islands, three materials and one UV set. Solid and wire sheets showed seated bolts and a continuous rim.

On an isolated e3a5df7e archive with fresh absolute XDG data, cache and config paths, run `godot-ng --headless --import` and `godot-ng --headless --script res://tests/hospital_helicopter.gd`. The pinned a1e61e917 build passed the helicopter scenario. Set LIGHT_OUT to an existing absolute directory outside the project and run `godot-ng --display-driver x11 --rendering-method gl_compatibility --resolution 1152x720 --windowed --script res://tools/review_helipad_light.gd`.

![Close and rooftop views by day and night](images/helipad-light.png)

AMD OpenGL checks confirmed 12 instances on the deck at radius 8.11 m with one emissive surface per fixture. The retained game emission reads cyan and loses some lens shading in daylight. The fasteners resolve only up close. No new lights or collision shapes. Windows rendering and frame cost remain untested.
