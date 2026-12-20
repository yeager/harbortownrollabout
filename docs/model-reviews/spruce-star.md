# Christmas spruce star

The old star's lower notch sat 8 cm above the shoot. The [Canadian Tire Jillian Harris × CANVAS product photograph](https://www.canadiantire.ca/en/pdp/jillian-harris-x-canvas-metallic-gold-star-christmas-tree-topper-11-in-1519483p.html) shows a faceted five-point star on a matching gold cone. The new hollow sleeve follows that shape, scaled to the game's existing star and shoot. The dimensions are game design choices. No reference pixels are included.

![Original gap, fitted sleeve, side view, winter day, winter night and summer](images/spruce-star.jpg)

## Verification

Run `blender -b --factory-startup --python-exit-code 1 -P tools/build_spruce_star.py` with Bob 0.1.5 on PATH. Blender 5.3.1 writes `source_blender/SpruceStar.blend` and `environment/spruce_star.glb`. Blender game QA passed with one expected warning. The sleeve extends 0.50 m below the origin because the star mounts at its centre, 12.75 m above the tree base. The sleeve overlaps the shoot by 17 cm. The two closed shells share one mesh, material and UV map. The topper now has 164 triangles including the 20 star facets. It reuses the same emission settings and adds no light or persistent scene node.

On an isolated archive of ba686ee4, use fresh absolute XDG data, cache and config paths. Run `godot-ng --headless --import` then `godot-ng --headless --script res://tests/weather_transition.gd`. The weather scenario passed on a1e61e917. AMD X11 OpenGL captures used forced full snow for the winter tree visibility check and zero snow for summer. They show the attachment from the front and edge, the night glow and the summer changeover. The sleeve is subtle at street distance. No FPS or Windows test was performed.
