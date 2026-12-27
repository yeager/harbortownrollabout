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
