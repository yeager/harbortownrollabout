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
