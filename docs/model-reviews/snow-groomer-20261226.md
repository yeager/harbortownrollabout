# Snow groomer

The generic tracked piste machine has an enclosed cab, two control levers, independent track loops, a curved front blade and a rear tiller with a toothed rotor and grooming mat.

## References

- [PistenBully PB 100 product sheet](https://www.pistenbully.com/_Resources/Persistent/a/b/0/0/ab00b5d9e0175b6c8d8cd96ccac1bb55acb1f7a7/260821__Datenblatt_PB100_EN.pdf) — cab, blade, tracks and rear implement arrangement.
- [PistenBully 800 product sheet](https://www.pistenbully.com/_Resources/Persistent/8/1/6/e/816ed91018abda68e42a3195be88dbee83e5a4aa/260416__PB800-en-web.pdf) — wide blade, five running axles and rear tiller.
- [PRINOTH Leitwolf catalogue](https://www.prinoth-snowgroomers.com/02_snow-grooming/Downloads/Vehicles/Prinoth_Leitwolf_master_of_slopes_catalogue_1026.pdf) — blade construction and track layout.

## Source and controls

Bob 1.3.1 generates the engine enclosure.

```sh
bob eval --strict tools/snow_groomer_engine.pipe --out vehicles/snow_groomer_engine.glb
```

`environment/snow_groomer_model.gd` returns the chassis, boarding and seat markers, two control pivots, ten wheel pivots, two track MultiMeshes, blade, tiller and rotor. Forward is local -Z. Each lever has a `grip_target` marker in its metadata. Positive X lifts the blade and lowers the tiller. Wheel and rotor pivots rotate around X. `pose_tracks` takes the two signed distances in metres and updates the track cleats.

## Verification

Bob strict evaluation, pinned Godot NG import and a headless runtime model probe passed. The probe checked the exported hood, wheel and track counts, moving pivots and bounds. In-game graphics and activity acceptance are tracked by the workplace integration.
