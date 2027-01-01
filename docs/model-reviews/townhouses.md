# Police yard townhouses

[Four matching views, original left and revised right](../verification/townhouses.jpg) show the yard, opposite street, summer night and winter night. The five homes run west to east at z = −38 m. Numbers 1 and 5 have exposed gables. The rust, sand, pale green, rust and sand finishes repeat by design.

The [Ålstensgatan archive](https://stockholmskallan.stockholm.se/post/6394) and [Stockholm's Grimsta heritage assessment](https://meetingspublic.stockholm.se/welcome-sv/namnder-styrelser/kommunstyrelsen/mote-2024-05-15/agenda/bilaga-miljokonsekvensbeskrivning-kulturmiljo-grimsta-12-solleftegatanpdf-18456?downloadMode=download#page=22) are references for row spacing and repeated house forms. This fictional row has no exact photographic counterpart.

At the first review all five scored **50/100**. A continuous ridge replaces overlapping roof sections. New street doors, framed glazing, varied blinds and intermittent warm rooms improve the silhouette and night views. Address plaques clear the windows. The original roof and wall finishes lacked tile and plaster relief. Door designs repeat and the yard fence limits approach. Doors are decorative.

## Linux checks

Godot NG 26443087b Compatibility on llvmpipe with eight workers at 960 × 760. The paused city used a 56 m far plane. Three ABBA rounds per view compared the old and new detail meshes with the revised plaques held constant. Each block settled for four frames and timed six.

| View | Draws before → after | Mean ms before → after |
| --- | --- | --- |
| Yard | 3031 → 2985 | 62.65 → 64.51 |
| Street | 5316 → 5275 | 53.41 → 53.10 |
| Summer night | 1086 → 1061 | 33.63 → 33.75 |
| Winter night | 1051 → 1022 | 54.92 → 55.65 |

Draws fell in every view. Three views took longer on average. No frame rate gain established.

## Shared walls

[West and east ends before and after](../verification/townhouse-ends.jpg). Five 5.3 m shells at 5.4 m spacing left four 10 cm gaps. The inner walls now meet halfway while the outer edges stay at −44.65 and −17.75 m. Two outward-facing triangles close the roof ends in place of five solid prisms. The material score remains unchanged.

The same Linux ABBA protocol compared the two shell designs with identical facade details and fixed occluders. The yard camera moved west to inspect the opposite gable. Draws fell by 6, 7, 4 and 4 respectively. Mean ms changed from 77.83 to 82.45 in the west yard, 61.66 to 59.17 on the street, 35.02 to 34.24 on the summer night and 58.12 to 58.53 on the winter night. Timing was mixed.

## Twin-roll roof tiles

[Four in-game comparisons](../verification/townhouse-tiles.jpg) show the original on the left. The [Benders Palema product photograph and data sheet](https://www.benders.se/globalassets/c4-assets/document/PB-SE-2026-TAK-Palema-2kupig-0200-HU.pdf) informed the two curved rolls, red finish, 300 mm cover width and 310–375 mm course spacing. This fictional roof fits 90 tiles across 27.15 m and 12 courses down each 4 m slope. The modeled cover dimensions are approximately 302 × 333 mm.

Run `python3 tools/build_townhouse_tiles.py` with NumPy and Pillow to reproduce both 384 × 256 maps. The colour map varies the firing tone and darkens overlaps. The tangent-space normal map turns the highlights across each roll. Both slopes face their eaves and share a single 36-triangle surface with the ridge. No photograph is bundled. The edges still have straight silhouettes, the plaster walls are flat and all five doors retain the same design.

The anisotropic prototype took 72.86 ms in the elevated close view against 67.78 ms with the original. Linear mipmap filtering narrowed this to 66.09 against 65.49 ms in a second trial. The final comparison below also corrects the exposed lip normals. Godot NG Compatibility on Linux llvmpipe with eight workers, 960 × 760, paused city and a 56 m far plane. Swap only the roof mesh for three ABBA rounds per view, four settling and six measured frames per block, 36 timed frames per variant per view.

| View | Draws both | Before ms | After ms |
|---|---:|---:|---:|
| Yard | 2978 | 62.28 | 62.39 |
| Street | 5189 | 52.06 | 52.44 |
| Elevated | 1911 | 67.08 | 67.32 |
| Winter night | 1006 | 56.63 | 55.98 |

The first three timings rose slightly. No speedup established. The access test checked the assembled roof, both texture mip chains, all four UV corners on both slopes and 2 m clearance at 39 existing destinations. All five homes share the revised finish. Their provisional material and overall ratings increase from 50 to 55. The winter view shows the eaves from below and does not verify snow on the tiles.

## Entrance hardware

The [Ålstensgatan 102 photograph](https://www.boneo.se/bostad/id-3586076-radhus-5rum-alsten-bromma-alstensgatan-102) shows how a contrasting surround separates an entrance from the plaster wall. The lever, letter plate and two glazing layouts are original details for this row. [Six in-game comparisons](../verification/townhouse-doors.jpg) show the previous version on the left. The yard fence obscures parts of the north-facing doors.

Each entrance has a lever on a narrow plate, mirrored to face inward across the door. Homes 1, 3 and 5 have divided glass above the letter plate. Homes 2 and 4 retain single panes. The doors remain decorative. Modeled detail rises from 55 to 60 on each house. Flat plaster and limited resemblance to the reference still constrain materials and likeness to 55. Each provisional overall score remains **55/100**.

A shared five-sided mesh omits the face embedded in the wall, casing or door. Applied to the frames, mullions and sills of 48 windows and the flush door parts, this reduces the combined detail meshes from 2,480 to 2,412 triangles including the new fittings. Both versions use five material batches. The access test checked the submitted lever and letter plate corners on both faces of all five houses, glazing direction, addresses and clearance at 39 destinations.

Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 960 × 760. The paused city retained its walls, plaques and occluders while the detail meshes alternated against 9162d86b. Three ABBA rounds per view, four settling and six timed frames per block gave 36 timed frames per variant per view.

| View | Original ms | Revised ms | Draws in both |
| --- | ---: | ---: | ---: |
| Yard | 83.50 | 78.07 | 2979 |
| Street | 77.13 | 75.79 | 4506 |
| Summer night | 57.59 | 53.73 | 924 |
| Winter night | 89.90 | 85.91 | 1003 |
| Street entrance | 109.36 | 106.84 | 10724 |
| Yard entrance through fence | 73.20 | 77.73 | 750 |

The close yard view regressed. Five lower means in static views do not establish an overall gameplay FPS gain.

## Continuous plaster

The [Björnsonsgatan 147 exterior in Bromma](https://www.notar.se/kopa-bostad/objekt/5L22J00RHR09ADBN) informed the uninterrupted painted wall areas and contrast with window surrounds. It is a finish reference only. The [six paired city views](../verification/townhouse-plaster.jpg) show the flat paint on the left and the new surface on the right. The two close views show the green entrance and the rust gable.

The five houses use the existing mineral albedo and fine-grain normal and roughness maps. A 1.15 color multiplier compensates for the gray mineral texture. Each gable shares the finish of the corresponding end house. The tangent follows the direction of increasing U on that side of the box. V continues above the eaves at the same scale as the 5.1 m wall. The test compares UVs at both joins on both gables. All 61 occluders fit inside their shells and the access test retained clearance for 39 destinations.

Material response rises to 60 on all five homes. Overall scores remain 55 because the repeated elevation, plain foundations and identical window spacing still limit architectural likeness. A small dark mark on the exposed roof ridge remains visible in the close gable view.

Linux Compatibility on pinned Godot NG 26443087b with eight llvmpipe workers at 960 × 760. Three ABBA rounds per view, four settling and six timed frames per block, 36 timed frames per finish. Only the seven material overrides changed in the paused city. The control used the original colors and roughness on the same geometry including the newly assigned gable UVs.

| View | Flat ms | Plaster ms | Draws in both |
| --- | ---: | ---: | ---: |
| West yard | 115.19 | 106.12 | 4125 |
| Street | 74.40 | 71.12 | 4521 |
| Summer night | 52.15 | 52.79 | 924 |
| Winter night | 100.13 | 98.18 | 1003 |
| Street entrance | 113.82 | 109.25 | 10748 |
| West gable | 81.95 | 84.19 | 2565 |

The close gable and summer night views were slower. The mixed timings do not establish a driving FPS improvement.

## Street canopies and ridge

The [Vällingbyvägen 73 exterior](https://www.hemnet.se/salda/radhus-5rum-vallingby-centrum-stockholms-kommun-vallingbyvagen-73-5386410307777176993) provides Stockholm row-house context. The [Byggahus entrance roof discussion and photographs](https://www.byggahus.se/forum/threads/aterskapa-entretak-pa-40-50-tals-trahus-bilder-och-tips-efterlyses.337049/page-2) informed the shallow projecting roof and narrow paired supports. The dark brick-colored plinth is an original choice that visually connects the five units and separates plaster from the pavement. It shares the chimney finish and lacks individual brick joints.

[Six comparisons](../verification/townhouse-shelter.jpg) show the previous design on the left. The five street entrances have a shallow fall toward the street and a folded drip edge. The opposite entrances remain clear of the yard signs. A first rectangular cap closed the opening above the gable but cast a square shadow. The [final ridge close-up](../verification/townhouse-ridge.jpg) shows the outer strips following the roof slope with a small central flat and a 6 mm end projection. A thin shadow remains under the lip. Reference likeness rises from 55 to 60 on all five homes for the more distinct entrance and foundation treatment. The shared window spacing and simplified materials still limit overall quality to **60/100**.

The access test probes the cap at both ends, checks both plinth corners and measures overhead clearance and drainage direction at three lateral positions per door. All 39 destination clearances and 61 occluder bounds passed. The detail geometry increased from 2,412 to 2,680 triangles while retaining five material batches.

Linux Compatibility, pinned Godot NG 26443087b, eight llvmpipe workers at 960 × 760. Three ABBA rounds swapped only the detail group against 2e624e9d in a paused city. Each block settled for four frames and timed six, giving 36 frames per variant per view.

| View | Original ms | Revised ms | Draws before → after |
| --- | ---: | ---: | ---: |
| Yard | 141.23 | 135.02 | 2979 → 2979 |
| Street | 97.79 | 85.80 | 4506 → 4506 |
| Summer night | 54.83 | 52.68 | 924 → 924 |
| Winter night | 84.71 | 83.98 | 1003 → 1003 |
| Street entrance | 116.99 | 134.02 | 10377 → 10377 |
| West ridge | 81.04 | 73.11 | 2276 → 2277 |

The close entrance was slower and the ridge view added a draw. These mixed static timings do not establish a driving FPS improvement.

## Window and door profiles

The trim builder used to remove rear triangle indices but still copied four unused vertices into every instance of the profile. Reindexing the shared profile once reduces the ivory batch from 4,560 vertices to 3,840 and painted metal from 1,080 to 1,040. The five material batches now use 5,344 vertices in total, down from 6,104. All 2,680 triangles remain. A comparison of the two revised batches against cbd16e78 matched every submitted triangle by position, normal and UV. The access test also checks that every vertex in each batch has an index.

### Rejected alternatives

- At the nearest isolated window, median frame time with both panes and trim was 30.09 ms. Hiding panes gave 22.20 ms and hiding trim gave 18.33 ms. The latter two runs change coverage and shadows. Their differences are not additive.
- A separate blind shader without the entrance branch kept the four captures identical. The initial isolated close view improved to 26.92 ms, but the wider view rose from 14.81 to 17.41 ms. In the paused city the close median rose from 72.72 to 87.00 ms. Retain the shared shader.
- Suppressing glass shadows changed pixels in three isolated views. Removing 96 downward-facing triangles inside the sills changed the shading below the windows in two city views, especially at night. Keep both sets of shadow casters.

### Compact profile verification

Pinned Godot NG 26443087b on Linux Compatibility, llvmpipe with eight workers at 960 × 760. The paused city used a 30 m far plane. The camera stayed fixed while both batches swapped together in ABBA BAAB order. Each block settled for four frames and timed seven. The original and compact meshes used the same materials. A separate headless build check timed 120 builds per version in each order. Median build time changed from 1.327 to 1.268 ms and from 1.683 to 1.748 ms in reverse order.

| Camera | Draws | Original median ms | Compact median ms |
| --- | ---: | ---: | ---: |
| Street window | 2308 | 113.01 | 101.38 |
| Entrance | 1661 | 125.30 | 126.54 |
| Whole row | 631 | 65.34 | 64.02 |
| Night yard | 55 | 54.47 | 53.70 |
| West gable | 40 | 37.10 | 37.30 |
| East gable | 49 | 34.08 | 40.03 |

All six RGB comparisons were pixel-identical. The city access check passed for 39 destinations and the building check verified 152 occluders. The measured saving is vertex storage. Frame times were mixed, with no established FPS or Windows gain. Visual scores stay unchanged.

## Brickwork and drainage

The five chimney stacks and continuous plinth now share the library brick shader. Its 265 × 77 mm course spacing approximates the 250 × 62 mm exposed brick face in [Wienerberger’s chimney brick guide](https://www.wienerberger.se/content/dam/wienerberger/sweden/marketing/documents-magazines/instructions-guidelines/SE_MKT_DOC_FAC_Skorstenstegel_Murtegel.pdf). The shader adds staggered joints, subtle clay variation and 1.2 mm of simulated mortar relief.

Eight 90 mm round pipes replace square strips. Two collars per pipe attach to short wall supports based on [Lindab’s SSVU collar](https://www.lindab.se/produkter/byggprodukter/takavvattning/stupror/ssvu/). The first straight layout crossed the police yard fence. Each pipe now runs 120 mm closer to the wall below the eaves and bends out to meet the gutter.

[Seven fixed cameras](../verification/townhouse-drains.jpg) show the original, revision and OpenCV absolute RGB differences from left to right. The masonry reads most clearly at the chimney and street base. The yard view shows the pipes behind the rails. The access test probes both sides of the row at four heights and checks the lower pipe envelopes against the rear fence. All 39 destinations retained clearance and 154 building occluders fit their shells.

The five homes move from 60 to **63/100** for modeled fittings, brick relief and fence clearance. Likeness remains the weakest axis because the windows and doors repeat and the references cover individual components only.

### Frame cost

Linux AMD integrated graphics, Godot NG 26443087b, Compatibility, 960 × 760, paused city, fixed 48° camera and 38 m far plane. The row still uses five material batches. Geometry rose from 2,680 to 3,672 triangles. Draw counts matched in all seven views. The first night comparison left the baseline panes in daylight mode. The replacement images and results below use the same pane lighting for all three variants. Each camera ran six 60-frame blocks per variant in all six permutations of the three versions, with six settling frames before each block.

| View | Original median ms | Shipped median ms | Experimental LOD median ms | Draws |
| --- | ---: | ---: | ---: | ---: |
| Street row | 6.84 | 7.08 | 7.68 | 1654 |
| Night yard | 11.80 | 12.06 | 11.65 | 856 |
| Street plinth | 9.63 | 9.95 | 9.77 | 354 |

A 14 mm mesh LOD cut 704 triangles per distant pass by omitting 16 collars and their supports. Native index checks confirmed only fitting vertices were removed. All five close views matched the shipped version exactly. The street and yard differed in 40 and 57 pixels respectively. The experiment improved the yard timing but slowed the street view, so 0.3.13 retains the full fittings. No gameplay FPS or Windows performance gain is established.
