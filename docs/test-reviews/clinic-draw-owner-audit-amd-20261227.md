# Clinic draw-owner audit, AMD, 27 December 2026

This is a read-only measurement of game main `c81be1e7` using pinned Godot NG `26443087b`, OpenGL Compatibility at 1280 × 800 and a fresh absolute XDG profile. It follows the [core clinic quality review](../model-reviews/clinic-whole-building-20261227.md). No game or engine source, GLB or material was changed.

## Current-city root attribution

The diagnostic loaded the actual city, finished startup, paused simulation and fixed day/night light. At each front camera it waited 12 completed render frames before recording counters with the target visible, hidden and restored. Every accepted row restored **exactly** to its original draw and primitive counters. The values below are **net hide/restore deltas**, including shadow passes and any scenery revealed by hiding the clinic. They are not a GPU timer or guaranteed pure per-object command count.

| Target and view | Day net draws / primitives | Night net draws / primitives |
| --- | ---: | ---: |
| Core clinic, front near | 655 / 59,084 | 337 / 31,174 |
| Core clinic, front far | 645 / 49,116 | 328 / 24,818 |
| Imported GLB child of core, front near | 576 / 57,368 | 297 / 30,310 |
| Imported GLB child of core, front far | 566 / 47,400 | 288 / 23,954 |
| Western repeat at (−490, 17), front near | 575 / 55,876 | 309 / 31,262 |
| Western repeat at (−490, 17), front far | 575 / 46,132 | 288 / 23,072 |

The core has 325 MeshInstance3D descendants; the repeat has 288. Subtracting separately measured core and imported-child net deltas suggests roughly **79 extra daytime near-view draws** from core-only entrance treatment and labeling, but that is an attribution estimate rather than a timed benefit. An earlier unpaused repeat probe failed exact counter restoration in three views as the world changed; its numbers were excluded. All rows above use the paused, stable A–hide–A gate. The source probe and logs remain in the private local cache at `/home/yeager/.cache/ht-clinic-draw-20261227/`.

## Why an atlas alone is not a draw fix

The delivered `environment/vardcentral.glb` contains 288 mesh primitives, 56,376 indexed triangles and 13 materials. All primitives have UV0 and normals, but none uses an image, normal map or metallic-roughness map. The largest material groups are 108 dark frame primitives, 49 galvanized steel, 45 **opaque** blue-glass primitives and 33 white trim; four clear entry-glass primitives use blending. A UV/PBR atlas could change normal and roughness response while keeping the separate meshes; **it would not remove their draw submissions**. Any actual draw consolidation would have to join fixed geometry and preserve separate transparency, runtime-named entrance parts, local light/shadow attribution, localization and the distinct core-only treatment.

That joining route has already faced relevant negative gates. The [clinic imported-draw audit](clinic-imported-draw-audit-20261221.md) recorded a frame/glass runtime grouping that saved 96 Bakery-route draws but changed 1,446 clinic-window pixels, increased submitted primitives and was slower in both warm paired frame comparisons. Its opaque-only and 2 m spatial-cell variants also changed window pixels. Rebuilding the unmerged clinic from its Blender builder changed 32,178 pixels against the committed GLB, so re-export currently lacks a visually identical baseline. The [fully warm facade-trim repeat](facade-trim-batch-warm-repeat-amd-20261220.md) removed 40 draws yet was slower in both paired comparisons. Those candidates remain rejected; this audit did not repeat them.

An immutable-geometry UV bake could be investigated for **visual quality** with model-only and current-city day/night architectural checks, without a draw or FPS claim. A new performance candidate needs a reproducible geometry/normal baseline, no-op image stability, matched gameplay and graphics, and guarded fully warm A/B/B/A timing before promotion. Linux draw counters do not establish Windows performance.

**Result:** the clinic is a persistent draw owner in these views, but this audit establishes no safe FPS improvement, PBR upgrade or product change.
