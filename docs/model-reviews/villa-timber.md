# Four timber villas

[TräGuiden](https://www.traguiden.se/underhall/ytbehandling-och-underhall/utforande---utvandigt/nymalning-av-olika-byggnadsdelar/fasader/) describes vertical boarded facades with cover strips and horizontal panel alternatives. A shared shader aligns seams across wall and gable, varies the paint and roughness, and fades fine relief with distance. Physical laps follow the horizontal courses. Twelve new rear windows follow existing floor heights. The positions are inferred from the exterior. No interior layout was modelled.

The sheets show the previous build at left and the revision at right in front daylight, rear daylight and front midnight views. These provisional whole-building ratings use the lowest of six axes. The other designs below are architectural comparisons. None establishes a surveyed match.

- [Villa 12](../verification/villa-12-timber.jpg) retains the red gable, white trim and shutter contrast from the [earlier reference audit](villa12-whole-building-20261227.md). Lower rear windows now balance the attic opening. Detail rises to 60 and material to 55. The glazing still reads as a single colour. **55/100**.
- [Villa 14](../verification/villa-14-timber.jpg) shares the two-storey hipped form of [Balans Vinkel Valm](https://www.eksjohus.se/husmodeller/balans-vinkel-valm/). The rectangular plan and small balcony are simpler. The original roof lacked tile relief and the yellow rear wall needs more trim around the openings. Initial review **50/100**.
- [Villa 16](../verification/villa-16-timber.jpg) uses horizontal boards and white frames like [Villa 4420](https://byggingenjorsbyran.se/referensprojekt/villa-4420/). The green finish and simple plan differ. The high corner, standing seams and projecting bay read clearly. The rear lacks a garden connection. Initial review **50/100**.
- [Villa 18](../verification/villa-18-timber.jpg) uses the standard gable option described for [Stjärnhem](https://www.eksjohus.se/husmodeller/stjarnhem/stjarnhem-klassisk/). The pictured option there is hipped. The front entrance is clear, but the pale trim blends into the boards in direct sunlight. The rear needs a stronger transition between the two storeys. Initial review **50/100**.

## Paused city checks

Pinned Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 960 × 760. Separate processes used matching cameras, a 56 m far plane, six settling frames and twelve timed frames per sample, repeated in reverse order. Mean ms/frame follows the draw count in each cell. Draws fell throughout. Nine views ran slower, with concurrent host workloads varying during the runs. These results cannot establish an overall speedup.

| House | Day front | Day rear | Midnight front |
|---|---|---|---|
| 12 | 2851 → 2827, 44.99 → 61.87 | 3804 → 3648, 51.21 → 61.52 | 559 → 538, 33.11 → 42.19 |
| 14 | 2304 → 2248, 35.87 → 41.19 | 4184 → 3954, 58.84 → 72.10 | 422 → 369, 27.59 → 31.40 |
| 16 | 2224 → 2083, 45.75 → 49.99 | 3233 → 3037, 56.68 → 60.13 | 710 → 593, 39.62 → 42.48 |
| 18 | 2174 → 1967, 36.78 → 35.69 | 3191 → 3065, 53.01 → 49.85 | 290 → 212, 24.62 → 24.07 |

The graphical suburban test checks all 75 lap heights, 26 pane positions, frame and sill counts, and shared night lighting. Driveway, route, parking and seasonal checks passed.

## Grouping control

A second run kept all revised materials and geometry. In the same paused scene, A drew 205 individual pieces and B drew the same transforms in 18 MultiMeshes. Each ABBA block settled for five frames and timed fourteen. Matched captures differed by less than 0.001 mean absolute levels per RGB channel on a 0–255 scale. The rear of 12 and 16 and front of 18 improved in both orders. The other views were mixed or slower.

| Camera | Draws A → B | ms/frame A1, B1, B2, A2 |
|---|---|---|
| 12 front | 2871 → 2827 | 46.78, 45.74, 44.77, 44.57 |
| 12 rear | 3828 → 3648 | 51.84, 51.50, 51.73, 52.21 |
| 16 front | 2304 → 2083 | 45.01, 46.99, 46.64, 45.58 |
| 16 rear | 3253 → 3037 | 58.16, 56.59, 56.35, 57.65 |
| 18 front | 2274 → 1967 | 36.63, 36.04, 35.98, 36.03 |
| 18 rear | 3231 → 3065 | 50.25, 51.30, 50.80, 49.96 |

## Whole revision control

The final ABBA run reconstructed the earlier 145 individual parts, original transom depth and plain materials in the same scene for A. B used the full revision. Each block settled for five frames and timed fourteen. Draw counts matched the separate runs and the daylight control images differed from their respective earlier captures by less than 0.001 mean absolute levels per RGB channel. The front of 14 and rear of 18 improved in both orders. The rear of 14 and fronts of 16 and 18 slowed in both. The remaining timings were mixed. Hardware, moving cameras and Windows remain untested.

| Camera | Draws A → B | ms/frame A1, B1, B2, A2 |
|---|---|---|
| 12 front | 2851 → 2827 | 44.70, 44.71, 44.18, 44.22 |
| 12 rear | 3804 → 3648 | 51.95, 50.08, 50.26, 50.19 |
| 14 front | 2304 → 2248 | 36.10, 35.65, 35.73, 36.08 |
| 14 rear | 4184 → 3954 | 58.35, 58.67, 58.21, 57.83 |
| 16 front | 2224 → 2083 | 44.63, 45.07, 46.62, 45.78 |
| 16 rear | 3233 → 3037 | 55.80, 54.26, 54.85, 54.59 |
| 18 front | 2174 → 1967 | 35.06, 35.32, 36.00, 35.58 |
| 18 rear | 3191 → 3065 | 49.73, 49.51, 49.70, 50.10 |

## Tile courses

The [Palema double-roll sheet](https://www.benders.se/globalassets/c4-assets/document/PB-SE-2026-TAK-Palema-2kupig-halvpall-0200-HU.pdf#page=1) gives a working width of 300 mm and a working length of 310–375 mm. The shader uses a 340 mm course along each slope. Paired rolls and row shadows fade separately at distance. Villa 14 needed flat normals per slope because averaging across the hips obscured the tile rows. Villa 18 retains its gable form. The material score rises from 50 to 55 for both, giving each **55/100** provisionally. The ridges still lack physical caps and the tile relief uses paint and roughness only.

[Before on the left and after on the right](../verification/villa-tiles.jpg). The graphical suburban villa test passed with the pinned Linux Compatibility renderer, including normal alignment, seasonal materials, driveway access and parked cars. The headless attempt stopped at the existing pane-to-frame transform check.

Linux llvmpipe at 960 × 760 with a paused world. Each camera alternated the original and revised roof in ABBA BAAB order with six settling frames and twelve timed frames per block. Draw counts matched within each view. These samples measure local rendering cost only.

| View | Draws | Original ms/frame | Revised ms/frame |
|---|---:|---:|---:|
| 14 front | 2414 | 37.03 | 36.68 |
| 14 rear | 3504 | 59.42 | 55.89 |
| 14 night | 369 | 27.86 | 27.79 |
| 14 snow | 2571 | 35.33 | 35.09 |
| 18 front | 2171 | 35.43 | 35.98 |
| 18 rear | 2808 | 48.51 | 48.76 |
| 18 night | 212 | 29.19 | 30.18 |
| 18 snow | 2402 | 50.34 | 46.09 |

## Standing seam roof

[Villa 16 before and after](../verification/villa-steel.jpg). The original eleven ribs ran across the slope. Fifteen folds now follow the sheet to the low gutter in the same mesh and use the snow-aware coated finish. The [Ruukki Classic C profile](https://www.ruukki.com/docs/default-source/system-products-pdfs/global-ruukki/ruukki-classic-c-en.pdf#page=3) informed the 475 mm spacing and 32 mm height. The end folds remain rectangular and the rear needs a garden entrance. Material and provisional overall score rise to **55/100**.

Both graphical and headless tests passed for the four villas. The pinned engine dummy backend returns identity transforms in servers/rendering/dummy/storage/mesh_storage.h. Headless checks now read the exact input arrays for laps, glazing, frames and sills. Graphical checks still use renderer readback. The test also checks that all fifteen seams span the slope in one surface.

Separate Linux llvmpipe Compatibility launches at 960 × 760 saved the comparison images. Draw counts fell by 22 but all four views took longer with other tests running concurrently. A second comparison alternated both roofs within the same paused scene, using the same shader with the coated finish switched off for the old roof. ABBA BAAB with six settling and twelve timed frames per block gave the following means.

| View | Original draws | Revised draws | Original ms/frame | Revised ms/frame |
|---|---:|---:|---:|---:|
| Street | 1973 | 1951 | 44.90 | 45.17 |
| Garden | 2905 | 2883 | 55.12 | 54.76 |
| Overhead | 2878 | 2856 | 46.04 | 46.05 |
| Snow | 3184 | 3162 | 54.98 | 54.50 |

The mixed differences below half a millisecond do not establish an FPS improvement.

## Garden fences

[Street views of 12, 14, 16 and 18, original left and revised right](../verification/villa-fences.jpg). The [Magnus timber fence](https://outl1.se/trastaket-200x100-cm-vit-magnus) informed the spacing and proportions. Each lot now has nine grounded posts supporting six sections. Rails meet the pickets from behind. Each fence uses one MultiMesh. Collision spans and entrance widths are unchanged. The change addresses construction detail only. The four whole-building ratings remain 55/100.

Pinned Godot NG 26443087b on Linux llvmpipe Compatibility at 900 × 720. In each paused street view the original and revised assemblies alternated in ABBA BAAB order with five settling and twelve measured frames per block.

| Villa | Original draws | Revised draws | Original mean ms/frame | Revised mean ms/frame |
|---|---:|---:|---:|---:|
| 12 | 1989 | 1917 | 95.56 | 97.78 |
| 14 | 1309 | 1227 | 59.92 | 55.13 |
| 16 | 1403 | 1303 | 71.98 | 70.80 |
| 18 | 1108 | 1026 | 62.45 | 63.07 |

All views needed fewer draws. Frame times moved in both directions, so this does not establish an FPS improvement.

## Room light and blinds

[Matched views](../verification/villa-glazing.jpg) show the previous finish at left and the shared city glazing shader at right on identical exterior faces. Each house has three views in order, front daylight, front night and rear daylight. Compare the mix of warm rooms and dark windows in the [Kullavik evening photograph](https://www.hemnet.se/bostad/villa-5rum-kullavik-kungsbacka-kommun-vastra-ekekullsvagen-18-21606746). Room assignments are inferred. Villa 18’s two adjacent narrow panes share their lighting and blind setting.

Material rises from 55 to 60 on all four houses for the shaded recesses, blind response and reduced uniform glow. Villa 12 and Villa 16 reach **60/100**. Villa 14 and Villa 18 remain **55/100** on reference likeness. The rear panes are quite dark in shade. The sky gradient is an approximation. Side windows, doors and the separate rear attic window retain the old finish.

Pinned Godot NG 26443087b on Linux software OpenGL at 900 × 720 reported equal draw counts within each of the twelve pairs. Each of the 26 box panes became a two-triangle quad at the former outside surface, saving 260 triangles. No FPS gain is inferred. The villa scenario checked positive winding, outward orientation, rear offsets, shader binding and night and day values alongside driveway, pedestrian and season checks.

## Villa 14 balcony

[Previous and revised views](../verification/villa14-balcony.jpg) show the front, upper corner, underside and winter lighting. Visual references include the [white timber railing examples](https://se.pinterest.com/erkanerkansson/balkongr%C3%A4cke/) and [Röda Grind renovation](https://www.byggahus.se/forum/threads/renovering-roda-grind.306445/page-21). The layout is fitted to the existing slab. Five posts carry a continuous cap with four lower rails and thirty vertical boards. The light string follows the raised cap. Detail rises from 60 to 65. Likeness still limits the overall score to **55/100**. The door glazing remains flat and the house lacks the wing of the architectural comparison.

The railing uses one MultiMesh with 42 boxes instead of 22 separate boxes, adding 240 triangles. Pinned Godot NG 26443087b on Linux Compatibility with llvmpipe at 900 × 720 reported 349 to 286, 2041 to 1984, 2197 to 2150 and 697 to 655 whole-view draws. These separate captures do not establish an FPS change. The villa test checks post bases and board heights. Winter facade tests passed with 22 hosts and 69 decoration meshes.

## Villa 18 trim

[Previous and revised elevations](../verification/villa18-trim.jpg) show the front, both rear corners and winter night. [Caparol’s white timber house](https://www.caparolfarg.se/mala-utomhus-1/inspiration/vita-hus/vitt-sekelskifte-3) informed the contrasting joinery. The muted green-grey is an interpretation to complement the existing door.

Four corner boards now meet a belt at the 3.31 m siding joint on all elevations. Nine surrounds sit behind the white sashes on front and rear walls. The side windows retain their original trim. Colour rises from 65 to 70 and detail from 60 to 65. Likeness remains the limiting score at **55/100**. The bright front wall still shows intermittent dark strokes at the weatherboard edges in both versions.

One 17-part MultiMesh replaces three boxes, adding 168 triangles. Whole-view draw counts in separate pinned Godot NG 26443087b Linux llvmpipe Compatibility captures at 900 × 720 changed from 866 to 862, 1663 to 1659, 3459 to 3456 and 300 to 296. No FPS claim. The villa scenario passed with checks for the siding joint height, corner count, recessed surrounds, seasonal lighting and driveway access.

## Horizontal siding in motion

[Isolation crops](../verification/villa-lap-isolation.png) show Villa 18 at three successive camera offsets of 60 mm horizontally and 14 mm vertically per step. Columns show both treatments, the board shader alone, raised strips alone and plain paint. The broken marks follow the strips. In a 115 × 98 patch between windows at (380, 292), 81, 81 and 80 pixels fell below 160 in 8-bit PIL luminance with strips, both with and without the shader. Without strips the shader kept continuous seams with no pixels below that threshold. A separate launch of the revised scene reproduced the three shader-only patches exactly.

[Eight comparisons](../verification/villa-lap-views.jpg) show the original left and revised right on Villa 18 then Villa 16. The existing shader supplies colour, roughness and normal variation at each course, including on the wall heads. Compare [horizontal timber cladding](https://www.monter.no/trelast/kledning/liggende-kledning). The old strips doubled the seams at close range. Removing them sacrifices physical projection at grazing angles and saves 75 boxes, 900 triangles and six MultiMesh nodes. Scores unchanged.

Pinned Godot NG 26443087b on Linux llvmpipe Compatibility at 900 × 720, paused daylight, ABBA per view, four settling and eight measured frames per block. Draws fell by 5–8 per view. Mean frame time fell in five views and rose in three, with other tests running on separate cores during part of the trial. No consistent FPS result. The revised villa scenario checks the shader origin, spacing and continuity across both wall heads instead of the removed strips. Route, driveway and seasonal checks passed.

## Garden spruces

[Four gardens in street order](../verification/villa-spruces.jpg). Each row compares the previous and revised tree in daylight, then the same pair on a winter night. Reference material includes the [Norway spruce description and photographs from NC State Extension](https://plants.ces.ncsu.edu/plants/picea-abies/) and a [young potted spruce](https://www.ebay.com/itm/274287504367). The procedural model uses layered, downward-sloping branches and a tapering crown with uneven tips. The four stacked cones had no individual branch silhouette.

Each tree has eight staggered tiers of eight forked branches. Vertex colours vary by height and branch without advancing the simulation random number generator. The trunk and boughs share one double-sided surface, 648 triangles per tree. This adds geometry compared with the four low-sided cones and trunk but replaces five mesh instances with one. The separate town-square spruce is unchanged.

Provisional scores for the shared garden model are shape 70, detail 60, colour 65, material 55, likeness 60 and in-game fit 70. Overall **55/100**. The silhouettes are more varied, but the folded foliage still reads as broad facets at close range. Needle texture and snow resting on the branches are missing.

Pinned Godot NG 26443087b on Linux Compatibility with llvmpipe at 900 × 720 reported 8–19 fewer whole-view draw calls across the eight comparisons. No frame rate claim. The villa scenario checked the height and footprint, nondegenerate faces, single surface and all 128 bulb attachments. Driveway and seasonal checks passed.

## Spruce needles and snow

Compare the [Norway spruce reference](https://plants.ces.ncsu.edu/plants/picea-abies/) and [spruce branch photographs](https://kwiatyzdaleka.pl/686-swierk-sadzenie-i-pielegnacja-w-otwartym-terenie-uprawa-swierka-z-nasion.html). Each half of a bough now has texture coordinates in metres. Short tapered strokes vary albedo and roughness and fade as their spacing approaches a pixel. An earlier continuous pattern produced stripes in close views. The shader uses the visible face orientation to keep branch undersides clear, excludes the trunk and reduces snow towards the thin edges. The first snow trial left too little green visible at 85% cover.

[Close views](../verification/spruce-needles.jpg) compare the previous flat finish, dry needles and snow. [All four gardens](../verification/spruce-snow.jpg) show the previous finish at 85% ground snow, new finish at 42% and 85%, and the 85% night view. Snow is a material effect. It does not change the outline or bend branches.

Pinned Godot NG 26443087b on Linux Compatibility with llvmpipe at 900 × 720. The paused capture harness set ground snow explicitly and varied the villa snow input through the daylight update. Compare the old and new finish on the same tree, including zero cover before and after the cycle. The test scenario also changes snow while daylight remains fixed, checks trunk UV exclusion, and verifies all 128 bulb attachments.

Draw counts matched across all 20 pairs. Each of the four thawed RGB images matched its initial zero-cover view exactly. No frame rate claim. The material score rises from 55 to 60 for the seasonal response and detail, bringing the overall score to **60/100**. The folded surfaces remain visible at close range.

## Villa 18 side sashes

The [white house with green windows](https://www.slojdochbyggnadsvard.se/kunskap--fakta/byggnader-och-hantverk/Sahar-fargsatter-du-ditt-hus/exempelhus/hus-12/) and the earlier Caparol reference informed the contrast. The four new surrounds use the existing sage trim batch. Each sash includes a vertical divider and an offset crossbar matching the front. Across villas 12–18, twelve side panes now overlap the frames slightly and use one outward-facing quad per opening, grouped by lot. This removes 120 glass triangles. The four surrounds and eight dividers add 144 triangles, for 24 more overall.

[Matched elevations with the original on the left](../verification/villa18-side.jpg). Sunlit white siding still washes out and side rooms share one light setting. Likeness remains 55. The isolated comparison retains a fixed directional light even in the final view. The villa scenario checks the shared glass material and emission settings separately.

On pinned Linux Godot NG Compatibility with 960 × 760 captures and eight llvmpipe workers, four blocks per view used four settling and twelve measured frames. Draw counts fell from 210 to 203, 169 to 162, 203 to 197 and 162 to 156. Mean frame times in ms changed from 30.39 to 21.49, 32.46 to 24.46, 26.69 to 25.96 and 32.14 to 31.24. Separate runs overlapped other checks and cannot establish an FPS improvement.
Both the headless and graphical villa scenarios passed, including frame geometry, pane orientation, seasonal displays, lighting transitions and driveway clearance.

## Daylight paint and wall orientation

The [Caparol timber house](https://www.caparolfarg.se/mala-utomhus-1/inspiration/vita-hus/vitt-sekelskifte-1) provided a white facade reference. Villa 18 now uses a slightly darker warm white (#c1c2b1) so the sash edges remain distinct in direct sun. [In-game captures](../verification/villa18-paint.jpg) compare the old and revised side, entrance and night views. The bottom row checks the revised rear walls at 16 and 18. The 32 m camera limit excludes distant scenery. The rear elevation still lacks detail. Score unchanged.

Both gables used to face the garden. The street triangles now face +Z and the garden triangles face −Z. The siding shader culls back faces on walls, bays and courtyard prisms. The roof remains two-sided. Triangle construction now takes the final material directly, avoiding an unrelated change to a shared material. Headless checks verified both face normals on villas 12, 16 and 18, the hipped roof exception at 14 and access to 39 infill destinations.

An isolated box and prism test compared the same paint with culling disabled and enabled. Linux Godot NG Compatibility, eight llvmpipe workers, ABBA BAAB, four settling and twelve measured frames per block. Mean ms changed from 9.79 to 9.76, 11.74 to 8.55, 14.22 to 14.59 and 16.14 to 13.45. Between three and eight pixels changed per view. Mixed results do not establish city FPS gains.

## Villa 14 garden windows

The [window crown and muntin photograph](https://www.pinterest.com/pin/690106342872086502/) informed the stepped profile. The earlier [hipped house reference](https://www.eksjohus.se/husmodeller/balans-vinkel-valm/) still differs in plan and balcony proportions. Likeness remains 55.

[Original left and revised right](../verification/villa14-casings.jpg). Two painted jambs per opening meet the existing sill. A wider head board supports a projecting cap pitched ten degrees toward the garden. All sixteen pieces share the existing frame MultiMesh, adding 192 triangles. The villa test checks jamb and sill contact, the head height, cap width, projection and slope.

The pinned Linux Godot NG Compatibility run toggled the appended instances on the same house with a 32 m camera limit. After four settling frames the full-view draw counts matched for each pair at 1,275, 1,177, 1,512 and 671. The final pair shows the night setting. Unchanged draw counts do not establish equal frame times.

## Straight ridge caps

[Benders Nockpanna Rak](https://www.benders.se/sortiment/tak/betongtillbehor/nockpanna-rak/) informed the rounded profile and flared overlap. The dimensions are game approximations. The horizontal ridge on 14 has 13 caps and the longer gable roof on 18 has 26, with 40 mm overlaps. Each roof uses one MultiMesh and a matching snow-responsive material without the double-roll slope pattern. The caps have a 48 m range with a 5 m margin. The diagonal tiles on Villa 14 were added in the following pass. The likeness scores remain 55 because the building footprints and elevations still differ from the references.

[Original left and revised right](../verification/villa-ridge-caps.jpg). Each house has a close daylight view, a wider view and a snow check. Godot NG 26443087b on Linux Compatibility with llvmpipe, 38 m camera limit, 45 degree field of view, four settling frames per capture. Toggling the ridge in the same scene changed total draws from 119 to 122, 195 to 197 and 224 to 226 at 14 and from 138 to 141, 171 to 173 and 345 to 347 at 18. This adds detail at a small submission cost. Frame time was not measured.

The headless and graphical suburban villa scenarios passed, checking the roof selection, overlap, winding, snow updates, seasonal displays and access. The graphical run also checked the combined span and centring.

## Villa 14 hip tiles

[Before and after](../verification/villa-hip-tiles.jpg). The [Benders overlapping cap](https://www.benders.se/sortiment/tak/betongtillbehor/nockpanna-fals/nockpanna-med-fals---0330/) informed the joint direction. The four slopes share the straight ridge batch and snow finish. Each run has 16 tapered caps, broad end downhill. The initial run through the gutter corner exposed two white intrusions in the end face. The revised run stops 20 cm up the diagonal. This first version used overlapping shells at the three-way joints. Overall likeness stays at 55.

Headless and graphical suburban villa tests passed on Godot NG 26443087b. The graphical checks verify orientation, overlap and termination at all four corners. Six Linux Compatibility llvmpipe comparisons held the same camera and toggled the additional instances after the first 13 straight caps. After four settling frames the daylight ridge, street, overhead and winter views held at 119, 177, 994 and 629 draws respectively. Gutter and rear apex close-ups increased from 793 to 795 and 909 to 911. The added 2,432 triangles per full pass reuse the existing mesh. No frame time gain is claimed.

## Three-way ridge junctions

[Comparison with the previous ridge, original left](../verification/villa-hip-junctions.jpg). The [Benders universal hip cap photographed by K-Bygg](https://k-bygg.se/produkt/valmklocka-benders-univ-hans-lert-nrod-valmklocka-natur-naturrod/7340018157611) informed the rounded crown. The skirt follows the three planes at each end of Villa 14. The profile is an approximation. The footprint still limits likeness to 55.

Each narrow end now sits under the preceding tile or one of the two junction caps. Removing its nine triangles on 77 tiles saves 693 triangles. The two caps add 440, reducing the full ridge from 2,926 to 2,673 triangles. Villa 18 retains both ends. The headless test checks triangle counts, crown orientation and shared snow material. The graphical test checks both junction positions and directions.

The Linux Godot NG 26443087b Compatibility comparison alternated the previous and current ridge in one scene, with four settling frames, 38 m camera limit and 45 degree field of view. Total draws were 125 to 128 at the street junction, 177 to 179 from the street, 795 to 796 above the gutter, 817 to 820 at the rear junction, 994 to 996 overhead and 629 to 631 in snow. The 960 × 760 gutter comparison had zero changed pixels. The extra batch costs one to three draws, so fewer triangles alone do not demonstrate higher FPS.

## Villa 18 garden doors

[Six comparisons, previous version on the left](../verification/villa18-garden.jpg). The first two pairs show the garden elevation. The next two show the new doors at walking distance. The bottom pairs check the roof and window changes at 14 and 12.

The tall pale frames and glazed garden opening follow the proportions in the [Tallbacken photograph](https://www.husval.se/hus/eksjohus-tallbacken). The [Ekstrands timber door](https://www.ekstrands.com/sv/fonster/fonsterdorrar/fonsterdorr-tra-utatgaende/) informed the lower panels, glazing bars and handle. The central double door is an interpretation for the existing rectangular [Stjärnhem-style gabled house](https://www.eksjohus.se/husmodeller/stjarnhem/stjarnhem-klassisk/). The rear wall previously had four windows and no garden access detail.

The pair is fixed. Both leaves share one pane and the same blind and lighting as the adjacent ground floor room. The centre stile, two painted panels, raised surrounds, lever, threshold and two stone treads reuse the house's existing batches. The porch, driveway and collision bounds are unchanged. The house still lacks an interior, a furnished terrace and the reference's full landscaping.

Likeness rises from 55 to 60 for the garden elevation. Shape 65, detail 65, color 70, material 60 and integration 65 give **60/100** overall. The estimate concerns the assembled exterior.

### Chimneys and window frames

Six mortar joints now share one MultiMesh at each of 12, 14 and 18. Compatibility draws the opaque window frames before the procedural siding on all four houses. On Linux Godot NG 26443087b with eight llvmpipe workers, compare the reconstructed previous boxes and windows with the revision in the same paused city. Each test uses 960 × 760, 49° field of view, a 38 m camera limit, four settling frames and eight timed frames per block. The two columns give median block means in milliseconds for ABBA BAAB and BAAB ABBA. Draws include the surroundings. Concurrent CPU load varied.

| Camera | Draws | First order | Reverse order |
| --- | ---: | ---: | ---: |
| 18 garden day | 1072 → 1062 | 54.00 → 49.29 | 54.59 → 54.25 |
| 18 garden night | 455 → 445 | 207.61 → 176.27 | 80.23 → 79.61 |
| 18 doors day | 776 → 776 | 76.82 → 77.74 | 80.89 → 81.07 |
| 18 doors night | 157 → 157 | 164.34 → 170.01 | 69.56 → 71.55 |
| 14 roof | 665 → 650 | 76.50 → 73.01 | 68.22 → 70.50 |
| 12 roof | 646 → 631 | 77.70 → 68.64 | 99.60 → 107.73 |

Both wider garden views improved in both orders, with less than 1% improvement in the reverse run. The two close views slowed in both orders despite unchanged draw counts. The roofs saved 15 draws per view with mixed timings. No pixel in either roof comparison changed by more than three levels per RGB channel in either order. These local software-rendered measurements do not establish city-wide or Windows performance.

The villa scenario passed headlessly and graphically, including step contact, shared room lighting in the graphical renderer, mortar placement, saved navigation, driveways and seasonal displays. A separate render priority comparison at 16 returned identical RGB pixels in front and rear views at noon and midnight.

## Villa 14 veranda

The [Eksjöhus entrance photograph](https://www.eksjohus.se/wp-content/uploads/2021/02/balans_eingang_final-1-1-1920x1080.jpg) and [Balans Vinkel Valm design](https://www.eksjohus.se/husmodeller/balans-vinkel-valm/) show a broad covered veranda with square posts, white rails and a central entrance. The revised Villa 14 adapts this composition to the existing yellow house, hip roof and upper balcony. The footprint remains rectangular and the tile colour, siding and upstairs layout differ. The lower roof is a single slope rather than a hip. The white fascia and paired bays give more depth to the street elevation. Provisional scores are shape 70, detail 70, colour 70, materials 60, likeness 60 and integration 65. Overall **60/100**.

[Six matched pairs](../verification/villa14-veranda.jpg) show the original on the left and the revision on the right. The door, number, lantern and approach stay visible. The 8.82 m canopy covers four posts with individual feet and capitals. The concrete decks align with the 0.34 m threshold. Flower beds moved 0.96 m towards the garden. The villa scenario checks both deck obstacles, four supports meeting the beam and 12 clear path positions. Driveway and parked-car checks passed. The winter scenario verified 23 decoration hosts and the seasonal transitions.

The veranda uses two batches with 66 boxes in place of two posts. This adds 768 triangles. The metal parts of the existing garden bench now share one batch instead of 22 separate meshes. Timber slats retain their colour variation. Whole-view draw counts fell in all six captures on pinned Godot NG 26443087b with Linux Compatibility and eight llvmpipe workers at 960 × 760. Separate launches used eight settling frames and four blocks of eight timed frames per view. Other tests overlapped part of the second run. The median block means in milliseconds were mixed.

| Camera | Draw calls | Frame time |
| --- | ---: | ---: |
| Street | 481 → 439 | 74.30 → 81.65 |
| Balcony side | 416 → 374 | 74.40 → 67.78 |
| Bench | 495 → 454 | 76.82 → 78.74 |
| Door | 112 → 106 | 64.18 → 59.74 |
| Driveway | 964 → 922 | 53.02 → 67.11 |
| Winter lights | 286 → 244 | 72.24 → 78.98 |

A separate paused-city run switched only the bench between the original 29 nodes and the revised eight. Each ABBA BAAB block settled for four frames and timed eight. Street, garden, bench close-up, driveway and winter each saved 42 draws except the close-up, which saved 54. Median frame times changed from 62.45 to 54.39 ms, 91.94 to 94.04 ms, 62.10 to 61.73 ms, 70.68 to 76.21 ms and 77.89 to 73.43 ms respectively. Across the five pairs only one pixel differed by more than three levels in any RGB channel. The comparison helper initially left two unparented seasonal nodes from the old script at shutdown. A minimal reproduction confirmed that freeing them cleared the warning. Both normal game captures exited cleanly. No general FPS or Windows claim follows.

## Villa 16 garden glazing

The garden wall had two small horizontal openings under a tall roof. The revised wall uses the broad glazing of [Blink Hus Lunner](https://www.blink-hus.no/hus/lunner), the pale trim against horizontal boards of [Villa 4420](https://byggingenjorsbyran.se/referensprojekt/villa-4420/) and the [AChoice single-pitch roof](https://achoice.se/stenhus-modeller/taktyper/pulpettak/) as design references. The extra upper window is an original interpretation of the space under the high end of the roof.

Two 3.38 × 2.16 m frames have slim sidelights, sloped caps and projecting sills. The upper frame shares its blind and light with the room below. An initial daylight render made the panes look almost black. Only these three panes now pick up a view-dependent sky and lawn tint that fades at night. It approximates outdoor light without rendering a reflected scene.

[Six fixed views with OpenCV absolute differences](../verification/villa16-garden.jpg) show the original, revision and heatmap from left to right. The street view stayed pixel-identical. Detail rises from 60 to 65. Material response and reference likeness remain at 60, limiting the overall score to 60/100. The panes lack reflected garden detail and the garden still has no terrace or path.

The pinned Linux engine passed suburban_villas and hospital_handoff headlessly and with the Compatibility renderer initialized. Checks cover cap clearance, mullions, paired blinds and isolation of the glass effect from other villas and hospital windows.

The revision adds 194 triangles in the existing three batches. At 960 × 760 on Linux llvmpipe the original and revised windows alternated in the same scene (ABBA BAAB, five warmup frames and eight timed frames per block). All eight final captures matched their respective standalone images exactly.

| View | Draws in both versions | Original median ms/frame | Revised median ms/frame |
| --- | ---: | ---: | ---: |
| Garden | 963 | 73.57 | 71.14 |
| Close | 541 | 60.53 | 58.34 |
| Street | 580 | 81.50 | 78.39 |
| Winter night | 402 | 61.14 | 62.91 |

The hospital scenario ran concurrently. The unchanged street view varied by more than the other differences. These timings do not demonstrate an FPS gain or predict Windows performance.

## Sunlight on tile rolls

The [Palema cross-section and photograph](https://www.benders.se/globalassets/c4-assets/document/PB-SE-2026-TAK-Palema-2kupig-0200-HU.pdf#page=1) show two rounded rolls per 300 mm of working width. The game retains the 340 mm course. Reduce the painted highlight and turn the shading normal across each 150 mm roll. The 0.53 peak slope approximates a sinusoidal section with about 25 mm between crest and trough. The original tile edges and the building silhouette are unchanged.

[Fixed Compatibility comparisons and amplified differences](../verification/villa-tile-light.jpg) show the hip at 14 and gable at 18, their two close views and snow at 14. The 12 views included the street, garden, distant and snow-covered roofs on both lots. At distance the maximum RGB difference was 0 and 4 levels, respectively. Under snow it was 0 and 1. The close views show stronger cross-slope shading. The shape of the houses and their correspondence to the design references still limit both scores to 60. Material response rises to 65.

In `tools/villa_tile_lighting.gd`, illuminate the same 0.61 radian slope from opposite directions. At normal incidence the mean absolute red-channel response was 0.0038 with the previous painted rolls on Compatibility. The revised material produced 0.1523 on Compatibility and 0.1501 on Forward+. A flat control stayed below 0.004 and full snow gave zero on both. The old shader fails the minimum 0.04 relief check.

## Closed roof faces

Villas 16 and 18 use closed panels. The other roofs have open elements, including the thin hip surface on Villa 14. The ridge and hip caps also need two-sided shading. Keep those surfaces two-sided and use a shared shader include for both face modes. The initial Forward+ trial produced differences along the eaves, so only Compatibility skips the concealed sides.

For a paired comparison on Linux with Godot NG 26443087b and the integrated Radeon, use a fresh absolute XDG data, cache and config directory for each run. Keep the Mesa shader cache warm and use the same display. Repeat with `-- --flip`.

```sh
godot-4.8 --display-driver x11 --audio-driver Dummy --rendering-method gl_compatibility \
  --resolution 960x760 --windowed --disable-vsync --fixed-fps 60 \
  --script res://tools/villa_roof_profile.gd
```

This pauses the simulation and alternates the same roof material with back faces enabled or disabled. It leaves the tile normal change active in both variants. Each of six camera positions per villa uses eight blocks, seven settling frames and 24 timed frames per block. The preceding prototype averaged 5.658 → 5.547 ms and 5.888 → 5.769 ms in reverse order. Both orders matched 12 image pairs byte for byte. The changes were small and some views were slower. The first integrated timing run overlapped a Forward+ capture and is excluded.

| Integrated run | Mean ms, two-sided → closed | Median ms | Faster pairs | Identical frames |
| --- | ---: | ---: | ---: | ---: |
| ABBA BAAB | 14.394 → 14.215 | 13.991 → 13.519 | 22/48 | 12/12 |
| BAAB ABBA | 10.047 → 9.963 | 9.558 → 10.117 | 24/48 | 12/12 |

The closed surfaces avoid processing their backs. Mean times fell in both orders, but the median changed direction and host load rose substantially between measurements. Villa 18 was slower in the first order and Villa 16 in the second. These data do not establish a reliable FPS gain, simulation performance or Windows behaviour.

The final suburban villa test passed headless and on Forward+ with both seasonal displays, four driveways and the two parked cars. It also checks that the ridge caps use the two-sided finish.
