# Firehouse vent-wire consolidation — rejected isolated prototype

Current game main `20b74e07`, pinned Godot NG build 2. The active dirty worktree was untouched. Source assets and gameplay were isolated under this cache directory. A Blender 5.3 script joined the 26 `Facade vent vertical screen wire` objects in the fire-station model into one opaque mesh. The GLB fell from 221 to 196 mesh nodes. A fresh unmodified Blender reexport had byte-different binary data but equal glTF JSON and the exact same 90-frame route endpoint PNG as committed source, so reexport did not itself affect this view.

The 90-frame dry-night Bakery route used the Performance preset, 100 m view, 960×600 X11 OpenGL Compatibility, separate render thread, fixed 60 Hz simulation, and fresh XDG paths. The candidate saved 39 median draws (6,729 → 6,690) and added 90 primitives. Endpoint changed 126 pixels, maximum channel difference 19, in bounding box x665–781/y82–109. This is visible firehouse facade geometry at a distance; the source join is not pixel-identical.

A subsequent A/B/B/A attempted warm-cache comparison of regenerated control and candidate. A1/B1 paired median control-minus-candidate frame time was **−2.184 ms** (candidate slower). B2 lost focus on all 90 frames, so its apparent improvement against A2 is invalid. All accepted runs exited zero, with matching world positions and no scripted errors. The evidence does not justify a product patch or a close-view trial. Logs, CSVs and images are in `control`, `regen`, `candidate`, `a1`, `b1`, `b2`, and `a2` subdirectories.

[Regenerated control view](../verification/firehouse-vent-control-20261221.png) · [joined-wire candidate view](../verification/firehouse-vent-candidate-20261221.png).
