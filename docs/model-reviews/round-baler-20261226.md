# Tractor and round baler

The generic model uses a compact cab tractor, a PTO-driven drawbar, a front pickup reel, a closed bale chamber and a hinged rear gate. The references informed the overall proportions and component placement. The model does not reproduce a specific manufacturer's machine.

## References

- [KRONE Bellima round baler](https://www.krone-agriculture.com/en/products/round-balers/bellima) — chamber, pickup and drawbar layout.
- [KRONE Fortima round baler](https://www.krone-agriculture.com/en/products/round-balers/fortima) — pickup and rear gate arrangement.

## Sources and integration

Bob 1.2 generates the rounded bonnet and chamber enclosure from `tools/baler_tractor_hood.pipe` and `tools/round_baler_cover.pipe`. Rebuild them with:

```sh
bob eval --strict tools/baler_tractor_hood.pipe --out vehicles/baler_tractor_hood.glb
bob eval --strict tools/round_baler_cover.pipe --out vehicles/round_baler_cover.glb
```

`environment/round_baler_model.gd` adds the cab, wheels, steering, pickup and gate. The tractor faces local -Z. The model returns seat and boarding markers, a steering wheel, two steering knuckles, six wheel pivots with radius metadata, a pickup pivot and a rear gate pivot. Rotate the pickup around X and the gate around negative X to open it. Fixed opaque parts are merged by finish within each moving assembly.

## Verification

Bob strict evaluation succeeded for both source files. A Godot 4.8 headless probe instantiated the model, checked the six wheel pivots and two steering knuckles, and rotated the pickup and gate without errors. Imported mesh bounds matched the expected dimensions. In-game visual and interaction checks remain dependent on the mission integration.

## Crop press roller — 2026-12-27

The [KRONE Bellima pickup reference](https://www.krone-agriculture.com/en/products/round-balers/bellima/page) shows and describes a crosswise crop press roller above the pickup tines. The generic game baler had only the lower reel. `tools/baler_press_roller.pipe` adds a 1.66 m wide, 0.27 m diameter Bob 1.3.1 roller. The fixed steel part joins the existing baler steel material batch; the pickup pivot, tines, gate, road envelope and collision bounds are unchanged. This represents the roller's visible form, without a separate rotation or height adjustment.

Bob strict evaluation passed: one watertight genus-zero surface, 68 triangles. The fixed roller's centre at local (0, 1.05, 3.62) is about 0.63 m from the pickup pivot in the vertical/longitudinal plane. The maximum existing tine reach is 0.41 m and roller radius is 0.135 m, leaving approximately 0.08 m swept clearance. Pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` imported the GLB and passed `tests/round_baler_job.gd` and `tests/workplace_selection.gd`.

Matched AMD OpenGL Compatibility city views show the crosswise roller while retaining pickup access: [front control](../verification/baler-press-roller-control-front-day.png) · [front candidate](../verification/baler-press-roller-candidate-front-day.png) · [angle control](../verification/baler-press-roller-control-angle-day.png) · [angle candidate](../verification/baler-press-roller-candidate-angle-day.png) · [night control](../verification/baler-press-roller-control-angle-night.png) · [night candidate](../verification/baler-press-roller-candidate-angle-night.png). Draws matched in all four paired views: front day 103, angle day 114, front night 181, angle night 110. Submitted primitives rose by 204 in each, corresponding to the 68 source triangles in three render passes. These counts do not measure gameplay FPS or Windows rendering. Roller mount geometry, operation and full 99/100 model quality remain open.
