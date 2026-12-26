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

## Pressed hood louvres, 2026-12-26

Independent [compact groomer](https://www.pistenbully.com/_Resources/Persistent/c/f/6/1/cf61ca6a7621ba196fc1108273b70ac5617aad2f/PB100_Facelift%20%283%29-1280x853.webp), [open power-compartment](https://www.pistenbully.com/_Resources/Persistent/9/8/8/f/988f59fc02c7497a72edd8ba45eec8d72767b3ef/822%20Facelift_20.jpg), and [rear detail](https://www.pistenbully.com/_Resources/Persistent/6/0/4/7/604788486eb1fda9728c87cd0ac7c532c2da75d5/Bild1-578x578-578x578.webp) references informed an original, shallow pressed lip profile on the engine hood. Twelve old square bars now use one shared Bob 1.3.1 louvre mesh. The lips overlap the red enclosure; they are decorative surface detail and do not cut ventilation holes through it.

`tools/snow_groomer_louvre.pipe` reproduces the small exported `vehicles/snow_groomer_louvre.glb` byte for byte. Bob reports one closed component with no boundary or non-manifold edges. Blender checked the actual GLB's winding, positive volume and all twelve placements against the hood. The change adds 672 triangles per groomer. In matched in-game software OpenGL side and close views, draw calls stayed at 73/70 while rendered primitives rose from 15,756/15,516 to 16,428/16,188; the rounded lips replace visibly flat bars. The pinned snow-grooming scenario passed in the isolated fixture. Native AMD and Windows/macOS graphics, whole-game frame cost and a 99/100 model score remain unverified. Private source and capture record: `/home/yeager/.cache/ht-groomer-duct-20261226/`.

After copying the candidate into active `main`, pinned Godot NG import, `tests/snow_groomer_job.gd` and `tests/workplace_selection.gd` exited 0 with fresh XDG paths. Four active software OpenGL side, close and rear captures completed with the same draw/primitive counts as the isolated candidate. Their RGB difference from the isolated captures was at most 4/255 per channel, with no pixel differing by more than 8/255. Active test logs: `/home/yeager/.cache/ht-groomer-duct-active-7a2/`.
