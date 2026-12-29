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
