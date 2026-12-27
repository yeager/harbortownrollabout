# Core bakery whole-building audit, current main 15638d35

This is a bounded visual review of the playable city, not a model change or frame-rate claim. Independent architectural context: [Kjellgren Kaminsky Architecture's Flying Carpet cafe pavilion in Örebro](https://www.archdaily.com/63401/flying-carpet-kjellgren-kaminsky-architecture) for a Swedish street cafe's all-around facade and sheltered public entrance, and [Studio 2Pi's KOSMOS Bakery & Coffee](https://www.archdaily.com/989587/kosmos-bakery-and-coffee-studio-2pi-architecture) for a bakery's street threshold and complete outer shell. Neither is asserted to be the original of this fictional bakery. No reference images were copied.

## Game-view evidence

The sheets use game-only captures from current main with pinned Godot NG `26443087b`, AMD OpenGL Compatibility at 1280 × 800. The core sheet pairs front, rear and unobstructed right side at near and far distances by day and night. A first left-side camera was obstructed by a neighboring roof, so the unobstructed right side was used instead. The repeat sheet pairs the front and rear of one western copy at day and night. It does not establish access for all seven copies, including those rotated 180°.

![Core bakery front, rear and side in paired near and far day and night city views](../verification/bakery-core-whole-building-20261227.jpg)

![Western bakery repeat front and rear in paired day and night city views](../verification/bakery-repeat-whole-building-20261227.jpg)

The core is a two-storey red timber bakery with a pitched standing-seam roof, white trim, large bread-display windows, a striped awning, cup sign, threshold and entry light. Its shop purpose reads from the street in both periods. The rear and right side are almost entirely blank red boards, without service openings or shop cues. The roof and facade materials look broad and simple outside the detailed front. The close front also shows the upper sign lettering crossing the fascia/window line; its placement merits a focused correction and a new view check.

The seven western placements share [`bageri.glb`](../../environment/bageri.glb) but do not receive the core-only cup sign, threshold assembly, scraper grate, facade flashing or entry light in [`main.gd`](../../scripts/main.gd). The sampled western copy opens toward grass with no dedicated paved approach, while the core faces a sidewalk. Its front still communicates bakery through the display windows and awning. The repeats remain **unscored** pending separate entrance/access and rotated-placement reviews.

The delivered GLB contains 161 meshes, 169 primitives and 28 materials, with no image textures, normal maps or metallic-roughness maps. A current-city traversal counted 221 runtime `MeshInstance3D` nodes at the core and 161 at each of seven repeats. These counts do not measure frame time or prove a performance opportunity.

## Provisional core-only six-axis score

| Axis | Score | Basis |
| --- | ---: | --- |
| Silhouette/proportions (S) | 70 | Legible red pitched-roof shop mass and awning, but simple box-like side and rear. |
| Modeled detail (D) | 50 | Cup, shop windows and built entrance add front detail; the rear and side have little articulation. |
| Color (C) | 70 | Red, cream, burgundy and warm shop colors form a coherent bakery identity. |
| Material response (M) | 40 | Delivered GLB has no image, normal or metallic-roughness maps; broad rear/side/roof surfaces read flat in day and night views. |
| Likeness to cited bakery/cafe class (L) | 55 | Street-facing display and sheltered entry fit the class, but the building lacks the cited references' complete facade treatment. No exact original is claimed. |
| In-game integration (I) | 60 | Core entrance meets sidewalk and supports the flour-delivery mission; sign alignment and blank service sides limit polish. |

**Provisional core overall: 40/100** (lowest axis). The gap to the user's 99 target remains 59. This is a conservative visual judgment, not measured similarity to a real bakery.

## Pinned verification and limits

`tests/delivery_receipt_layout.gd` passed on pinned Godot NG: core facade windows clear the entry, the glazed door meets its threshold, the flour receipt persists, and the receipt opens in all seven locales. It does not validate repeated bakery pedestrian approaches. No source was changed, no paired FPS measurement was made, and Linux captures do not establish Windows performance.
