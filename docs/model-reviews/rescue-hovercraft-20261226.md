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
