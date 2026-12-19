# Fire station door controls · 19 December 2026

The [Garage Door Parts three-way switch](https://www.garagedoorparts.co.uk/roller-shutter-3-way-push-button-switch-up-stop-down-industrial.html) has [three round buttons with raised collars, a pale cover and four corner screws](https://www.garagedoorparts.co.uk/image/catalog/Universal/3-way-industrial-roller-shutter-push-button-station-up-stop-down-arrows-2284.jpg). The [SWS SecuroGlide controller photograph](https://www.garagedoorsonline.co.uk/userfiles/download/sws_electric_roller_door_set_up_guide_gdo_71061.pdf#page=1) shows the vertical open, stop and close sequence in a dark enclosure. The game keeps its green, red and charcoal button sequence and uses raised arrow and square shapes in place of font glyphs. The controls remain visual details.

## Build and verification

[Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) builds the geometry in [fire_control.pipe](../../tools/fire_control.pipe). With Bob on PATH, run from the project root.

~~~sh
bob eval --json --scene --out /tmp/controls.glb tools/fire_control.pipe
bob render --size 400x420 --spp 22 --out /tmp/controls.png tools/fire_control.pipe
blender -b --factory-startup --python-exit-code 1 -P tools/build_fire_control.py
~~~

Each of the 20 parts is watertight with positive volume. A surface contact check connects every part to the enclosure. The model uses 1,360 triangles and five surfaces. Blender 5.3.1 game QA passed with no measured UV overlap. The origin is at the stop button height, so the cable entry ends 1.041 m below zero. GLB reimport also reports 1,180 duplicate vertices at split seams and no loose vertices. Six random-colour and wireframe angles were inspected.

The former conduit stopped in mid-air above the ground. The new elbow enters the pier through a round fitting. Each control mounts directly to its pier at 1.36 m above the station origin. Godot NG a1e61e917 passed the isolated fire engine driver and building occlusion tests. The driver test checks the three panels against the pier faces and widths, pedestrian access, vehicle departure and parking.

X11 verification confirmed the same mesh at all three pier locations. The [daytime close view](../verification/fire-control-20261219.png) and night view show the arrow orientation and the central stop square. Two oblique views checked the lower elbow and the space between the guard post and the control station.
