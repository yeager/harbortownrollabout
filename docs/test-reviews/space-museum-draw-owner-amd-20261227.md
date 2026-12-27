# Rymdhamnen imported-model draw attribution — AMD Linux, 27 December 2026

An isolated `git archive` of authoritative game main `7069c677` ran pinned Godot NG `26443087b` on AMD OpenGL Compatibility at 1280 × 800. The paused game held front and interior cameras in day and night lighting. Only the imported `environment/rymdhamnen.glb` child of the `Rymdhamnen` site was hidden, then restored; procedural forecourt, walls and lights remained. The diagnostic script and run log are under `~/.cache/ht-space-draw-7069/`, outside the active source tree.

| View | Visible → hidden → restored draws | Net draws | Visible → hidden → restored primitives | Net primitives |
| --- | ---: | ---: | ---: | ---: |
| Front day | 1852 → 366 → 1852 | 1486 | 337872 → 228732 → 337872 | 109140 |
| Interior day | 1516 → 174 → 1516 | 1342 | 189998 → 77476 → 189998 | 112522 |
| Front night | 1167 → 242 → 1167 | 925 | 246888 → 180214 → 246888 | 66674 |
| Interior night | 777 → 98 → 777 | 679 | 93908 → 31214 → 93908 | 62694 |

Every restored PNG is pixel-identical to its visible partner (maximum RGB difference 0). Hidden images differ visibly and remove the hangar and orbiter, so hiding the GLB is not a production option. Front and interior day/night originals show the same flat exterior panels noted in the whole-building review; no new clipping defect was identified in these views. Draw and primitive changes are owner attribution, **not an FPS estimate**. Host load prevented a guarded frame-time comparison.

A read-only Blender 5.3.1 import inventory of the current GLB counted 908 mesh objects in 25 exact material-slot groups. A bounded candidate is to join only identical-material static parts that do not need separate animation, collision or visibility. The largest simple groups are 109 single-material `Hangar walls`, 48 `Graphite trim` and 34 `Polished museum floor` objects. These counts are potential submission reductions, not proven net draw savings; culling and material sorting could offset them. The 42 clerestory and 24 entrance glass objects should remain separate pending transparency and sorting review. A candidate must preserve mesh transforms, materials, normals and UVs, then pass close front/interior day/night image checks and a guarded paired FPS route. No GLB or game code changed here.

## Isolated whole-wall grouping trial

A scratch Blender 5.3.1 import joined the 109 identical-material opaque `Hangar walls` objects into one mesh without changing their aggregate 29,939 vertices or 20,148 triangles. The pinned engine imported the candidate. At the same four held views, control → candidate draws were 1,852 → 1,684 (front day), 1,516 → 1,367 (interior day), 1,167 → 1,060 (front night) and 777 → 700 (interior night). Primitives **rose** 337,872 → 346,756, 189,998 → 238,608, 246,888 → 250,132 and 93,908 → 147,576 respectively. Whole-wall bounds reduced culling, especially indoors. Pixel differences above 12 RGB occurred at 416, 36, 252 and 35 pixels in the four paired original/candidate PNGs. Candidate hide/restore itself remained stable. This broad grouping is rejected because visual parity failed and the reduced draws came with much more submitted geometry indoors; net frame-time impact was not measured under host load. The candidate GLB and scripts remain only under `~/.cache/ht-space-draw-7069/`; tracked GLB and runtime code were not changed.

## Isolated 10 m-cell wall grouping trial

A narrower scratch Blender candidate joined 30 small opaque `Hangar walls` pieces in eight local spatial cells of about 10 m, reducing mesh count by 22. Large pieces and translucent glazing stayed separate. Pinned Godot NG imported the GLB and rendered the same held front/interior day/night views:

| View | Control → candidate draws | Control → candidate primitives | Pixels with RGB delta >12 |
| --- | ---: | ---: | ---: |
| Front day | 1,852 → 1,820 | 337,872 → 339,648 | 71 |
| Interior day | 1,516 → 1,492 | 189,998 → 190,672 | 19 |
| Front night | 1,167 → 1,146 | 246,888 → 247,746 | 55 |
| Interior night | 777 → 763 | 93,908 → 94,420 | 22 |

Primitives rose in all four views, and nonzero image drift persisted (maximum channel deltas 144, 112, 74 and 119). Even this spatially limited join failed the culling and strict image-parity gates, so it remains rejected. No FPS timing was run under host load, and the tracked model and runtime were unchanged. Scratch candidate, Blender script and captures are under `~/.cache/ht-space-draw-7069/`.
