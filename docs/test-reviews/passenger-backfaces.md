# Passenger car hidden faces

Four more cars use the [closed surface importer](../../tools/closed_enamel_import.gd). It checks every imported detail level for consistent winding, paired edges, a single connected shell and positive volume. A separate directed-edge and component-volume check covered 2,843 index buffers on the 572 newly culled surfaces. The [regression](../../tests/closed_vehicle_surfaces.gd) cross-checks workshop materials against the game catalog. The classic sports car already used backface culling on one transparent glass surface. It stays separate from the opaque counts below.

| Vehicle | New single-sided surfaces | Kept two-sided | Full-detail triangles on selected surfaces | Detail buffers including full detail |
| --- | ---: | ---: | ---: | ---: |
| Classic estate | 125 | 67 | 43,526 | 646 |
| Electric sedan | 148 | 55 | 44,074 | 693 |
| Sports sedan | 178 | 55 | 47,400 | 879 |
| Classic sports car | 121 | 111 | 29,174 | 625 |

## Isolated comparison

Compared with 3ec3f8e6, the importer alone retained mesh transforms, surface arrays, detail indices, material names and albedo. The [estate cargo fix](../model-reviews/early-fleet.md#classic-estate-cargo-trim) was tested separately after this comparison.

Godot NG 26443087b on Linux Compatibility, Xvfb 960 × 760, eight llvmpipe workers, FOV 39 and directional shadows. The same camera path alternated between the previous and candidate imported scenes in ABBA BAAB order. Each block used four settling and twelve timed frames. Times are median block means in ms per frame. The final column gives changed pixels per settled image pair in view order out of 729,600 pixels. Submitted triangle counts and draw counts matched each pair.

| Vehicle | Rear wheel | Front quarter | Side | Rear quarter | Changed pixels |
| --- | ---: | ---: | ---: | ---: | --- |
| Classic estate | 89.27 → 57.65 | 57.81 → 49.35 | 34.68 → 28.46 | 58.92 → 47.52 | 2, 3, 0, 3 |
| Electric sedan | 84.39 → 54.34 | 45.97 → 37.72 | 49.07 → 40.99 | 60.32 → 42.54 | 3, 3, 0, 1 |
| Sports sedan | 78.83 → 67.60 | 55.24 → 55.85 | 47.77 → 38.05 | 61.70 → 61.61 | 2, 1, 1, 2 |
| Classic sports car | 37.78 → 34.87 | 42.58 → 39.21 | 37.00 → 33.88 | 40.45 → 34.22 | 1, 1, 0, 0 |

All four passed menu selection, movement, steering, braking, reverse, repaint and factory restoration. The import audit verified all 256 GLBs.

## City checks

The [four city views](../verification/passenger-backfaces.jpg) use the normal selection and start routines. A preliminary direct model swap left the previous driver's pose in place, so those timings were discarded. Each final view froze the simulation and alternated the culling state of the active car's opaque, single-surface, backface-culled materials. This includes runtime fittings and can affect shared materials. The estate uses the corrected trim throughout. Three settling and six timed frames per block followed the same ABBA BAAB order. Draw counts and submitted triangles matched across each pair.

| Vehicle | Double-sided ms | Culling ms | Changed pixels |
| --- | ---: | ---: | ---: |
| Classic estate | 229.81 | 209.38 | 15 |
| Electric sedan | 194.10 | 188.30 | 9 |
| Sports sedan | 222.26 | 213.97 | 15 |
| Classic sports car | 199.80 | 150.91 | 9 |

The four short samples favored culling, with substantial variation between blocks. They measure stationary rendering in software and cannot establish sustained driving FPS, hardware GPU performance or Windows results.
