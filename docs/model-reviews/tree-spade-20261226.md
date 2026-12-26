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
