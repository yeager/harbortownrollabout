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

## Clinic glazing revision

[Ashton Community Health Centre](https://www.ericwright.co.uk/work/ashton-community-health-centre-ashton-makerfield) and its [dusk photograph](https://www.ericwright.co.uk/app/uploads/2022/07/7Y9A4160ba.jpg) informed the contrast between dark glazing and small groups of warm rooms. The game retains its own pale facade. Room lighting and shade heights vary deterministically by world position. Shading provides an impression of depth without adding transparent layers, interiors or light nodes. Glazing remains opaque. The scene does not have physically traced reflections.

Seven clinics use four independently culled elevations each. The 45 blue surfaces per model include the automatic door sensor lens. Only the 44 room panes are grouped. The sensor and four clear entrance panels stay separate. Across the city 308 pane nodes become 28 MultiMesh instances. The original frames, lobby, canopy and building occluders stay in place.

The clinic_windows test checked the inventory headlessly. A graphical run also matched all 44 local transforms, parents, bounds and triangle counts against the imported model. The dummy renderer does not supply usable instance readback. The canopy, building occlusion and localized world name tests passed.

### Isolated comparison

Godot NG 26443087b on Linux with software OpenGL at 900 × 720. Placed all seven clinic meshes at their city positions with a directional light and ambient environment. Reinstated original panes for the control. After one full warm-up per variant and lighting condition, alternated original and revised in ABBA BAAB order. Each pass settled for four frames. The camera moved for 14 frames from offset (−19,3.8,20) to (−6,3.8,16.36) relative to (−310,0,−24), looking at offset (0,4,4).

| Light | Original FPS | Revised FPS | Draw calls per 14-frame pass |
| --- | ---: | ---: | ---: |
| Day | 41.71 | 43.73 | 28504 → 24612 |
| Night | 40.49 | 46.48 | 28504 → 24612 |

FPS equals 56 frames divided by the combined elapsed time per variant. These isolated results exclude streets and traffic. They cannot establish normal gameplay or Windows performance.

![Isolated clinic comparison](../verification/clinic-isolated.jpg)

### Paused city comparison

An initial control duplicated the door sensor and a later attempt stalled under memory pressure. Both were discarded. The completed run restored only the 44 room panes per building and switched groups in ABBA order. Three settling frames then six measured per block. The core camera was at offset (10,6,17) and the western camera at (−13,6,−14) from the clinic at (−310,0,−24). Both aimed at local height 4.5 m.

| View | Original ms/frame | Revised ms/frame | Draws before and after |
| --- | ---: | ---: | ---: |
| Core day | 91.98 | 85.76 | 5387 → 5324 |
| West day | 80.70 | 78.77 | 7897 → 7735 |
| Core cycle | 88.62 | 88.17 | 2616 → 2553 |
| West cycle | 77.84 | 78.62 | 7268 → 7164 |

![Main and western clinics in daylight and during the cycle, original left and revised right](../verification/clinic-windows.jpg)

Provisional core axes S 65, D 55, C 65, M 45, L 50, I 70. The weakest axis rises from 40 to **45/100**. The shades and selective room lighting give the floors more depth. The walls still read flat, and the window reflections lack surrounding trees and buildings. A small slowdown in the western night view remains.

## Plaster and trim

Compared with the Hoskins reference above, the facade still lacks deep openings and a distinct public entrance. Warm render, recessed joints and a contrasting base improve material separation. The window test checked transforms, sizes and materials for 96 trim pieces per building, now in eight groups. The canopy test passed.

![Original left and revised right, day then midnight](../verification/clinic-plaster.jpg)

Paused Linux Godot NG 26443087b Compatibility, eight llvmpipe workers at 960 × 760. Each camera used ABBA with four settling and twelve measured frames per block. The control restored separate trims and the old wall material. Repeated images matched within each state. These short software-rendered samples cannot establish hardware or Windows performance. The midnight core difference is negligible.

| View | ms/frame before → after | Draws before → after |
|---|---:|---:|
| Core day | 106.64 → 97.18 | 3924 → 3787 |
| West day | 43.06 → 39.94 | 1388 → 1126 |
| Core midnight | 94.18 → 94.08 | 1022 → 965 |
| West midnight | 46.61 → 45.59 | 899 → 691 |

Provisional scores use the lowest axis. Western rows follow the image order. The original unpaved approaches limited site fit. Repeated room lighting still limits fidelity. Front, rear and midnight views cover the exterior only.

| X, Z | S | D | C | M | L | I | Overall | Observation |
|---|---:|---:|---:|---:|---:|---:|---|
| 16, -15 |65|55|65|50|50|70|50| Paved landing, faint lettering |
| -490, 17 |65|55|65|50|50|65|50| Short paved approach across lawn |
| -448, 17 |65|55|65|50|50|65|50| Lamp overlaps entrance in oblique view |
| -310, -24 |65|55|65|50|50|65|50| Long path meets the raised landing |
| -268, -24 |65|55|65|50|50|65|50| Broad empty rear lawn |
| -220, 17 |65|55|65|50|50|65|50| Short pavement connection |
| -178, 17 |65|55|65|50|50|65|50| Bare rear service threshold |

![Western clinic elevations](../verification/clinic-west-sites.jpg)

## Western clinic approaches

[Day and night comparison](../verification/clinic-approaches.jpg). Each pair shows the old and new approach. The core is unchanged. The six western clinics now connect to the avenue in both orientations. Following the sheltered frontage and street integration references above, the paths meet the tactile landing rather than ending on the lawn. Each is 1.95 m wide and rises 85 mm over 1.78 or 8.78 m. The existing vehicle bounds remain. The pedestrian outline permits access to the door while keeping the walls and interior closed.

The library approach scenario now checks six clinic round trips as well as six library routes. For each clinic it compares walking height and collision rays along three lines, twenty points per line, including the flat landing. All 360 comparisons passed within 10 mm. The canopy test and graphical window checks also passed. Western detail reaches 55 and integration 65. Material response and reference likeness keep each overall score at 50. The four short approaches remain shaded and the rear service areas are still sparse.

Linux Godot NG 26443087b Compatibility, eight llvmpipe workers at 960 × 760. One paused-city launch per version, three settling frames and ten measured frames per site. The new path costs one extra draw per western view. Western mean times went from 39.51 to 35.56 ms by day and 35.13 to 34.67 ms by night. The unchanged central site varied from 71.10 to 57.76 and 59.58 to 82.32 ms, so the launch comparison does not establish a frame rate gain.

The walking height lookup uses a metre-wide X cell and the avenue side to distinguish opposite addresses. A separate microbenchmark extracted the original and revised west approach branches, including the new clinic heights in the latter. Four blocks per version ran in ABBA BAAB order. Each block sampled 4,096 positions across both rows fifty times. Mean time for 204,800 lookups fell from 67.54 to 40.10 ms. This measures only the ramp branch.

## Entrance signs

[Walking-height comparison](../verification/clinic-signs.jpg). Each row shows one clinic before and after by day, then before and after at night. The first row is the core. Following the sheltered entrance in the Hoskins reference above, a teal board now carries the localized name over the doors. The sign design is original. The former upper lettering was outside the walking view. The navy address plates now sit 1 mm off the plaster between the canopy post and window, including on the opposite side of the avenue.

The approach test checks all seven backings against the actual facade and checks contact between the name boards and canopies. The world sign test covers seven locales. The graphical clinic window test checks all eight tactile paving transforms, bounds and materials against the imported geometry. One batch per entrance replaces eight individual strips. Each clinic remains at **50/100**. The improved entrance contrast leaves the uniform side walls and limited material variation unresolved.

Linux Godot NG 26443087b Compatibility, 960 × 760, eight llvmpipe workers. One paused city run per version used three settling and ten measured frames per view. Draws fell by 10–11 in every view. Core day/night frame times went from 65.96/70.04 to 64.32/68.22 ms. Western means went from 37.15/42.75 to 37.43/42.38 ms. These mixed timings establish no general frame rate improvement.

## Service entrances

[Original left, revised right](../verification/clinic-service.jpg). The [UPMANN aluminium grille](https://webshop.schachermayer.com/cat/de-AT/product/wetterschutzgitter-mit-fliegenschutz-200-x-200-mm-aluminiumsilber-eloxiert/102203558) informed the screened louvres. The [Häfele StarTec catalogue](https://files.hafele.co.uk/catalogfiles/www/135-59.pdf#page=1) informed the tubular pulls. Dimensions are estimates. Dark backing suggests a screen without modelling individual wires. Each grip now has two feet and 66.5 mm of finger clearance. The seven rear elevations still have repetitive finishes and limited service detail. Overall scores remain 50/100.

The graphical clinic test checks contact and clearance via transformed bounds and counts 432 triangles for ten blades, two backings and both handles including feet. Previously ten blades and two solid pulls used 2,256 triangles. This saves 12,768 triangles across seven runtime models. The source GLB remains unchanged. City approach, canopy and occlusion tests passed.

Linux Godot NG 26443087b Compatibility with eight llvmpipe workers at 960 × 760. The isolated model ran in ABBA BAAB order with four settling and twelve timed frames per block. In sheet order, mean ms/frame changed from 17.70 to 16.31, 20.15 to 20.18, 8.92 to 8.61 and 15.25 to 15.12. Draws fell from 50 to 47, 105 to 99, 153 to 141 and 102 to 99. Only the vent close-up showed a substantial timing improvement. The first prototype retained bevels and took 18.28 versus 17.85 ms on that view.

## Room window seals

[Original left, revised right](../verification/clinic-seals.jpg). The sheltered healthcare frontage references above informed the glazing review. The dimensions are game choices. Room panes use an approximately 20 mm dark gasket, angle-dependent sky tint and an 85 mm simulated blind recess. A separate clinic material keeps the library and police glazing profiles intact while sharing the night setting. The bakery uses the default shader mode. These are opaque approximations without true reflected scenery.

Four batches per clinic now share box profiles with the original bounds. Each room pane drops from 188 to 12 triangles, saving 54,208 triangles across 308 panes at full detail. The sensor and clear entrance glass remain separate. Material rises to 55 for both entries. The repeated facade layout and sparse service elevations keep reference fit and overall quality at 50.

Godot NG 26443087b passed clinic_windows in headless and graphical modes. The graphical test checked each pane transform, parent, bounds and triangle cost. Both materials received the same night value. Clinic canopy, western approaches, building occlusion, police station gates and bakery display passed.

Linux Compatibility, eight llvmpipe workers at 960 × 760, isolated against 799ebcf9 in ABBA BAAB order with four settling and twelve timed frames per block. In sheet order, mean ms/frame changed from 15.53 to 15.51, 18.10 to 17.07, 10.21 to 10.35 and 9.91 to 9.81. Draw counts remained 39, 141, 141 and 141. Only the side view showed a substantial improvement. No citywide or Windows FPS result.

## Rear weather protection

[Earlier rear elevations on the left](../verification/clinic-hoods.jpg). The sheltered healthcare entrance references above informed the service entrance treatment. The folded flashings, triangular brackets, powder coating and window hood depths are original design choices. Rebuild the 54-triangle shared profile with `bob eval --strict tools/clinic_hood.pipe --out environment/clinic_hood.glb`. The twelve hoods and wider service shelter share one batch. The central site and two western variants have different coatings and projections. Detail rises to 60 and design fit to 55. The seven clinics still share a floor plan and service door colour. There is no simulated runoff.

The original pipes passed through three continuous sills. Round pipes now stand beyond the ends with four wall clips each. The graphical clinic window test checks sill clearance, wall contact, twelve matching cap locations and service door clearance. The first shelter bounds overlapped the door by about 7 mm. Raising it 70 mm leaves about 63 mm clear above the door. Canopy, building occlusion and western approaches passed.

Linux Godot NG 26443087b Compatibility at 960 × 760, eight llvmpipe workers against 1ecdd3f6. Both isolated models used matching night values. ABBA BAAB, four settling and twelve measured frames per block. In sheet order, mean ms/frame changed from 14.50 to 14.46, 18.05 to 16.99, 8.81 to 8.36 and 7.36 to 7.08. Draws fell from 105 to 102 near the door and 141 to 131 elsewhere. No citywide or Windows FPS conclusion.

[City rear views](../verification/clinic-hood-city.jpg) show seven day and seven night captures in reading order. The Västra torget shelter obscured the last site, so the final two views move closer to that entrance.

## Roof access

The [BMI Zaragoza maintenance route](https://www.bmigroup.com/our-solutions/roof-project/commercial-roofing-projects/restoration-flat-roof-ikea-zaragoza/) inspired the contrasting path. The [Swegon school installation](https://www.swegon.com/references-and-insights/references/schools/t-blokje-loenhout/) informed the ventilation access panels and lid. These are references for equipment on flat roofs. The game uses its own dimensions, muted red pads and the existing clinic parapets and enclosure. No reference textures were imported.

[Original left and revised right](../verification/clinic-roof.jpg). The rows show a dry roof, intake, wet drain, snowy roof, street and maintenance path. Direct changes to the material isolate wetness and snow in the comparison. A separate game update checked the seven registered roofs at wetness and snow values (0.71, 0), (0.2, 0.82) and (0, 0). The first path had nine pads and ended before the second hatch on the air handler. Eleven now reach both access panels and stop before the drain collar. The access hatch and panels are fixed scenery.

Bob inspected the 25 original roof components. The deck, two strainers, four upstands and intake blades used 5,084 full-detail triangles. Their replacements plus the hatch, maintenance path, lid, catches and service panels use 938 triangles in four surfaces, shared across all seven sites. The existing solid slab remains underneath. A runtime check verified nonzero face areas and agreement between winding and vertex normals, allowing for the smooth edges of the 24-sided drain rings.

Linux Godot NG 26443087b Compatibility at 960 × 760 on eight llvmpipe workers. Paused city, 28 m far plane, same core clinic and camera per pair. Four settling frames and ten measured frames per block in ABBA BAAB order. Other tests ran on separate CPU sets during part of the test. The isolated test retained the roof, parapets, support slab and ventilation casing under a fixed directional light, uncapped at 40 measured frames per block. The second pass reversed both camera and variant order. Values are median block averages in milliseconds.

| Camera | City draws | City ms | Isolated ms | Reverse ms |
| --- | --- | --- | --- | --- |
| Dry roof | 752 → 710 | 119.54 → 115.88 | 16.48 → 14.58 | 13.81 → 10.84 |
| Intake | 182 → 159 | 129.56 → 130.44 | 22.15 → 21.87 | 23.20 → 19.65 |
| Wet drain | 345 → 327 | 204.85 → 182.64 | 23.21 → 18.52 | 24.92 → 19.78 |
| Snow | 357 → 315 | 167.16 → 162.94 | 15.38 → 13.82 | 18.18 → 22.93 |
| Street | 380 → 351 | 142.73 → 132.79 | 6.70 → 5.38 | 7.28 → 6.72 |
| Hatch and path | 548 → 517 | 165.50 → 154.42 | 17.61 → 16.26 | 17.88 → 18.61 |

Both isolated passes were faster in four views. Snow and the path were slower in the reverse pass. All six city views used fewer draws. Five recorded lower median frame times, though the small differences near the intake and in the snow are within run variation. No general city FPS or Windows claim follows.

The clinic window test passed headless and graphically, including crown height, face direction and tile extent. All seven sites used one shared material and mesh. The approach, canopy, occlusion, police gate and fire engine scenarios passed. The graphical approach check used the first path length. The final length was checked headless in the city and graphically in the clinic scene.

Provisional detail rises from 60 to 65 for the service hardware. Materials rise from 55 to 60 for the weather response, joints and grain. The unweathered hatch and pads stand out in snow. Drain edges are sharper than the old bevels. All seven facades and roof layouts still repeat, so likeness and the overall score remain **55/100**.

## Solar shading

[All seven locations](../verification/clinic-solar-sites.jpg) in reading order show the central clinic and western sites at x = −490, −448, −310, −268, −220 and −178 m. The final panel shows an upper bay at night. [Paired views](../verification/clinic-solar.jpg) show the previous design on the left and the revised design on the right.

The dark glazing frames and external sun control at [Klinikum Kempten](https://www.schindler-roding.de/referenzen/hotelswohngebaeudekliniken/klinikum-und-bezirkskrankenhaus-kempten) informed the projecting cheek plates and inclined blades. The warm masonry and repeated bays at [Springfield University Hospital](https://architizer.com/idea/3960226/) informed the clay tone and spacing. The game retains plaster finishes. No reference pixels were used as textures.

The central clinic keeps its cream walls and central mullions. Each western pair uses two finishes from ochre, clay and blue-green. The westernmost pair has outward-offset mullions with two blades per upper window, the middle pair has inward offsets with three blades, and the eastern pair shares the single shade profile with the central clinic. Ground-floor windows have no projecting shades. The seven combinations are distinct, but the building volumes and entrances still repeat.

Bob inspected the source frames. Fourteen surrounds and fourteen mullions previously used 5,264 full-detail triangles. Their replacements including all twelve upper shades use 768, 912 or 1,056 triangles in one opaque surface. The original sill courses and glass remain separate. The clinic window scenario checks the original backing corners, mullion extents, upper-only projections and closed edges. The city approach scenario checks all seven combinations and the western routes. The signs, canopy and building occlusion scenarios cover localized text, supports and shell bounds.

### Frame comparison

Linux Godot NG 26443087b Compatibility at 960 × 760, eight llvmpipe workers, 52° vertical field of view and 32 m far plane. The paused city switched only the selected facade between the prior batches and finish from 2aee26a6 and the revised parts. The isolated test showed only the front glass and frames. Four settling frames per block, then ten measured city frames or forty isolated frames. The table gives median block means in milliseconds for ABBA BAAB. The second isolated pass reversed camera and state order. Concurrent local checks affected absolute timings.

| Camera | City draws | City ms | Isolated ms | Reverse ms |
| --- | --- | --- | --- | --- |
| Central day | 835 → 833 | 264.29 → 236.22 | 20.98 → 19.33 | 12.85 → 10.89 |
| Twin day | 331 → 328 | 183.48 → 191.47 | 21.39 → 20.59 | 14.57 → 14.49 |
| Triple day | 255 → 252 | 162.68 → 168.43 | 20.58 → 23.60 | 16.81 → 18.34 |
| Central night | 349 → 347 | 213.25 → 206.24 | 13.74 → 12.71 | 11.42 → 13.96 |
| Twin night | 124 → 122 | 105.46 → 89.65 | 19.78 → 21.98 | 16.77 → 16.87 |
| Triple night | 183 → 182 | 79.99 → 70.17 | 17.56 → 16.22 | 15.08 → 15.59 |

Each city view saved one to three draws. Four city medians decreased and the two western daylight medians rose. The triple-blade close view was slower in both isolated runs. The central daylight view improved in all comparisons. These runs establish a geometry and draw reduction, with no general FPS or Windows claim.

The reference fidelity score rises from 55 to 60 for both the central and western groups. The physical projections and varied facade proportions better match the reference bays. Both groups now have a provisional minimum of 60/100. Hard profile edges, repeating footprints, simplified interior lighting and the visible streetlamp overlap at the second western site remain limitations.
