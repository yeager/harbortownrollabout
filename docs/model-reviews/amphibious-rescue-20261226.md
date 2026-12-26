# Amphibious rescue vehicle

The generic eight-wheel rescue vehicle uses a low, dished hull with paddle tires, a protected front seating area and a rear stretcher mount. The tires provide water propulsion.

## References

- [Argo Aurora 950 SAR](https://argoxtv.com/vehicles/aurora-950-sar-8x8) — eight-wheel rescue configuration and stretcher.
- [Argo Aurora 950 XT SAR](https://argoxtv.com/intl/archived-vehicles/2025/aurora-950-xt-sar-8x8) — low-pressure tires and structural protection.
- [Argo Aurora 850 Responder R](https://argoatv.com/archived-vehicles/2023/aurora-850-responder-r) — roll protection and stretcher mounts.

## Source and controls

Bob 1.3.1 generates the watertight hull.

```sh
bob eval --strict tools/amphibious_rescue_hull.pipe --out vehicles/amphibious_rescue_hull.glb
```

`environment/amphibious_rescue_model.gd` returns the chassis, boarding and seat markers, steering pivot, eight wheel pivots, two handlebar grip markers and the stretcher. The vehicle faces local -Z. Wheel pivots rotate around X and carry radius metadata. The handlebar rotates around Y.

## Verification

Bob strict evaluation reports one watertight hull. The pinned Godot NG import and headless runtime model probe passed, including wheel and handlebar motion. In-game graphics and activity acceptance are tracked by the workplace integration.
