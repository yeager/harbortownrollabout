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
