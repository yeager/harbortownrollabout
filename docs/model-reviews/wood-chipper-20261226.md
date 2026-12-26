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
