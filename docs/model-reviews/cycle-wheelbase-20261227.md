# Commuter bicycle wheelbase

The [Gazelle city bicycle side view](https://www.gazellebikes.com/en-gb/bikes/retro-bikes) informed the gap around the crank, swept fork, full guards and rear carrier. The dimensions below describe the game model. No reference artwork is embedded.

The shared [bicycle generator](../../tools/build_environment.py) now uses [Bob rear stays](../../tools/cycle_stays.bob) that pass on either side of the wheel. The chain reaches the relocated rear sprocket. The fork, axle attachments, mudguards, brakes, light and dynamo cable follow the new geometry. The courier uses the same [GLB](../../environment/cyklist.glb).

## Export checks

Blender 5.3.1 rebuilt only the cyclist using Bob 1.3.1. Reimported both GLBs into clean Blender scenes and measured transformed vertices. The old and new assets each have 160 meshes with UVs. Triangles increased from 37,796 to 38,548. The rider, handlebar, saddle, seat post and pedal meshes retained their vertex positions within 0.01 mm. Bob reported two watertight components for each pair of stays, with zero boundary and non-manifold edges.

| Measurement | Previous | Revised |
| --- | ---: | ---: |
| Axle separation, model space | 1.16 m | 1.48 m |
| Gap between facing tyre edges, model space | 0.17 m | 0.49 m |
| Axle separation at 0.72 traffic scale | 0.8352 m | 1.0656 m |
| Tyre gap at 0.72 traffic scale | 0.1224 m | 0.3528 m |

Triangle intersection checks found that the old rear tyre cut into the seat tube, stays and crank. The front tyre intersected the down tube and pedal. Each revised tyre intersects only its own rim in the exported pose. The two rim and hub centres agree with their respective tyre centres within 0.01 mm. Each guard spans radii 0.512 to 0.535 m around its hub, outside the 0.495 m tyre radius. All four brake pad centres are within 1.8 mm of the 0.401 m brake track radius.

## Game checks

Reimported the delivered GLB with Godot NG 26443087b. The traffic indicator test checks both cyclists for a wheelbase within 5 mm of 1.0656 m and at least 34 cm between tyres. All 16 traffic vehicles passed forward and reverse wheel checks. The junction queue test passed including the depot cyclist crossing. Inspected both riders side-on and from the front quarter with a quarter pedal turn in the Linux Compatibility renderer. No frame rate claim.
