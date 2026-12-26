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

## Tractor rear fenders — 2026-12-27

The [official CLAAS ARION product photo](https://www.claas.com/caas/claas/media/1345156/data/a1227269924bdef6c1f03f86d57467ff#page=1) and [rear fender options](https://www.claas.com/caas/claas/media/66064/data/d7a65506e1ef855fd29b88f953ba2ec2#page=83) show formed guards above the large rear tires. The generic tractor previously had two straight boxes whose lower faces cut through the tire crowns. `tools/baler_tractor_rear_fender.pipe` makes one shared pressed arch for the two rear wheels. Rebuild with `bob eval --strict tools/baler_tractor_rear_fender.pipe --out vehicles/baler_tractor_rear_fender.glb`. The original green runtime paint and wheel pivots are retained. The existing rear lamps were moved up 0.15 m to remain visible above the rear lip.

Bob 1.3.1 strict evaluation passed: one watertight 34-face mesh. Each arch replaces a 12-triangle box with 68 triangles, adding 112 source triangles across both fenders while keeping the draw count unchanged. A sampled full wheel revolution using a conservative 0.90 m tread radius cleared the arch underside by at least 0.055 m. Steering uses the separate front knuckles, so rear tire clearance does not vary with steering. The pinned Godot NG 4.8 round-baler driving/job and workplace-selection tests passed, including leaving and reboarding.

Matched 1280 × 800 actual-city AMD OpenGL Compatibility views show the correction: [side baseline](../verification/baler-fender-baseline-side-day.png) · [side candidate](../verification/baler-fender-candidate-side-day.png) · [oblique baseline](../verification/baler-fender-baseline-oblique-day.png) · [oblique candidate](../verification/baler-fender-candidate-oblique-day.png) · [night baseline](../verification/baler-fender-baseline-oblique-night.png) · [night candidate](../verification/baler-fender-candidate-oblique-night.png). Draws before/after matched: day side 325/325, day oblique 1,414/1,414, night side 237/237 and night oblique 859/859. Submitted primitives increased by 224 in each view, corresponding to the 112 source triangles across two passes. These are geometry and visibility checks, not a frame-time or Windows result. Fine fender fasteners, accurate lamp clusters and exact reference likeness remain open.
