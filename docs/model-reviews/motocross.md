# Motocross bike

The [450 SX-F side view](https://www.ktm.cl/mx/450_sx-f) informed the long rising tail, high front mudguard, narrow saddle and orange frame. The [450 EXC-F photos](https://www.ktm.com/en-int/models/enduro/4-stroke/2026-ktm-450-excf.html) informed the enduro-style light mask and fork guards. The game bike combines these references with original side graphics and its own swept grips for the shared motorcycle rider.

[Model views](../verification/motocross.jpg) show the crossed spokes, three staggered rows of tread blocks, single-cylinder engine, rear spring and raised exhaust. The wheelbase is 1.488 m, the saddle marker is 939 mm above ground and the tyre radii are 355 mm front and 334 mm rear. The forks, forward lights, handlebars and front wheel steer together. The coil and drive chain are static. The tread, steel and coated rims use separate roughness and metallic values packed in one embedded texture.

## Checks

Rebuild with Bob 1.3.1 and Blender 5.3.1 from the game root.

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/build_motocross.py
blender -b --factory-startup --python-exit-code 1 -P tools/check_motocross.py
```

The first sweep caught the mudguard inside the shrouds on turns and insufficient clearance between swingarm and tyre. The revised lip and wider swingarm passed in the source and reimported GLB. The checker verifies ground contact, checks rear clearance outside the central 140 mm radius and tests the front tyre and guard against fixed geometry at 69 angles from −34° to +34°. In the imported Godot NG 26443087b scene, the existing rider width function contained the front assembly at every whole degree from −33° to +33° with at most 0.061 mm difference.

[Blender inspection](../verification/motocross-qa.jpg) shows random colours and wireframes on the source above and reimport below. Both passed the game profile after replacing floating spring rings with a supported helix and separating the tyre and rim seam. We retained the two coincident source vertices where handlebar sections meet, the split normals and UV seams of the GLB and 12 source or 13 exported opposing face contacts inside the frame to keep the separate solids closed.

| Mesh | Triangles |
| --- | ---: |
| Road tire, front and rear | 4,672 each |
| Frame and powertrain | 4,922 |
| Fork and handlebars | 1,204 |
| Grip saddle | 334 |
| Race plastics | 324 |
| Fork protection | 348 |
| Headlamp optic | 28 |
| Tail lens | 76 |
| Indicator lenses | 44 each, four total |
| Total | 16,756 |

The provisional 60/100 minimum reflects the simple plastic finish and missing textile and rubber microdetail. The side profile and wheel construction follow the references more closely than the broad handlebar sweep and simplified brake hardware.

## Rider fit

[Axel and Alma on the monster course](../verification/motocross-riders.jpg) were captured with Godot NG 26443087b on Linux in Compatibility mode with llvmpipe. A separate headless check selected Road ID 79 at the course, applied each rider's appearance and advanced the driving controller at 1/60 s for each whole degree from −33° to +33°. Hand centres stayed within 0.062 mm of the grip markers. Both shoes on each rider covered the pegs lengthwise with 2 mm of sole clearance. These checks cover seated controls and the staging pose. They do not establish suspension behaviour or a race speed benchmark.
