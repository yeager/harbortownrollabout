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

## Workshop bicycle pair

The [Gazelle city bicycle reference](https://www.gazellebikes.com/en-gb/bikes/retro-bikes) and the [game commuter review](cycle-wheelbase-20261227.md) informed hub spacing, split stays, the seat post and the position of the crank below the axle line. The parked props use an estimated 1.12 m wheelbase with 660 mm tyres. They are separate from the playable bicycle. The rack now sits between the two frames and its collision area ends before the former crossbar location.

Previously each saddle floated above the frame, single tubes crossed the tyres, the crank lacked pedals and the bikes had no support. The revision splits the stays and forks, adds hubs, cranks, pedals, chain runs and kickstands and reuses a single uncapped six-sided tube for joined parts. A five-segment tyre trial failed the 1 mm contact test. The mesh reached only 325.225 mm of its 330 mm radius. Six segments bring all four tyres to paving level. The access test also verified 39 destinations, 28 paths and the cleared rack position.

Initial pair rating **50/100**. The silhouettes are clearer and the contrasting frames read separately. The dark tyres still share a steel finish with the rack. The short spoke set, square drive hubs and lack of guards limit close views. The two bicycles share one design.

[Full city views](../verification/workshop-bicycles.jpg) show the street side, the reverse side and the approach at night. Isolated workshop comparison against ab2934e1 used the North Clay ABBA procedure above with camera offsets (.4, .68, 2.4), (−1.3, .65, −2.5) and (3, 2, 4) from local (3.1, .81, 10.5). Workshop lot geometry fell from 8,650 to 8,370 triangles. Draws stayed at 52, 9 and 52. Mean ms per frame went from 17.51 to 16.84, 5.46 to 5.45 and 14.22 to 13.85 respectively. Reverse timing is essentially unchanged. These Linux software measurements cover the isolated lot only.

## Rubber and wheel hardware

The same Gazelle reference above guided the long rear guard and shorter front arc. The [comparison](../verification/workshop-rubber.jpg) shows d5928571 on the left and the revision on the right. All four wheels now have curved guards on twin stays. The hubs and drive discs have a circular profile. The tyres, pedal pads and saddles share a dark dielectric finish with fine-grain normal and roughness maps. The rack retains its brushed finish. Four tyre contacts and the rack bounds passed the access test.

The first candidate used triplanar detail on the rubber. Mean isolated frame times regressed in all three views, by 0.47, 0.39 and 0.46 ms. Using the authored UVs for both maps gave the results below. Both trials followed the isolated workshop protocol above, comparing against d5928571 within each run.

| View | Original → revised draws | Original → revised mean ms |
| --- | --- | --- |
| Street | 52 → 57 | 16.40 → 16.03 |
| Reverse | 9 → 11 | 5.27 → 5.27 |
| Approach | 52 → 55 | 13.06 → 12.89 |

The lot now has 8,850 triangles, up from 8,370. The separate finish adds draw calls. Timing differences are small and apply only to this Linux software test. Provisional **55/100**. The saddle and grips remain angular, the spokes sparse and the chain lacks sprocket teeth. The material separation and wheel hardware raise material and detail scores to 55 and 60.

## Street-level glazing

[Original left and revised right](../verification/shop-fascias.jpg). The cafe uses broad timber lights with two blind heights. The bicycle workshop uses narrow steel divisions with a high crossbar. References include the [timber shopfront photograph](https://devshopfitters.co.uk/timber-shopfronts/) and [steel window examples](https://www.bbc.co.uk/news/business-68777865). The dimensions and colours are game choices.

The former centre bars floated 17 mm ahead of the glass. Their backs now reach the window frames. All three localized signs move from behind the canopy to its front edge. The first brushed steel backing showed a distracting repeated pattern, so the finished fascia shares the canopy finish. Detail and readability improved, especially from below. Both North Cream and West Workshop initially stayed at **50/100** because the same flat sky gradient still stands in for depth and reflections.

Isolated Linux Godot NG 26443087b Compatibility, Xvfb 960 × 760 and eight llvmpipe workers. Compared against d75fc0b5 with ambient fill, five settling frames and ten timed frames per block over three ABBA rounds. Mean milliseconds per frame follow.

| Building | Front | Oblique | Dim light | Draws in each view, unchanged |
| --- | --- | --- | --- | --- |
| Cafe | 15.83 → 13.46 | 20.45 → 16.36 | 18.83 → 17.47 | 52, 52, 46 |
| Workshop | 16.72 → 15.83 | 21.63 → 16.92 | 20.52 → 16.64 | 54, 56, 48 |
| Florist | 19.54 → 17.87 | 20.74 → 17.98 | 27.01 → 23.25 | 52, 52, 51 |

Across the nine equally weighted views the mean changed from 20.14 to 17.31 ms (14.1% less time). This comparison covers isolated buildings under software rendering only.

The initial facade revision alone increased mean time in eight views. The final version samples detail through the existing mesh UVs for roof, steel, trim and sandstone instead of three projections. These four material copies are shared only by the three shop lots. Normal and roughness textures remain present. Texture scale now follows each surface, so long fascias can stretch grain. The access test checked the material assignments, shop names and glazing counts.

## Recessed blinds

[Matched views](../verification/infill-bays.jpg) show the cafe, workshop and florist in rows. Each pair shows the original on the left. The Venue photograph above guides the contrast between warm occupied rooms, blinds and dark frames. The shared apartment pane shader, also used on the townhouse row, projects the view onto a recessed blind and darkens the jambs. Sky tint changes with angle. This approximates depth without reflecting actual buildings. North Cream and West Workshop rise to provisional 55 for material and overall quality. Flat room interiors and bright trim remain limitations.

The shop plaster now has 1.5 texture repeats per metre along each face with direct albedo, normal and roughness sampling. Timber uses existing mesh UVs. The access test checked the plaster triangle edges, material maps, window counts and 39 destinations.

Linux Godot NG 26443087b Compatibility, 960 × 760, eight llvmpipe workers, against 4473a03b. Hosting both variants together biased timings toward the first building instantiated, confirmed by reversing creation order. The final comparison used separate launches in ABBA order per site with fresh XDG paths. Each launch used two blocks per angle with five settling and ten measured frames per block. Mean ms per frame follow.

| Building | Front | Oblique | Dim |
| --- | ---: | ---: | ---: |
| Cafe | 13.77 → 12.44 | 16.75 → 14.87 | 16.27 → 14.05 |
| Workshop | 15.19 → 13.72 | 16.81 → 15.56 | 16.36 → 15.31 |
| Florist | 17.98 → 15.67 | 18.01 → 16.11 | 24.35 → 20.40 |

Equal weighting gives 17.28 → 15.35 ms across these isolated views. This measures the combined revision. City driving, townhouse timing and Windows performance remain unverified.

## Display drivetrains

[Original left and revised right](../verification/workshop-gears.jpg). The [Solé Dutch city bike](https://www.solebicycles.com/products/the-dutch-step-through) and Gazelle reference above guided the relative sprocket sizes. Both static display bicycles now have a 170 mm front chainring and a 76 mm rear sprocket with two tangent chain runs. Round bars terminate inside textured rubber grips. The access test checks both disc radii in the drive plane, all four grips and tyre contact. Revised score 60/100. Shape 65, detail 65, color 60, material 60, likeness 60 and integration 70. The saddles remain rectangular and the solid discs omit teeth.

Isolated workshop on pinned Linux Compatibility, eight llvmpipe workers at 960 × 760. Separate ABBA launches against d2e0a7ed, two blocks of five settling and ten measured frames per view. Camera offsets from (3.1, .8, 10.5) were (0, .06, 1.34), (.88, .52, 1.08) and (−1, .35, 2.5) with dimmer lighting in the last. Draws stayed at 54, 44 and 57. Mean ms changed from 23.54 to 20.51, 22.68 to 18.94 and 19.96 to 18.73. The added grips increase geometry, so these short runs alone cannot attribute a speedup to the changes. Ground and city surroundings are excluded.

## Entrance hardware

[Original left and revised right](../verification/infill-door-pulls.jpg) at West Workshop. The [commercial door reference](https://www.doorclosersusa.com/Custom-Commercial-Storefront-Doors-s/34354.htm) informed the vertical pull and contrasting bottom plate. The rectangular block on the pane is replaced by a 34 mm round pull mounted on two brackets on the 110 mm stile. Its inner edge clears the metal by 62 mm. The plate below the glass uses the darker existing canopy finish after a pale version washed out in sunlight. North Cream and North Clay use the same fitting. All three detail scores rise to 65. Overall ratings stay at 55 because the glass still lacks interior depth and the finishes lack wear.

Isolated comparisons against 4d509b67 used the separate ABBA launches above, with camera offsets (0, .12, 2.35), (1.48, .13, .69) and (−1, .35, 4.8) relative to local (0, 1.42, 4.62). The last view used dim light.

| Mean ms per frame | Front | Oblique | Dim |
| --- | ---: | ---: | ---: |
| West Workshop | 26.46 → 22.97 | 20.72 → 18.96 | 26.49 → 27.98 |
| North Cream | 22.97 → 23.72 | 17.47 → 17.20 | 25.81 → 25.94 |
| North Clay | 25.75 → 24.04 | 20.39 → 17.10 | 32.99 → 25.27 |

Draw counts stayed at 50, 31 and 52. Timings are mixed. The access test checks both bracket contacts and pull placement at all three shops.

## Entrance glass

[Before left and after right](../verification/shop-entry-glass.jpg) shows West Workshop, North Cream and North Clay. The [Sanergies glazing examples](https://films.sanergies.fr/films-de-securite-w1.html) informed two rows of markings. The supplied Venue photograph guided warm interior lighting. A shallow projected partition moves relative to the marks as the camera passes. It approximates depth without adding rooms, light nodes or surfaces. Negative blind height in UV2 selects the entrance treatment. The test checks all twelve marked vertices per shop against the door and sidelight positions.

Material rises to 60 for all three. North Clay reaches 60 overall. North Cream and West Workshop retain 55 for likeness because the upper facades still look too similar. The daylight reflection remains a sky gradient.

The initial fragment overlay slowed all three workshop views. The revision projects partition coordinates per vertex and skips blind shading on marked panes. Same isolated launch procedure and camera positions as the hardware test, against 24e4dd41.

| Mean ms per frame | Front | Oblique | Dim |
| --- | ---: | ---: | ---: |
| West Workshop | 27.75 → 26.11 | 21.92 → 21.39 | 29.05 → 30.98 |
| North Cream | 23.62 → 24.20 | 16.79 → 16.66 | 26.56 → 26.06 |
| North Clay | 23.91 → 30.53 | 18.16 → 22.74 | 28.81 → 31.70 |
| North Clay reverse order | 23.94 → 23.61 | 18.50 → 18.31 | 26.12 → 25.44 |

The first workshop launch overlapped the prior experiment. Draw counts remained 50, 31 and 52. The North Clay regression did not repeat in reverse order. No reliable speed change established.

## Upper floor frames

[Before left and after right](../verification/shop-upper.jpg). The supplied Venue photo informed the dark framing around lit apartments. The [HG7 project](https://architizer.com/projects/hg7/) provides district context for contrasting neighboring facades. The two fictional buildings keep their footprints. North Cream carries its warm cafe timber onto the apartment windows and balcony doors. West Workshop uses graphite steel with three horizontal transoms replacing the central bars in the wide windows. North Clay retains pale trim. The access test samples a finished frame corner on all three buildings and checks transom counts.

Likeness rises to 60 for both revised buildings, bringing each to 60/100. Rear window spacing and balcony dimensions still repeat. The two finishes reuse existing batches.

Separate ABBA launches against 10b190ab used the isolated Linux software procedure above. Offsets from local (0, 6.35, 3.8) were (0, −2, 10), (5, 2, 6) and (−3, −2, 9) with dim lighting last. Draws stayed at 42. Mean ms changed from 16.94 to 14.73, 22.49 to 21.92 and 17.73 to 18.61 for the workshop. The cafe measured 14.68 to 15.19, 20.63 to 21.18 and 15.72 to 16.04. No consistent speedup.

## Direct surface maps

The old shader multiplied the base colour by a fully opaque detail map and mixed in a normal map through a white mask. These surfaces use a single UV set. Binding the same images to the base colour and normal slots removes the unused layer and mask. All 31 affected batches keep their roughness textures, geometry, filtering and UV scale. The existing plaster setup now uses the same helper. Materials with triplanar projections keep their original mapping.

[Visual comparison](../verification/infill-direct-maps.jpg) pairs the old view on the left with the new view on the right, two pairs per row in table order. The first eight pairs show the paused city. The last four show isolated lots. This is a rendering change and leaves the design scores unchanged.

Godot NG 26443087b ran in Linux Compatibility mode with eight llvmpipe workers at 960 × 760. Cameras used a 55° field of view. Each block settled for five frames and timed ten. Values show median block means in milliseconds, old → new. The first two runs used material overrides in isolated lots with one directional light, in ABBA BAAB and BAAB ABBA order. The third switched between the actual lots built by commit 56148384 and the revised code in ABBA BAAB order. The city run switched material overrides in BAAB ABBA order, keeping the camera and time fixed. The street camera sits at local (−11, 5, 12) aimed at (−1, 4, 0). The rear corner uses (5, 6, −16) aimed at (0.1, 6, −7).

| Camera | Isolated | Reverse | Separate builds | City |
| --- | ---: | ---: | ---: | ---: |
| Venue street | 23.13 → 17.76 | 18.59 → 16.90 | 25.08 → 25.04 | 65.89 → 70.95 |
| Landing | 18.13 → 16.23 | 14.27 → 14.91 | 23.67 → 17.86 | 66.79 → 64.45 |
| Rear | 24.21 → 18.68 | 19.90 → 18.13 | 25.37 → 22.13 | 62.55 → 64.91 |
| Rear corner | 24.92 → 18.70 | 24.11 → 21.30 | 26.82 → 21.64 | 104.45 → 82.66 |
| Café | 22.59 → 16.36 | 19.18 → 17.90 | 24.49 → 21.21 | 61.69 → 55.55 |
| Florist | 21.56 → 15.19 | 21.94 → 20.37 | 25.67 → 23.19 | 67.37 → 64.27 |
| Workshop | 23.34 → 19.78 | 19.61 → 17.82 | 20.72 → 16.44 | 122.95 → 113.08 |
| Courtyard | 11.94 → 10.40 | 13.43 → 11.18 | 9.90 → 8.76 | 73.78 → 67.74 |
| Reading garden | — | — | 7.17 → 6.16 | — |
| Herb garden | — | — | 10.34 → 9.73 | — |
| Pavilion | — | — | 8.96 → 7.50 | — |
| Venue after dusk | — | — | 19.64 → 17.42 | — |

Ten of the twelve separate-build pairs matched pixel for pixel. The rear view differed at one pixel and the florist at two. In the full city at most 46 of 729,600 pixels changed per view. No draw count changed. The isolated street result was effectively flat in the separate builds and the landing slowed in the reverse run. Six of eight city views improved, with the largest reduction at the rear corner. Venue street and rear views regressed in the city. This does not establish a general FPS improvement on a hardware GPU or on Windows.
