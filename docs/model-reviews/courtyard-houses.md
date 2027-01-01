# Western courtyard houses

[Original left and revised right](../verification/courtyard-houses.jpg) in front daylight, rear daylight, summer midnight and winter midnight. The [TräGuiden facade reference](https://www.traguiden.se/underhall/ytbehandling-och-underhall/utforande---utvandigt/nymalning-av-olika-byggnadsdelar/fasader/) and [local villa study](villa-timber.md) guided the vertical timber finish. The two houses are fictional. The scores reflect architectural comparisons, with no surveyed original for either house.

- **Green house, 55/100**. The pergola and darker boards give the entrance a distinct silhouette. The roof remains plain and the rear elevation lacks a garden door.
- **Ochre house, 55/100**. The first review scored 50 because the cream trim blended into the siding and both rear elevations were identical. The bare entrance deck still needs work.

The old side sills reached 3.55 m from the wall centre on a 3.30 m half-depth shell. The new openings sit at ±1.60 m. The outer sill edges have 85 cm to spare. The access test checks the actual side pane vertices and includes the extra 25 cm of sill on either side. Door pulls now reach the backing. The two houses share 28 glazed quads with the apartment shader. Blinds and light levels vary by opening. Eight corner trims and continuous shader courses replace 52 strips that stopped at the gables.

## Performance

Godot NG 26443087b on Linux Compatibility, Xvfb 960 × 760 and eight llvmpipe workers. Separate full-city launches with fresh XDG paths and warm shader cache, six settling frames then twelve timed frames. Draw counts remained 572, 2,606, 52 and 109. Mean ms per frame were 23.27 → 23.28, 34.58 → 33.17, 23.17 → 22.10 and 24.13 → 24.79. Full-scene results are mixed.

The isolated lot fell from 6,212 to 5,404 triangles. A temporary probe compared a1dc3b3b and the revision in the same scene under one directional light, using offsets (5, 3, 16), (−8, 4, −16) and (−4, 2, 15) from local (0, 3, −1.6). The third view used dim light and night emission. Each view ran four ABBA rounds, five settling and 24 timed frames per block. Mean ms per frame fell from 13.17 to 10.79, 10.75 to 8.39 and 16.26 to 12.47, with unchanged draw counts of 48, 41 and 50. All eight paired blocks per view favoured the revision. This measures the entire lot revision together on the software renderer.

The headless city access test passed for 39 destinations and 28 paths. Winter facade checks passed for 22 hosts including the courtyard glass and four paper stars.

## Rear windows

[Before left and after right](../verification/courtyard-trim.jpg). The ochre boards now contrast with the cream trim in sunlight. Two narrower upper openings repeat the front rhythm while the green house retains a wide rear window. The lower windows and winter star anchors stay in place. The isolated test omits terrain and deck surfaces.

The courtyard now shares the shop materials that use mesh UVs for roof, steel, sandstone and trim. The timber board shader is unchanged. The extra window brings the isolated lot from 5,404 to 5,454 triangles. Long surfaces can stretch detail grain.

Compared with 41b41f1e on Linux Godot NG 26443087b Compatibility, eight llvmpipe workers at 960 × 760 with ambient fill. Four ABBA rounds per view, five settling frames and ten measured frames per block. Mean ms changed from 8.66 to 8.10 in front daylight, 7.00 to 6.61 in rear daylight and 7.53 to 6.82 in dim rear lighting. Draw counts remained 48, 41 and 37. These timings apply only to the isolated courtyard. Access checks verified the rear glass corners and winter checks passed for all 22 hosts.

## Standing seams

[Front and rear comparison, original left](../verification/courtyard-roofs.jpg). The narrow ribs in the [Plannja roof reference](https://www.plannja.no/konsument/produkter/b%C3%A5ndtekking) guided the transition from mottled sheets to parallel seams on both pitches. Both houses share a graphite version of the hangar roof shader, with steel ridge caps and cream bargeboards. The winter cable moved 80 mm outward. Each house now scores 60/100 for the complete exterior. Shape 65, detail 65, color 65, material 60, likeness 60 and integration 65. The seams affect shading only. Gutters are still missing.

The isolated test above used offsets (5, 9, 14), (−8, 5, −16) and (3, 1, −14), ten timed frames per block and four ABBA rounds. The roof and trim raised lot geometry from 5,454 to 5,574 triangles. Mean frame times changed from 10.07 to 9.72, 8.31 to 8.55 and 9.93 to 9.92 ms. Draw counts changed from 49, 36 and 37 to 49, 37 and 38. Results are mixed. The isolated test excludes seasonal decorations and ground surfaces.

[Winter daylight and night](../verification/courtyard-roof-winter.jpg) show the finished decks and gable lights. The access test covers all 96 roof vertices, including overhangs. The seasonal test checks bulb clearance from the trim and passed across 22 hosts.

## Painted courtyard windows

[Mockfjärds side-hung timber window](https://mockfjards.se/fonster/trafonster/prima-sidohangt) guided the pale painted surround, inset sash and projecting sill. Both courtyard houses previously used sandstone surrounds and mineral-textured frames. Their 27 openings now share the trim paint with the corner boards and bargeboards. The sill falls outward ten degrees and projects about 9 cm past the mullion. The foundation retains its sandstone finish.

[Before on the left and after on the right](../verification/courtyard-paint.jpg). The access scenario checks the paint map and counts pitched sill tops in the merged mesh. Building occlusion and seasonal facade checks passed. Both exteriors remain at 60/100 pending further work on detailing and likeness, including missing gutters.

The first paint pass used triplanar mapping and took longer in all four views. The retained version uses the box atlas with two repeats per broad face. Isolated Linux Compatibility test on Godot NG 26443087b with eight llvmpipe workers, four alternating ABBA and BAAB blocks per view, five settling frames and 24 timed frames per sample. Mean frame times in image order changed from 21.85 to 22.24, 22.77 to 22.36, 16.15 to 15.59 and 21.77 to 22.17 ms. Geometry stayed at 5,574 triangles. The mixed timings do not establish an FPS improvement.

## Courtyard roof drainage

The [Lindab roof drainage guide](https://www.lindab.se/globalassets/commerce/lindabwebproductsdoc/assets/production/ztgwnmi5zdgtngq3ns00mwqxlwi5otytzgy2mzq0mtq2nzlh/5250066606480905283/roof_drainage_system_technical_se.pdf?v=1755392994#page=1) informed the half-round channel, tapered outlet, offset pipe and wall clips. The [Plannja FAQ](https://www.plannja.se/konsument/support/faq) informed the 125 mm gutter and 90 mm pipe proportions. All four pipes disappear into the ground. Drainage is visual only.

[Before, after and OpenCV absolute difference](../verification/courtyard-drains.jpg) shows six daylight views and two night views on Linux Radeon Compatibility, Godot NG 26443087b, 960 × 760, fixed cameras and seed 74. The bends clear the rear windows. The graphite finish separates the eaves from the lighter roof even at night. Both houses move from 60 to 63 overall. Detail reaches 70 and likeness 65. Material response reaches 63 for the contrasting brushed drainage and lighter standing seams. Uniform siding and the lack of weathering around the outlets still limit realism.

The drains add 1,168 triangles to the existing steel surface. Reusing the garden mesh for 26 small flower heads saves 1,040 triangles, leaving 128 extra per lot before render passes. The flowers look slightly more angular in close crops. Comparing the two drainage variants, at most 240 pixels per view changed by more than 10 channel levels. Draw calls matched the original in all eight views. Submitted primitives rose by 256 to 1,424 depending on the view. No frame rate gain is claimed.

The city infill access test checks joint coordinates and a single steel surface. It also confirmed clearance for 39 destinations. Winter facade lights and building occlusion tests passed.
