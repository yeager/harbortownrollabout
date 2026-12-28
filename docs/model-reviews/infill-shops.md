# Apartments above shops

The background of the [supplied Venue night photograph](venue-20261220.md) shows warm rooms beside dark ones, tall storefront glazing, light frames, balcony rails and contrasting wall colours. These three fictional buildings use that street as a visual reference. Their footprints and floor counts are game designs. Each comparison places the previous version on the left and the revision on the right, with front daylight, rear daylight and front midnight views.

All three had a window assembly behind the entrance, including a horizontal sill. Every apartment glowed at night. The new doors sit between two tall sidelights. Stable per-pane values control blind height and lighting, so changing time never reshuffles the occupants. The shop remains bright. The gradient approximates sky colour. There are no room interiors or view-dependent reflections.

The original 100 windows, three doors and three rooflights used 1,272 glass triangles. The replacements use 109 quads (218 triangles). Each rooflight has a solid curb. The three removed centre windows each free four non-glass boxes, balancing the new surround, two sidelight frames and curb per site.

## Local verification

Linux Godot NG 26443087b, Compatibility, eight llvmpipe workers at 960 × 760 under Xvfb. Separate launches with fresh XDG paths and a warm shader cache. Paused scene, 56 m camera far plane, six settling frames then twelve timed frames per view, repeated in reverse order. The camera targets local (0, 5, 0) from offsets (9, 4, 19), (−10, 6, −18) and (−6, 2, 18). The table gives mean milliseconds per frame, original → revised.

| Building | Front | Rear | Midnight |
| --- | --- | --- | --- |
| North clay | 32.53 → 33.93 | 36.29 → 39.37 | 32.90 → 37.29 |
| North cream | 34.77 → 33.19 | 35.27 → 36.40 | 31.35 → 27.25 |
| West workshop | 55.74 → 54.97 | 57.38 → 59.16 | 54.05 → 54.17 |

Eight views had the same draw counts. North clay at midnight averaged 83 → 81 with background variation between launches. Timing is mixed and the clay building needs a closer profile. No frame rate gain established.

## Provisional ratings

- [North clay](../verification/north_clay-panes.jpg) **55/100**. The stacked balconies and warm plaster come closest to the reference. The rear remains repetitive and lacks the recessed balcony depth visible behind Venue.
- [North cream](../verification/north_cream-panes.jpg) **50/100**. The tables and canopy identify the cafe. Bright trim blends into the upper walls and the rear needs more variation.
- [West workshop](../verification/west_workshop-panes.jpg) **50/100**. The bicycle racks help identify the shop. The facade is hard to distinguish from north cream in sunlight, especially on the top floor. The next revision should differentiate the shopfront and add visual depth behind the glass.

The first headless run reached report writing but failed because the fresh cache directory did not exist. The access test now creates that directory and checks the file handle.
The clean rerun wrote valid JSON and confirmed 39 destinations with two metres of clearance, 28 paths and four young trees.

## Balcony access and isolated timing

[Day, night and winter close-ups](../verification/infill-balconies.jpg) show North Clay, North Cream and West Workshop in that order. Eight projecting balconies and three recessed terraces had only ordinary windows. Each now has a pair of glazed sliding leaves with a centre stile and pull. The doors are exterior modelling only. Their positions are inferred from the decks. The Venue photo establishes the balcony and glazing style, without confirming the door hardware.

Lowering each projecting slab by 57 cm brings its top to the assumed storey level. Side rails now reach the plaster. The top rail turns back to meet the recessed wall at each end. Seasonal wire anchors follow the new heights and span. The access test checks both lower pane corners within 2 mm at all eleven openings. The winter test counted 22 hosts and 63,916 seasonal triangles. Material and design limitations still set the overall ratings above.

A temporary isolated North Clay scene used the same three camera offsets, one shadowed directional light, no street traffic and the Linux software renderer above. Within each view, four ABBA rounds switched visible building variants in place with five settling and 24 timed frames per block. The third view uses dim directional light and night emission. Mean frame times in ms for ef800220 → 00e4f869 were 14.57 → 14.37, 12.14 → 12.01 and 17.01 → 16.85. The earlier full-scene slowdown did not recur in isolation. This compares the entire glazing and entrance revision together.

Repeating the comparison for 00e4f869 → balcony revision gave 13.24 → 13.51, 12.72 → 12.37 and 15.83 → 15.55 ms. The mixed changes cannot establish a driving performance gain.
