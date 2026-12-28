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

## Blade and carry revision

![Original, revised, open and closed spade](../verification/tree-spade-lift.jpg)

Page one of the [Big John 90D sheet](https://big-john.com/wp-content/uploads/2023/02/90D-single-sheet-8-1-19_web.pdf)
shows a broad, tapered spade folded over a tandem chassis. This generic model retains an upright rear carrier for the game. Four 70 degree sectors cradle a tapered root ball. The guides and piston rods follow the same inclined axis. Added lift masts, bracing, oil lines, clamps, pump vents and stabilizer sleeves. Corrected the steps, mudguards and ground pad travel. Provisional 40 to 50. The bright cab, sheet edges, missing flexible lines and simplified transport configuration still limit fidelity.

The job test checks three pickups, closed blades before and after restoring a load, stationary trees after release, open blades after planting, rewards and reset. The last two images isolate blade closure at the same carrier height. Loaded gameplay still needs a visual pass.

Linux Godot NG 26443087b compared with 8718bb31. Six-sided lug nuts and a box-section hoop helped reduce triangles from 18,316 to 13,756. Shared finishes reduced assembled surfaces from 60 to 54. Reusing the wheel meshes on each side helped reduce median build and free time from 3.46 to 3.11 ms on CPU 4 (headless, warm yard, ABBA BAAB, 30 builds per pass).

Two uncapped 900 × 720 Compatibility llvmpipe studio comparisons each used ABBA BAAB, six settling frames then 30 rotating frames per pass. Final frame draws fell from 150 to 128. Median pass means rose from 8.65 to 8.85 ms. No verified FPS gain or Windows result.

## Off-centre pickup and placement

![Pickup before and after alignment, loaded transport and delivery, planting before and after correcting depth](../verification/tree-spade-placement.jpg)

The Linux Compatibility city run used the actual mission with a fixed inspection camera, paused background simulation and 50 ms driving steps. A 72 cm lateral offset previously moved the tree sideways at pickup. The revised open head follows the trunk on approach. The truck checks the short longitudinal correction for obstructions before rolling, and the lateral slide returns to centre with the load. After release it stays aligned until the truck moves clear. This is a gameplay aid within the existing 82 cm tolerance.

The bottom row compares exposed and seated roots. The 38 cm root ball now sinks 35 cm into the planting site. The three-tree regression covers centred and mirrored 65 cm lateral and 40 cm longitudinal offsets, loaded restoration, motion at the handoff and restored planting depth. The score remains 50 pending further material work. Earlier studio timings predate the cross slide.

## Blade steel and pickup

The [Bradco attachment](https://skidsteersdirect.com/products/tree-spade-bradco-attachments) provides an additional reference for the four curved blades and hydraulic towers. The truck keeps the upright carrier and original sector shapes. Each blade previously had material maps without texture coordinates. Unrolling the conical sector gives 42 indexed vertices and tangents with consistent grain scale down to the tip. The existing brushed colour, machined normal, roughness and metallic maps now follow the sheet. The material estimate rises from 50 to 55. Blade thickness, soil wear and hydraulic routing remain simplified.

[Matched steel comparison](../verification/tree-spade-steel.jpg), original left, revision right. These staged open, closed and intermediate poses predate the separate starting depth correction. The four slides now use three MultiMesh groups for blades, shoes and chrome pistons. Instance transforms change only when closure changes. Godot NG 26443087b on Linux llvmpipe Compatibility at 960 × 760, paused city, operator hidden, seed 74, 45 m far clip, ABBA BAAB, four warmup frames per block and 40 measured frames per variant.

| View | Mean ms original → revised | Draws | Rendered primitives |
|---|---|---|---|
| Open | 24.68 → 24.49 | 160 → 137 | 79,010 → 79,226 |
| Closed | 26.76 → 26.98 | 169 → 142 | 103,522 → 103,522 |
| Intermediate | 34.62 → 34.83 | 154 → 130 | 122,040 → 122,160 |

Submission counts fell. Timing was mixed and the grouped bounds can submit extra primitives. No overall FPS gain is established.

[Live pickup at 0, 1, 1.2 and 1.5 seconds](../verification/tree-spade-source.jpg). The starting trees and reset pose now use the same 35 cm burial depth as the destination. At closure the tree is still seated. The lift eases out the burial offset while raising the carrier. Recorded root heights were −0.35, −0.35, 0.177 and 0.70 m relative to the plot.

Both headless and graphical tree spade jobs passed all three transplants, carry restore, reward and reset. The tests check UV triangle area, tangent count, all four maps and vertical steps below 20 cm per 50 ms. The graphical test also compares all twelve renderer instance transforms to the slide mounts on every sampled pickup and planting step. Workplace selection passed.
