# Midsummer pole frame

The [Flaggfabriken Kronan brass finial](https://flagga.com/produkt/flaggstangskula/) guided the teardrop and narrow collar. The miniature version is 82 mm across and sits on a 25 mm round staff. The collar starts 15 mm above the cloth. The hoist moves 0.2 mm inward to meet the faceted shaft across the thickness of the fabric. The original flag, bindings, foliage, wreath pivots and collision remain in place.

![Original at left and revised at right, close detail and summer daytime and night views](images/midsummer-frame.jpg)

In the running town, four 768-triangle cylinders and a 12-triangle box became one 364-triangle mesh with two materials. The three foliage meshes still have 41,736, 6,540 and 6,570 triangles. These counts describe the base geometry. No frame timing or Windows check was performed.

## Reproduction

Run `blender -b --factory-startup --python-exit-code 1 -P tools/build_midsummer_frame.py` with [Bob](https://github.com/Bndrwe/bob) 0.1.5 and Blender 5.3.1. The source is `tools/midsummer_frame.pipe`. Bob reports 24.3 mm between the two diagonal brace ends. Each terminates inside the central mast, which spans 153 mm there. Blender game QA on Mast passed without warnings, with five closed islands, ground at zero and one UV map. The solid and wire reviews show both braces entering the mast and crossbar.

On an isolated f3296efd archive with fresh absolute XDG directories, run `godot-ng --headless --import` then `godot-ng --headless --script res://tests/weather_transition.gd`. The season, collision and wreath checks passed on a1e61e917. AMD OpenGL Compatibility captures used the running town on X11, summer, a 45-degree camera and noon and midnight lighting. The first export made the timber too light. The revised oak uses linear colour components matching the previous #77644a finish.
