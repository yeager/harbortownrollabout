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
