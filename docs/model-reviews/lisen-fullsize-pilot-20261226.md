# Lisen full-size static study — 2026-12-26

This is an isolated source and runtime-asset study. It does not replace the active Lotten ferry, add a second sailing, or alter boarding code. The earlier shared-resource Lisen preview still uses Lotten's approximately 12.8 × 4.0 m hull. The new scratch mesh targets Lisen's published 18.98 m length, 6.88 m beam and 1.60 m draft.

## References

- [Ressel M/S Lisen](https://ressel.se/ms-lisen/) — published principal dimensions and passenger capacity.
- [Skärgårdsredarna M/S Lisen](https://skargardsredarna.se/fartyg/m-s-lisen/) — vessel particulars.
- [Sjöfartstidningen Lisen electric conversion](https://www.sjofartstidningen.se/passagerarsjoefart/lisen-blev-eldriven-efter-lang-vaentan/105694) — service history.
- The three Lisen/Lotten photographs supplied by the user in this conversation informed the white saloon, turquoise hull, open boarding decks, raised wheelhouse, rails and fenders. No photo texture was copied.

## Measured preview

Blender 5.3.1 produced an editable static hull/deck/wheelhouse GLB with four Bob 1.3.1 gate leaves. Reimport of the **delivered GLB** measures 18.97999954 × 6.88000011 m with 1.60000014 m below-deck draft. Nine mesh/material surfaces contain 12,068 base triangles. Pinned Godot NG `26443087b` imported and rendered the GLB on AMD OpenGL Compatibility at nine draw calls and 11,576 visible primitives; the empty control drew zero. Both 2.40 m end openings and the approximate 2.4 m central aisle are visibly clear in isolated gate views. A matched scratch refinement changed the hull's 8-point chamfered ends to 28-point curved shoulders and added three framed wheelhouse end panes. It added 432 triangles, retained nine draws and kept the exact external dimensions and openings.

This is visual and dimensional clearance only. There is no collision, gangway, gate hinge animation, character navigation, Axel/Alma boarding, second-vessel scheduling, or full-city frame-cost test. The boxy hull and simplified glazing/wheelhouse are below the requested 99/100 likeness target. A functional Lisen needs distinct, pivoting gates and the full physical boarding tests before any game integration. Linux draw counts do not establish Windows performance.
