# Harbor Fuel station

[Before and after by day and night](../verification/fuel-shop.jpg). The rows show the forecourt, pump approach, shop front, interior inspection, view through the window and rear wall. The interior camera is for inspection only. The public door remains fixed. A seventh camera inside the canopy was discarded.

The [canopy study and street photographs](station-canopy.md) informed the colored fascia, pale soffit and lighting. The [shopfront references](station-front-20261219.md) informed the dark aluminum window profiles. The site reads clearly at road distance. At the pumps the cabinets, hoses, grade colors and prices give useful scale. The shop has a plain rear wall, an abrupt roof edge and little visible interior furnishing beyond the left-hand shelving. The large posters obscure most of the view toward the checkout. The detached wash hall has a separate review.

Shape 65, detail 65, color 70, material 55, design fidelity 50, game fit 70. Provisional **50/100**. Rear service access, perimeter detailing, seasonal appearance and close inspection of individual pump hardware remain open.

## Grocery bays

The [Shopfitting Warehouse assembly guide](https://www.shopfittingwarehouse.co.uk/pages/retail-wall-shelving-assembly-guide) informed the uprights, bases and shelf layout. The former six unsupported shelves stopped 215 mm short of the rear wall. The left shelf extended 55 mm into the side wall. The two new freestanding bays have four tiers each and 56 cartons with three heights and blank label bands. Their dark shelf edges and plinths separate the stock from the pale floor and wall. The first two window posters move toward opposite edges to reveal the stock. All three clear the transoms. The doughnut icon uses 32 by 8 segments.

Shape 65, detail 60, color 65, material 55, reference fidelity 60 and game fit 65. Provisional **55/100**. The labels lack product artwork. The cases have square edges and use a shared matte finish. The stock is culled beyond a nominal 24 m with a 2 m margin.

## Rendering checks

Linux Godot NG 26443087b Compatibility, eight llvmpipe workers at 960 × 760. The sheet shows the supported shelving with shadows enabled. The final interior batch receives lighting but skips casting shadows. Matched day and night exterior window captures before and after that change had zero RGB difference. The interior itself is sealed. The original dispenser instancing experiment remains off.

The original 48 shelf and carton boxes used 576 triangles. The revised 134 instances use 1,608 triangles in one submission. A single merged mesh with simplified labels and a full back panel was slower in isolated tests. The revised open shelves also cost more in isolated close-ups. The earlier full-city run with shelf shadows enabled took 42.80 versus 41.45 ms at the nearest daylight window.

A separate full-city run alternated the original shelf layout and the final one behind the revised posters. ABBA BAAB order, four settling and twelve timed frames per block. Mean ms/frame changed from 40.70 to 40.87 at the daylight window, 40.21 to 40.33 from the forecourt, 41.97 to 41.90 at the night window and 36.05 to 36.51 from the night forecourt. The cost was mixed despite fewer submissions. There is no measured frame rate gain here.

Draw calls fell by 143 at the closest daylight window and by 95 in the other three views. The graphical pump price test checked the floor, posts, shelf contacts, all 56 carton bases, eight displays and 24 nozzle prices across seven locales. The pump trip, world signs, city perimeter and building occlusion tests passed.

## Nozzles

[Original and revised grip](../verification/nozzle-guard.jpg). The [ELAFLEX ZVA Slimline 2 photograph](https://elaflex.de/dokumente/download/Manual/Manual_HowToUse_ZVASL2_EN.pdf#page=2) informed the raised protective flange near the steel spout. Both holster side walls now meet the mounting flange across the former 3 mm gap. Each swivel uses a straight hexagonal sleeve without redundant axial subdivisions. Dimensions are estimates. The grips remain generic, the metal lacks wear and the triggers are static. Shape 70, detail 70, color 75, material 60, fidelity 65 and game fit 75. Provisional **60/100** for the shared design across 24 nozzles.

[All fittings left, distance filtering right](../verification/nozzle-distance.jpg). The first experiment dropped every mesh smaller than 20 cm after 13 m, including the outlet and spout connectors. It was rejected. The revised version retains these and the molded grips, trigger guards and hose loops at all distances. The 25 finer parts per nozzle have a 13 m limit with 1 m hysteresis. The previous optional pump instancing experiment stays off by default.

Linux Godot NG 26443087b Compatibility, 960 × 760 with eight llvmpipe workers. A paused full-city run toggled only the 600 fitting ranges on the revised model in ABBA BAAB order. Four settling and twelve timed frames per block. RGB comparisons cover uncropped last captures. The close view was identical. Small changes remain on distant dispensers.

| View | Draws before / after | Mean ms before / after | Changed pixels |
| --- | --- | --- | --- |
| Grip | 2342 / 2342 | 53.36 / 53.13 | 0 |
| Lane | 3740 / 3196 | 45.25 / 45.63 | 182 |
| Elevated forecourt | 4691 / 3491 | 44.86 / 39.32 | 340 |
| Night street | 2424 / 1824 | 31.37 / 29.18 | 221 |

The two broad views improved. The lane was slightly slower. These timings do not establish Windows or hardware GPU performance. The price test checks all mounting contacts and visibility groups with ordinary and experimental pump rendering, plus 24 price labels in seven locales.

## Payment terminals

[Old left, revised right](../verification/payment-keys.jpg). The [Verifone UX100 outdoor terminal](https://www.verifone.com/en-uk/hardware-product/verifone-ux100) is a tactile 16-key reference. The game retains its compact 12-key arrangement. An original [vector face sheet](../../environment/pump_keys.svg) supplies the digits, a printed locator dot, a dark cross and a check mark. Each tapered key meets the membrane. The eight readers share one 120-triangle keypad mesh. The old 96 boxes and 96 text nodes are gone. Dynamic prices and localized fuel names remain separate.

Shape 65, detail 65, color 70, material 60, reference fidelity 55 and game fit 65. Provisional **55/100**. The blank display, simplified housing and static keys limit the score. This is a visual prop.

Paused city on Linux Godot NG 26443087b Compatibility, 960 × 760, eight llvmpipe workers. A single run alternated the original key construction and revised mesh on all eight readers in ABBA BAAB order. Each block used four settling and twelve measured frames. The oblique view was effectively unchanged. The other three means improved by 3–4.5% in this run.

| Camera | Draw calls before / after | Mean ms before / after |
| --- | --- | --- |
| Face on | 3341 / 3137 | 48.74 / 47.17 |
| Oblique | 3650 / 3470 | 52.89 / 52.84 |
| Lane | 4262 / 3992 | 38.69 / 37.07 |
| Night | 2677 / 2466 | 56.97 / 54.46 |

The pump price scenario verified mesh sharing, backing contact, UV orientation and twelve key faces under normal graphical and experimental headless rendering. All seven price locales, the world sign scenario and a separate refueling trip passed.

## Recovery trolley

[Before and after](../verification/recovery-cart.jpg). The original cabinet floated 15 cm above the asphalt and faced the wall. The five drawers now face the repair bay. The [Bahco trolley photograph](https://www.bahco.com/jp_ja/productpdf/download/file/id/58288/name/53%2522_Tool_Trolley_General_Purpose_Tool_Kit_-_488_Pcs.pdf/#page=1) informed the stacked drawers, handle and castors. Red paint follows the old cabinet. Proportions are estimates. Static fittings and plain paint limit the provisional score to **60/100**.

Bob 1.3.1 and Blender 5.3.1 produced one mesh with 1,048 triangles and four materials. Source and reimport passed mesh checks with zero UV overlap. The 62 hidden opposing triangle pairs keep fitted pieces closed. The lowest vertex is 0.58 m below the collision pivot by design. Export splits 776 vertices at seams. The repair test checks four contacts at pavement level and clearance from the workshop car.

Linux Godot NG 26443087b Compatibility on llvmpipe, held city with four 12-frame samples per state in ABBA BAAB order. Mean ms/frame changed from 30.28 to 30.55, 33.50 to 39.44, 43.54 to 42.01 and 29.04 to 31.18 in picture order. The wider view improved but close-up rendering costs more, particularly from ground level.

### Closed trolley surfaces

The coated steel, satin metal and rubber parts were double-sided despite being closed. Backface culling now matches the enamel body. The GLB binary payload matched byte for byte and the JSON differed only in those three flags. Both Blender checks retained the same warnings. The repair test now checks all four imported materials.

Using the same four views and timing protocol above, the runtime trial changed mean frame times from 29.72 to 28.55, 32.36 to 29.60, 35.88 to 36.67 and 31.88 to 29.01 ms. A second run with the final export and the old flags restored on the comparison copy measured 37.00 to 35.99, 33.02 to 31.10, 39.98 to 40.74 and 32.14 to 30.33 ms. The three close views improved in both runs. The wider view regressed about 2% in both. Final paired screenshots differed at 4, 4, 1 and 5 pixels respectively. No rating change.

## Service wall

[Before and after](../verification/fuel-service.jpg). The shopfront and canopy references above guide the dark perimeter trim and framed door. The rear layout is original. The delivery door has three hinges, a threshold, kick plate and raised pull. Three grilles have inclined blades over dark backings. The fixed door preserves the wall occluder and existing collision shell. The fittings share a single 36-instance batch. Design fidelity rises to a provisional 55, setting 55/100 overall. The door cannot open, the trim remains angular and the wall grain stretches differently across narrow and wide panels.

The graphical pump price scenario verified fitting contact, grip clearance, the grocery bays, eight pump displays and 24 nozzle prices in seven locales. Building occlusion passed. A separate inspection of the original ten-vertex hose rings found the nozzle end centred on the heel. Linear interpolation along the cabinet connection gave centre offsets of 4.0, 0.8 and 0.3 mm at the plate, steel joint and sleeve end. Sag starts below these points. No hose geometry changed.

Linux Godot NG 26443087b Compatibility on llvmpipe at 960 × 760. The paused city alternated the original triplanar finish on twelve wall sections with fittings hidden and the revised box UV finish with fittings visible. ABBA BAAB, four settling and twelve timed frames per block. In sheet order, mean ms/frame changed from 31.18 to 30.33, 29.79 to 29.18, 38.00 to 37.65 and 23.05 to 23.80. Draw counts rose by two or three per view. Mixed timing, no demonstrated general speedup.

## Spare tyre rack

The [two-tier rack reference](https://www.ubuy.co.in/product/NFY3589Q0-two-tier-heavy-duty-tire-rack-floor-standing-large-car-tyre-holder-storage-display-for-home-garage-workshop-holds-14-tires-200x50x140cm-79x20x55in) shows the width of the tread relative to the shoulders and the two support rails. [Four views, original on the left](../verification/fuel-tyres.jpg) compare the narrow circular tubes with 210 mm casings, rounded shoulders and an inner liner. The two rows now sit symmetrically between the uprights. The tread lacks grooves and sidewall markings. The station remains at 55.

Two MultiMeshes replace 20 individual parts. Rack geometry falls from 9,312 to 8,736 triangles including the frame. The pinned Linux Compatibility renderer used llvmpipe at 960 × 760 with directional shadows. Four eight-frame samples per variant in ABBA BAAB order gave 65 → 23, 40 → 12, 40 → 12 and 42 → 17 draw calls in the isolated views. Mean frame times in ms were 21.52 → 21.17, 18.68 → 20.30, 29.50 → 26.50 and 26.82 → 27.98. Two views slowed down. The improvement is in draw submissions and geometry count. No city FPS gain is established.

The workshop tyre test passed headless and graphically, including traction, swapping and persistence. The graphical run also checked all 24 tyre-to-rail contacts within 0.1 mm.

## Shop wall occlusion

The shop's two solid ends and ceiling now use the same inset occluders as its back wall. The end panels are 90 mm thick inside 180 mm walls. The ceiling core is 75 mm thick. All three stop 180 mm short of the panel edges. The entrance, glazing and canopy remain outside these volumes. Building occlusion checked the opaque finishes, both end offsets, the registered ceiling and containment across 107 occluders.

The comparison used pinned Godot NG on Linux, Compatibility with llvmpipe at 960 × 760. Pause the daytime city with UI hidden and leave existing occlusion enabled. Use the shop centre at (−133, 1.5, 23). For each 28-frame sweep, move the camera 12 m along Z at Y = 2.5 from Z = 17 to 29. Aim at the centre with a Z offset interpolated from −1.5 to +1.5. Warm up five frames per pass. Toggle only the three extra boxes in ABBA BAAB order with A disabled.

The east trial used temporary boxes at X = −123 with the default Camera3D lens and far plane. Average draw calls fell from 30,924 to 24,488 (20.8%). Mean frame time fell from 678 to 614 ms but the first baseline was 901 ms and the last was 542 ms. The median of pass means changed from 634 to 620 ms. All six RGB pairs matched exactly.

The west sweep at X = −143 used the registered boxes with a 75 m far plane and 52° field of view. Average submissions fell from 2,296 to 1,962, but the first baseline was 183 ms. Median pass time increased from 49.18 to 51.20 ms. The [six paired checks](../verification/kiosk-occlusion.jpg) cover three eastern angles, the western approach, roof and shopfront. Full-resolution RGB matched exactly in all six.

The final run used the registered boxes, 75 m and 52° on both sides. One full A and B sweep per side preceded the timed ABBA BAAB sequence. Six further RGB comparisons matched exactly.

| Camera side | Mean draws A → B | Mean ms A → B | FPS A → B |
| --- | --- | --- | --- |
| East | 4,362 → 3,327 | 109.57 → 85.70 | 9.13 → 11.67 |
| West | 2,243 → 1,962 | 46.88 → 45.11 | 21.33 → 22.17 |

On the east side all four enabled passes (83–88 ms) beat all four disabled passes (105–119 ms). West timings overlap and the earlier median went the other way. Only the east approach showed a clear local timing benefit. These camera tests exclude gameplay simulation and do not establish hardware GPU or Windows results.

## Checkout

[Day and night comparison](../verification/fuel-checkout.jpg) with the previous layout on the left. The [retail display reference](https://au.stockinthechannel.com/Product/HP-ElitePOS/8542906) informed the pedestal, rectangular bezel and compact customer screen. The cashier faces the larger screen. The counter now starts at the tile surface instead of extending 50 mm into the floor. Moving the right poster 330 mm toward the outer jamb opens the sightline from the pavement.

The 17 checkout pieces share the grocery batch, replacing three individually submitted boxes. This adds 168 triangles at close range. The checkout now shares the stock's 24 m visibility range and skips shadow casting. No frame rate gain is claimed. The screens show static bars, and the closed shop remains inaccessible. Shared matte finishes and simple silhouettes still limit the station to 55/100.

Pinned Linux Godot NG Compatibility on llvmpipe passed the graphical pump price test. It checks floor contact, cabinet and pedestal support, both displays and their screen graphics, the original 134 grocery pieces, eight pump displays and 24 nozzle prices across seven languages.

## Shop glazing

The [ToughGlaze entrance examples](https://www.toughglaze.com/a-guide-to-safety-markings-manifestations-on-glass-doors) informed the two rows of pale dots on the fixed entrance. The [six comparisons](../verification/fuel-glazing.jpg) show the former material on the left in daylight and at night. The glass now becomes less transparent at grazing angles. The three poster windows share one material without marks. The door uses the same shader with rougher 58 mm marks at 1.02 and 1.52 m above ground. The checkout and groceries remain visible. There is no second pass or new geometry. This is an angle-dependent tint, without a reflected image of the street.

The graphical pump test verified the four panes, both material settings, disabled shadow casting and single passes on pinned Linux Godot NG Compatibility with llvmpipe. All six revised views matched byte for byte after making the door setting explicit. The headless shopping centre test passed for both shared-shader entrances. No FPS change was measured.

Material 55 → 60 for the distinct clear and ceramic finishes alongside mineral walls and steel pump hardware. The uniform interior finishes and limited reflection detail remain visible. Shape 65, detail 65, colour 70, likeness 55 and game fit 70 leave the overall rating at **55/100**.

## Card reader display

The [outdoor terminal reference](https://bestawards.co.nz/industrial-design/non-consumer/invenco-group-ltd/g6-300-outdoor-payment-terminal/) shows how the illuminated interface stands out from the dark housing. The [six comparisons](../verification/fuel-card.jpg) show the former blank screen on the left. The new [original card and arrow](../../environment/pump_card.svg) point to the existing slot without adding text. The green background stays readable under the hood from the front and at an angle. The screen is a static prop and never requests real payment.

All eight readers share a single 170 × 44 mm quad and mipmapped texture. A thicker gasket supports the face with a 0.5 mm rendering offset. This replaces 96 screen triangles with 16 and removes screen shadow casting. No FPS measurement was made.

Shape 65, detail 70, colour 70, material 60, reference fidelity 60 and game fit 65. Provisional **60/100** for the terminals. The visible instruction connects the display to the card slot. The flat panel lacks lens reflections, the housing is square and the compact keypad still differs from the 16-key reference. The overall station remains at 55.

The pinned Linux Compatibility run on llvmpipe checked all eight screen orientations, shared mesh, gasket margins and the seven-language price and grade checks.

## Dispenser hardware distance

This trial extends the nozzle detail rule to the four panel screws, lock barrel, lock insert, keyway and four steel slot guides on each of eight dispenser faces. All 88 parts use a 13 m end distance and 1 m margin. The opening, keypad, display, louvres and price labels remain visible. The graphical pump test checked all eight groups and prices across seven languages.

[Day](../verification/dispenser-day.jpg) and [night](../verification/dispenser-night.jpg) comparisons show unlimited range on the left. Both close views matched pixel for pixel. At camera X offsets of 11, 15 and 18 m, respectively, 4, 135 and 75 pixels changed by day and 4, 54 and 30 by night at 960 × 760. The two distant views lose the fine silver edges and dark locks. The near dispenser at 11 m retains its details.

Pinned Linux Godot NG Compatibility on llvmpipe with eight workers. Pause the daytime city, hide the UI and aim a 52° camera with 55 m far plane at the first payment keypad. Move from offset (−16, 1, −5) to (−16, 1, 3) in 24 frames after five settling frames. A disables the new ranges and B enables them. Warm up one sweep per variant. The first ABBA BAAB run gave 60.33 → 56.22 ms by day. Reversing both order and travel at night gave 50.86 → 53.33 ms.

The repeat used identical travel in both light settings, with ABBA BAAB followed by BAAB ABBA after warm-up. Eight measured sweeps per variant per light setting gave the following results.

| Light | Mean draws A → B | Mean ms A → B | Median sweep ms A → B |
| --- | --- | --- | --- |
| Day | 2,726 → 2,550 | 51.24 → 52.40 | 51.96 → 53.38 |
| Night | 1,882 → 1,750 | 55.84 → 51.06 | 56.00 → 49.72 |

Keep the 6.5–7.0% reduction in submissions on this route. Both timing comparisons reversed between runs, so a frame rate gain remains unproven. The rating is unchanged.

## Printed cartons

[Before and after](../verification/station-cartons.jpg) shows the isolated bays, daytime window, daytime forecourt and night window. The fruit silhouettes and colour coding draw on [Moa Ahlström’s juice packaging](https://cargocollective.com/moaahlstrom/Juiceforpackning-1) and the light panel and folded top on the [Fructal packaging photograph](https://m.planet-lepote.com/tetra-pak-in-fructal-predstavila-embalazo-tetra-brik-aseptic/). All artwork is original. Run `python3 tools/bake_station_cartons.py` with Pillow and NumPy to regenerate the atlas.

The three designs use smoother ink on coated board. Alpha in the atlas stores roughness. Instance alpha selects the design, with opaque white in the first column preserving the shelf and checkout tints. The 56 separate blank label boxes are gone. The batch falls from 151 to 95 boxes (1,812 to 1,140 triangles) in one draw. Detail rises from 60 to 65 and materials from 55 to 60. The provisional minimum is 60/100. The corners are still square, the folds are printed and the poster limits visibility.

Compared with `60650219` on pinned Godot NG 26443087b, Linux Compatibility, llvmpipe, 960 × 760. Each view alternated ABBA BAAB with four settling frames per block. Median milliseconds per frame across four blocks per version, 40 frames per isolated block. The reverse pass also reversed camera order and which version appeared first.

| Isolated offset from bay centre (m) | Original → printed | Reverse pass |
| --- | --- | --- |
| 0.65, 0.2, −3.3 | 3.58 → 2.99 | 3.29 → 2.89 |
| 1, 0.4, −6 | 3.32 → 2.08 | 1.86 → 1.93 |
| −1.5, 0.4, −5 | 1.63 → 1.47 | 1.87 → 1.71 |
| 0, 1, −12 | 1.11 → 1.01 | 1.43 → 1.20 |

The paused city used 12 frames per block at the shop window and forecourt. The first run overlapped the graphical pump scenario on the same cores. The reverse pass ran alone. Median frame times in milliseconds were mixed.

| Camera | Original → printed, shared CPU | Reverse pass, alone |
| --- | --- | --- |
| Day window | 73.76 → 79.23 | 68.15 → 69.43 |
| Day forecourt | 102.93 → 99.16 | 101.83 → 102.47 |
| Night window | 78.00 → 78.67 | 74.91 → 74.71 |
| Night forecourt | 90.14 → 96.33 | 79.90 → 72.23 |

These samples support a geometry reduction without establishing a city-wide FPS improvement or Windows performance. The headless and graphical pump price scenarios passed in seven languages. Graphical checks also cover the mip chain, three print counts, plain fixtures, shelf supports and checkout alignment.

## Printed window posters

[City comparison, old left and new right](../verification/station-posters.jpg). The final row looks out from inside the shop. The doughnut used to pass through the paper and show up on the reverse. The separate ketchup pieces left gaps along the hot dog. The old 3D decorations could cast real shadows onto their own posters.

The designs carry forward the [original shop artwork](../verification/fuel-shop.jpg), including the colour scheme, dancing doughnut, rocket ice lolly and balancing hot dog. The online reference search also turned up [vintage frozen treat advertising](https://www.pinterest.com/pin/536421005586037199/) and a [Popsicle print listing](https://www.redbubble.com/i/poster/POPSICLE-Vintage-Advertising-Print-by-posterbobs/38995041.LVTDI). The search previews were unavailable for close inspection. The comparison and scores use the game's own designs. All three SVGs are original and contain no lettering.

The first version put the artwork on a second layer. Isolated close views slowed down despite fewer draws. The final shader prints directly on the existing panel, uses vertex lighting and samples the plain corner for the edges and reverse. Three 512 × 352 textures have mipmaps. The three backing boxes and six labels remain. The 28 separate decorations are gone. The illustrations are 12% smaller than the first draft to clear the headlines.

[Isolated lettering checks](../verification/station-poster-languages.jpg) in Swedish, English, German, Finnish, French, Spanish and Norwegian Bokmål. The test loaded the game catalogs and applied the existing world sign sizing to each label. All 21 combinations fit within the borders. The graphical pump scenario checks the artwork assignments, orientation, dimensions and mipmaps. It and the headless scenario passed, including pump prices and wash access.

Poster estimates are shape 70, detail 70, colour 75, material 65, likeness 70 and integration 75. Overall **65/100**. The clean panels lack weathering and visible mounting clips. The station still has a fixed door, a sparse interior and a simplified forecourt. Its overall rating stays at 55.

Godot NG 26443087b on Linux Compatibility with eight llvmpipe workers at 960 × 760. The same cameras switched between the original decorations and revised material in ABBA BAAB order. Reverse runs reversed both camera and version order. Times in milliseconds are medians of four block averages per version after three settling frames per block. The paused city sampled eight frames per block. The first run overlapped the pump test on the same cores. The isolated panels and labels used 60 frames per block and a fixed directional light, including for the oblique angle. Draw counts include shadow passes.

| View | City draws | City ms | Reverse city ms | Isolated ms | Reverse isolated ms |
| --- | --- | --- | --- | --- | --- |
| Rings | 84 → 70 | 43.11 → 43.29 | 55.79 → 53.91 | 2.48 → 1.46 | 2.40 → 1.36 |
| Rocket | 71 → 59 | 44.05 → 41.96 | 50.09 → 49.49 | 2.24 → 1.38 | 2.30 → 1.33 |
| Yoga | 175 → 145 | 46.86 → 55.61 | 61.22 → 60.36 | 2.39 → 1.32 | 2.43 → 1.44 |
| Forecourt | 202 → 146 | 52.26 → 53.09 | 62.23 → 65.64 | 1.05 → 0.78 | 0.98 → 0.69 |
| Oblique at night | 101 → 86 | 69.74 → 61.00 | 57.74 → 52.36 | 1.74 → 1.15 | 1.63 → 1.23 |
| Night forecourt | 176 → 120 | 73.31 → 74.64 | 64.75 → 69.47 | — | — |
| Inside | 1865 → 1844 | 81.23 → 81.65 | 87.03 → 88.09 | — | — |

All ten isolated comparisons improved. Both wide views saved 56 draws but took longer in both orders, as did the interior inspection. Only the rocket close-up and the oblique night view improved in both city runs. Investigate the wide views on hardware before making a general FPS claim. This software renderer does not establish Windows performance.

## Dispenser cabinets

[Installed dispensers by day and night](../verification/station-cabinets.jpg). The [manufacturer's European dispenser brochure](https://www.gilbarco.com/eu/sites/gilbarco.com.eu/files/pdfs/sk700-ii-brochure-digital.pdf#page=3) gives a reference for the white meter cabinet, grouped coloured grips and hanging black hoses. The brochure also shows several control layouts. The comparison uses the conventional numeric display as its reference.

The rounded white case, two display apertures, separate unit price strip and plain upper number plate read clearly from both sides. The yellow service panel echoes the canopy. The compact segmented keypad, conspicuously clean paint and lack of instructions or inspection marks weaken close views. The open gaps between hose holders are wider than on the reference. The game's cabinet and three grades are an original arrangement. For the assembled dispenser I estimate shape 65, detail 70, colour 70, material 60, likeness 60 and integration 70, giving **60/100**. The previously rated nozzles, payment terminals and overall site retain their scores.

### Rejected cabinet occlusion trial

The earlier [geometry merge trial](../test-reviews/dispenser-shadows-20261227.md) changed local material mapping. In this prototype the visible geometry, mapped finishes, labels and shadows are unchanged. Each of four opaque cabinets hides objects behind a box measuring 0.58 × 1.54 × 0.56 m in its local frame. Both holster recesses reach 0.30 m from the centre, so a box fitted to the full 0.83 m width would be unsafe. Bob found a closed original shell with 232 vertices and 460 triangles. The prototype test checked that even the box expanded by 5 mm clears each imported triangle's bounds at all four levels (460, 230, 114 and 56 triangles). The box is attached to the cabinet and registered with the existing camera guard. The guard bypasses viewport occlusion near a solid core, including within a metre of these boxes at the normal near plane.

Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers, 960 × 760, paused city, UI hidden. The first pump centre was (−137, 0.995, 12.79). Aim 0.30 m above it with a 52° field of view and 45 m far plane. Only the four dispenser boxes switch. Both runs started by putting the camera inside each cabinet and checking the bypass, then verifying culling resumed outside. Each fixed view warmed for six frames and ran ABBA BAAB, A off and B on. Five settling frames preceded eight timed frames per block. The second pass reversed both camera order and variant order. Values are median draws and median block means in milliseconds.

| Offset in metres | Draws | Reverse draws | Time | Reverse time |
| --- | --- | --- | --- | --- |
| East (1.7, .32, 0) | 2988 → 2804 | 2988 → 2804 | 78.77 → 95.91 | 133.83 → 133.35 |
| West (−1.7, .32, 0) | 2921 → 2443 | 2921 → 2443 | 100.01 → 99.87 | 94.92 → 102.63 |
| Oblique (3, .6, 1.6) | 3009 → 2967 | 2954 → 2912 | 105.70 → 114.32 | 121.28 → 122.35 |
| Centre lane (5, 1.1, 0) | 3889 → 3863 | 3889 → 3863 | 103.76 → 111.67 | 111.12 → 114.07 |
| Shop approach (2, .8, −5) | 3694 → 3687 | 3694 → 3687 | 125.39 → 114.28 | 131.27 → 114.97 |
| East night | 1746 → 1562 | 1746 → 1562 | 122.05 → 123.90 | 122.75 → 128.11 |
| West night | 2131 → 1653 | 2131 → 1653 | 113.39 → 106.28 | 114.14 → 128.32 |
| West approach (−4, .85, −.2) | 4033 → 3934 | 3739 → 3651 | 109.26 → 112.56 | 108.96 → 102.74 |

The two orders gave 16 exact RGB matches in the captured pairs. Only the shop approach improved in both orders. A moving test used 18 positions from (−3.2, .65, −.62) to (−1.47, .39, .25) relative to the pump with the same aim, five settling frames and eight sweeps per variant per light setting. Average draws fell from 3,367 to 3,274 by day and 2,425 to 2,281 at night. Median sweep times per frame changed from 98.36 to 103.82 ms by day and 120.83 to 113.07 ms at night. The first daytime control sweep reached 248 ms per frame while the scene settled. Given the mixed results and additional camera bypass zones, the boxes and their test changes were removed.

### Hose detail trial

The centre hose uses the original imported mesh. The two sag variants rebuild the surface without the imported distance levels. An isolated prototype reused the first two reduced index sets for those sixteen hoses. With 24 hoses arranged in eight groups and 32 timed frames per block, total triangles fell from 9,600 to 5,760 at both 12 and 18 m. Median block means changed from 3.25 to 3.12 ms and 3.03 to 3.37 ms respectively. The silhouettes changed at 8 m. The existing hose geometry stays in use.

### Shared nozzle geometry

All 24 nozzle assemblies use one set of four immutable meshes for the grip shell, trigger guard, swivel and collar. A station build now creates four meshes for these parts instead of 96. Each instance retains its own transform, the original material assignment, visibility range and hose routing. All three fuel colours remain visible on both sides.

A headless test built 24 assemblies per sample, including creation of the shared geometry. It used the original and new construction functions in ABBA BAAB order with one warm-up sequence and four measured sequences. Both ran in the same process with common test finishes and a placeholder hose mesh. Timing excluded freeing and validation. The median for 16 samples each fell from 7.28 to 3.29 ms. The two ranges were 7.01–9.13 and 3.02–3.97 ms. Local transforms, surface array hashes, albedo colours and visibility ranges matched. This measures construction of the nozzles only.

[Six in-game views](../verification/station-nozzle-meshes.jpg) with the cabinet trial removed. In the paused city, compare separate copies of the four meshes against shared resources with identical surface arrays. Both sides of the rack, centre lane, shop approach and night close-up matched exactly. The oblique view differed at one pixel out of 729,600 with a maximum channel change of 25. Draw counts matched in all six pairs. The wrapper reported status 143 while Godot was still running. Godot completed all 48 samples and 12 captures with no logged errors. The graphical pump test ran concurrently during part of this comparison. The mixed frame times do not establish an FPS improvement on Linux or Windows.

The headless and graphical pump price scenarios checked all seven languages, all 24 nozzles, the three grade finishes and the wash lane. The test requires 24 uses of each shared mesh and eight uses of each grip finish.

## Roadside prices and canopy clearance

The [fuel price totems at Hellopro](https://www.hellopro.fr/panneau-affichage-prix-carburant-2018768-fr-1-feuille.html) and [Bever Innovations LED display brochure, page 3](https://docs.beverinnovations.com/brochures/FUEL_BROCHURE_LED%20Price%20Displays_PT.pdf#page=3) informed the stacked prices and dark display panels. The indexed image descriptions informed the design. The artwork, casing, amber figures and side markers are original. Green and red match the petrol grade colours. Light grey distinguishes diesel from its black background. Grade names remain visible independently of colour.

The old canopy extended 0.545 m into the tower body and hid part of the 95 row. The canopy and four roof signs moved 0.85 m toward the shop. The tower now clears the roof by 0.245 m at the widest point of its crown in plan. Both pump islands retain at least a metre of cover along their length. Columns, lamps, pump positions, driveways, collision boxes and the price source stay in place.

Rebuild the two bevelled cases with `python3 tools/build_tariff_display.py` using Bob 1.3.1. The script maps the same [original artwork](../../environment/tariff_display.svg) upright on each side. Blender 5.3.1 checked the delivered OBJ for 40 contiguous edges, positive enclosed volume and one UV layer. The imported asset replaces eight boxes with one surface and 40 triangles instead of 96. The pump scenario checks the mesh, texture mipmaps, row markers, canopy clearance, both price faces and the widths and values in all seven languages.

[Before and after, left and right](../verification/tariff-display.jpg). Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 960 × 760, 55° field of view and 95 m far plane. The paused city switched the display, label formatting and canopy assembly together in ABBA BAAB order. Medians use four blocks per variant with four settling and eight measured frames per block. The price test used separate cores during startup.

| View | Draws before → after | Frame time before → after |
|---|---:|---:|
| East approach | 6833 → 6819 | 171.04 → 128.84 |
| East pavement | 8601 → 8579 | 219.86 → 226.38 |
| East close | 6055 → 6039 | 194.21 → 188.12 |
| West close | 2156 → 2136 | 77.59 → 78.69 |
| West approach | 3192 → 3178 | 100.49 → 101.21 |
| Forecourt | 1775 → 1753 | 101.81 → 101.10 |
| East night | 6459 → 6450 | 165.04 → 180.95 |
| West night | 5113 → 5099 | 149.33 → 148.16 |

Frame times varied by camera. These results do not establish a general frame rate improvement or Windows performance.

Both approaches now show the complete grade and amount, even in the close views where the roof previously intersected the display. Draws fell by 9–22 across the eight views. The east approach had a large timing spread and the first samples overlapped the end of the price test. Four medians fell and four rose.

The clear sightlines and framed, contrasting tariff rows raise design fidelity from 55 to 60. The display still uses continuous text rather than individual LED elements. The crown and advertising graphic have basic silhouettes and the shop windows still lack reflected street detail. Shape 65, detail 65, colour 70, material 60, likeness 60 and game fit 70. Provisional **60/100**.

## Nozzle mounting bolts

A close inspection of the original upper screws showed the heads extending past the mounting flange. The indexed [Pro-Bolt stainless fastener photograph](https://www.probolt-usa.com/stainless-steel-flanged-hex-head-m10x1-25mmx25mm/) informed the external hex profile. The 16 mm span, 0.9 mm chamfer and 8 mm depth are game dimensions. The simplified head omits the separate washer flange and threads. The upper pair now sits 7 mm lower. Four heads fit within the main plate and two fit the hose outlet plate, each embedded 1 mm.

Rebuild with `bob eval --strict tools/holster_bolt.pipe --out environment/holster_bolt.obj`. Bob 1.3.1 reported a closed solid. Blender 5.3.1 verified 30 contiguous edges and positive volume in the exported mesh. The stainless finish uses local triplanar coordinates. The [earlier cylinder merge](../test-reviews/dispenser-shadows-20261227.md) changed the mapping. Here each bolt retains a local coordinate system and all 24 holders share a six-instance MultiMesh. Each group switches together at the existing nominal 13 m range with a 1 m margin. Nozzle assemblies remain independent.

Fastener geometry drops from 144 × 40 to 144 × 32 triangles. The 144 separate nodes become 24. A headless comparison built all 24 holders per sample including shared geometry, excluding teardown, with the same hose mesh and plain materials. After one warm-up sequence, nine ABBA BAAB sequences gave 36 samples per variant. Median build time fell from 2.929 to 2.627 ms.

[Paused city comparisons, original left](../verification/holster-bolts.jpg). Linux Compatibility on pinned Godot NG 26443087b, eight llvmpipe workers at 960 × 760. Aim 0.22 m above the first dispenser and 0.86 m toward the rack with 52° field of view and 45 m far plane. Switch only the fasteners in ABBA BAAB order. Medians use four blocks per variant with five settling and six measured frames per block. The two distant frames match exactly. At the close east view, 833 pixels changed by more than ten levels on any 8-bit channel, concentrated on the fasteners.

| View | Draws before → after | Frame time before → after |
|---|---:|---:|
| East close | 3137 → 3077 | 124.48 → 122.78 |
| West close | 3133 → 2975 | 76.84 → 81.72 |
| Oblique | 2341 → 2265 | 94.77 → 100.67 |
| Centre lane | 3100 → 3006 | 104.53 → 103.04 |
| Shop approach | 3959 → 3821 | 87.05 → 81.61 |
| East close at night | 1994 → 1892 | 118.60 → 119.50 |
| West 12.9 m offset | 2947 → 2947 | 48.12 → 45.74 |
| West 14.6 m offset | 2443 → 2443 | 64.66 → 63.81 |

Frame times varied by camera. These results do not establish a general frame rate improvement or Windows performance.

### Isolated fastener timing

A separate fixture arranged the six fasteners from each of 24 holders in one row with 0.29 m spacing, the game steel material and a shadowed directional light. The second pass reversed both camera order and variant order. Each camera warmed both variants, then used six settling frames and 24 timed frames per block in the same eight-block comparison. These measurements include the empty background and omit all other city geometry.

| Offset | Draws before → after | Median ms before → after | Reversed order |
|---|---:|---:|---:|
| 2 m | 105 → 20 | 6.98 → 6.95 | 6.56 → 6.18 |
| 5 m | 263 → 46 | 7.76 → 7.16 | 7.00 → 6.68 |
| 10 m | 288 → 48 | 7.45 → 6.65 | 6.81 → 6.04 |

The gain was most consistent at 10 m, about 11% for this isolated fixture. The dispenser score remains 60/100. The improved fasteners do not change the remaining limitations of the main cabinet, controls and surface finish.

### Mounting the holsters

The [SK700-II reference, page 3](https://www.gilbarco.com/eu/sites/gilbarco.com.eu/files/pdfs/sk700-ii-brochure-digital.pdf#page=3) shows grouped nozzles seated against a recessed cabinet. The following dimensions come from the game. Rotating the holder by 90 degrees and accounting for its 83 mm offset puts the rear face of its flange 214 mm from the rack centre. The panel only reached 190 mm. It now reaches 215 mm on each side, seating each flange by 1 mm. Its upper edge also used to extend 2.5 mm into the fascia. The revised flange ends 1 mm below it. The grip, bolt seats, hoses, spouts and controls retain their positions.

[Four daylight views and two night views](../verification/nozzle-seats.jpg) show the original, the revision and the maximum RGB channel difference amplified tenfold. Fixed cameras on both sides of the first rack used 48° vertical FOV and 960 × 760 Linux Compatibility with llvmpipe. The heatmaps show the narrow edges of the recesses. The contact test checks the hidden joint directly.

The pump price scenario now checks the full contact rectangle in pump coordinates on all 24 mounts. It passed headless with and without experimental pump instancing and graphically in the default configuration, including the fastener clearance checks and all seven languages. The cabinet stays at 60/100 pending work on finish and control detail.

### Rejected grouping across nozzle holders

On main at 285719d6, group only the repeated full-range boxes, tubes and guards across the three holders on each face. This crosses the parent boundary of the earlier experiment. The prototype replaced 288 submissions with 88 groups before shadow passes and culling. The hoses, coloured grips and distance-filtered fittings remained separate.

Godot NG 26443087b, Linux Radeon Compatibility, 960 × 760, paused daylight city, seed 74, adaptive resolution disabled, far plane 45 m. Aim at (−137, 1.295, 12.79) and sweep laterally at west offsets of 2.2, 6 and 14 m. Draw counts fell by about 369, 400 and 400 respectively. Paired RGB captures differed at 37, 9 and 3 pixels with maximum channel deltas of 12, 2 and 2. The desktop window lost focus during the first sequence, invalidating the timing comparison. The prototype was discarded. A repeat needs uninterrupted focus and night lighting checks before drawing a performance conclusion.

#### Focused Radeon follow-up

Replayed the above grouping on 3d236533 in a separate Weston/Xwayland session with direct Radeon rendering and fixed 60 Hz simulation. All timed frames retained focus. Each block swept eight camera positions four times after nine settling frames. After warming both modes, take the median of four blocks per mode in ABBA BAAB order. A uses individual parts. B uses the 88 groups.

| Lighting | West offset | Frame ms A → B | GPU ms A → B | Pixels changed out of 729,600 |
|---|---:|---:|---:|---:|
| Day | 2.2 m | 26.35 → 27.96 | 19.85 → 20.25 | 37 |
| Day | 6 m | 22.38 → 23.30 | 17.50 → 17.31 | 9 |
| Day | 14 m | 24.39 → 23.51 | 15.01 → 15.43 | 3 |
| Night | 2.2 m | 17.18 → 16.90 | 15.84 → 15.54 | 19 |
| Night | 6 m | 14.39 → 15.11 | 13.47 → 13.56 | 3 |
| Night | 14 m | 11.95 → 10.60 | 9.98 → 9.58 | 1 |

Grouping saved about 300–400 draws. Three sample medians increased, including both 6 m views. A concurrent compute job triggered an AMD GPU compute ring reset during the run, between the final daylight and first night capture timestamps. Treat these timing samples as contaminated and keep independent holders until runs on an idle GPU establish a repeatable gain. These paused-city samples do not predict Windows or whole-route frame rates.

### Meter lens

The [SK700-II meter examples on page 3](https://www.gilbarco.com/eu/sites/gilbarco.com.eu/files/pdfs/sk700-ii-brochure-digital.pdf#page=3) informed the stacked display and contrasting border. The lens dimensions are original to the game. Both panes previously stopped 1 mm short of each side lip. The upper one ended 10 mm below the top of the LCD. The divider also stopped 2 mm short of each side.

A single 604 × 378 × 4 mm cover now seats 1 mm into all four lips. The divider spans both side lips with 2 mm clearance behind the glass. The two LCDs retain their positions, lighting and text. This reduces 16 transparent boxes to eight across four two-sided dispensers.

[Day and night comparison](../verification/meter-lens.jpg). Each row shows the old panes, the continuous lens and the largest RGB channel difference amplified tenfold. Godot NG 26443087b on Linux Compatibility with llvmpipe rendered 960 × 760 views at 48° vertical FOV. Compare the first two faces at local offsets (0, 0, −.66), (.61, .20, −.61) and (.46, .22, −2.16) from the lens centre, alternating sides. Changes follow the perimeter and divider. The text remains legible. In the wide daylight view the original, revised, revised and original draw counts were 3306, 3300, 3300 and 3306. Counts drifted in some other views. This is a geometry and fit correction with no measured FPS claim. The provisional cabinet score stays at 60/100.

The pump price scenario passed graphically on llvmpipe and headless with both instancing settings. All eight lenses passed the fit checks and all seven languages matched the nozzle prices. Two Radeon verification runs stalled waiting for GPU synchronization and were stopped.

### Rejected internal dispenser occluders

The [station screen](../test-reviews/current-main-station-root-screen-20261227.md) identified two expensive pumps. Instead of combining visible meshes or shadow casters, test occluding the far meter and fittings from the near side. A preliminary 740 mm wide box intersected the side recesses at X ±300 mm. Discard that geometry. Use one 560 × 1,560 × 600 mm box inside each rounded cabinet and one 835 × 880 × 600 mm box inside each lower rack. This left the visible meshes, shadows, fittings and all price displays alone.

Test on Linux Radeon Compatibility at 960 × 760, Godot NG 26443087b with the local fleet, paused noon city, 52° camera, 45 m far plane. Look at the first dispenser from the west and sweep the camera ±1.35 m laterally in a 32-frame cycle. Each distance has two capture blocks, then eight balanced timing blocks with ten settling frames each. Repeat in a second process with order inverted. All blocks had focus.

| West offset | Median draws A → B | Median ms A → B | Reversed order ms A → B |
|---|---:|---:|---:|
| 2.2 m | 2,950 → 2,917 | 12.20 → 12.51 | 11.18 → 11.62 |
| 6 m | 2,942 → 2,899 | 8.39 → 9.49 | 9.92 → 10.12 |
| 14 m | 2,573 → 2,566 | 8.82 → 8.48 | 8.19 → 8.37 |

Two of nine captures differed within a process by 348 and 15 pixels. These differences followed capture order. The first block matched the first block in the reversed run across all nine positions. The two closer sweeps regressed in both orders. Keep the existing renderer.

## Grip shoulders and hose ribs

The [nozzle photograph](https://gerkon.com/en/product/zva-fuel-nozzle) shows a bright rolled shoulder and a shadow beneath the protective lip. The old grip normals pointed straight out across every change of radius. The new normals follow the slope of each elliptical section. The three coloured covers use the existing rubber grain normal and roughness maps on their own UVs. Material response rises to 65 and the shared design to **65/100**. The smooth sides still lack the reference's inset details and the trigger remains static.

[Day and night comparison](../verification/nozzle-grain.jpg). Each row shows the original at 5166edd7, the revision and the largest RGB channel difference amplified five times. Seven fixed city views used Linux NG 26443087b Compatibility, llvmpipe, 960 × 760, 55° vertical FOV and five settling frames. Lighting changes concentrate on the grip. The four ribs retain their 1 mm gaps. Their local texture coordinates now use one origin per sleeve.

One shared mesh replaces four separate rubber cylinders per nozzle. The 24 sleeves remove 72 nodes. Each sleeve has 160 triangles and one 13 m cutoff with a 1 m margin. The holder and other fittings still cull separately. Across the seven views, draw counts fell by 109, 99, 57, 126, 117, 90 and 72. The first view submitted 320 extra primitives because the ribs now cull together. Primitive counts matched for the other six.

A separate paused city replay switched between the original grip mesh, plain finishes and four individual ribs and the revised assembly in ABBA BAAB order. Each block used four settling and twelve timed frames. Daytime draws fell from 3,004 to 2,920 and nighttime draws from 1,754 to 1,718. Median block times fell from 81.80 to 74.42 ms and 82.81 to 68.25 ms respectively. Block times varied from 53.50 to 91.66 ms and a headless test ran on separate cores. Treat the draw reduction as repeatable evidence. These software timings cannot establish a GPU frame rate improvement or Windows performance.

The pump price scenario checks the two shoulder normals, tangent data, maps, all four rib radii and end planes, alignment with the swivel, mesh sharing, price labels and mounting geometry. Both headless pump configurations and the default graphical configuration passed in all seven languages.

## Folded cartons

The [Elopak Pure-Pak Classic](https://www.elopak.com/en-US/packaging-solutions/chilled-products/pure-pak-classic/) and its [early folding diagram](https://www.elopak.com/globalassets/packaging-solutions/ill_ppc_1915_original_001.jpg) informed the square base, pitched shoulders and raised seam. The dimensions are game scale. Each carton has a 205 mm square base and stands 340, 365 or 390 mm tall. Run `python3 tools/build_station_carton.py` with NumPy and Bob 1.3.1 to rebuild the 28-triangle mesh. Flat normals preserve the crease. The vertex shader flattens the top for the 39 fixtures in the same draw.

[Fixed views and OpenCV differences](../verification/station-gable-cartons.jpg) show the original, revision and heatmap for a shelf close-up, day window, forecourt and night window. The first pass rounded the edges and compressed the fruit. The revision restores hard edges and gives the printed panel 77% of the taller profile. Shape and detail rise to 70 and likeness to 65. The ends still lack recessed folds. Colour and integration stay at 65. Uniform board finish away from the ink keeps materials and the provisional minimum at **60/100**.

The headless and graphical pump scenarios passed in seven languages. Two Linux AMD Compatibility runs on NG 26443087b compared the meshes in opposite orders in a paused city at 960 × 760. After two warm-up blocks per view, each variant had four blocks of ten settling and forty measured frames. Day window, day forecourt, night window and night forecourt draws stayed at 965, 2190, 151 and 828 respectively. The grocery batch rose from 1,140 to 2,660 triangles. Night forecourt median block time went from 12.97 to 13.30 ms in one run and 14.13 to 12.95 ms in the other. No consistent frame rate gain or Windows result is established.

## Sixteen-key terminals

Compare the [outdoor keypad](https://www.verifone.com/en-uk/hardware-product/verifone-ux100) and [installation photographs](https://docs.verifone.com/device-installation-guides/installation-guides/device-installation-guides/engage-devices/ux1-3-4xx-series) with the [original and revised game captures](../verification/pump-function-keys.jpg). The right column now separates cancel, correction, information and confirmation from the twelve numeric and navigation positions. The original symbols avoid adding untranslated button text.

The existing 180 × 160 mm area now holds 16 chamfered keys with a satin metal finish, 3 mm clipped corners and a 1.5 mm locator above 5. All eight pump faces share one surface and one mipmapped sheet. The close mesh has 360 triangles including the locator. A two-triangle version sits 1 mm ahead of the backing and uses the same sheet with printed gaps. The LCD, card opening and prices retain their own materials.

The first check caught keys touching the membrane without seating into it. Bases now extend 0.5 mm into the rubber. The second caught redundant vertices on coplanar caps. Explicit face normals allow each cap to share its eight corners. The pump scenario checks the runtime vertices, print orientation, function colours, locator height, distant indices, backing clearance and all eight assemblies. Linux 26443087b and 84f437b4b passed with 24 nozzle prices in all seven languages.

Two completed Linux 26443087b Radeon Compatibility launches used a paused daylight city, seed 74, 960 × 760, 52° camera, 55 m far plane, X3D cores and disabled VSync. Swap the shared mesh on all eight readers, keeping the camera target on the first keypad. Use ABBA BAAB and its reverse, eight settling frames then 36 frames of lateral motion per block. The percentages compare medians of four block means per condition. A preliminary run saved the images but stalled on exit and is excluded.

| View | Frame time | Reverse | GPU time | Reverse | Scene primitives |
|---|---:|---:|---:|---:|---:|
| 0.36 m | −2.77% | −3.66% | −3.87% | −4.14% | +0.04% / −0.03% |
| 2.8 m | +2.51% | +0.50% | +0.82% | +1.29% | −0.64% / −0.53% |
| 11 m | −1.44% | −0.49% | +1.55% | +0.51% | −0.73% / −0.73% |

At 11 m the scene used 1,888 fewer primitives in both orders with unchanged median draw counts. The changes do not demonstrate a general frame rate gain. The angled and opposite-face views show the locator and separate controls. Individual digits become hard to distinguish at street distance.

Provisional **65/100**, up from 60. Shape 65, detail 75, colour 75, material 65, likeness 65 and integration 65. The housing is still rectangular and the screen lacks glass reflections. The terminal remains a non-interactive prop.

## Shared nozzle hardware

The [two-sided rack comparison](../test-reviews/nozzle-racks.md) covers the original meshes, finish, contact points and ten day and night views. Only fixed parts share draws across the two sides.
