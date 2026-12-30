## Fastback hidden faces

The classic fastback now uses the [closed surface importer](../../tools/closed_enamel_import.gd). All seven factory paint surfaces stay double-sided for the workshop. Of 183 imported surfaces, 124 opaque solids covering 38,260 full-detail triangles passed at every detail level. The other 59 retain two-sided rendering. A separate check paired directed edges and measured signed volume per connected component across 637 index buffers on the selected solids.

Compared with 0fda7601, all 172 mesh transforms, surface arrays, detail indices, material names and albedo values matched. The [import regression](../../tests/closed_vehicle_surfaces.gd) checks the selected counts and ensures the paint stays two-sided.

Godot NG 26443087b on Linux Compatibility, Xvfb 960 × 760 with eight llvmpipe workers, FOV 39 and directional shadows. The isolated test alternated imported scenes with identical lights, camera motion and four settling plus twelve timed frames per block. Each measurement is the median block time per frame in milliseconds. One settled image pair per angle checked for visible changes.

| View | 0fda7601 | Culling enabled | Changed pixels out of 729,600 |
| --- | ---: | ---: | ---: |
| Rear wheel | 69.49 | 65.70 | 1 |
| Front wheel | 62.68 | 43.20 | 2 |
| Side | 48.14 | 43.19 | 2 |
| Rear quarter | 57.01 | 43.59 | 5 |

The ABBA BAAB comparison above kept draw and triangle counts identical. In the city, one 16-frame sample per view after 14 settling frames gave 242.47 → 246.81, 198.23 → 206.68, 184.49 → 117.48 and 159.24 → 150.55 ms in the same order. Traffic colors and some background geometry varied. The isolated savings do not establish citywide or Windows FPS gains.

A separate 16-block run used ABBA BAAB BAAB ABBA to compare 4ecc5d2b before the [wing revision](../model-reviews/early-fleet.md#fastback-wheel-arches) against the revised model with culling. In the same view order the medians were 72.01 → 61.10, 71.69 → 59.54, 47.53 → 42.74 and 45.56 → 38.50 ms. The revised shape still cost six to eight extra draws, but took 10.1–16.9% less time per frame in this isolated test.
