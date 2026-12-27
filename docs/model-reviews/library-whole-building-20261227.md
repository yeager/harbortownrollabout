# Core library whole-building audit, current main 3f8b22be

This bounded audit scores the core library in the playable city, with six western repeats shown separately. Independent architectural context comes from [Stockholm Public Library's own account of Gunnar Asplund's building](https://biblioteket.stockholm.se/about-the-stockholm-public-library-by-gunnar-asplund), particularly its brick shell and emphasized entrance portal, and [Kalmar County Museum's Kalmar City Library building drawings](https://kalmarlansmuseum.se/wp-content/uploads/2022/10/tullslattenabborrenlagupplost.pdf#page=101) for another Swedish public library's elevation and roof composition. Neither is asserted to be this fictional model's exact original. No external images were copied.

## Game-view evidence

The sheets use game-only captures on current main with pinned Godot NG `26443087b`, AMD OpenGL Compatibility at 1280 × 800. The core sheet pairs front, rear and side near/far views by day and night. The repeat sheet pairs the front and rear of one western copy in both periods. Six repeat placements exist, including both orientations; the sampled copy does not establish access for all six.

![Core library front, rear and side in paired near and far day and night city views](../verification/library-core-whole-building-20261227.jpg)

![Western library repeat front and rear in paired day and night city views](../verification/library-repeat-whole-building-20261227.jpg)

The core is a low red-brick library with a pitched green standing-seam roof, book displays behind tall front glazing, a labeled facade, shallow entry canopy, granite portal and side door with steps and rails. A book-shaped projecting sign and book return identify the library at the street; warm window glow and canopy lighting support night recognition. The front sits on a grass plot without a paved route from the sidewalk to its main door. The side has a second stair entry, but the rear is an almost entirely blank brick gable. The facade and roof composition is much simpler than the cited Swedish public-library examples; no exact-original likeness is claimed.

The six western copies share [`bibliotek.glb`](../../environment/bibliotek.glb) and the replaced granite stair flight, but [`main.gd`](../../scripts/main.gd) gives only the core the detailed portal, threshold grille, book return and projecting book sign. The sampled repeat's shop-like front windows remain readable as a library, yet its main door faces a grass patch with no obvious paved path. The six repeats are **unscored** pending separate entrance/access and rotated-placement reviews.

The delivered GLB contains 219 meshes, 222 primitives, 20 materials and no image textures, normal maps or metallic-roughness maps. Runtime brick, granite and glazing shaders add course variation, grain and night window emission to parts of the core; the brick shader's mortar normal relief is not enabled at the core's default recess parameter. A current-city traversal counted 248 runtime `MeshInstance3D` nodes at the core and 220 at each repeat. These are geometry/material counts, not frame-time results.

## Provisional core-only six-axis score

| Axis | Score | Basis |
| --- | ---: | --- |
| Silhouette/proportions (S) | 65 | Coherent low brick-and-pitched-roof mass; simple rear gable and modest civic presence. |
| Modeled detail (D) | 55 | Book displays, return, projecting sign, portal and side stair add close detail; rear has almost none. |
| Color (C) | 70 | Brick, green roof and warm reading-room light form a coherent palette. |
| Material response (M) | 50 | Procedural brick/granite/glazing treatment adds variation, but delivered GLB has no PBR image maps and broad planes remain simple. |
| Likeness to cited library class (L) | 60 | Clear public-library front and portal cues; whole-building facade and roof lack the references' articulation. |
| In-game integration (I) | 45 | Signs, return and side steps connect it to the city; the core main door lacks a paved approach and the rear has no public or service treatment. |

**Provisional core overall: 45/100** (lowest axis). The gap to the user's 99 target remains 54. This is a conservative visual judgment, not measured similarity to a real library.

## Pinned verification and limits

`tests/street_addresses.gd` passed on pinned Godot NG: 76 unique property addresses, a library plaque, a book return against the wall clear of that plaque, and a projecting book sign aligned with the wall and above the sidewalk. This test does not prove a continuous walkable route to the door or evaluate all repeat entrances. No active source or frame-rate change was made; Linux captures do not establish Windows performance.
