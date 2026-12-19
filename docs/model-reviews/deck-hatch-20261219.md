# Low-profile foredeck hatch · 19 December 2026

All seven moored boats now share one mesh and one material. The old assembly used seven boxes and two hinge pins per boat. The replacement keeps the 570 × 460 mm frame footprint and the deck pivot. The bevel runs around a recessed black gasket and a dark insert. Two opposing latch grips face inward. A pair of horizontal hinge barrels sits on the aft edge. The insert is opaque because the hull has a solid deck beneath it. The hatch is fixed.

The [Lewmar LP-40 product photograph](https://media1.svb-media.de/media/snr/514357/images/large/img_2023-12-27_10-12-37_c1f4238cecfce60797aef8576ed2e8de.jpg) on [SVB](https://www.svb24.com/en/lewmar-lp-40-low-profile-hatch.html) informed the rounded rim, dark panel and paired grips. The game version is rectangular with exposed hinges. No reference artwork ships with the model.

## Verification

- Rebuild with `blender -b --factory-startup -P tools/build_deck_hatch.py`. Blender 5.3.1 game QA passed for the source and GLB. The source has 476 vertices and 916 triangles across nine closed islands, zero UV overlap and no warnings. The reimport reported 812 duplicate vertices at split seams and no loose vertices. Keeping the splits preserves hard edges, UVs and vertex colours. Four random-colour and wireframe views were inspected.
- Godot NG 4.8 a1e61e917 on X11 with OpenGL Compatibility loaded the isolated main-based candidate. The check compared each hatch base with the hull top in 60 wave poses and verified all seven share a single surface mesh. Close and whole-boat views were reviewed. The ferry passenger test passed both crossings and 58 wave samples. Fewer mesh instances come with more close-up geometry. No frame-rate change was measured.
- The separate local mooring anchor test calls `_update_buoys`, which is absent from the tested main revision. It ran against an isolated copy of the active worktree with this model and recorded zero anchor drift over 3,600 steps.

![Foredeck hatch on the open boat in Godot](../verification/deck-hatch-20261219.png)
