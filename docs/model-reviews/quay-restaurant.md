# Quay restaurant

[Daylight and night comparison, original on the left](../verification/quay-upper-glass.jpg). The upper windows used the same luminous material as the dining lamps. Six bays appeared almost white at night and solid brown by day. The replacement uses the existing city window shader with recessed blinds at different heights, a sky gradient and warm room lighting. The third bay remains dark. The [Hammarby Sjöstad district photographs](https://www.fabege.se/en/our-city-districts/stockholm/hammarby-sjostad/) provide waterfront context. No exact building match has been established.

Initial exterior rating **55/100**. Shape 65 for the two-storey silhouette and roof lantern, detail 65 for the sills, mullions and terrace furniture, color 65 for the timber and warm lighting, material 60 for the simplified sky response, likeness 55 pending direct facade comparison, integration 65 for the checked sightlines and day/night transitions. Upper rooms are simulated. The rear was unreviewed at this stage.

Seven box meshes became one surface of seven outward-facing quads, reducing pane geometry from 84 triangles to 14. The opaque surrounds remain behind them. The south quay scenario checks all 28 corners, orientation, the unlit bay and the lighting cycle.

Linux Godot NG 26443087b Compatibility on eight llvmpipe workers. Alternate the old and new panes in the same paused city in ABBA BAAB order. Four settling frames and eight timed frames per block.

| View | Draws | Mean ms |
| --- | --- | --- |
| Day front | 437 → 427 | 65.11 → 57.62 |
| Day oblique | 2,569 → 2,554 | 115.52 → 108.62 |
| Night front | 764 → 751 | 79.17 → 85.90 |
| Night oblique | 1,447 → 1,436 | 93.58 → 98.49 |

Both night comparisons were slower. Fewer submissions do not establish an overall FPS improvement.

The six restaurant visibility views matched exactly with occlusion disabled, enabled and restored (9,698 → 6,381 → 9,698 draws).

## Service facade and terrace sashes

[Six comparisons with the previous version on the left](../verification/quay-service.jpg). The rear wall previously had two uninterrupted bands of brown. The new elevation uses the pale divided windows and dark timber contrast visible at [Kolviksstrands Gård](https://www.skargardsstugor.se/sv/hyra-hus-i-stockholms-skargard/mellersta_skargarden?id=764). [Visit Sweden’s island accommodation photographs](https://visitsweden.com/where-to-go/middle-sweden/stockholm/cabins-glamping-accommodation-stockholm-archipelago/) informed the repeated window spacing. The restaurant is fictional. Its flat roof, terrace and contemporary ground floor differ from the pitched roofs and traditional siding in the references.

Five upper windows align with four lower windows and a central pair of fixed kitchen doors. The narrower lower windows sit above counter height. Glazing uses one surface with nine outward-facing quads and different blind settings. Three groups hold the painted frames, door leaves and hardware. The handles project from the kick-plated doors. The original guest entrance and solid service rooms are unchanged.

The terrace retains seven window bays. Three MultiMeshes replace 56 separate boxes for the surrounds, oak trim and folded sills. They share the tower lobby's opaque draw priority on Compatibility. The two sides have separate bounds.

Current exterior rating **60/100**. Likeness rises from 55 to 60 for the timber and divided window composition on the service side. The plain lower wall and missing paved delivery route still limit the comparison. Shape 65, detail 65, color 65, material 60 and integration 65 remain unchanged.

### Rendering comparison

Godot NG 26443087b on Linux with Compatibility, eight llvmpipe workers and a 960 × 760 viewport. In the paused city, alternate the previous trim from bad41c68 without rear fittings (A) and the current facade (B). Each camera uses ABBA BAAB and a separate BAAB ABBA run. Values are median block means in milliseconds, with four settling frames and eight timed frames per block. Draws include the surrounding city. Other CPU workloads were active.

| Camera | Draws | First order | Reverse order |
| --- | ---: | ---: | ---: |
| Day rear | 1972 → 1928 | 63.13 → 60.58 | 194.29 → 180.16 |
| Night rear angle | 2118 → 2123 | 75.44 → 72.83 | 114.70 → 134.77 |
| Day terrace | 1088 → 989 | 87.51 → 84.69 | 74.37 → 77.42 |
| Night terrace | 1068 → 968 | 83.68 → 78.44 | 97.91 → 84.45 |
| Day terrace angle | 1886 → 1788 | 202.84 → 190.42 | 133.80 → 123.34 |
| Night terrace angle | 1492 → 1409 | 221.81 → 225.11 | 105.10 → 106.21 |

Day rear, night terrace and day terrace angle improved in both orders. The angled night terrace slowed by 1.0–1.5% in both. The other results changed direction. CPU load varied substantially between runs. This does not establish a city-wide FPS gain or predict hardware GPU or Windows performance.

In both runs the straight terrace comparisons had zero pixels with any channel changing by more than three levels out of 255. The oblique terrace comparisons had seven such pixels by day and six at night out of 729,600. The rear changes are intentional.

The south_quay scenario passed headlessly and graphically, including rear pane orientation and blind settings. Graphical checks covered sill positions, slope and door bounds. The headless building_occlusion scenario verified all 152 occluders.

## Kitchen approach and lower siding

[Before and after, service elevation, approach and night view](../verification/quay-kitchen-approach.jpg). The [exterior photograph of Kolviksstrands Gård](https://www.skargardsstugor.se/sv/hyra-hus-i-stockholms-skargard/mellersta_skargarden?id=764) shows pale corner boards against dark red horizontal siding. The restaurant uses that contrast at the ends of the service facade. Eighteen thinner timber courses fit behind the lower frames and door jamb. The boards and corner trim reuse the two existing instance groups.

The fixed service doors now face a 3.34 × 2.8 m landing connected to the tower promenade by a 2.1 m wide walk. Both pieces share the promenade's weather material and walking height. The path layout is a game design choice.

Linux Godot NG 26443087b, Radeon Compatibility, 960 × 760, seed 74. Compare six fixed cameras by day and night against 9b4d043e, before the independent vehicle update. OpenCV found no changed pixels in either terrace view. The service elevation, oblique rear, doorway and overhead views show the new boards and paving. The far end view is mostly obscured by the boundary wall. Across all twelve captures, the two terrace views retained their draw counts, nine views added two draws and the night doorway added three. No timing improvement is claimed.

Provisional exterior rating **63/100**. Shape 65, detail 68, colour 65, material 64, likeness 63 and integration 67. The continuous siding, pale corner boards and connected path improve the service side. The end walls still have broad plain areas and the loading doors lack hinge detail.

## Terrace string lights

The [commercial black cable and warm globes](https://www.lights4fun.co.uk/products/pro-connect-135m-270-warm-white-connectable-festoon-lights-black-cable) are a visual reference for the terrace. Keep the existing 35 cm spacing and six hanging spans. The provisional exterior rating remains **63/100**. This pass targets rendering cost.

The station inventory attributed 410 draws to the restaurant with no drift on restoration. The string alone had 135 mesh nodes. One hanger batch and three batches per span cover 42 cable sections, seven hangers, 43 sockets and 43 bulbs. Only the cylinder axis changes length. Each joint retains half a radius of overlap and all bulbs still share the restaurant's night emission.

Compare against f67d7d10 in the same scene on Linux AMD integrated Radeon, Godot NG 26443087b Compatibility, 960 × 760, VSync off. Seed 74, 60 warm ticks, then 360 throttle ticks before freezing the world with the HUD and adaptive resolution off. Switch only the strand's layer masks in ABBA BAAB order over 32 blocks per view. Let eight frames settle and measure twelve per block. The close camera at (85, 2.4, 86) looks toward (90.26, 2.55, 91). FPS uses frames divided by elapsed time.

The first trial used four batches across the full strand. That saved 131 draws at the station, but up close it submitted 13,712 extra primitives by day and 14,040 at night. Dividing the wire, sockets and bulbs at the suspension points allows partial culling. Each intermediate anchor owns only one globe. The initial six-span timing run stalled at shutdown after capture and was stopped. Discard its timings.

The repeat finished normally. Counts are frame medians. GPU time is the mean in milliseconds.

| View | Draws | Primitives | GPU ms | FPS | Faster pairs |
| --- | --- | --- | --- | --- | --- |
| Station | 12,837 → 12,721 | 1,788,723 unchanged | 39.47 → 38.31 | 21.62 → 22.00 | 11/16 |
| Terrace day | 759 → 565 | 250,644 → 255,188 | 8.67 → 8.87 | 81.56 → 79.77 | 7/16 |
| Terrace night | 689 → 496 | 176,324 → 179,180 | 13.37 → 13.86 | 56.69 → 55.58 | 8/16 |

Keep the six spans for the lower submission count, 116 fewer scene nodes and the measured station result. Both close views were about 2% slower on average. Paired results varied under shared load. No general live driving or Windows speedup is established.

The transformed render triangle positions matched exactly across all 135 original pieces. Use the render arrays because Godot rounds collision vertices to 0.1 mm. Paired station images matched exactly. OpenCV found no daylight terrace pixels and only one night pixel with any channel changing by more than eight levels. The bulbs still glow at night with emission energy 2.4 and turn off by day. Both headless and graphical runs of `tests/south_quay.gd` passed, including lighting, both berths and the boat patrol. The graphical run also checks all span endpoints, radii and overlaps.
