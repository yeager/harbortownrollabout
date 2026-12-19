# Eastern pontoon fenders · 19 December 2026

The fourteen vertical capsules partly intersected the deck. The replacement is a hollow 400 mm rubber extrusion with a rounded face towards the boats, a flat back against the rubbing strip and a top lip resting on the deck. Three screw heads sit on each lip. All seven berths share one mesh and one material. The pier walking surface and the boat and line transforms are unchanged.

## Reference

The [Boat Outfitters dock bumper guide](https://www.boatoutfitters.com/what-to-know-when-buying-dock-bumpers-learn-content) shows a [black extrusion on a timber dock and screws through the top of a white bumper](https://www.boatoutfitters.com/media/wysiwyg/page-content/learn/articles/BumpersLearnC.jpg). The [profile illustration](https://www.boatoutfitters.com/media/wysiwyg/page-content/learn/articles/BumperLearnA.jpg) shows the rounded face and hollow interior. The game uses a simplified P section without internal webs, sized to fit between the sterns and the pontoon. No source images were packaged.

## Checks

- Rebuild with `blender -b --factory-startup -P tools/build_dock_fender.py`. Blender 5.3.1 game-profile QA passed on `source_blender/DockFender.blend` and `environment/dock_fender.glb`. The source has 148 vertices, 284 triangles and four closed parts. The local bottom is 6 mm above the old capsule pivot, which explains the ground warning on both files. GLB reimport reports 214 duplicate vertices at split seams and no loose vertices. Neither check reported coplanar overlap, nonmanifold edges, degenerate faces or UV overlap.
- Godot NG 4.8 `a1e61e917` in an isolated project passed `tests/mooring_anchor.gd` with zero anchor drift and `tests/ferry_passenger.gd` with seven moorings checked at 58 wave positions, both crossings and 0.75 m minimum overhead clearance.
- Four random-colour and wireframe views showed the open channel and three fasteners. The Godot OpenGL Compatibility run checked fourteen instances and 60 wave poses. The closest hull vertex was 37 mm short of the contact plane along the world X axis. This measures the hull mesh only. The shoreward edge of the fixing lip stops 3.5 mm before the splice plates. The close camera looks below an existing stern line.

![Hollow pontoon fender and fasteners](../verification/dock-fender-20261219.png)
