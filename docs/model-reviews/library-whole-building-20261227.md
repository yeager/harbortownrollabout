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

## Core sidewalk approach follow-up, current main `777e44e0`

The baseline review's grass gap to the core main door has a bounded correction in [`main.gd`](../../scripts/main.gd). A single solid 1.95 m wide paving wedge uses the existing sidewalk finish, runs from the north sidewalk at world z 6.70/y −0.02 to the modeled granite threshold at z 11.25/y 0.35, and has a matching convex collision body. Its top rises about 1:12.3 along the 4.55 m route. This describes player walking in the game; it is not a certified real-world accessibility assessment. The six western library copies are unchanged. The architectural references cited above remain the context for the civic entrance.

![Baseline and integrated core library front, sidewalk, side and threshold views by day and night](../verification/library-sidewalk-approach-20261227.jpg)

The sheet pairs an isolated exact-main baseline with integrated current-main game views at 1280 × 800 on pinned Godot NG `26443087b`, AMD OpenGL Compatibility. Near/far front and close sidewalk/side/threshold views show a continuous route without a visible grass gap or floating slab; the path avoids the book return, street signs and tree trunks in the sampled site. Its first 0.55 m lies over the sidewalk; the remaining wedge is clear of the main road, whose asphalt edge is at z 4.8.

On integrated current main, `tests/street_addresses.gd` and `tests/world_name_signs.gd` passed in separate fresh XDG homes. A focused scratch check verified continuous sampled `_foot_height` values, clear building/roadside walking checks through z 11.20, a raycast collision top within 0.001 m of the walking profile, and matching ramp/threshold height. Normal `_walk` input carried the player from sidewalk z 6.65 to the doorway limit z 11.2475 and back to the sidewalk without sticking. The modeled threshold spans z 11.175–11.525; a terrain-height drop just beyond its inner edge at z 11.526 is inside the blocking building volume and cannot be reached by normal walking. The route's lateral edges remain open and are not represented as a real-world accessible ramp.

A paused, fixed-camera same-process path hide/restore A/B/A/B probe measured **one additional draw and 12 primitives** at both front and oblique views; repeat A and B stages were stable. The close and distant day/night screenshots check appearance, but no guarded frame-time improvement or Windows performance result is claimed. The conservative **45/100 whole-building rating remains unchanged** because rear treatment, materials and six repeat approaches remain below the 99 target.

## First western repeat approach, current main `4d6474a8`

The western repeat at `(-400, -24)` had a grass gap between its street sidewalk and north-facing main door. The architectural references cited at the top of this review remain the context for an emphasized public entrance. This bounded follow-up gives **only this repeat** a 1.95 m wide, 9.65 m long paving wedge from sidewalk z `-7.60`/y `0.065` to the modeled entry z `-17.25`/y `0.35`. It reuses the sidewalk shader, casts no shadow, and has one matching convex collision body. The buried underside is below the west district ground to avoid z-fighting. This is a game walking route, not a certified real-world accessible ramp.

![First western library repeat, path hidden and shown at paired near and far day and night city views](../verification/library-west-repeat-approach-20261227.jpg)

The matched active-source views show the paving reaches the sidewalk and the door without crossing the adjacent tree or produce display. The imported canopy extends the repeat's broad walking AABB ahead of the actual door. A narrow outline notch at this one entrance lets the player reach its threshold while blocking the facade to either side and the building interior behind the entry. Normal `_walk` input traversed from sidewalk to z `-17.178` and back, with no sticking. Sampled ramp/sidewalk heights, nearby trunks, adjacent wall blocking and raycasts against the collider passed. On pinned Godot NG `26443087b`, `tests/street_addresses.gd` and `tests/world_name_signs.gd` passed in fresh XDG homes.

A paused same-process path hide/show in near/far day/night city views changed each pose by **+1 draw and +12 primitives**. This measures ownership at those poses, not frame time or Windows performance. The other five western library entrances remain unchanged and unscored; the core's provisional **45/100** whole-building rating is unchanged.

## Seven entrance paths, 28 December 2026

[Core before and after, then the six western entrances](../verification/library-paths-20261228.jpg). Daylight captures in the playable city use Linux Compatibility with llvmpipe, pinned Godot NG 26443087b and the same camera offset relative to each entrance. The first core view illustrates the winding defect. Previously the ramp could support a walker while its top disappeared from above.

The core and the western pilot now share a clockwise paving mesh builder with five new approaches. The four long paths span 9.65 m and the two short paths span 2.65 m. Each follows its own street-facing orientation. A narrow opening beneath the canopy lets the walker approach the closed door. Both adjacent wall sections remain blocked. Five additional wedges add 60 triangles and five static colliders. No FPS change was measured.

