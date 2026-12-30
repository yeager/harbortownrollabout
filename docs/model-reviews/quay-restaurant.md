# Quay restaurant

[Daylight and night comparison, original on the left](../verification/quay-upper-glass.jpg). The upper windows used the same luminous material as the dining lamps. Six bays appeared almost white at night and solid brown by day. The replacement uses the existing city window shader with recessed blinds at different heights, a sky gradient and warm room lighting. The third bay remains dark. The [Hammarby Sjöstad district photographs](https://www.fabege.se/en/our-city-districts/stockholm/hammarby-sjostad/) provide waterfront context. No exact building match has been established.

Provisional exterior rating **55/100**. Shape 65 for the two-storey silhouette and roof lantern, detail 65 for the sills, mullions and terrace furniture, color 65 for the timber and warm lighting, material 60 for the simplified sky response, likeness 55 pending direct facade comparison, integration 65 for the checked sightlines and day/night transitions. Upper rooms are simulated. The rear needs separate inspection.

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
