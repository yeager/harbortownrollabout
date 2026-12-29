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

## Paddle wheels

The Aurora references above informed the rounded shoulders of the low-pressure casing and recessed metal wheel. The six-stud dish is an approximation. Each side shares a pair of meshes across four independent pivots. The chevrons face the same direction on both sides. The outside wheels travel farther through a turn using the actual yaw change and lateral offset. The basin uses the same visual drive ratio without simulating water slip. Provisional material and overall score rise to 55/100. The rear opening and windshield trim remain sparse.

```sh
bob eval --strict tools/rescue_tire.pipe --out vehicles/rescue_tire.glb
bob eval --strict tools/rescue_rim.pipe --out vehicles/rescue_rim.glb
```

Godot NG 26443087b passed amphibious_rescue_job including wheel radius within 5 mm, width inside the hull bound, differential rotation through a right turn, ramp crossing, rescue, return, restore and reset. [Matched captures](../verification/amphibious-wheels.jpg) show the original on the left. Linux llvmpipe Compatibility at 960 × 760, driver hidden, ABBA BAAB, four settling and ten measured frames with rotating wheels per block.

| View | Mean ms before → after | Draws before → after | Primitives before → after |
| --- | ---: | ---: | ---: |
| Tire | 26.95 → 26.63 | 853 → 814 | 147630 → 153018 |
| Apron | 21.81 → 24.44 | 295 → 251 | 96356 → 102916 |
| Basin | 37.53 → 32.87 | 1079 → 1043 | 216777 → 220737 |

All views traded fewer draws for more primitives. Basin baseline blocks ranged from 28.61 to 46.87 ms. Timing was too variable to infer a gameplay FPS improvement. No Windows measurements.

## Cockpit and paddle wheels

The [eight-wheel rescue reference](https://www.argoadventure.com/2025-argo-aurora-950-xt-sar-8x8_p_102737.html) and class references above guided the open rescue layout. The dished hull now carries projected normal and roughness detail. Both seats have rounded cushions, inclined backs and side bolsters. The console has a pedestal and the canopy has rolled edges. The console still lacks instruments and switches. Materials rise to 60 for a provisional minimum of 60/100.

![Original left and revised right](../verification/amphibious-banks.jpg)

Each side uses one tire and one rim MultiMesh. Each bank rotates by its own path length. The Linux Godot NG 26443087b amphibious rescue scenario passed headless and under Xvfb Compatibility. The dummy renderer returns identity on instance readback, so the graphical run additionally checked all 16 transforms after turning. Workplace selection passed all 16 activities.

The four matching isolated views went from 79/50/71/73 to 55/47/47/49 draw calls. A separate 900×720 llvmpipe studio comparison used a shadowed sun, camera at (4,4.1,-6) aimed at (0,1.1,0), 39 degree field of view, and 40 mm of wheel travel per frame. Each run warmed up for 20 frames and timed 80. The orders were ABBAAB and BAABBA.

| Version | Mean frame time per run (ms) | Median (ms) | Draws |
| --- | --- | --- | --- |
| A, 2d9f3047 | 23.50, 28.99, 25.55, 26.19, 22.24, 26.08 | 25.81 | 70 |
| B, revised | 23.98, 25.96, 21.74, 24.57, 22.77, 27.07 | 24.28 | 46 |

The timings overlap. This isolated comparison cannot establish a full-city or Windows FPS improvement.