The public entrance is more legible against the lawn, consistent with the emphasis on the portal in the Stockholm reference above. Core integration rises provisionally from 45 to 55. The plain rear and lack of service access still limit it. Material response now sets the minimum at 50. The six western entrances share the fix but still lack several core details and are not scored as equivalent buildings.

The new library_approaches scenario checks top winding at all seven sites, nine physics rays and foot heights per western path, both flanking walls and the closed interior, and normal walking input to each western threshold and back. The walker stopped about 7 cm short of each threshold centre. The final verbose run exited cleanly after allowing startup callbacks to run. street_addresses passed with 76 addresses and world_name_signs passed in all seven locales. Night and winter checks of these revised paths remain open.

## Western library exteriors, 28 December 2026

[All seven entrances at night and with snow cover](../verification/library-winter-20261228.jpg). The two left columns pair the core and six western entrances. The right column compares original and revised fittings and lighting at the first western site by night, then in snow, followed by a path crop.

The existing Stockholm and Kalmar references above guide the emphasis on a legible public entrance. The six copies have a clear book display and distinctive copper silhouette, but their small flat canopy lacks the core's projecting sign, return and detailed portal. Their blank rear is visible in the earlier western survey. All six fronts now have warmer reading-room light and more legible staggered paving. Provisional western scores are 65 shape, 45 detail, 65 colour, 50 material, 50 design fidelity and 55 integration. Detail limits this group to 45. Rear evidence still comes from one representative site. The overlay models reduced snow retention on maintained paths. The screenshots use forced snow cover on ground materials and do not assess a live storm.

One shared glass finish serves 28 upper panes and one granite finish serves the seven buildings. Each address draws 75 matching seams, collars, anchors and brackets in seven batches. One unmatched anchor stays independent. The original source meshes remain available for walking bounds.

Godot NG 26443087b on Linux llvmpipe Compatibility, 900 × 720, paused, 30 m far plane. The camera looked at the western library at (-400, -24). The same process alternated original and revised rendering in ABBA BAAB order. Each sample settled for two frames and measured five. The comparison toggled the fittings, western glazing and entrance paving together.

| Condition | Draws before → after | Mean ms/frame | Median five-frame sample in ms/frame |
| --- | ---: | ---: | ---: |
| Night | 322 → 247 | 46.65 → 45.69 | 46.37 → 45.47 |
| Winter ground | 548 → 421 | 42.84 → 43.46 | 43.10 → 42.77 |

Night improved in this short run. Winter results were mixed. These are local software-rendered samples, with no hardware GPU, driving or Windows inference.

The extended library_approaches scenario passed shared mesh, material, lighting, paving and walking checks. street_addresses and world_name_signs passed in fresh profiles.

## Rear windows and street fittings

[Seven sites from top to bottom](../verification/library-bays-20261228.jpg). Columns show the former rear wall, revised rear in sunlight and at night, then the revised front in sunlight and at night. The rear camera is fixed relative to each building. Linux Godot NG 26443087b ran in Compatibility mode on llvmpipe.

