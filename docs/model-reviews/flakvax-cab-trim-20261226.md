# Flakväx cab fabric trim — 2026-12-26

## Reference and scope

The [Volvo FMX product guide](https://www.volvotrucks.com/content/dam/volvo-trucks/markets/master/home/trucks/brochure-gallery/Volvo-trucks-volvo-fmx-product-guide-brochure.pdf) shows a noticeably lighter cab ceiling than the dark dashboard and windshield framing. The in-game truck remains a generic Flakväx. No reference artwork, marks, or manufacturer name were copied into the game.

The roof headliner and rear cab fabric trim now use a lighter gray weave (`#9fa4a2`, roughness 0.96 instead of `#686c6c`, roughness 0.94). No geometry, placement, controls, or collision changed.

## Visual check

The AMD Linux pinned Godot NG build rendered matching day and night cockpit views before and after the edit. The day comparison makes the ceiling legible while the dashboard and forward view remain unchanged. Night was also inspected; the trim does not appear self illuminated. These 1280 × 360 previews are downscaled from the 3840 × 1080 captures:

![Previous cockpit](../verification/flakvax-cab-headliner-before-20261226.png)

![Updated cockpit](../verification/flakvax-cab-headliner-after-20261226.png)

## Verification and limits

- Isolated `Glazed cab` inventory: 214 mesh instances, 214 surfaces, 14,132 triangles in both versions. Each edited trim is one 156-triangle surface.
- `container_jobs`, `container_fixed_parts`, `container_clearance`, and `container_walking` scenarios passed.
- Whole-city draw counters varied with live traffic across launches, so they cannot establish a frame-rate change. No FPS improvement is claimed.
- The broader 6×2 cab shape, pillars, hoses, and remaining materials still need refinement. This material pass does not establish a 99/100 likeness score.
