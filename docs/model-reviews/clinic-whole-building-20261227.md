# Core clinic whole-building audit, current main 95cd0190

This is a read-only current-city review; no game source was changed. The [Community Centre for Health by Hoskins Architects](https://www.hoskinsarchitects.com/en/projects/healthcare/community-centre-for-health) is an independent full-building healthcare architecture reference: a welcoming clinic with a legible glazed front, public entrance and sheltered frontage. It is not the game's exact building. [Chalmers' Karlskrona Primary Care Centre concept](https://www.chalmers.se/api/media/?url=https%3A%2F%2Fcms.www.chalmers.se%2FMedia%2Fvnlpmym4%2Fgroup09.pdf%3F#page=1) provides Swedish context for a three-storey clinic integrated into an urban street. No private material was used or copied.

## Playable-city visual evidence

The game-view sheet pairs fixed day/night captures at 1280 × 800 on pinned Godot NG `26443087b`, AMD OpenGL Compatibility. Rows show core front near/far, rear near/far, side near/far, then a representative repeated clinic front/rear. The core clinic is at `(16, 0, -15)`. Its main frontage has a teal canopy, glass vestibule, canopy posts and mat, upper pale plaster and a regular cyan window grid. Rear service door and vents are visible. Close and ordinary street distances are covered.

![Core clinic and a western repeat at matched day and night viewpoints](../verification/clinic-whole-building-20261227.jpg)

The shell is a plain three-storey box with a shallow parapet, repetitive flush windows and little depth or articulation on the side/rear. At night, glazing is uniform blue and the canopy/sign is subdued rather than a welcoming lit entrance. The road crossing and sidewalk place the core clinic clearly in the playable city, although a tree masks part of the near front view. No obvious floating foundation or gross geometric intersection was visible in the reviewed poses.

## Repeated instances

Runtime inspection found **six** western repeats of the same delivered `vardcentral.glb` at `(-490,17)`, `(-448,17)`, `(-310,-24)`, `(-268,-24)`, `(-220,17)` and `(-178,17)` in X/Z, plus the core. The first, second, fifth and sixth face the reverse direction (`PI` rotation); the others match the core orientation. Each repeat has only two direct root children, while the core has 32 due to installed detail and scene additions. In the representative repeat, the base canopy/door remains, but the core-only soffit liner, formed post treatment, entrance mat and local lighting are absent. The repeated fronts are less finished and should not inherit the core score. Runtime inspection confirmed a registered building collision for all seven. On-foot samples 8.5, 9.5 and 10.5 m from the local centre toward each front passed on all seven; the 7.8 m sample was blocked at six repeats and clear at the core. This sampled result does not prove full door interaction or accessibility.

## Delivered material and geometry inventory

The current `environment/vardcentral.glb` JSON contains 288 mesh primitives, 56,376 indexed triangles, 13 materials and zero images. None of its materials specifies a normal or metallic-roughness texture. This is the raw delivered GLB: the core receives runtime material overrides and extra geometry, so these counts do not equal full core scene cost or visible frame draws. The repeated copies reuse the same resource but can contribute significant draw work if visible; no timed performance comparison was run.

## Provisional core-only six-axis rating

| Axis | Score | Evidence |
| --- | ---: | --- |
| Silhouette/proportions (S) | 65 | Clear three-storey clinic mass and entry, but almost rectangular on every side. |
| Modeled detail (D) | 55 | Core canopy, posts, mat, vestibule and service elements help; side/rear facade stays repetitive and shallow. |
| Color (C) | 60 | Pale walls and teal entry read as medical civic design; large areas lack variation. |
| Material response (M) | 40 | Uniform opaque blue windows and plaster dominate day/night; delivered GLB has no image-based normal/roughness maps. |
| Likeness to cited clinic class (L) | 50 | Height and sheltered glazed entrance fit the references broadly; their welcoming, articulated architecture is absent. No exact real-world original is claimed. |
| In-game integration (I) | 70 | Core sits at a city crossing with visible entrance, registered collision and mission use; tree occlusion and opaque doors limit experience. |

**Provisional core overall: 40/100** (lowest axis). Gap to the user's 99 target: 59. This is a conservative visual estimate, not measured similarity. The six repeats are not rated; they lack the core-only entrance treatment and need their own representative score.

## Verification and limits

- `tests/clinic_canopy.gd` passed on pinned Godot NG: posts meet landing/soffit and clear ribs.
- `tests/building_occlusion.gd` passed: all 30 imported/procedural occluders fit inside shells; 11 Stockholm homes remain covered.
- `tests/world_name_signs.gd` passed across seven locales.
- A separate read-only city probe confirmed seven clinic roots, their collision registration and the sampled front approach points above.

Seasonal/wet variants, interior routes, precise material response and moving frame cost remain unreviewed. Linux captures do not establish Windows performance.

## Clinic frontage sightline follow-up, current main `14c3f75a`

The single street tree at `(22, 0, -8)` is omitted from the clinic's right-hand frontage, with its tree index reserved to keep later species and rotations unchanged. This opens a view of the existing canopy, side glazing and entrance from both road approaches. The other street trees remain. The independent public healthcare references cited above still apply; no new model, material or light was added, and the provisional core-only 40/100 rating remains unchanged.

[Baseline day](../verification/clinic-front-tree-baseline-day-20261227.png), [updated day](../verification/clinic-front-tree-updated-day-20261227.png), [updated night](../verification/clinic-front-tree-updated-night-20261227.png), and [east approach](../verification/clinic-front-tree-east-day-20261227.png) are actual-city 1280 × 800 captures on pinned AMD Godot NG `26443087b`. A paused same-process A/B/A/B toggle of only `StreetTree_57` produced identical repeated counts: near day -8 draws/-113,760 primitives, near night -4/-56,880, east near day/night -8/-113,760; at the far pose only -1 draw/-2 primitives because the tree was culled. These are fixed-view draw-owner observations, not guarded frame-time or Windows FPS evidence.

The active candidate passed pinned `tests/clinic_canopy.gd`, `tests/building_occlusion.gd`, `tests/world_name_signs.gd` across seven locales, and `tests/street_addresses.gd` with fresh XDG paths. A city probe confirmed the remaining nearby tree names/locations were unchanged and the former trunk center at `(22,-8)` is walk-clear. The clinic's flat materials, opaque glazing, repeat instances and 99/100 target remain open.