The grouped openings in [Kalmar County Museum's library elevations, PDF page 101](https://kalmarlansmuseum.se/wp-content/uploads/2022/10/tullslattenabborrenlagupplost.pdf#page=101) informed three pairs of reading-room windows per rear wall. Each uses the existing side limestone, glazing and mullion profiles. The 18 side meshes and 18 new rear components render in nine batches per building. The new glass varies shades and night lighting. The upper front panes keep their existing reading-room glow.

All six western sites now have projecting signs and returns. Moving their addresses below the right sill keeps the slot visible from the street on both orientations. Core detail rises to 60 and integration to 60. Western detail rises to 55 and integration to 60. Both remain limited by flat materials and the western buildings still lack the main portal's articulation. The signs and returns add geometry. No frame rate change was measured.

### Individual objects

These provisional scores use the existing close-ups together with the site views. Each row in the scorecard uses the lowest axis.

- [Book return](library-return-20261219.md). The [close-up](../verification/library-return-20261219.png) shows a folded hood, lip, keyhole and fixings comparable with the Abax catalogue on page K26. The brass colour is distinct from the photographed stainless steel and has little brushed variation.
- [Projecting sign](library-book-sign-20261220.md). The [night view](../verification/library-book-sign-20261220.png) shows a readable book silhouette and supporting arm. The Sigo reference is for a double-sided sign. The custom book shape is a loose interpretation. Flat page lighting limits material depth.
- [Side steps](library-steps-20261219.md). The [side view](../verification/library-steps-20261219.png) matches the narrow black balusters, low return and square feet in the Lundgrens reference. The granite grain repeats and the handrail ends are simplified. Current walkthrough tests cover the main paths only.

The library_approaches scenario passed all seven window, plaque, return and sign checks and six western round trips. street_addresses and world_name_signs also passed.

## Seven portals

[Day and night entrance comparisons](../verification/library-portals.jpg). Each pair shows the original followed by the revision. Rows run from the core to western x coordinates −400, −358, −310, −268, −130 and −88. The emphasized stone surround follows the Stockholm reference above. The six western entrances gain jointed granite jambs, a projecting lintel, recessed reveals and a metal scraper grille at the top of the existing ramp. All fourteen door panes now follow the reading-room glow. Only the core uses local spotlights.

Seven shared meshes per site carry the surround, grille and fixed door details. Original hardware nodes remain on layer zero for bounds. The library approach test compares each door material and all 5,680 hardware triangles per site within 0.2 mm, checks the granite cap and rail heights, and exercises six western round trips.

Western detail rises from 55 to 60 and likeness from 50 to 55. The portal has a clearer silhouette at night. The flat glass and repeated book displays still limit material quality to 50. The view shows an emitted gradient with no interior parallax. All seven overall scores remain 50.

The initial double-sided trial on Linux Compatibility used Godot NG 26443087b with eight llvmpipe workers at 960 × 760 and a paused city. Each site settled for three frames before ten measured frames. Core draws changed from 1,288 to 1,182 by day and 435 to 340 at night. All western views saved 18–48 draws. Separate launches recorded higher mean frame times at the core (74.33 to 84.55 ms by day and 69.47 to 77.13 ms by night) and across the six western sites (42.61 to 46.38 and 47.40 to 51.58 ms).

To separate launch variation from geometry cost, the two orientations at x = −400 and −310 were retested in the same process, alternating the original doors and revised assembly in ABBA BAAB order. Each block settled for four frames before ten measured frames. The first version cost 2.82–4.73 ms more per frame. The final version culls the back faces on closed glass and door parts. The original metal and oak materials are copied before changing their culling mode. The shared reading-room shader also culls the back faces of the closed upper windows.

| Entrance | Original mean ms | Final mean ms | Draws |
|---|---:|---:|---:|
| −400 day | 37.16 | 36.85 | 312 → 270 |
| −310 day | 51.76 | 52.18 | 429 → 381 |
| −400 night | 44.97 | 44.80 | 276 → 234 |
| −310 night | 58.39 | 58.28 | 323 → 282 |

These comparisons toggle the door assembly and glass override. The upper glass keeps its final shader throughout. The result is close to neutral for the doors and does not establish a general frame rate gain.

[Oblique views of all seven façades](../verification/library-wide.jpg) confirm that the upper glazing remains visible by day and night. The western sites share the same six-axis scores. The two sites at z = 17 have darker daytime doors under the canopy, while the central tree partly screens the core. The first walkthrough shutdown retained a pavement footstep playback. Switching the test to the game's normal audio-draining exit preserved the result code and the verbose rerun passed without leaked resources.

## Book displays

[Before and after](../verification/library-books.jpg). The original is on the left. The [Hydestor school library case study](https://www.hydestor.co.nz/library-case-study-ruapotaka-school) provides a comparison for shelf-scale book displays. The existing library GLB and the shelf layout in tools/build_environment.py supply the actual dimensions and stock count. The new small sailboat illustrations are original.

The imported display repeated the same two rows in all four bays. The runtime replacement derives width, height and position from each shelf, preserving the narrow inner pair. Nine spine-out volumes and two face-out books occupy each shelf. Alternating the cover position, varying book heights and adding spine labels distinguish the rows. The artwork remains abstract so no new text needs translation.

The display itself scores 55/100. Shape 70 for fitted spines and separate page blocks on face-out books, detail 65 for labels and illustrations, colour 70 for varied cloth tones, material 55 for a single matte finish without paper or binding texture, likeness 60 for the simplified shelf arrangement, and in-game 65 for the readable silhouettes. The same collection appears at every address.

The shared runtime mesh uses 1,712 triangles and one surface per library, down from 15,904 and four. The GLB on disk is unchanged. The approach test checks shelf contact, glazing clearance and non-overlap for 616 books across seven sites.

An isolated Linux Godot NG 26443087b Compatibility run with eight llvmpipe workers at 960 × 760 alternated the original and revised versions in ABBA BAAB order. Four settling frames preceded twelve measured frames per block.

| View | Draws | Mean ms original → revised | Median block ms original → revised |
|---|---:|---:|---:|
| Outer shelf | 64 → 61 | 17.20 → 16.14 | 17.21 → 16.15 |
| Inner shelf | 127 → 124 | 24.09 → 23.31 | 24.10 → 23.29 |
| Whole frontage, dim light | 145 → 142 | 11.82 → 11.59 | 11.72 → 11.46 |
| Outer shelf, dim light | 73 → 70 | 19.10 → 18.27 | 18.96 → 18.32 |

These views took about 2–6% less time per frame. Gameplay and Windows performance remain unmeasured.

[Day and night city views](../verification/library-book-sites.jpg) show the left outer bay in the same site order as the portals. Labels and separate silhouettes remain visible in both orientations. The blue night tint reduces cover contrast, and the same arrangement repeats between sites. The whole-building material score remains 50.

## Copper roof

[Original at left and revised at right](../verification/library-copper.jpg). The original close view shows an unwanted check pattern across the copper. [Nordic Green](https://www.robametals.com/nl/producten/koper/nordic-green/) provided the patina colour reference. The simulated weathering varies the tone, roughness and metallic response between 860 mm panels and toward the eaves. Real oxidation is less regular. The ridge and slopes share one runtime mesh per library. Each raised seam keeps its original dimensions and placement with a square edge in place of a tiny bevel. The 30 folds drop from 5,640 triangles to 360.

The first shader trial with additional edge and runoff calculations took 40.52 ms versus 37.65 ms in the close view. A simpler finish alone still cost 40.24 versus 38.50 ms. Simplifying the raised seams recovered the cost. The final version retains narrow shading along the folds for contrast.

The original and final exterior scripts alternated in ABBA BAAB order on the same isolated building with four settling and twelve timed frames per block. Linux Godot NG 26443087b Compatibility at 960 × 760 used eight llvmpipe workers.

| View | Draws | Mean ms original → revised | Median block ms original → revised |
|---|---:|---:|---:|
| Roof overview | 142 → 140 | 14.83 → 13.79 | 14.83 → 13.86 |
| Close slope | 140 → 138 | 46.21 → 45.68 | 47.28 → 45.68 |
| Street, dim light | 142 → 140 | 9.19 → 7.98 | 8.08 → 7.50 |
| Opposite slope, dim light | 142 → 140 | 15.56 → 14.93 | 15.50 → 14.75 |

Mean frame time fell by 1–13% in these samples. The street mean is sensitive to slower baseline blocks. Neither citywide nor Windows performance was measured.

[Day and night city views](../verification/library-copper-city.jpg) follow the same site order as the portals. The core and the two rotated western roofs look very pale in direct sun. The seams are clearer at night. With the new copper and display work, the material axis rises from 50 to 55 across all seven sites. Uniform patina, flat glazing and repeated displays limit the result. The approach test compares the joined slopes and ridge against the original triangle positions within 0.25 mm, verifies all thirty seam bounds per roof and exercises six western round trips. Building occlusion also passed.

## West approach draw groups

On 521b7710, freeze the pinned Linux Compatibility Supercar drive at frame 120 with a warm Mesa cache. Repeat the bakery chimney diagnostic for visible library descendants within 160 m. Classify names by the first matching substring in the table order, hide one group by layer, restore it and compare stable counts. Two western buildings contributed. All groups restored to 4,499 draws and 653,107 primitives. These counters include multiple passes.

| Group | Draws removed | Primitives removed |
|---|---:|---:|
| Brick | 4 | 204 |
| Copper including roof sheets and grouped fittings | 30 | 2,728 |
| Window including side and rear bays | 22 | 1,732 |
| Glazing | 32 | 1,320 |
| Display | 26 | 4,912 |
| Granite | 18 | 1,624 |
| Downpipe | 1 | 10 |
| Door | 8 | 368 |
| Other including generated portal meshes | 100 | 16,620 |

Unmodified twelve-frame blocks varied from 91 to 151 ms. Do not rank changes by these timings. The seven generated portal assemblies per building contain 5,992 triangles including the grille and fittings, though only a subset may be submitted. Profile them independently before simplifying.

### Rejected masonry trials

The core applies a material override. The other six buildings inherit the same shader through surface overrides from tools/model_surface_import.gd. Clearing the material override therefore retains brick courses. The library approach test now checks the active material and shader on both wall and gable at all seven sites.

[Shared colour and 1 mm mortar trial, existing left and trial right for each light condition](../verification/library-mortar-trial.jpg). Rows follow the core then western x coordinates −400, −358, −310, −268, −130 and −88. Direct sun made the western walls pale. At −400 median block means changed from 47.82 to 51.35 ms by day and 57.78 to 57.37 at night. At −310 they changed from 71.98 to 73.50 and 55.33 to 64.21. Keep the existing colour and joints.

A second trial guarded the normal gradient with a uniform nonzero mortar depth condition. ABBA BAAB on the same paused views with four settling and ten measured frames per block gave 51.26 to 48.90 and 47.04 to 47.02 ms at −400, 52.56 to 52.56 and 57.01 to 57.65 at −310. Across fourteen views no more than two RGB pixels differed per view. A shadowed isolated view could not distinguish recessed and flat joints. With direct lighting and three ABBA cycles of twelve measured frames, flat walls at 3 and 26 m went from 36.64 to 39.02 and 5.35 to 5.98 ms. The 3 mm relief control at 3 m went from 32.81 to 33.47 ms and matched in RGB. Reject the extra branch. All timings used llvmpipe at 960 × 760.

### Door hardware at distance

Godot NG 26443087b on Linux llvmpipe Compatibility, daylight. Hide one group at a time and restore it. Count pixels with any RGB channel change. The driving column covers two libraries at frame 120 on the 150-frame west clinic drive with vehicle 45, 130 m view, fixed paint and adaptive graphics off at 960 × 600. The walking column gives the range over all seven entrances at 960 × 760 with a 52° camera at local (1.05, 1.8, 10.45) facing (0, 1.52, 6.45). All 49 walking comparisons restored exactly.

| Group | Triangles per entrance | Driving pixels | Walking pixels |
|---|---:|---:|---:|
| Insert | 12 | 0 | 41–966 |
| Reveals | 24 | 0 | 3,311–3,398 |
| Scraper rails | 132 | 2 | 4,608–5,277 |
| Granite | 144 | 20 | 34,789–44,030 |
| Pulls, supports and kick plates | 1,600 | 3 | 10,644–15,678 |
| Mounting plates and fasteners | 1,824 | 0 | 26–56 |
| Leaves, crossbars and beads | 2,256 | 22 | 51,465–56,319 |

Use the same 48 m range and 4 m margin as the library sign for mounting plates and fasteners only. Keep the two inexpensive trim groups intact. Switching the range on, off and back on preserved RGB, draw and primitive counts at every walking viewpoint. The approach test checks the range alongside the existing material and vertex comparisons.

At the driving checkpoint the range reduced draws from 4,499 to 4,497 and submitted primitives from 653,107 to 649,459. The independent baseline and revised PNGs matched byte for byte. Twelve-frame block means with the range enabled, disabled and enabled again were 170.68, 182.09 and 178.82 ms. The spread is too large to infer a gameplay FPS improvement.

## Cloth bindings and paper

[Isolated comparison, original left](../verification/library-bindings.jpg) and [seven city sites, day left and midnight right](../verification/library-binding-sites.jpg). The [Hydestor school library display](https://www.hydestor.co.nz/library-case-study-ruapotaka-school) informed the alternating covers and spines. [Rebound Photo Poems](https://phmuseum.com/submissions/rebound-photo-poems) informed the contrast between the book cloth and paper. No reference artwork was added.

The material uses the existing weave tile at a consistent physical scale across the different spine widths. A darker shoulder and foot give the bindings depth. Exposed paper sits inside the cover outline on top. The shader assigns separate roughness values to the printed details, cloth and paper within one surface. The two UV streams add vertex data. The inset is a shading effect, and the spines remain rectangular. The collection still repeats across the seven libraries. Revised assessment S70 D65 C70 M60 L60 I65, minimum 60, up from 55 for the previous uniform matte material. This score covers the displays only.

Removing 88 bases hidden by shelves and 16 faces inside the covers saves 208 triangles per display, from 1,712 to 1,504. All four shaded views matched pixel for pixel with those faces present and removed. The approach scenario checked the shared material, 72 exposed tops and 16 page blocks per library, glazing clearance, shelf contact and non-overlap across 616 volumes.

Linux Godot NG 26443087b Compatibility, llvmpipe with eight workers at 960 × 760. The same isolated views used ABBA BAAB with four settling and twelve measured frames per block. A is the previous single matte surface, B includes the shader and geometry reduction.

| View | Draws both | Mean ms A → B | Median block ms A → B |
|---|---:|---:|---:|
| Close | 59 | 29.13 → 28.29 | 29.51 → 28.89 |
| Oblique | 122 | 42.98 → 41.84 | 44.21 → 41.26 |
| Distant dim | 140 | 22.41 → 21.32 | 22.48 → 21.15 |
| Close dim | 68 | 31.30 → 31.87 | 30.67 → 31.65 |

The dim close-up was slower. These isolated results do not establish city FPS or Windows performance.

## Book backs

Base 60a2164a. The four opaque display recesses close the view from behind the books. Retain all visible page blocks, cloth and illustrations and omit the rear quad on each of the 88 bindings and 16 inset paper blocks. The shared display drops from 1,504 to 1,296 triangles, saving 208 per library at full detail. This is a geometry change only. The visual assessment above stands.

Two trial index sets at native LOD edge length .05 were discarded. Removing prints as well as paper blocks saved 800 triangles but removed visible labels. Keeping the prints and dropping inset paper saved 336 triangles. That version matched 12 initial views, then changed 81 pixels by over 12 channel levels in one steep view. Neither index set ships.

The retained version matched every RGB pixel in 24 isolated daylight pairs at offsets 2, 7, 14, 22, 36 and 55 m along two view vectors with model detail thresholds 1 and 4. [City checks at seven libraries](../verification/library-book-backs.jpg) compare front, elevated oblique and rear views. All 21 pairs matched at 960 × 760. Primitive counts fell by 208–624 per frame including extra passes. Foliage partly obscures the first location. The approach scenario checks backing coverage, shelf fit, face direction and the new index counts across 616 volumes.

Pinned Linux Godot NG 26443087b on llvmpipe Compatibility. All 244 GLB cache records matched between projects. Repeating the four isolated timing views above in ABBA BAAB order gave these median block times, in ms.

| View | Original | Revised |
|---|---:|---:|
| Close | 28.68 | 30.66 |
| Oblique | 38.64 | 38.01 |
| Distant dim | 22.37 | 22.01 |
| Close dim | 27.37 | 30.54 |

All four timed captures matched byte for byte with unchanged draws and 208 fewer primitives each. Both close views timed slower. The smaller mesh is retained for its verified geometry reduction. These timings do not establish an FPS improvement.

## Rejected shelf batching

At c14c0110, hiding the library 47 m from the rear Venue camera removed 148 draws. This separate test changes only display shelves at the seven libraries. The imported meshes have two widths with four identical copies apiece. The trial reused those two meshes, their existing distance levels and all eight transforms in two shared MultiMeshes. It left the original nodes on layer zero for walking bounds and fitting the books. A duplicate of the original oak material culled back faces on the solid shelves without changing the door finish.

The first trial retained two-sided oak. It saved draws but three of the six isolated camera positions ran slower. In the final trial the camera alternated between the original and the grouped, backface-culled shelves in ABBA BAAB order. Each block settled for four frames before timing twelve. The table gives median block times on pinned Godot NG 26443087b with Linux llvmpipe Compatibility and a 960 × 760 viewport. [Matched crops](../verification/library-shelves.jpg) show the original on the left.

| Camera | Original draws | Revised draws | Original ms | Revised ms | Changed pixels |
| --- | ---: | ---: | ---: | ---: | ---: |
| Outer shelf | 59 | 58 | 32.19 | 31.42 | 0 |
| Inner shelf | 122 | 116 | 42.92 | 43.17 | 0 |
| Whole front, dim | 140 | 134 | 20.23 | 20.35 | 0 |
| Outer shelf, dim | 68 | 66 | 32.91 | 33.53 | 1 |
| 30 m | 140 | 134 | 5.85 | 6.55 | 0 |
| Oblique 54 m | 140 | 134 | 4.74 | 4.97 | 4 |

[City pairs](../verification/library-shelves-city.jpg) switch all 56 original shelves against the 14 new groups. At the seven library approaches the draw savings were 16, 12, 14, 12, 16, 12 and 14. Between 1 and 75 pixels changed per image, mostly along thin shelf edges. The first shot is obstructed by a tree. The additional close view of that library saved 11 draws, with 49 pixels changing by at most three levels per channel. From behind Venue the same switch reduced 693 draws to 687 and 177,366 primitives to 176,946 with identical RGB output.

The library approaches scenario passed both headless and graphically. The graphical run also matched all 56 instance transforms and meshes against the original shelves. Five of six isolated views had higher median frame times in the final run. Several differences were small relative to block variation, and the draw savings did not yield a consistent timing improvement. Reject both variants and retain the original shelves and visual scores. This is Linux software rendering only. Revisit only with new evidence such as a GPU profile showing a submission bottleneck.

## Reading room blinds

The four upper panes now share a single front surface per library. The [Draper roller shade photographs](https://www.draperinc.com/windowshades/productdetail/11/clutchoperated-flexshade) informed the restrained fabric colour and narrow bottom rail. The two drops and light transmission are original approximations. The outer bays have longer blinds. The frame hides the former bevels and backs. Door glazing keeps its unfiltered gradient.

[Original left and revised right](../verification/library-blinds.jpg) and [all seven buildings by day and night](../verification/library-blinds-sites.jpg) show the same material in both street orientations. The fabric and rail break up the flat glass and filter the warm evening light. Material scores rise from 55 to 60 on both rows. The core reaches 60 overall. The western sites remain at 55 because the repeated elevation and furnishings still limit likeness. The strips have no real interior depth.

Pinned Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 960 × 760. The original source nodes retain their walking bounds. The active geometry falls from 752 to 40 triangles per building. Paused street comparisons alternated original and revised glass in ABBA BAAB order with four settling frames and ten measured frames per block. Other tests ran on separate CPU sets during part of this comparison.

| Camera | Draw calls before → after | Median ms before → after |
| --- | --- | --- |
| Close at x = −400, day | 191 → 188 | 108.82 → 96.41 |
| Street at x = −310, day | 418 → 412 | 100.33 → 118.48 |
| Close at x = −400, night | 132 → 130 | 102.93 → 110.48 |
| Street at x = −310, night | 285 → 280 | 104.83 → 103.94 |

The isolated glass test first reached the 60 FPS cap. Uncapped 40-frame blocks gave mixed results. Longer uncapped runs used eight settling and 150 measured frames per block in ABBA BAAB order and then reversed both the camera sequence and the variant order. Values below are medians of four block averages in milliseconds.

| Isolated glass | First order | Reverse |
| --- | --- | --- |
| Close pair | 2.89 → 2.79 | 3.14 → 2.40 |
| Street | 2.23 → 1.93 | 2.99 → 2.77 |
| Oblique | 1.76 → 1.45 | 2.65 → 2.33 |
| Distant | 1.08 → 1.26 | 1.46 → 1.52 |

The single draw helped three isolated views in both longer runs. The distant view regressed in both. The city timings do not establish an overall FPS improvement or predict Windows performance. The library approach test passed headless and graphically, including plane bounds, six western routes and clinic checks. Equipment warmup passed in a Compatibility window.

## Projecting stone sills

The [exterior stone sill photograph](https://www.kompositprofi.de/fensterbank-aussen-flach-blaustein-grob-geschliffe.html) shows a projecting lip and ends that extend beyond the opening. The game retains the pale limestone colour and the grouped rear windows from the Kalmar elevation study above. The dimensions are original. Each sill projects 85 mm past the jambs, extends 35 mm on either side and drops 22 mm towards the street. The paired rear sills leave a 50 mm gap.

The previous three solid bevelled blocks totalled 564 source triangles per opening. The two jambs, lintel and sloping sill use 48 triangles. The glazing and mullion add 24. Across twelve windows per library this reduces the full-detail count from 6,768 to 864 triangles, with the same nine MultiMesh groups. The old nodes still supply walking bounds. The pane shader still uses each instance's world location to vary shading and night light. This is separate from the front reading room blinds.

[Original left and revised right](../verification/library-sills.jpg). The rows show six western sites in order of increasing world X, from −400 to −88. The projecting edge gives the frames a visible shadow and a sill below the glass. The buildings still repeat the same window arrangement. Keep the western likeness score at 55.

### Comparison

Godot NG 26443087b on Linux Compatibility, Mesa llvmpipe with eight workers, 960 × 760, 52° field of view and 30 m far plane. The paused city swaps all seven buildings between the original and revised window groups. The separate window-only test renders one set of twelve openings without the brick shell, so far-side windows can also be visible. Each view warmed for six frames. Each block settled for four frames before timing eight city frames or eighty isolated frames. The table shows medians of four block averages per variant in ABBA BAAB order. The second isolated run reversed both camera and variant order. City draws use the last frame in each block. CPU load varied during comparisons.

The table reports the completed first pass. Memory pressure was high during overlapping tests. The fourth city view was partly obstructed and one block exceeded one second per frame. Exclude that city comparison from interpretation. The pictures show a second pass with the fourth camera moved from (−4, 4.7, −20) to (−2, 4.7, −15) in library space. That pass captured all six pairs but stopped during the final timing sequence under heavy system load. No second-pass timings are included.

| Camera | City draws | City ms | Isolated ms | Reverse ms |
| --- | --- | --- | --- | --- |
| Rear pair | 749 → 749 | 117.51 → 116.56 | 13.23 → 9.37 | 13.49 → 9.90 |
| West | 176 → 176 | 72.13 → 72.27 | 15.49 → 10.86 | 13.57 → 7.64 |
| East | 205 → 205 | 77.04 → 67.56 | 20.12 → 11.37 | 23.51 → 17.24 |
| Distant | 317 → 317 | 121.63 → 62.74 | 8.13 → 5.33 | 13.38 → 10.07 |
| Night rear | 117 → 117 | 136.42 → 137.62 | 14.86 → 8.05 | 19.05 → 13.12 |
| Night east | 108 → 108 | 182.56 → 186.18 | 9.94 → 5.52 | 18.18 → 11.85 |

The isolated medians were lower for all six views in both orders. Of the five unobstructed city views, two improved and three slowed. These Linux software-rendered samples do not demonstrate an overall FPS gain or predict Windows performance.

The library approaches scenario passed in both headless and graphical modes, including the six western walking routes, clinic checks and geometry counts. The graphical run also checked outward orientation at all 84 windows. The headless dummy renderer returns identity instance transforms and cannot verify that check.

## Western branch fronts

The six addresses used to repeat the same masonry and four lowered shades. The two ochre branches draw on the yellow brick cladding of [Cobe's Tingbjerg Library](https://cobe.dk/projects/tingbjerg-library). The remaining four use fired red, brown and umber variations on the brick library references above. The colours and shade positions are original choices. The warm ochre at −400 and buff at −88 needed a dark outline around the translated name in sun. The other four retain the original white lettering.

Unlike the earlier shared colour and mortar trial, this keeps flat joints and sets clay and mortar together for each site. Each gable matches its wall. The six reading rooms use the six ways of raising two of four roller blinds, with different fabric drops for the other two. Raised blinds leave one glass quad per opening. The upper glass falls from 40 to 24 triangles per branch. This trades the shared mesh for six small address-specific meshes and six masonry materials. Each still uses one glass surface. Doors, signs' translation keys, paths, roof and the core library's palette and shade positions are unchanged.

[Six western branches](../verification/library-branch-fronts.jpg) in increasing world X. Each row shows the previous and revised fronts by day, followed by the same comparison at night.

The branch fronts now differ in both daylight and silhouette of the lit openings after dark. With the new sills and these variations, the western group reaches the core library’s provisional 60 for design fidelity and 70 for colour. The repeated footprint, central portal and shelf arrangement still limit resemblance. The six-axis minimum is **60/100**.

### Paused city measurements

Linux Godot NG 26443087b Compatibility on eight llvmpipe workers at 960 × 760, 52° field of view and 31 m far plane. The original upper glass and imported brick shader alternate with the revised materials and panes in ABBA BAAB order. Each camera warmed for six frames. Four blocks per variant each settled for three frames and measured five. Values are median block means in milliseconds and median draw counts on the last frame of each block. The two pale addresses were measured again with the sign outline. Only the final pairs for those addresses appear below.

| Branch X | Day draws | Day ms | Night draws | Night ms |
| --- | --- | --- | --- | --- |
| -400 | 317 → 318 | 81.56 → 79.06 | 203 → 204 | 83.88 → 84.29 |
| -358 | 274 → 274 | 169.54 → 189.41 | 186 → 186 | 158.53 → 184.21 |
| -310 | 421 → 421 | 191.72 → 195.55 | 285 → 285 | 173.73 → 181.46 |
| -268 | 462 → 462 | 204.39 → 199.08 | 332 → 332 | 196.18 → 193.12 |
| -130 | 2183 → 2183 | 214.33 → 205.62 | 1005 → 1005 | 190.16 → 204.03 |
| -88 | 262 → 263 | 86.90 → 82.16 | 170 → 171 | 62.45 → 53.97 |

The outline adds one draw per visible pale sign. Draw counts elsewhere were unchanged. Six of twelve median frame times improved, with considerable differences in background CPU load between runs. This does not demonstrate a general speedup or predict Windows performance. The second comparison shell returned 143, but all 32 timed blocks and eight captures were recorded with no script error. Treat it as visual and timing evidence only.

The library approaches scenario passed separately in headless and graphical modes. It checks all six western clay colours and blind patterns, pane bounds and triangle counts, the two outlined signs, navigation and both street orientations. The world sign scenario passed all seven locales. The reference comparison also matched all core upper glass triangle positions.
