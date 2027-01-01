# Central zebra approaches

The [Stockholm kerb reference](https://www.funka.com/projekt/myter-om-tillganglighet/finns-det-losningar/finns-det-losningar-som-passar-alla-manniskor--oavsett-funktionsformaga/) shows a lowered section for passage beside a raised edge. The game has level asphalt and paving at these crossings. The original separate kerb continued across each landing, 11 cm above both surfaces.

[Crossing comparison](../verification/central-kerbs.jpg) shows the original at left and the revised layout at right. The close views use the same seeded drive at step 900 and two poses. The lower row shows the opposite approach and the two boulevard crossings. A tree obscured the fourth overhead angle.

At the south crossing all four ankle centres were at 0.03 m. All four ground queries returned −0.02 m. Raising the rear feet would leave the separate kerb intersecting other walkers. The revised layout uses the edge paint spans for the kerb mesh and its collision boxes. The two boulevard crossings at x = ±12 and two side street crossings at z = ±6.35 each have two clear approaches. No changes to walking speed, animation, signal timing or route choice.

The initial score was **55/100**. Shape 65, detail 55, color 65, material 55, reference likeness 60 and integration 70. The raised ends still have square profiles and uniform color. The landing lacks tactile paving and stone joints.

Godot NG 26443087b on AMD Linux passed city_perimeter headless and in Compatibility with llvmpipe. Physics rays cleared 24 approach samples and hit eight adjacent raised sections. The graphical run matched all twelve runtime box instances to collision bounds and verified 1,215 zebra paint samples. The capture-only scene disabled physics and was unsuitable for collision testing. No frame-rate change was measured.

## Granite finish

The [Beer Sten granite edging photograph](https://www.beersten.no/produktkategorier/kantstein) shows grey blocks with a speckled finish and narrow transverse joints. Each existing span now fits a whole number of stones close to 1.1 m long. This is an art scale estimate. Grain fades with pixel footprint and the seams continue down the vertical faces. Rain darkens the finish and snow settles on top.

[Four paired views](../verification/kerb-stone.jpg) show the former surface at left. The right column uses dry stone on both axes, then isolated wet and snow inputs on the kerb only. The surroundings remain dry for comparison. Godot NG 26443087b passed the graphical city perimeter test. All 16 adjacent pairs matched draw and primitive counts within each pair. The third camera had more visible geometry after the first pair. Under concurrent CPU load median llvmpipe frame time rose from 203 to 214 ms, with 10 of 16 pairs slower. A performance cost remains possible. Repeat on a quiet machine before extending this treatment elsewhere.

Previous provisional score **60/100**. Shape 65, detail 60, color 70, material 65, reference likeness 60 and integration 70. Block joints and grain address the uniform strip. Square ends, the missing bevel and lack of tactile paving still limit fidelity.

## Isolated grain cost

The trial skipped the crystal hash when footprint reached 0.011, where the grain weight already reaches zero. The controls were the current granite shader and the original #ddd6ba standard material with roughness 0.82. Godot NG 26443087b rendered a single MultiMesh box at 960 × 760 with one directional light, 52° vertical field of view, Compatibility and one llvmpipe worker on AMD Linux CPUs 6–7. The first two cameras viewed the long and transverse spans from 1.4 and 1.9 m. The next two viewed them from 7 and 12.7 m. No city logic or other scenery ran.

Each view had one warm-up round followed by twelve measured rounds. For each material visit two frames settled and four were timed. Each round averaged the two visits per material. With A for granite, B for the shortcut and C for plain, the first run alternated ABCCBA and BCAACB. The second alternated CBAABC and ACBBCA. Times are median milliseconds per frame. Win counts compare each round against the current granite shader for the shortcut and against plain for granite.

| Run | View | Plain | Granite | Shortcut | Shortcut wins | Granite wins |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 1 | 11.95 | 7.93 | 8.50 | 3 | 12 |
| 1 | 2 | 12.65 | 10.32 | 10.12 | 8 | 12 |
| 1 | 3 | 4.79 | 3.52 | 4.59 | 2 | 12 |
| 1 | 4 | 5.36 | 4.17 | 4.34 | 5 | 11 |
| 2 | 1 | 6.33 | 5.33 | 5.00 | 8 | 11 |
| 2 | 2 | 6.20 | 4.36 | 4.66 | 6 | 12 |
| 2 | 3 | 4.64 | 4.38 | 4.13 | 7 | 8 |
| 2 | 4 | 4.10 | 4.33 | 4.27 | 7 | 5 |

All eight paired granite and shortcut images matched exactly in RGB. The shortcut won 46 of 96 rounds and reversed direction between runs at both distant views. Keep the current code. Granite beat plain in 83 of 96 isolated rounds. This does not reproduce the apparent slowdown from the city shots. Background load still varied substantially and a quiet moving city comparison remains open. No hardware FPS inference.

## Tactile paving and painted crossings

The [S:t Eriks Super Kupol slab](https://steriks.se/produktsortiment/mark/plattor/super-kupol-350x350x60-65-vit-super/) provides the pale concrete, dome pattern and 350 mm module. Six by two slabs per landing is an art choice. It does not establish compliance with a street design standard. The domes use normal mapping and fade with distance and snow. There is no new collision surface. Two signal masts intersected the approach and now stand 1.8 m farther from the junction center along the side street.

[Fixed-camera comparison](../verification/central-tactile-crossings.jpg) shows box paint without tiles, flat paint with tiles, then OpenCV maximum absolute channel difference. Both states use the corrected masts. Rows cover the slab detail, side street, overhead view, driver approach, night, wet and snow inputs. Weather inputs were applied to the ground finishes in a frozen scene.

Provisional **63/100**, up from 60. Shape 65, detail 65, color 70, material 65, reference likeness 63 and integration 70. The joints and domes improve close views. Square kerb ends, flat silhouettes and the absence of a measured site layout still limit the score.

### Geometry and timing

Godot NG 26443087b, AMD Linux Compatibility, 960 × 760, VSync off. The five paint families contain 385 strokes in 95 batches. Each plane retains the transformed box top. The old 4,620 triangles become 770 plus 16 for eight landing panels. Across eight camera pairs in both orders the renderer submitted 934–1,824 fewer primitives and one additional draw per view. Existing quay and tram markings were excluded from the swap.

Median frame time in ms over five blocks per state per run, with five settling frames and 16 measured frames per block. The second run reversed view and state order.

| Camera | Box 1 | Flat with paving 1 | Box 2 | Flat with paving 2 |
| --- | ---: | ---: | ---: | ---: |
| Day approach | 9.81 | 9.89 | 10.39 | 10.28 |
| Night landing | 15.04 | 14.94 | 15.07 | 14.82 |

The night view was faster in ten of ten pairs. Daytime medians changed direction. This supports a geometry reduction and a small local night improvement. Moving gameplay and Windows frame rates remain unverified.

The graphical city perimeter test checks eight panel poses against roadside obstacles, all 385 paint strokes and 1,215 zebra height samples. Headless city perimeter and weather transition checks also passed.
