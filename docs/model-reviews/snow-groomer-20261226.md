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

## Rounded rear tiller cover, 2026-12-26

The [PistenBully PB 100 product sheet](https://www.pistenbully.com/_Resources/Persistent/a/b/0/0/ab00b5d9e0175b6c8d8cd96ccac1bb55acb1f7a7/260821__Datenblatt_PB100_EN.pdf) shows the shape and placement of a protective cover above a rear grooming implement. An original low Bob 1.3.1 cover replaces the thin rectangular tiller hood. `tools/snow_groomer_tiller_hood.pipe` reproduces `vehicles/snow_groomer_tiller_hood.glb`; strict Bob evaluation reports one watertight 50-face part with a 4.02 × 0.94 × 0.24 m bound. The original cover was 0.16 m high. The replacement keeps its bottom at local Y 0.08 m and its center at local Z 1.08 m, so the existing moving rotor, end plates and grooming mat retain their clearance and controls. The new fixed cover uses the existing PAINT finish and tiller batch.

Pinned Godot NG import, `tests/snow_groomer_job.gd`, and `tests/workplace_selection.gd` passed in fresh XDG paths. Matched isolated in-game software OpenGL left, right and rear views each held at 73 draws; rendered primitives rose from 16,428 to 16,572 (+144) per visible groomer. The close view remained 65 draws and 15,036 primitives because the cover was outside that view. In the paired rear views, the rounded rim reads more naturally than the flat box while the teeth and grooming mat remain visible. A night rear view showed no obvious shading break. See [control rear](../verification/snow-groomer-tiller-control-rear-20261226.png), [candidate rear](../verification/snow-groomer-tiller-candidate-rear-20261226.png), and [candidate night rear](../verification/snow-groomer-tiller-candidate-night-rear-20261226.png). These isolated graphics do not establish whole-game FPS or Windows/macOS rendering; those remain open.

## Tapered front blade end wings — 27 December 2026

The [official PistenBully 100 Trail photograph](https://www.pistenbully.com/_Resources/Persistent/a/2/3/0/a230c53dd6c58ac85fa7ac45f556015a23a34892/100_Trail_brochure_09_20.pdf#page=1) and [blade-loader views](https://www.pistenbully.com/_Resources/Persistent/4/3/c/c/43ccbbab5ffba44534fc02af99e0929e1058a93f/PistenBully_Raeumschildlader_EN.pdf#page=2) informed formed side plates instead of the game blade's two rectangular end boxes. `tools/snow_groomer_blade_wing.pipe` creates one shared tapered wing mesh for both sides; rebuild with `bob eval --strict tools/snow_groomer_blade_wing.pipe --out vehicles/snow_groomer_blade_wing.glb`. The original DARK runtime finish, blade hinge, push arms and cutting edge remain.

Bob 1.3.1 strict evaluation passed: one watertight 26-face mesh. Each 52-triangle wing replaces a 12-triangle box, adding 80 source triangles for both wings with no new draws. The new side extent is ±2.24 m within the existing ±2.30 m machine hull. With the blade lowered to −0.20 rad, the end wing's lowest point is about −0.036 m, above the existing cutting edge's roughly −0.163 m; with the blade raised to +0.08 rad, it remains about 0.316 m above the site ground. The panel edge overlaps the wings at both sides. Pinned Godot NG 4.8 snow-groomer job and workplace-selection tests passed.

Matched 1280 × 800 actual-city AMD OpenGL Compatibility captures held the control and candidate blades at identical raised and lowered poses. [Lowered front baseline](../verification/groomer-wing-baseline-front-lowered-day.png) · [candidate](../verification/groomer-wing-candidate-front-lowered-day.png) · [raised front baseline](../verification/groomer-wing-baseline-front-raised-day.png) · [candidate](../verification/groomer-wing-candidate-front-raised-day.png) · [lowered oblique baseline](../verification/groomer-wing-baseline-oblique-lowered-day.png) · [candidate](../verification/groomer-wing-candidate-oblique-lowered-day.png) · [raised night oblique baseline](../verification/groomer-wing-baseline-oblique-raised-night.png) · [candidate](../verification/groomer-wing-candidate-oblique-raised-night.png). Before/after draws matched in all eight pose/light/view pairs: front 155, oblique day 163 and oblique night 136. Submitted primitives rose by 160 in each pair, corresponding to the 80 new source triangles across two renderer passes. The end-wing silhouette is softer and the cutting line stays continuous. These views do not establish frame-time or native Windows performance; exact reference likeness and a finer formed edge remain open.
