# Rescue hovercraft

The generic compact hovercraft has a composite hull, segmented inflatable skirt, open two-seat cockpit, guarded ducted fan and twin steering rudders.

## References

- [Neoteric hovercraft technology](https://www.rescuehovercraft.com/technology.php) — lift airflow, skirt and ducted fan arrangement.
- [Neoteric skirt system](https://www.rescuehovercraft.com/hovercraft-parts/skirt.php) — replaceable skirt fingers.
- [Hoverguard 700](https://hovertechnics.com/Rescue%20Light%20Hovercraft/rescue-hoverguard-700.php) — compact rescue craft with guarded fan and rudders.
- [RNLI rescue hovercraft](https://rnli.org/what-we-do/lifeboats-and-stations/our-lifeboat-fleet/rescue-hovercraft) — rescue operating context and composite construction.

## Source and controls

Bob 1.3.1 generates the watertight composite hull.

```sh
bob eval --strict tools/rescue_hovercraft_hull.pipe --out vehicles/rescue_hovercraft_hull.glb
```

`environment/rescue_hovercraft_model.gd` returns the chassis, boarding and seat markers, steering wheel, fan, rudders and grip markers. The bow faces local -Z. The fan spins around local Z, the rudders turn around Y, and the steering rim spins around its local Z.

## Verification

Bob strict evaluation reports a watertight hull. The pinned Godot NG import and headless model probe passed, including the fan, rudders and grip markers. In-game graphics and activity acceptance are tracked by the workplace integration.

## Swept ducted fan — 2026-12-27

The [Neoteric technology page](https://www.rescuehovercraft.com/technology.php) describes a compact, close-clearance ducted thrust fan; the [Hovertechnics rescue craft specification](https://www.hovertechnics.com/Rescue%20Light%20Hovercraft/rescue-hoverguard-600.php) documents a multi-bladed fan. The generic game's seven fan blades were broad rectangular boxes. `tools/rescue_hovercraft_fan.pipe` uses Bob 1.3.1 to make seven gently swept and tapered thick blades in one dark-material GLB surface. The existing hub, pivot, spin, shroud, guard, rudders and collision bounds are unchanged.

Strict Bob evaluation passed with seven watertight blade components, zero boundary or nonmanifold edges, and 196 triangles versus 84 for the seven boxes (+112). The source blade radius reaches 0.821 m, leaving approximately 0.029 m to the 0.85 m duct inner radius. Its axial extent remains within the 0.39 m shroud and ahead of the aft guard. Pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` imported the asset and passed `tests/rescue_hovercraft_job.gd` and `tests/workplace_selection.gd`.

Matched AMD OpenGL Compatibility in-city views show the improved blade profile through the guard: [aft day control](../verification/hovercraft-fan-control-aft-day.png) · [aft day candidate](../verification/hovercraft-fan-candidate-aft-day.png) · [aft night control](../verification/hovercraft-fan-control-aft-night.png) · [aft night candidate](../verification/hovercraft-fan-candidate-aft-night.png) · [angle control](../verification/hovercraft-fan-control-angle-day.png) · [angle candidate](../verification/hovercraft-fan-candidate-angle-day.png). With scene processing paused for count parity, control and candidate draws matched in all four views: aft day 7,561, angle day 16,138, aft night 6,978, angle night 14,789. Submitted primitives rose by 224 in aft day/angle night and 336 in angle day/aft night according to render passes. These counts do not establish moving gameplay or Windows FPS. The fan remains an artistic approximation; full 99/100 likeness is open.

## Tapered steering rudders — 2026-12-27

[Neoteric's steering description](https://br.rescuehovercraft.com/hovercraft-resources/faq.php) places the rudders behind the fan; its [rescue craft design notes](https://www.rescuehovercraft.com/why-neoteric.php) describe the stator and rudder arrangement. The game used two broad rectangular vertical plates. A shared Bob 1.3.1 loft now tapers both vane ends and gives each a lightly cambered cross section. The two existing steering pivots, spindles, aft placement, fan, guard and collision bounds remain unchanged. The shape is an artistic interpretation of compact air rudders.

`tools/rescue_hovercraft_rudder.pipe` strictly evaluates to one watertight genus-zero surface, 56 triangles versus 12 for each former box (+88 across both rudders). The imported vane retains the 1.10 m height and approximately 0.37 m chord; its maximum width is 0.072 m rather than 0.055 m. Pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` imported the GLB and passed `tests/rescue_hovercraft_job.gd` and `tests/workplace_selection.gd`. Both ±0.45-radian steering poses were visually checked against the unchanged guard and shroud.

Matched AMD OpenGL Compatibility actual-city views show a clearer fan through the tapering aft vanes: [aft day control](../verification/hovercraft-rudder-control-aft-day.png) · [aft day candidate](../verification/hovercraft-rudder-candidate-aft-day.png) · [angle day control](../verification/hovercraft-rudder-control-angle-day.png) · [angle day candidate](../verification/hovercraft-rudder-candidate-angle-day.png) · [aft night control](../verification/hovercraft-rudder-control-aft-night.png) · [aft night candidate](../verification/hovercraft-rudder-candidate-aft-night.png) · [steer left](../verification/hovercraft-rudder-candidate-left-turn-day.png) · [steer right](../verification/hovercraft-rudder-candidate-right-turn-day.png). With scene processing paused for count parity, control and candidate draws matched in all six paired views: aft day 7,561, angle/turned day 16,138, aft night 6,978 and angle night 14,789. Submitted primitives rose by 176–264 depending on view and render passes. These are geometry counts, not a frame-time or Windows FPS result; full 99/100 model quality remains open.

## Cockpit and skirt

[Neoteric rescue craft](https://bootstrap.neoterichovercraft.com/hovercraft/rescue-hovercraft.php) and the skirt references above informed the material separation. The hull and shroud use projected enamel. The skirt has wrapped UVs, tangents, normal and roughness maps. The wheel now faces the operator above the rounded console, with its column on the rotation axis. The seats have rounded cushions and side bolsters. The dials are decorative and the upholstery still lacks seams. Materials rise to 60 for a provisional minimum of 60/100.

![Original left and revised right](../verification/hovercraft-controls.jpg)

Linux Godot NG 26443087b passed hovercraft_skirt, rescue_hovercraft_job and workplace_selection. The last checks palm contact during turns against the merged rim geometry, including the three municipal trucks. The skirt retains 2,432 triangles and 152 lip points inside the hull. Combining spokes and rim reduced draw counts from 49/34/41/46 to 47/31/39/43 in isolated matching llvmpipe Compatibility views. This does not measure overall frame rate or Windows performance.
