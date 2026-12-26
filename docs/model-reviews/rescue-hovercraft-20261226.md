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
