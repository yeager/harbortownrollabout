# Mobile wood chipper

This generic truck-mounted chipper has a rear folding feed hopper, two powered feed rollers, a rotor enclosure and a swivelling discharge duct. The truck has no manufacturer markings.

## References

- [Ufkes truck-mounted chipper](https://www.ufkes.net/index.php/machine/greentec-952-mega-truck-body/?lang=en) — feed equipment and adjustable discharge pipe.
- [Overland woodchippers](https://www.overland-es.com/woodchippers/special/MXRH) — hopper, hydraulic rollers and deflector.
- [Tajfun CUBE](https://tajfun.com/chipper-cube) — drum chipper housing and controlled discharge.

## Model and pivots

`environment/wood_chipper_model.gd` uses the Bob 1.3.1 housing generated with

```sh
bob eval --strict tools/wood_chipper_housing.pipe --out vehicles/wood_chipper_housing.glb
```

The cab roof is shared with the tree-spade truck. The truck faces local -Z. The model returns the truck, boarding and seat markers, steering wheel, front knuckles, six wheel pivots, hopper, two rollers, chute, deflector, feed marker and discharge marker. Wheel pivots rotate around X and have radius metadata. The steering rim spins around local Z. Hopper rotation around negative X raises the rear edge. The rollers rotate around X in opposite directions, the chute rotates around Y, and the deflector around X. The feed and discharge markers follow their moving parents.

## Verification

Bob 1.3.1 strict evaluation passed. The Linux executable was checked against the [official release checksums](https://github.com/Bndrwe/bob/releases/tag/v1.3.1). The regenerated housing retains 252 vertices, 444 triangles and identical position sets and bounds. Triangle indexing and normals differ from Bob 1.2, and the 1.3.1 output was reviewed in the AMD OpenGL in-game view. Pinned Godot NG import passed for the 1.3.1 export. A headless probe instantiated the actual housing and checked the runtime bounds and pivot structure. In-game graphics and activity acceptance are tracked by the workplace integration.

## Formed folding feed hopper — 2026-12-27

The [Ufkes 952MEGA truck-mounted chipper](https://www.ufkes.net/index.php/machine/greentec-952-mega-truck-body/?lang=en) documents a raisable infeed table, and the [Schliesing 235 MXRH photograph](https://www.overland-es.com/datasheets/special/Schliesing-Data-Sheet-235-MXRH.pdf#page=1) shows a flared feed hopper. The game used three zero-thickness planar panels. Bob 1.3.1 now generates a single GLB mesh with three thick, slightly crowned panels. The existing pivot, side and rear rim, safety bar, feed marker, roller opening and collision envelope are unchanged. This is a generic interpretation, not a dimensional copy.

`tools/wood_chipper_hopper.pipe` strictly evaluates to three watertight genus-zero components, 84 triangles versus six on the three flat panels (+78). Its 2.09 m outer mouth and 1.61 m depth include the new panel thickness, extending at most about 17 mm beyond the old surface while retaining the truck collision bounds. Pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` imported the GLB and passed `tests/wood_chipper_job.gd` and `tests/workplace_selection.gd`. The hopper was also inspected at its resting angle and a raised −0.6-radian pose.

Matched AMD OpenGL Compatibility actual-city views show the deeper front lip and continuous sloping tray, including in the raised pose: [rear control](../verification/wood-chipper-hopper-control-rear-day.png) · [rear candidate](../verification/wood-chipper-hopper-candidate-rear-day.png) · [angle control](../verification/wood-chipper-hopper-control-angle-day.png) · [angle candidate](../verification/wood-chipper-hopper-candidate-angle-day.png) · [raised control](../verification/wood-chipper-hopper-control-raised-day.png) · [raised candidate](../verification/wood-chipper-hopper-candidate-raised-day.png) · [night control](../verification/wood-chipper-hopper-control-angle-night.png) · [night candidate](../verification/wood-chipper-hopper-candidate-angle-night.png). With scene processing paused for count parity, control and candidate draws matched at 14,339 rear day, 10,067 angle/raised day, 10,798 rear night and 7,943 angle night. Submitted primitives rose by 234 in day views and 156 in night views, reflecting render passes. The three formed panels retain a visible join when raised. These counts do not measure moving gameplay or Windows FPS, and full 99/100 model quality remains open.
