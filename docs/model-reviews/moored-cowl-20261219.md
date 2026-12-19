# Outboard covers on the open moored boats · 19 December 2026

The two open boats at the eastern quay used a scaled capsule and a rectangular strip for the engine cover. The replacement is a closed graphite shell with a rounded shoulder, recessed aft intake, continuous dark seal and narrow lower trim. The original clamps, hinge, leg and gearcase remain in place.

## Reference

The [Suzuki Marine 2026 catalogue, pp. 24–25 (PDF page 13)](https://assets.suzukimarine.com/wp-content/uploads/2026/02/13125355/Suzuki-Marine-FULL-Catalog-WEB-2026.pdf#page=13) shows portable motors in profile along the bottom. The upper photograph shows a dark horizontal opening near the top of the white motor and the joint around its lower edge. These details informed the simplified, unbranded cover. Its dimensions come from the game. No photography or decals were imported.

## Checks

- Rebuild with `blender -b --factory-startup -P tools/build_moored_cowl.py`. Blender 5.3.1 game-profile QA passed on `source_blender/MooredCowl.blend` and `environment/moored_cowl.glb`. The source has 546 vertices, 576 faces, 1,088 triangles and three materials. Four random-colour and wireframe views showed the intake and continuous joint.
- The origin remains at the centre of the old capsule, putting the lowest point at −132.6 mm in both QA reports. GLB reimport reports 394 duplicate vertices at split seams and no loose vertices. Neither pass found nonmanifold edges, degenerate faces or UV overlap.
- Godot NG 4.8 `a1e61e917` in a separate project copy passed `tests/mooring_anchor.gd` with zero drift at all seven anchors and `tests/boat_wakes.gd` with 343,220 surface samples. The graphical Linux OpenGL Compatibility check exercised both motors through 60 wave updates and checked their mounting centres and 216 × 265.2 × 270 mm bounds.

![Outboard cover at the eastern quay](../verification/moored-cowl-20261219.png)
