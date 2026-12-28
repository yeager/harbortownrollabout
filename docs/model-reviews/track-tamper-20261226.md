# Track tamping machine

The generic compact rail machine has a front cab, rear power pack and a vertically sliding tamping bank. Eight tines squeeze ballast around the sleeper beneath the two rails.

## References

- [Plasser & Theurer tamping overview](https://www.plassertheurer.com/en/machine/technologie/stopfung/ueber-stopfung/schneller-zu-hoeherer-qualitaet-nivellier-hebe-richt-und-stopfmaschinen) — tamping principle and machine types.
- [Plasser & Theurer tamping units](https://technology.plassertheurer.com/en/stopfen/stopfaggregate-f%C3%BCr-alle-einsatzbereiche) — tamping bank construction.
- [Plasser India compact tamping machine](https://www.plasserindia.com/en/machines-systems/tamping/universal-tamping-machines/plasser-08-16-sh) — compact chassis and split work units.

## Source and controls

Bob 1.3.1 generates the cab shell and engine enclosure.

```sh
bob eval --strict tools/track_tamper_cab.pipe --out vehicles/track_tamper_cab.glb
bob eval --strict tools/track_tamper_engine.pipe --out vehicles/track_tamper_engine.glb
```

`environment/track_tamper_model.gd` returns the chassis, boarding and seat markers, steering wheel, four wheel pivots, tamping slide, eight tine pivots and grip markers. Forward is local -Z. The slide moves from Y=1.12 to Y=.58. Tines rotate around X using the `squeeze_sign` metadata to move toward the sleeper. Wheel pivots rotate around X and the steering rim around its local Z.

## Verification

Bob strict evaluation and pinned Godot NG import passed. A headless model probe checked the exported meshes, wheel and tine counts, slide travel, squeeze direction and grip markers. In-game graphics and activity acceptance are tracked by the workplace integration.

## Shouldered tamping-bank cover, 2026-12-26

The [Plasser & Theurer tamping-unit overview](https://technology.plassertheurer.com/en/stopfen/stopfaggregate-f%C3%BCr-alle-einsatzbereiche) informed an original, shallow shouldered cover above the working tines. It replaces only the former rectangular `Tamping bank`; `tools/track_tamper_bank.pipe` reproduces `vehicles/track_tamper_bank.glb` with Bob 1.3.1. Strict evaluation reports one watertight 66-face part with the same 2.15 × 1.40 × 0.28 m bound as the box. It retains the YELLOW finish and mounting at local Y 0.27 m on the existing moving slide. The eight tine pivots, guide locations, operator grips and rail clearance were not moved.

Pinned Godot NG import, `tests/track_tamper_job.gd` and `tests/workplace_selection.gd` passed with fresh XDG paths. Matched isolated in-game software OpenGL side and rear views each held at 56 draws; rendered primitives rose from 11,286 to 11,486 (+200). The close view held at 48 draws and rose from 10,602 to 10,802 primitives. In paired [control](../verification/track-tamper-bank-control-close-20261226.png) and [candidate](../verification/track-tamper-bank-candidate-close-20261226.png) close views, the protective shoulder is visibly softer and the working tines remain unobstructed. A [candidate night view](../verification/track-tamper-bank-candidate-night-close-20261226.png) shows no obvious shading break. Isolated graphics do not establish whole-game FPS or Windows/macOS rendering; those remain open.

## Lift revision

![Original, revised, raised and lowered views](../verification/tamper-lift.jpg)

The [Plasser 08-16 SH](https://www.plasserindia.com/en/machines-systems/tamping/universal-tamping-machines/plasser-08-16-sh)
[side view](https://www.plasserindia.com/fileadmin/user_upload/Machines_Systems/Tamping/Plasser_08-16_SH/pla0816sh-1.jpg)
and [tool bank](https://www.plasserindia.com/fileadmin/user_upload/Machines_Systems/Tamping/Plasser_08-16_SH/pla0816sh-4.jpg)
informed the braced support, four telescoping rods, access steps and panel divisions.
The game retains a compact generic eight-tool layout.

The old carrier overlapped the girders by 145 mm per side. The revision allows
40 mm per side. Two rotating rows replace eight individual pivots. A 0.22 radian
squeeze and 510 mm pivot offsets keep opposing paddles apart. The clearance
test samples 57 angles including both limits with 120 mm stopping tolerance.
The job test passed cycling, coverage, restoration and reset.

Linux Godot NG 26443087b Compatibility studio views use software rendering.
Against 428a5a20, assembled mesh surfaces fell from 56 to 39 (moving bank
27 to 9), while triangles rose from 11,932 to 14,392. Frame time remains unmeasured.
Provisional 40 to 45. Polished rods improve material separation. Flat cab panels,
bright sunlit paint, sparse plumbing and missing wear still limit fidelity.

## Running gear

[Matched views](../verification/tamper-rail.jpg) show the original left and revision right. The Plasser India compact machine above guides the chassis layout. The wheel section is an approximation fitted to the game track. Four wheels share an indexed profile with an inboard flange, recessed web, painted hub and polished tread. The rail web bridges a 20 mm gap. Raising the head 2.5 mm matches the wheel contact plane at rest. The clearance test checks the tread span, flange side and depth of every wheel at rest, then samples each tine row at 57 squeeze angles. The job test completed all sleeper cycles, restore and reset. Dynamic contact between individual polygon edges and rails remains approximate.

Linux Godot NG 26443087b Compatibility, eight llvmpipe workers, isolated truck fixture with 12 m rails, ambient fill and shadows, 960 × 760 before cropping. Original, revised, revised, original with six settling and thirty timed frames per block. Repeat captures within each state matched exactly. The last view uses the lowered bank and maximum squeeze. The [control rim](../verification/tamper-rim.jpg) uses 48 by 12 subdivisions and was inspected separately without shadows.

| View | Original draws | Revised draws | Original primitives | Revised primitives | Original ms/frame | Revised ms/frame |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Overview | 179 | 143 | 64866 | 64154 | 16.56 | 16.67 |
| Rear | 88 | 78 | 32024 | 35160 | 16.57 | 16.36 |
| Front | 60 | 48 | 19056 | 22752 | 16.97 | 16.31 |

The detailed wheel profile costs primitives close up. Draws fell throughout but timing was mixed. No whole-game speedup established. Provisional material rises from 45 to 50 and sets the overall **50/100**. The bright cab panels and sparse hydraulic lines remain visible.

## Lift hydraulics

The compact machine and tamping unit references above guide the layout. Hose routing is an approximation. Each lift cylinder now has two curved rubber lines with steel ferrules and a distributor on the portal. Rebuild with `bob eval --strict tools/track_tamper_hoses.pipe --out vehicles/track_tamper_hoses.glb`. The imported mesh needs the Z-up conversion in the recipe. Shared enamel, dark frame, rubber and satin steel finishes reduce batch count while keeping the rods polished. Provisional material and minimum rise to 55/100. Cab highlights, surface wear and the simplified tine hinges still need work.

Godot NG 26443087b passed track_tamper_clearance and track_tamper_job. The clearance test found all eight hose ports in the imported assembly and checked the raised bank and piston lanes against the hose envelope. [Matched captures](../verification/tamper-hoses.jpg) show the original on the left. Linux llvmpipe Compatibility at 960 × 760, stationary without operator, ABBA BAAB, four settling and ten measured frames per block.

| View | Mean ms before → after | Draws before → after | Primitives before → after |
| --- | ---: | ---: | ---: |
| Cylinder | 25.85 → 26.97 | 533 → 522 | 179112 → 181188 |
| Lowered bank | 44.55 → 44.92 | 2346 → 2330 | 568610 → 569294 |
| Overview | 19.02 → 18.70 | 247 → 231 | 125056 → 124652 |

Close views cost more despite fewer draws. The overview alone cannot establish a gameplay speedup or Windows performance.
