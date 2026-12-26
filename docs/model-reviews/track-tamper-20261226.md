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
