# Core bakery whole-building audit, current main 15638d35

This is a bounded visual review of the playable city, not a model change or frame-rate claim. Independent architectural context: [Kjellgren Kaminsky Architecture's Flying Carpet cafe pavilion in Örebro](https://www.archdaily.com/63401/flying-carpet-kjellgren-kaminsky-architecture) for a Swedish street cafe's all-around facade and sheltered public entrance, and [Studio 2Pi's KOSMOS Bakery & Coffee](https://www.archdaily.com/989587/kosmos-bakery-and-coffee-studio-2pi-architecture) for a bakery's street threshold and complete outer shell. Neither is asserted to be the original of this fictional bakery. No reference images were copied.

## Game-view evidence

The sheets use game-only captures from current main with pinned Godot NG `26443087b`, AMD OpenGL Compatibility at 1280 × 800. The core sheet pairs front, rear and unobstructed right side at near and far distances by day and night. A first left-side camera was obstructed by a neighboring roof, so the unobstructed right side was used instead. The repeat sheet pairs the front and rear of one western copy at day and night. It does not establish access for all seven copies, including those rotated 180°.

![Core bakery front, rear and side in paired near and far day and night city views](../verification/bakery-core-whole-building-20261227.jpg)

![Western bakery repeat front and rear in paired day and night city views](../verification/bakery-repeat-whole-building-20261227.jpg)

The core is a two-storey red timber bakery with a pitched standing-seam roof, white trim, large bread-display windows, a striped awning, cup sign, threshold and entry light. Its shop purpose reads from the street in both periods. The rear and right side are almost entirely blank red boards, without service openings or shop cues. The roof and facade materials look broad and simple outside the detailed front. The close front also shows the upper sign lettering crossing the fascia/window line; its placement merits a focused correction and a new view check.

The seven western placements share [`bageri.glb`](../../environment/bageri.glb) but do not receive the core-only cup sign, threshold assembly, scraper grate, facade flashing or entry light in [`main.gd`](../../scripts/main.gd). The sampled western copy opens toward grass with no dedicated paved approach, while the core faces a sidewalk. Its front still communicates bakery through the display windows and awning. The initial review left these copies unscored. See the eight-site review below.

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

## Fascia sign alignment follow-up, current main `36e71994`

The baseline review's sign overlap has a narrow correction in [`main.gd`](../../scripts/main.gd): the existing localized `Label3D` uses the imported `Bakery signboard` bounds. The core text occupies the clear right half because the coffee-cup support projects in front of the left/center fascia. Western repeats have no cup support, so their text centers on the board. The delivered [`bageri.glb`](../../environment/bageri.glb) sign face was inspected before placement; no mesh, material or light was added. The same independent bakery/cafe architectural references cited above apply to this storefront detail.

![Baseline and integrated core and western-repeat bakery fascia signs at matched near/far day/night city poses](../verification/bakery-sign-layout-20261227.jpg)

The sheet pairs an isolated exact-main `7069c677` baseline with the integrated `36e71994` city at 1280 × 800, pinned Godot NG `26443087b`, AMD OpenGL Compatibility. The core lettering clears the cup arm in the sampled near/far day/night views, while the repeat's lettering is centered and readable. Both `tests/world_name_signs.gd` and `tests/delivery_receipt_layout.gd` pass on the integrated current main in separate fresh XDG homes; the former verifies fitted signs in all seven locales, and the latter verifies all 21 receipt layouts, seven languages and bakery entry geometry. The scratch candidate also passed those gates before integration.

A paused, fixed-camera same-process core sign A/B/A/B toggle submitted **2,860 draws and 1,081,487 primitives in every stage**. Baseline stages were pixel-identical to each other, as were candidate stages; the 1,827 changed pixels lay only in the sign region (x 380–658, y 323–359). This supports zero added draws at that sampled pose, not a frame-time or Windows FPS improvement. The conservative **40/100 whole-building rating remains unchanged**: material response, rear/side treatment and repeat access still need work toward the 99 target.

## Eight entrance approaches

The earlier core review overstated pavement continuity. Closer inspection showed a 77 cm strip of lawn between the main sidewalk and the scraper surround. It now has a flush paved connection. The seven western doors started 30 cm above the building origin, with no attached threshold. Their new 2 m wide paved paths meet the adjacent sidewalk and door at local height 0.065 m. The stone bases now reach through the lawn while retaining the original top course. The [smooth grey paving reference](https://molnsatra.se/produkt/632-markplatta_villa_slat_fasad_gra_50) informed the surface choice. The paths share the game's sidewalk material.

Both orientations use the same local plaque attachment between door and display window. The back of each plate meets the projecting cladding within 1 mm. On the western copies, the walking boundary follows the handle under the awning. Vehicle obstacle bounds retain the existing canopy clearance.

[The access scenario](../../tests/bakery_access.gd) checks 51 steps along three lines per western entrance, the blocked handle and display side of the facade, the foundations, all eight plaques and 12 positions across the core connection. Pinned Godot NG 26443087b on Linux with fresh profiles. The captures use software OpenGL, a 45 m camera far plane and two lighting states. The first and third rows start with the main bakery. The western sites follow in the same order in both sets. No broad performance claim follows.

![Eight bakery approaches at noon and midnight](../verification/bakery-access-20261227.jpg)

The western entrances remain visually repetitive. Upper-floor and display glazing look flat after dark. These entrance checks do not establish whole-building quality or interior access.
The bakery access, delivery receipt layout, street address and vehicle contact release scenarios passed. The address test retained 76 unique property addresses.

## Bakery display lighting

The [Ischgl bakery interior](https://www.baeckerei-kurz.at/standorte/hauptfiliale-ischgl/) informed the warm shelf lighting. No photograph is embedded in the game. The two rows now have different crust scores. Three overlapping pools of light fade in with the night setting. The recessed backing simulates illumination without adding lights to the street. The front glass is unchanged.

Each window keeps its own culling bounds. The two shared meshes retain the different triangle orders of the two imported displays. The [geometry test](../../tests/bakery_display.gd) compares every triangle vertex to within 0.01 mm and checks both materials through a day and night cycle.

![Original on the left and updated on the right, daytime followed by three night views](../verification/bakery-display-20261227.jpg)

Pinned Godot NG 26443087b, Linux llvmpipe Compatibility, eight workers, 35 m far plane. Switch between 192 original loaves with the original backing and 16 grouped displays with the new backing in the same scene. At shops 0, 1, 3 and 7 hold the camera for four blocks in original, updated, updated, original order. Discard four frames per block and time twelve. The first digit selects day (0) or night (1). The second identifies the view in shop order.

| View | Original draws | Updated draws | Original mean ms | Updated mean ms |
| --- | ---: | ---: | ---: | ---: |
| 00 | 2186 | 2153 | 121.29 | 118.72 |
| 01 | 245 | 218 | 51.14 | 52.85 |
| 02 | 835 | 791 | 62.85 | 63.12 |
| 03 | 1552 | 1508 | 54.45 | 62.36 |
| 10 | 640 | 607 | 94.25 | 94.33 |
| 11 | 280 | 247 | 59.69 | 61.63 |
| 12 | 435 | 391 | 65.22 | 65.21 |
| 13 | 411 | 375 | 56.86 | 56.29 |

The combined shader prototype took longer in seven views. Splitting off the unshaded backing reduced the number of slower views to five in this sample. View 03 still had a slow block (68.89 and 55.83 ms updated). Grouping submitted up to 1,020 extra primitives at an angle despite saving 27–44 draws. Treat this as a visual change with a possible cost. There is no demonstrated FPS gain or hardware or Windows result. The upper windows and repeated facade design remain open.

## Continuous timber siding

The [Dalarna café illustration](https://dalarna.nu/lokala-kafeer-dalarna/) informed the contrast of vertical red boards with cream window surrounds. It is a design reference, not a measured original. The sheltered storefront and existing bakery signage remain. A shared painted timber shader now shades the shell and gables, including the previously bare rear. Board relief is simulated. The separate stone foundation already covers the bottom 68 cm. The plaque moved inward by 19.5 mm to meet the shell after removing the projecting strips.

The previous [facade instance test](../test-reviews/facade-instance-check-20261227.md) retained the old geometry. This revision removes 17 front and 34 side strips per instance during installation. The eight buildings now have 408 fewer live mesh nodes, with no change to the imported GLB. The walls share the station siding shader with a bakery-specific red.

![Old horizontal trim and revised vertical boards from the front and rear in day and cycling lighting](../verification/bakery-siding.jpg)

Provisional core axes S 70, D 50, C 70, M 45, L 55, I 60. The lowest axis rises from 40 to **45/100**. The gables and rear now respond to changing light across individual boards. The large cup sign is washed out in direct sun. The rear remains windowless and the roof needs weathering.

Pinned Godot NG 26443087b on Linux with software OpenGL, 900 × 720. The static comparison changed only the wall finish and strip visibility in the same scene. Original, revised, revised, original with three frames settling and six measured in each block. This excluded the plaque move.

| View | Original ms/frame | Revised ms/frame | Draws before and after |
| --- | ---: | ---: | ---: |
| Day front | 134.40 | 126.19 | 10244 → 10040 |
| Day rear | 120.55 | 121.49 | 9838 → 9736 |
| Night front | 127.74 | 118.69 | 6744 → 6540 |
| Night rear | 146.45 | 151.02 | 3633 → 3565 |

The moving camera comparison used a paused city. The original control restored the 408 imported strips and old wall finish in the revised scene. Both paths kept the new plate position. In the first run the initial revised daylight pass had 147919 draws versus 115294 on each repeat. Including startup yielded 6.25 → 5.74 FPS in daylight and 7.34 → 7.13 in cycle mode. A separate run warmed each variant through the full approach before timing.

For each lighting condition, warm original and revised once each, then alternate ABBA BAAB with A as original. Each pass settles for four frames then moves through 14 points at (10−k, 3.8, 13−0.23k) relative to the core bakery, looking at (0,3,5) relative to it. Four passes per variant, 56 frames total per variant per light. FPS equals measured frames divided by elapsed time.

| Warm approach | Original FPS | Revised FPS | Total draws per pass |
| --- | ---: | ---: | ---: |
| Day | 6.157 | 6.863 | 118031 → 115235 |
| Cycle (mode 2) | 7.050 | 7.693 | 79405 → 76854 |

![End of approach before and after the wall change](../verification/bakery-siding-approach.jpg)

This is one warmed software-rendering run. It does not establish a general driving improvement, GPU speedup or Windows result. The rear and startup costs remain open. Passed bakery_display, bakery_access, bakery_contact_release and building_occlusion. All eight address plates now meet the shell within 1 mm.

## Upper windows

[Core views before and after](../verification/bakery-upper.jpg) show daytime and forced midnight. All eight sites reuse the front pattern at the rear with one shared cream trim mesh and shaded panes. The side walls were still plain at this stage. Core detail rises to 55 and materials to 50, setting the provisional minimum at 50. The display and seven-language receipt tests passed.

Linux Compatibility llvmpipe 26443087b, paused city, 960 × 760, original/revised/revised/original, four settling then twelve measured frames. Repeat images matched. Day front and rear times changed from 103.26 to 100.05 and 107.33 to 104.79 ms/frame. Forced midnight changed from 82.54 to 81.48 and 85.30 to 86.04. Cycle mode changed from 143.44 to 155.83 and 134.41 to 135.60. No general gain established.

## Eight whole buildings

[All eight sites](../verification/bakery-sites.jpg) appear in table order. Columns show the entrance, rear, night entrance and night rear. The oblique views also show both eaves walls. The Flying Carpet and KOSMOS references above guide the treatment of all sides and the street threshold. These fictional shops share a single design. The comparison measures how each fits its surroundings, with no claim of an exact replica.

| Site (x, z) | Shape | Detail | Colour | Material | Likeness | In game | Minimum | Observation |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| −15, −15 | 70 | 60 | 70 | 55 | 55 | 60 | 55 | The cup and lit threshold distinguish the core. Trees partly screen the rear. |
| −490, −24 | 70 | 55 | 70 | 55 | 55 | 60 | 55 | The neighbouring garden frames the entry. The rear opens onto empty lawn. |
| −448, −24 | 70 | 55 | 70 | 55 | 55 | 60 | 55 | The approach reads clearly, but the original unlit door competed with the upstairs light. |
| −400, 17 | 70 | 55 | 65 | 55 | 55 | 55 | 55 | The shaded storefront faces the bend. The street sign overlaps the rear in this view. |
| −358, 17 | 70 | 55 | 65 | 55 | 55 | 55 | 55 | A pole interrupts the approach sightline. The dark fascia loses contrast at night. |
| −220, −24 | 70 | 55 | 70 | 55 | 55 | 60 | 55 | The uninterrupted path leads to a clear awning. The rear lacks a service entrance. |
| −178, −24 | 70 | 55 | 70 | 55 | 55 | 60 | 55 | The red facade contrasts with the pale neighbour. The original entrance was dark. |
| −88, 17 | 70 | 55 | 65 | 55 | 55 | 55 | 55 | The pole overlaps the shop from this angle. The white trim remains legible at night. |

All scores are provisional. Opaque glazing and repetitive paint remain material limitations. The entrance checks above cover the western paths. These views do not establish visibility from every driving direction.

### Window cost

The twelve upper windows per bakery now use two shared MultiMesh resources. A 70 cm offset keeps the side rows seated against the wider axis of the building. A five-degree outward slope replaces the rounded sill profile. The original six windows used 4,512 triangles per building. The twelve revised windows use 576. GLB source sizes are unchanged.

The first trial retained all rounded geometry and slowed all four camera views. Keeping just the rounded sills also cost 0.14–0.56 ms per frame in that trial. For the final comparison the original and revised standalone bakery alternated in ABBA BAAB order with four settling and twelve measured frames per block. Godot NG 26443087b ran in Linux Compatibility at 960 × 760 with eight llvmpipe workers. Draw calls fell from 92 to 86 in each view.

| Isolated view | Mean ms original → revised | Median block ms original → revised |
|---|---:|---:|
| Front corner | 11.16 → 10.47 | 10.79 → 10.47 |
| Rear corner | 9.08 → 9.59 | 9.18 → 9.57 |
| Side, dim light | 11.12 → 10.94 | 11.70 → 10.98 |
| Entrance, dim light | 13.06 → 13.11 | 13.05 → 13.10 |

The rear view regressed and the results do not establish an overall speedup. The isolated test has no ambient sky light. Use the actual city sheet above for the visual review. The graphical bakery display test checks all twelve transforms on two copies. Headless checks cover mesh counts, shelf geometry and material sharing because the dummy renderer returns identity for instance transforms.

## Door visibility

[Walking views at all eight sites](../verification/bakery-door-night.jpg) follow the table order above. Each row pairs the original approach and close view on the left with the new pair on the right. From 1.65 m eye height at 6 m and 3 m from the doors, the earlier pole and sign overlaps at z = 17 do not obstruct the tested path. The overhead views still show them, so street furniture stayed in place.

[Isolated door comparison](../verification/bakery-door-studio.jpg) shows the former blue pane and revised frosted finish. The two etched stripes and warm gradient are design choices for these fictional bakeries. A shared shader follows the same night setting as the adjacent bread shelves. It adds no light nodes and casts no additional light onto the path. At this stage the remaining roof and paint limitations kept the ratings at 50.

The six screws and four pull components now use two shared meshes. The display test compares every transformed triangle vertex and source material on two copies. The kick plate stays separate. The isolated test used the window protocol above with the camera at walking height. Draws changed from 84 to 76 on approach and 73 to 65 close up. Mean frame times in ms changed from 20.72 to 21.11 and 22.78 to 22.85 in daylight, then 22.12 to 22.89 and 25.06 to 24.69 in dim light. This is a visibility improvement with mixed render cost.

## Graphite roof

[Original left and revised right](../verification/bakery-roof.jpg). The [standing seam reference](https://loveks.com.ua/falts-nastil-volna-ukraina-0-45-pema/) shows the contrast between the raised folds and broad sheet faces. The [Plannja flashing profile](https://www.bimobject.com/en/plannja/plannja-flashingswallflashing?location=us) provided a second comparison for folded edges. The bakery retains its authored 560 mm spacing, ridge, drip edges and flashing. The coating now has small changes in tone and roughness across panels, with darker folds and rougher lower edges. The first attempt was too dark in Compatibility. The final shader uses a colour-managed graphite tint.

Two shared meshes replace thirteen fixed parts per bakery. The source GLB is unchanged. The graphical test compares 7,788 triangle corners per building on two instances. The largest measured displacement after combining compressed geometry was 0.123 mm, within the 0.15 mm test tolerance.

Linux Godot NG 26443087b Compatibility, eight llvmpipe workers at 960 × 760. The same isolated building alternated between the previous and current scripts in ABBA BAAB order. Each block settled for four frames before twelve timed frames. Draw calls fell from 78 to 67 in each view.

| Camera | Mean ms original → revised | Median block ms original → revised |
|---|---:|---:|
| Roof overview | 13.86 → 11.17 | 13.81 → 11.19 |
| Chimney | 36.07 → 26.78 | 36.01 → 26.77 |
| Street | 7.87 → 7.30 | 7.77 → 7.27 |
| Opposite slope | 15.97 → 13.03 | 16.06 → 13.01 |

These isolated views cost 7–26% less frame time. No driving or Windows gain is established.

[Day and night city views of all eight roofs](../verification/bakery-roof-city.jpg) follow the site table order. The three rotated buildings have stronger daylight reflections on the near slope. The folds remain visible in both orientations. Following the door and roof changes, material response rises from 50 to 55 across these sites. Identical repeated details, uniform timber and opaque panes still limit the result.

## Chimney brickwork

At west approach frame 120 a diagnostic based on station_frame_times.gd paused the Supercar and hid one geometry group at a time by changing layers. After counts settled, ten frames each before, hidden and restored gave 68.33, 49.93 and 64.98 ms for imported scenery (1,048 draws, 213,698 primitives). A second pass split imports within 160 m by scene file using six frames per block. Removing bakery geometry saved 262 draws and 77,524 primitives. The library saved 241 and 29,518. The clinic saved 287 and 23,592. Timing noise was substantial. These are selection diagnostics, not additive cost estimates.

The bakery's largest mesh was the 396-brick stack. Each course has exposed front faces, bevels and recessed sides around a solid mortar core. One shared mesh retains all 7,920 original triangles near the camera and uses the 792 front triangles at distance, with the six original materials. The renderer selects the index buffer using a 0.013 m edge length. There are no additional scene nodes or frame callbacks. Repacking compressed positions moved vertices slightly, so the shared copy stores decoded positions. This costs additional mesh memory. The bakery display test checks the original triangles, material identities and all six index buffer lengths across two instances.

[Isolated views at 3, 9, 18 and 45 m, original left](../verification/bakery-chimney.jpg). Pinned Linux Compatibility llvmpipe at 960 × 760, shadows enabled. Three ABBA cycles with four settling and twelve measured frames per block. Median block means in ms were 34.12 → 35.00, 25.30 → 22.86, 20.51 → 18.91 and 8.80 → 7.62. The close view retained the bevels. At 9 m the simpler joints appear lighter and less speckled.

### Paused city checks

The same warm Mesa seed as the continuous check below. Pause at each step, alternate the original and revised chimney resources on all eight bakeries for three ABBA cycles, settle six frames and time ten. Compare RGB captures from the first cycle at 960 × 600. The translucent HUD covers part of the stack on this approach. The first attempt stopped after frame 40 because the drive expected one draw and counted the entire paused test. The complete run resets the draw counter after each paused block as in the parking probe.

| Step | Draws both | Original primitives | Revised primitives | Original ms | Revised ms | Changed pixels |
|---|---:|---:|---:|---:|---:|---:|
| 40 | 3,533 | 570,401 | 556,145 | 55.47 | 53.68 | 7 |
| 80 | 4,746 | 806,726 | 785,342 | 71.56 | 69.74 | 18 |
| 120 | 4,499 | 681,619 | 653,107 | 70.42 | 71.62 | 3 |
| 150 | 5,230 | 733,875 | 705,363 | 67.38 | 69.65 | 6 |

### Continuous west drives

Use the [west approach](../test-reviews/supercar-city.md#warehouse-glazing-and-tram-seating) with equipment preparation, engine times and both schedulers. Seed four independent XDG profiles from the first completed glazing B run including its west drive. The controls replace all eight chimney meshes with the original imported resource immediately after starting the game. Compare render costs only, since both build the shared mesh. [Per-frame counters](../test-reviews/west-chimney.csv).

| Run | Mean ms | Median ms | p95 ms | FPS | Mean primitives | Draw thread running ms |
|---|---:|---:|---:|---:|---:|---:|
| A1 | 76.49 | 78.45 | 87.41 | 13.07 | 731181 | 57.66 |
| B1 | 83.59 | 84.24 | 96.70 | 11.96 | 709493 | 63.06 |
| B2 | 73.33 | 75.28 | 82.97 | 13.64 | 709717 | 55.21 |
| A2 | 76.91 | 78.30 | 87.89 | 13.00 | 731179 | 58.35 |

All 150 positions, graphics settings, focus and both movement checksums matched. Draw counts varied between runs including controls. Final images matched within each variant and differed at 26 of 576,000 pixels between variants. The reduction of about 21,600 primitives per frame and the isolated gains justify retaining the shared distance mesh. The paused views and continuous runs were mixed. There is no demonstrated gain in sustained city FPS or Windows performance.

## Suspended cup

The [projecting café sign reference](https://hypebeast.com/2018/10/maison-kitsune-seoul-flagship-korean-capsule) informed the dark silhouette against timber. The central bakery uses teal enamel with a cream lip and saucer. The support bar now enters the coffee by 30 mm. Previously its end floated 290 mm above the surface and part of the handle showed through the inside of the bowl. Raising the coffee and shortening the liner conceals the inside of the handle. The seven western sites have no projecting cup.

[Four isolated views](../verification/bakery-cup-study.jpg) show the previous model on the left. The bracket and cup now use 1,744 triangles instead of 11,096. The rim and handle have independent segment budgets and two hidden caps were removed. Pinned Linux Godot NG Compatibility on llvmpipe at 960 × 760 with directional shadows, four eight-frame samples per variant per view in ABBA BAAB order. Mean ms changed from 19.50 to 13.66, 11.12 to 7.11, 7.63 to 6.45 and 8.20 to 5.79. Draw counts remained 39, 16, 16 and 18.

[Day and night street views](../verification/bakery-cup-city.jpg) show the handle against the striped awning. The arm can still obscure part of the wordmark from some angles. A paused city camera traversed 14 m at a 7 m offset in eight 36-frame passes, alternating the two assemblies in ABBA BAAB order. Mean times were 195.08 and 177.56 ms. The first baseline pass took 282.81 ms and the last two passes of either version were near 149 ms. Given the strong drift, only the geometry reduction and isolated timing improvement are established. The overall bakery rating remains 55 pending wider work on the building.

The bakery access, display and delivery receipt layout tests passed, including all seven locales for receipt persistence.

## Folded window flashings

[Before and after](../verification/bakery-metal.jpg) with the old model on the left. The central shop had metalwork on the entrance side only. At the checks over the wooden sill and surround, the lower and upper sheets cleared their supports by approximately 15 and 34 mm. The lower sheet now follows the five-degree sill. The plates overlap their supports by at most 3 mm at the six test points. Folded edges, raised ends and a muted grey finish follow the [RainTec sill photographs](https://www.raintec.nl/aluminium-waterslagen/).

One shared MultiMesh repeats the same 24-piece row on the four sides of each bakery. The graphical display test compares row transforms against all four timber frames. The access test reached all seven western doors and the contact release test passed.

Isolated 960 × 760 Linux Compatibility llvmpipe comparison, Godot NG 26443087b. Four blocks per state per view, four settling and twelve measured frames per block. The two central front views changed from 46 to 35 and 58 to 43 draws, averaging 43.11 → 40.69 and 35.69 → 36.70 ms. Side and rear views previously without metalwork added one draw each, averaging 38.61 → 37.86 and 33.18 → 32.60 ms. No consistent FPS change.

[Daylight city views](../verification/bakery-metal-sites.jpg) show the eight fronts in table order followed by the corresponding backs. Leaves partly screen the core rear. All eight sites reference the same metal mesh. The seven western detail scores rise from 55 to 60 for the fitted head and sill profiles on twelve windows per building. Plain lower rear walls and repetitive finishes still limit the overall ratings to 55.

## Rejected gabled occluder

The trial extended the box to a ridge 18 cm below the gable. The paused daylight camera swept from local x −12 to +12 m in 0.5 m steps at y 4.5, z −13, looking toward (x + 1, 6.6, 0) with a 55° field of view and 70 m far plane. Each of eight blocks had 24 warm-up frames and 49 measured frames.

Across 196 Linux software-rendered frames per variant, mean draws fell from 12,147.3 to 12,145.9 and primitives from 1,615,241 to 1,609,920. Mean frame time rose from 277.29 to 309.20 ms. Both test orders were slower (3.89 to 3.37 and 3.36 to 3.11 FPS). Seventeen of eighteen paired captures matched exactly. The last pair differed by one pixel. Concurrent build activity near the end limits timing conclusions. Keep the existing box. Revisit only with a different visibility workload or hardware evidence.

## Rejected single-surface chimney palette

[Paired game captures](../verification/bakery-brick-palette.png) show the original on the left. The trial merged six finishes using a second UV channel for palette indices. It retained the 7,920 near triangles, 792 distant triangles, six color and roughness pairs, primary UVs and three imported texture maps. An earlier untextured version lost the mineral grain and was rejected before city measurements.

On pinned Linux Godot NG with llvmpipe the isolated chimney went from six draws to one. The first close view improved from 14.41 to 11.27 ms in Compatibility and from 20.29 to 16.15 ms in Forward+. That saving did not carry over to the city.

Pause the city, disable processing and hide the HUD. Aim at the central chimney bounds center with a 55° camera, 95 m far plane and 900 × 720 Compatibility viewport. Swap all eight stacks together. Run ABBA BAAB and the reverse, settling five frames and timing sixteen per block. Each state has 128 measured frames per view.

| Camera offset from chimney | Draws before / trial | Mean frame ms before / trial |
| --- | ---: | ---: |
| Day (3, 1, 5) | 1886 / 1876 | 140.00 / 140.64 |
| Day (−10, −5, −16) | 5016 / 5006 | 112.57 / 118.78 |
| Night (6, −4, 12) | 253 / 248 | 87.31 / 87.48 |

The second daytime view slowed in both orders. The largest RGB channel differences were 17, 2 and 3 respectively. Keep the existing six materials. These software-rendered timings do not establish hardware or Windows performance.

## Awning supports

[Day and night city captures, original left](../verification/bakery-braces.jpg). The two solid blocks stopped midway beneath each awning. The [angled steel bracket photograph](https://www.etsy.com/listing/4477637519/heavy-duty-angled-awning-brackets-thick) informed the open triangular web. The new profile follows the existing fabric slope and matches the graphite mounting plates. The profile is original and sized for the game.

Rebuild with `blender -b --python-exit-code 1 --python tools/build_bakery_bracket.py` using Bob 1.3.1 and Blender 5.3.1. Bob reported one watertight component with a single opening. All 16 arms share the imported mesh. Each has 60 triangles instead of 188, saving 2,048 full-detail triangles across eight bakeries. The mesh checks verify 2.5 mm of plate overlap and contact over a metre apart on the canopy underside with less than 3 mm penetration. Both the western pedestrian access and vehicle contact release scenarios passed.

Pinned Linux Compatibility on llvmpipe at 900 × 720, paused core bakery with 95 m far plane, 55° camera, ABBA BAAB, five settling frames and sixteen measured per block. Mean ms per frame were 100.50 → 97.24 close, 93.46 → 94.56 from the street and 81.20 → 85.49 at night. Draws stayed at 2,462, 792 and 105 respectively. No consistent FPS improvement. The change improves support geometry but leaves the repetitive lower walls and overall scores unchanged.

A separate trial grouping 104 original stripes, plates, bolts and brackets into 32 MultiMesh nodes was discarded. Both daytime views slowed in both orders (close 98.28 → 103.96 and 97.51 → 111.47 ms, street 107.14 → 111.73 and 102.32 → 108.66 ms). The two daylight image pairs matched. The night pair differed by up to 11 channel levels.

## Upper sill color

[Original left and revised right](../verification/bakery-sill-color.jpg). The [Swedish timber house reference](https://scandinavianland.blogspot.com/2012/01/czerwone-domy-falurod.html) informed the contrast against the red boards. The actual tints come from the painted cream surround and warm white sill in bageri.glb. Previously the surround material covered the entire row. Each closed timber block now carries its own source tint as vertex colors, with a single exterior finish shared across all four elevations at eight sites. The rendered trim looks brighter in daylight. Roughness is shared at 0.66 instead of the sill source value of 0.65. The material and likeness limits of the whole building remain.

Pinned Linux Godot NG 26443087b passed bakery_display headless and graphical with two copies, all 216 color samples per row, a single surface and original window transforms. bakery_access reached all seven western doors and bakery_contact_release passed.

Isolated 900 × 720 Compatibility, llvmpipe with eight workers. BAAB ABBA with ambient fill, four settling and twelve measured frames per block. Mean ms in sheet order changed from 32.46 to 29.21, 16.94 to 15.10, 16.05 to 15.32 and 20.49 to 17.01. Draw counts remained 46, 68, 68 and 68. An earlier ABBA BAAB run without fill also favored the revised trim but left the rear in shadow. No city-wide or Windows performance claim.

## Service doors and kitchen windows

[Before and after](../verification/bakery-service-door.jpg). The [Studio Karin photographs of green doors on red timber houses](https://studiokarin.blogspot.com/2014/05/farg-pa-dorren-till-rott-hus.html) informed the green paired leaves and cream perimeter. The raised panels, low kick plates and divided glazing distinguish this closed service entrance from the playable shopfront. The front door remains the flour delivery target. The rear threshold covers the foundation. The geometry is decorative and has no separate interaction or new collision.

All eight buildings share one rear mesh. The two leaves share a contiguous pane behind the central meeting stile so they cannot light up as separate rooms. Each eaves wall reuses the upper window frames and folded flashing at 78% height, centred 2.08 m above grade. The metal-coloured plates use the same roughness as the wood to keep the new rear trim in one surface. The kitchen glass is opaque with simulated blinds.

### Measured cost

Pinned Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 960 × 760. The opaque glazing and then the timber shell draw early to reduce overdraw. The first prototype with only early glazing slowed the side view in both orders. The final comparison against 2f9a2f3a includes the lower side windows and early siding. Each camera used ABBA BAAB and its inverse, four settling and twelve timed frames per block. Values are median block means in milliseconds.

| Isolated camera | First run, old → new | Reverse run, old → new |
| --- | ---: | ---: |
| Service door day | 24.98 → 14.30 | 20.55 → 11.11 |
| Rear quarter day | 18.76 → 12.66 | 18.44 → 12.48 |
| Service door night | 27.45 → 16.07 | 27.37 → 15.50 |
| Rear quarter night | 19.71 → 13.54 | 18.82 → 11.85 |
| Shopfront day | 18.52 → 16.31 | 15.09 → 14.11 |
| Side day | 16.90 → 11.81 | 17.03 → 12.86 |

The service door close-ups rose from 64 to 65 draws and wider views from 68 to 69. The six isolated views improved in both orders. The timing fixture has direct light without ambient fill, leaving one side dark. It cannot establish city-wide or Windows performance.

[Day and night city review](../verification/bakery-service-sites.jpg) follows the site order in the eight-building table, two rows per lighting state. The geometry test passed headless and graphically, including all six rows of trim and flashing, 21 panes and the shared rear mesh. All seven western entrances remained reachable and the vehicle contact release scenario passed.

The three newly fitted elevations bring detail to 65, material response and architectural likeness to 60 across all eight sites. The repeated painted panels and simulated interiors still look simplified. The core and four north-side copies reach 60 overall. The rotated shops at x = −400, −358 and −88 retain their 55 for street integration and overall. The shopfront sightlines and lighting around the bend still need separate work.

## Green fascia and street approaches

[Before and after](../verification/bakery-fascia.jpg) shows x = −400, −358 and −88 by day and then night, original on the left. [All eight sites](../verification/bakery-fascia-sites.jpg) follow the earlier table order. The red fascia blended into the shaded siding. The green timber and gold leaf at [The Surrey Larder](https://www.firststopsignsprint.co.uk/projects/shop-signs-reigate-the-surrey-larder) inspired a deep green finish and a narrow gilded border. Warm pale lettering preserves the translations. Western lettering is 16% larger. The first trial let the Swedish lowercase g touch the border, so the final version uses a smaller increase and raises the line by 35 mm. The core retains its shorter line beside the hanging cup.

The three shared fitting meshes group four jambs, four shelves and four bolts by material. Tests compare all 6,480 triangle vertices against the original parts within 0.01 mm for each of two copies. Compatibility draws the opaque door pane and shop backing before the siding. Transparent shop glass is unchanged.

### Isolated display cost

Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 960 × 760. Baseline 0968fcba and revised display used the same imported scene, without runtime localization or city lighting. Each test used ABBA BAAB and its inverse with four settling and twelve measured frames per block. Times are median block means in milliseconds.

| Camera | Draws | First order | Reverse order |
| --- | ---: | ---: | ---: |
| Shaded right | 69 → 60 | 19.01 → 17.17 | 16.42 → 14.58 |
| Lit left | 69 → 60 | 16.46 → 14.93 | 15.79 → 14.32 |
| Shaded right, night | 69 → 60 | 17.87 → 16.84 | 16.27 → 16.68 |
| Lit left, night | 69 → 60 | 10.45 → 9.34 | 16.13 → 15.62 |
| Door | 65 → 58 | 18.19 → 15.22 | 23.23 → 20.11 |
| Bread display | 44 → 41 | 24.53 → 21.13 | 20.66 → 14.59 |

The unfilled shadows in this fixture leave the door very dark. The right night view regressed in reverse order. The results describe isolated software rendering only. City-wide and Windows performance remain unmeasured.

[Sidewalk checks](../verification/bakery-fascia-walk.jpg) at y = 1.65 m and z = 6.75 m alternate x offsets of −7 and +7 m from each rotated site in the same order, first day then night. The entrances and names at −358 and −88 read clearly from both directions. The lamps cross some elevated views but leave these walking approaches clear. Both sites reach 60 for integration and overall. At −400 the corner street blade masks the name on the western approach. Leave integration and overall at 55 pending a corner layout review that preserves pedestrian signal visibility. All three now score 70 for color. The repeated design and artificial light limit realism.

The display test passed graphically and headless. All seven locales passed the sign width check. The seven western doors remained reachable. Vehicle contact release and 21 delivery layouts passed. No street furniture or collision geometry moved.

## Lindgatan corner and enamel street signs

[Eight paired city views](../verification/bakery-corner.jpg) show the previous layout on the left of each pair. The signpost at the southeast corner moved from (−406.8, 7.8) to (−408.4, 9.35) on the grass. Its roadside and breakable bounds follow its new position. Three west sidewalk poses now clear the bakery lettering, including the repeated evening view at x = −407. The [four approach crops](../verification/bakery-crossing.jpg) show the street names and signal heads at this crossing. The stopped police car still obscures part of the pole from the south. The bakery at −400 reaches 60 for integration and 60 overall, matching the other seven. The address and tram scenarios checked 75 corners, 18 street names, 76 addresses, all six tram crossings and all eight signal phases. The address test now checks nine lines of sight against each panel here.

[Close and oblique views](../verification/street-panels.jpg) compare the old overlapping plates and new shared enamel mesh. [Stockholm street sign photographs](https://commons.wikimedia.org/wiki/Category:Street_signs_in_Stockholm_(standardized_model)) informed the dark outline and light face. Each of the 150 blades uses a single box. A material draws the rounded inset and the two steel fixing caps on each face. Lettering remains localized independently on each side.

The corner sign assembly scores 65 for shape, 60 for detail, 70 for color, 60 for material, 60 for likeness and 65 for integration. The contrast survives the sampled oblique views. The pole and clamp still have square profiles, the caps have no relief and the generic typeface differs from the reference. The 60 overall is a provisional rating for this repeated design. Only the Lindgatan corner received the full visual approach check.

### Four-post comparison

Godot NG 26443087b, Linux Compatibility, eight llvmpipe workers at 960 × 760. Four posts spaced 16 m apart used the same two names, opposing labels and lighting. Each camera compared the blade builder from de454517 and the new builder in ABBA BAAB order and its inverse. Each block settled for four frames and timed 36. Values are median block means in milliseconds.

| Camera position in metres | Draws | First order | Reverse order |
| --- | ---: | ---: | ---: |
| 9, 2, 10 | 33 → 27 | 2.99 → 2.52 | 2.72 → 1.97 |
| 6, 1.65, 11 | 22 → 18 | 1.89 → 1.63 | 1.95 → 1.42 |
| 11, 1.65, 5 | 22 → 18 | 1.91 → 1.54 | 1.38 → 1.19 |
| 0, 1.5, 18 | 44 → 36 | 2.06 → 1.48 | 1.80 → 1.54 |
| 0, 1.5, 32 | 44 → 36 | 1.21 → 0.98 | 1.51 → 1.31 |
| 18, 1.5, 0 | 44 → 36 | 2.17 → 1.66 | 1.51 → 1.05 |

An earlier 12-frame fixture had mixed distant results and leaked detached game resources at shutdown. The table uses an isolated host with the same box and sign helpers and clean shutdown. The in-game comparison toggled the prior panels and post position for visual checks only. Neither city-wide nor Windows frame rates can be inferred from this fixture.
