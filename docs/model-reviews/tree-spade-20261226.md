# Tree-spade truck

This generic three-axle cab-over truck carries a rear tree transplanter. Its open hoop allows the truck to reverse toward a standing tree. Four curved steel blades slide inward and downward around the root ball. The rear stabilizers extend to support the equipment.

## References

- [Big John truck-mounted 90D specification](https://big-john.com/wp-content/uploads/2023/02/90D-single-sheet-8-1-19_web.pdf) — truck arrangement and hydraulic support structure.
- [Stocker tree spades](https://www.stockertreespade.com/products/tree-spades) — blade guides, hydraulic equipment and truck installation.
- [Dakota tree transplanter](https://dakotapeat.com/equipment/tree-transplanter/) — truck-mounted configuration and root-ball handling.

The model is an original generic interpretation. No manufacturer badges appear on the truck.

## Source and controls

Bob 1.2 produces the rounded cab roof from `tools/tree_spade_cab.pipe`.

```sh
bob eval --strict tools/tree_spade_cab.pipe --out vehicles/tree_spade_cab.glb
```

`environment/tree_spade_model.gd` returns the truck, boarding and seat markers, steering wheel, front knuckles, rolling wheels, carrier, four blades and two stabilizers. The truck faces local -Z. Wheel pivots rotate around X and carry radius metadata. The steering wheel spins around local Z. The carrier rests at (0, 1.05, 4.2) relative to the truck and can lower to y=0.35. Blade positions are relative to the carrier, and stabilizer positions are relative to the truck. Both carry `rest_position` and `down_offset` metadata for interpolation.

## Verification

Bob strict evaluation and pinned Godot NG import passed. A headless model probe checked the exported mesh, overall bounds, six wheel pivots, four blade motions and both stabilizers. In-game graphics and activity acceptance are tracked by the workplace integration.

## Formed equipment reservoir — 2026-12-27

The [Big John 90D product photograph](https://big-john.com/wp-content/uploads/2023/02/90D-single-sheet-8-1-19_web.pdf#page=1) shows a formed equipment housing immediately behind the truck cab. The game used a featureless yellow box there. `tools/tree_spade_reservoir.pipe` now defines a compact shouldered enamel enclosure in Bob 1.3.1; `vehicles/tree_spade_reservoir.glb` replaces only that box's mesh. The 1.72 × 0.65 × 0.78 m game envelope, position, material override, carrier and collision bounds stay unchanged. This is an original generic interpretation, not a 90D replica.

Bob strict evaluation passed: one watertight genus-zero surface, 116 triangles versus 12 for the box (+104). Pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` imported the GLB and passed `tests/tree_spade_job.gd` and `tests/workplace_selection.gd`. In matched AMD OpenGL Compatibility city views the fixed-part batch kept draw counts equal: side day 141/141, close day 86/86, side night 136/136 and close night 113/113 (control/candidate). Submitted primitives rose by 208–312 according to view and render passes. These are counts, not a frame-time or Windows FPS measurement.

The side and close views show the softened shoulders and top while retaining cab and deck clearance: [day control](../verification/tree-spade-reservoir-control-side-day.png) · [day candidate](../verification/tree-spade-reservoir-candidate-side-day.png) · [night control](../verification/tree-spade-reservoir-control-side-night.png) · [night candidate](../verification/tree-spade-reservoir-candidate-side-night.png) · [close control](../verification/tree-spade-reservoir-control-close-day.png) · [close candidate](../verification/tree-spade-reservoir-candidate-close-day.png). The enclosure remains simple and the full truck is not yet a 99/100 model.
