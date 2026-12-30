# Harbor Town hospital

[Day and night city comparison](../verification/hospital-ward.jpg). Each row shows the old and new hospital by day, then the same pair at night. Rows show the main facade, pedestrian entrance, ambulance intake, west wall, rear, east wall and helipad. This is the procedural [hospital](../../environment/hospital.gd). The unused imported shell does not receive this rating.

[Region Stockholm’s Södersjukhuset overview, page 26](https://www.regionstockholm.se/496bda/contentassets/f9068bd8b0be4a3bb78020d0f034d1c2/region-stockholm-green-bond-impact-report-2024.pdf#page=26) describes separate emergency, care, treatment and service functions. The game compresses those functions into one small ward with an intake and public entrance. The comparison is functional. The [hospital's entrance and rear photographs](https://www.sodersjukhuset.se/for-vardgivare-och-myndigheter/nationell-hogspecialiserad-vard/) could not be verified at full resolution, so exact facade likeness remains open.

| Axis | Score | Evidence |
| --- | ---: | --- |
| Shape | 65 | Recognizable projecting intake and rooftop pad, simple rectangular ward. |
| Detail | 65 | Rails, shutter, tactile path, split panes and blinds. Sparse side walls. |
| Color | 65 | Three green tones wrap the west wing beside white render and warm window surrounds. |
| Material | 60 | White render and stone base. Daylight gradient and shaded edges give depth. The glazing lacks actual reflected scenery and the wall panels have little relief. |
| Design fidelity | 60 | [Contrasting entrance wing](#west-entrance-wing), separate emergency and service approaches. The compact ward still compresses a larger campus. |
| In-game fit | 70 | The ambulance can enter the lit intake. The ward stays sealed and the medical helicopter has a dedicated pad. |

Provisional **60/100**. Winter and the full pedestrian perimeter still need review.

## Ward glazing

The former 204 box panes and 204 opaque backings plus 30 blinds and 30 rails used 5,616 triangles. One opaque batch of 204 quads now uses 408. The 34 illuminated panes use the day cycle. Per-pane data preserves the previous blind pattern. The shader approximates the blinds on the glass plane, so they lose physical parallax at grazing angles. The entrance glass and intake remain separate.

Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 960 × 760. One paused city launch per version, three settling and ten timed frames per viewpoint. Mean frame time over seven daylight views went from 43.52 to 41.56 ms and night from 43.25 to 41.20 ms. Draw counts fell by 5–11 in all 14 views. A few timings were flat or slower. These single-run means do not establish citywide or hardware GPU performance.

The graphical hospital handoff test verified the four outward elevations, 204 panes, 34 lit panes and 30 blinds. The ambulance handoff and doctor route passed, as did the headless helicopter, occlusion and seven-locale sign tests.

## Roof equipment

[Original left and revised right](../verification/hospital-plant.jpg). The outdoor installation section in the [Swegon GOLD accessories catalogue, page 98](https://int.swegon.com/globalassets/digizuite/6359-en-gold_f_accessories_technicalcatalogue_en.pdf#page=98) informed the protected intake, exhaust and roof. The opposed grille layout and dimensions are estimates for the existing roof space. Each mirrored unit now has a shallow sloping metal cap with five raised seams, three hinged service doors and downward-facing weather blades at both ends.

Both units provisionally score **55/100**. Shape 65, detail 60, color 65, material 55, reference fidelity 55 and game fit 75. Flat coatings and missing duct connections limit realism. See the current hospital rating above. The graphical flight test checked the two original clearance boxes, all grouped parts inside them and 16 blades facing each direction per unit. Landing, both skids, takeoff, rotor audio and displays passed.

Isolated original and new pairs used the same box and material functions extracted from the game, Linux Godot NG 26443087b Compatibility, eight llvmpipe workers and 960 × 760. ABBA BAAB order with four settling and twelve timed frames per block. In sheet order, draw calls changed from 31 to 17, 27 to 9, 54 to 18 and 27 to 9. Mean ms/frame changed from 1.36 to 1.10, 1.74 to 1.20, 1.27 to 1.25 and 1.01 to 1.02. The overhead view improved most. The rear views were nearly flat. Geometry increased from 324 to 672 triangles per unit. An earlier harness that created an unused main scene leaked resources on shutdown and was excluded.

## Helipad

[Original left and revised right](../verification/hospital-pad.jpg) from overhead, low approach, snowy distance and reduced sunlight. [Wet finish](../verification/hospital-pad-wet.jpg). The red H centered on a white cross follows the hospital illustration described on [page 5 of the ICAO visual aids workshop](https://www.icao.int/APAC/Meetings/2016%20Annex14VII/ICAO%20Bangkok%204-2016%20Visual%20Aids.pdf#page=5). Dimensions and the widened yellow ring are game adaptations. The 12 lamps remain outside the paint. The original ring was hard to distinguish at distance, especially in snow.

Shape 70, detail 65, color 75, material 55, design fidelity 65 and game fit 75. Provisional **55/100**. Wet roughness and partial snow respond to weather. Paint stays clear by design. The even finish lacks wear and drainage detail. The graphical flight check verified deck center, height, light count, weather material registration, skid contact, departure, return and displays.

The first flat overlay cost more frame time in all views and was discarded. Painting directly in the deck shader removed four draws and reduced the deck plus markings from 1,380 to 192 triangles. Linux Godot NG 26443087b Compatibility at 960 × 760 with eight llvmpipe workers, isolated pad without windsock fabric, ABBA BAAB order, four settling and twelve timed frames per block. In sheet order, mean ms/frame changed from 1.36 to 1.09, 1.16 to 0.94, 0.84 to 0.72 and 1.25 to 1.00. Draw calls fell from 19 to 15. The separate wet check was visual only. These timings apply to the isolated pad.

## Ward frames and fins

[Matched views with the original on the left](../verification/ward-frames.jpg). The intake, west wall, east close-up and rear night view use the same ward lights and blinds. The previous frame left bright gaps above and beside the glass. Each new opening covers 5 mm of the pane on all four edges. The rear fins now clear the sills. The upper side rooms have deeper shading on the west. These are design choices for the fictional hospital. The whole building remains at 50/100.

Rebuild with `bob eval --strict tools/ward_frame.pipe --out environment/ward_frame.glb`. The 102 frames save 816 triangles before the 28 additional fins, saving 480 overall. The concrete trim shares one batch and the drain brackets share another.

Paused city on Linux with Godot NG 26443087b Compatibility, 960 × 760, eight llvmpipe workers, ABBA BAAB with four settling and twelve measured frames per block. In sheet order draw calls fell from 1164 to 1136, 1314 to 1268, 2214 to 2171 and 1917 to 1894. Mean ms/frame changed from 41.52 to 42.80, 44.61 to 44.35, 38.47 to 41.00 and 49.75 to 49.31. This gives no consistent frame rate gain.

A second east close-up compared the original, revised and revised with all fins hidden. Median block times were 41.61, 43.71 and 43.32 ms respectively. Removing fins alone did not recover the difference. The close-up regression remains open.

## Rejected glazing experiment

On 03b2c040 the same paused-city protocol compared the shipped glass against a temporary variant. It moved the sky gradient and night factor to the vertex stage, used flat room flags, skipped blind calculations in clear rooms and disabled shadow casting on the recessed panes. Both variants used the new frames and fins.

| View | Current mean ms | Trial mean ms | Current median block ms | Trial median block ms |
| --- | ---: | ---: | ---: | ---: |
| Intake | 44.72 | 43.71 | 44.50 | 43.52 |
| West | 45.10 | 44.90 | 45.04 | 44.66 |
| East close-up | 44.40 | 45.03 | 42.45 | 43.83 |
| Rear night | 49.71 | 48.86 | 49.29 | 48.57 |

The last intake and night captures matched exactly in RGB. Only one pixel changed in the close-up. The west view had a mean absolute difference below 0.00001 on each 8-bit channel. The close-up lost two draws but still ran slower. Keep the existing shader. The combined experiment cannot isolate individual shader costs. Next compare the frame geometry alone with identical glazing, trim and render order.

## Hidden frame faces

Removing 14 rear triangles per frame saved 1,428 triangles. Only the west image changed, with a mean absolute difference under 0.01 per 8-bit channel. The east close-up first slowed from 51.63 to 54.40 ms using an imported control and a runtime GLTFDocument trial. Loading both with GLTFDocument changed that result to 65.65 versus 63.92 ms. In that second run the intake went from 66.30 to 67.08, west from 79.39 to 78.95 and night from 67.69 to 68.14 ms. Same four cameras and timing protocol as above. System load varied. The change did not show a reliable benefit, so the closed Bob mesh remains in use.

## Public entrance

The [1177 photograph of Södersjukhuset](https://www.1177.se/hitta-vard/kontaktkort/Onkologiska-kliniken-Medicinsk-behandling-Sodersjukhuset/) shows a blue entrance band with white lettering. The game retains its localized name on a separate blue fascia under the existing folded lip. The original dark text nearly disappeared at night. The larger differences in campus layout and service access still limit the provisional overall score to 50/100.

[Before on the left and after on the right](../verification/hospital-lining.jpg). The eight wood cassettes now share a batch and the six metal channels and end flashings share another with the angled nose. The drip lip retains its darker finish. Hospital handoff, the three doctor stops and the seven-locale sign test passed. The handoff test also checks panel counts, fascia contact and sign clearance.

Compared with 51de59d0 in a paused city on pinned Godot NG 26443087b, Linux llvmpipe Compatibility at 960 × 760. Alternate the old and new assemblies and sign styles ABBA BAAB, four settling and twelve measured frames per block. The close angle slowed despite fewer draws. Other tests overlapped part of the run. The draw reduction is consistent but a general frame-time gain is unproven.

| View | Draws | Mean ms/frame | Median block ms/frame |
|---|---:|---:|---:|
| Public entrance | 885 → 861 | 34.92 → 33.82 | 33.99 → 33.95 |
| Under canopy | 1484 → 1456 | 41.34 → 41.99 | 41.27 → 41.95 |
| Intake | 1142 → 1122 | 39.38 → 39.20 | 39.34 → 39.20 |
| Entrance at night | 365 → 341 | 39.08 → 38.68 | 38.99 → 38.68 |

## Ward occlusion

The sealed collision volume includes the glass vestibule. Use the opaque box behind it instead, inset by 0.18 m on every face. The shared camera guard bypasses occlusion inside or near that volume. The ambulance bay, vestibule and helipad remain outside the blocker. This does not alter the architectural rating.

[Coverage off on the left and enabled on the right](../verification/ward-coverage.jpg). The paused Linux Compatibility trial used pinned Godot NG 26443087b and llvmpipe with eight workers at 960 × 760. Alternate the box in ABBA BAAB order. Let the occlusion buffer settle for 16 frames before measuring 12 frames per block. The final RGB pairs were identical.

| Local camera → target | Draws off → on | Mean ms off → on |
| --- | ---: | ---: |
| Entrance (-8,3,14) → (0,2,1) | 1398 → 1356 | 48.63 → 48.36 |
| West (-29,4,-14) → (-13,5,-10) | 1303 → 723 | 44.85 → 32.94 |
| East (30,4,-6) → (13.5,5.3,-6.58) | 3091 → 2314 | 56.26 → 50.26 |
| Rear night (1,6,-31) → (0,5,-18) | 1870 → 68 | 49.49 → 29.79 |

These are stationary software-rendered views. The rear wall fills nearly the whole screen. The small entrance difference is inconclusive. The results do not establish Windows performance or a citywide driving gain.

Run `tests/building_occlusion.gd` headlessly for bounds and with desktop Compatibility and `-- --ward-views` for the camera guard, 36 street positions, intake, vestibule, roof and three night views. The comparison uses a 55° field of view and 95 m far plane, checks raw image bytes and requires fewer total draws with coverage enabled.

The first regression run differed at the first street frame. Resetting daylight and settling the initial camera for 16 frames before each pass gave exact pixel matches in two fresh profiles. Total draws off, on and restored were 51,522 → 47,258 → 51,522 and 51,215 → 46,951 → 51,215. Both saved 4,264 submissions over 42 positions. The bounds, guard, hospital handoff, doctor route and medical helicopter tests passed.

## White render and stone base

[The hospital history on page 4](https://mb.cision.com/Main/18449/2827580/1053459.pdf#page=4) describes white render in the north facade renovation. The game applies that finish to all four opaque ward sections. The darker 0.88 m stone base and 1.5 m joint spacing are design choices for the fictional building. World coordinates carry the base through the recessed entrance. The projecting intake retains its warm finish.

[Original on the left and revised on the right](../verification/ward-render.jpg). The grey base separates the ward from the lawn and the plaster grain fades at street distance. Material response rises from 55 to 60 for the separate roughness and texture of stone and plaster. The glass still lacks reflected scenery. The compact layout and missing service frontage keep design fidelity and the overall score at 50.

The paused city comparison used Godot NG 26443087b, Linux llvmpipe Compatibility, eight workers at 960 × 760, 55° field of view and 95 m far plane. Swap only the four materials in ABBA BAAB order. Each block settled for four frames before timing twelve.

| Local camera → target | Draws both | Mean ms original → revised |
| --- | ---: | ---: |
| Public entrance (-11,3,14) → (-7,3,1) | 944 | 32.12 → 31.28 |
| West (-29,4,-14) → (-13,5,-10) | 651 | 31.34 → 30.26 |
| East (17,1.8,-6) → (13.5,1.55,-6.58) | 1000 | 30.73 → 27.47 |
| Rear night (1,5,-36) → (0,5,-18) | 99 | 25.56 → 24.34 |

The results cover these stationary views only. Windows and live driving performance remain unverified.

The graphical handoff, doctor route and 42 ward occlusion views passed. Draws off, on and restored were 50,149 → 45,885 → 50,149. The bounds check verified one opaque shared finish on all four sections.

## East service entrance

[Before and after](../verification/ward-service.jpg) from the street, straight on, along the pavement and at night. A closed pair of trolley doors replaces one ground-floor window beside the doctor car bay. The 2.8 m paved approach connects to the street. A signal leaves more walking room on the building side. The ward remains sealed.

[Aspex healthcare doors, page 30](https://aspex-uk.co.uk/assets/Uploads/Aspex-UK-Doorsets-for-Healthcare-v3.pdf#page=30) informed the narrow vision panels, pulls and impact plates. The canopy and blue finish adapt those cues for the exterior. The hospital gains five points for design differentiation. A separate service wing and loading area are still absent.

Rebuild with Bob 1.3.1 using `bob eval --strict --scene tools/ward_service.pipe --out environment/ward_service.glb`. The 10.5 mm side clearance between the closed leaves and jambs is deliberate. The hospital handoff test samples 24 points beside the signal, checks the sealed threshold and compares the entrance to the remaining 101 window units.

Linux llvmpipe Compatibility at 960 × 760, paused city, ABBA BAAB with four settling and twelve measured frames per block. Mean milliseconds in image order changed from 51.96 to 51.13, 37.63 to 37.82, 21.20 to 21.82 and 43.37 to 42.28. The entrance adds 11–13 draws. Results are mixed and establish no gameplay speedup.

## Intake brickwork

[Day and night comparison](../verification/hospital-buff.jpg). Each pair starts with the flat finish. [Longthorpe Buff facing brick](https://brickmongerslondon.co.uk/products/camtech-longthorpe-buff) informed the pale joints, stagger and variation across the warm faces. The game keeps its own clay color and uses 1.5 mm of shader relief on both walls. The hospital remains at 55 for design fidelity.

Pinned Godot NG 26443087b on Linux Compatibility llvmpipe at 960 × 760, five views by day and night, ABBA per view, four settling and six measured frames per block. Mean frame time was essentially flat (96.64 to 96.62 ms), with mixed changes per view. Draw counts matched in every pair. Hospital handoff and building occlusion passed.

## Rooftop service handles

[Original and revised equipment](../verification/hospital-grips.jpg). The raised rectangular pull follows the [Keaton handle silhouette](https://www.emtek.com/all-products/cabinet-hardware/cabinet-pulls/keaton/). Dimensions are estimates for this game. Each of six doors has a narrower backing plate, two feet and a 174 mm grip with 37 mm of free space. The graphical hospital helicopter test checked both contacts of every foot, at least 35 mm of clearance and the original equipment bounds on both sides of the pad. Three flight circuits passed.

The hinges and pulls now share a single unit-box batch per machine. This adds 108 triangles per machine while reducing draws across five isolated views from 17/9/18/9/9 to 16/8/16/8/8. The overhead and rear images matched exactly. An earlier trial adding grain normals and mapped metal roughness increased the isolated overhead median from 2.74 to 5.13 ms with little visual change, so the existing sheet material stays. Both units remain at 55/100 pending better surface and duct references.

Godot NG 26443087b, Linux Compatibility, eight llvmpipe threads, 960 × 760, ABBA BAAB, four settling and twelve measured frames per block. Median block means in image order went from 11.60/9.55/11.00/9.24/14.12 to 12.38/7.61/9.49/9.04/14.08 ms. Timings varied substantially between runs. Only the draw reduction was consistent.

## Distant service hardware

Only the hardware batch has a 65 m range with a 3 m margin. This saves one draw and 216 triangles per distant unit. The doors, cap, seams and vents remain visible. The flight scenario checks latch plate contact, cap slope and seam alignment on both units.

[Original left and revised right](../verification/hospital-hardware-distance.jpg). Isolated pair at 86652896 versus the range limit, Godot NG 26443087b, Linux Compatibility llvmpipe with eight workers, 960 × 760, vertical FOV 58°. Five close views and three of four distant views matched exactly. The last distant view changed 11 pixels, maximum channel difference 122/255. The last four camera offsets relative to the east unit centre in metres were (35, −9, 32), (−65, −9, 20), (0, 48, 55) and (70, −9, −45). Draws fell from 16 to 15, 15, 14 and 14. With ABBA BAAB order, four settling and twelve timed frames per block, median block means in ms were 3.17/3.76/3.81/3.77 before and 3.75/3.80/3.88/3.20 after. This is a geometry reduction with no demonstrated FPS gain.

Rejected combining doors, seams and cap as scaled instances. Draws dropped from eight to six per visible unit, but median time increased at eight of nine positions in the reverse run. A static mesh trial saved the same draws while changing some color channels by up to 76 levels versus two for instances. Neither combination shipped.

## Deck finish and distant lights

[Christchurch Hospital](https://www.aluminium-offshore.com/2019/01/10/xe-enhanced-safetytm-helideck-in-new-zealand/) informed the parallel deck joints and drainage treatment. The [Imamura General Hospital photograph](https://www.e-resident.jp/hospitalsearch/319/junior/program/284) provided a second comparison of how the landing symbol reads from above. The game keeps its own circular footprint and the [existing red H](#helipad). The 840 mm panel spacing and drainage band are artistic choices. The two wear bands follow the medical helicopter’s 1.08 m skid offsets after the landing yaw. Fine aggregate, joints and wear vary roughness and color. The band is shaded into the deck and has no physical depth. The material axis rises from 55 to 60, giving **60/100** overall. The repeated finish and lack of drain geometry limit close views.

A 1024² packed texture trial cost more in five of six views. The final shader keeps the markings procedural. No additional texture or paint overlay is loaded.

The detailed [Bob perimeter fixture](helipad-light.md) remains in use up close. At 16 m from the centre of the light batch a simpler Bob model retains the 290 mm footprint, 97 mm height, shared yellow finish and green emission. Rebuild with `bob eval --strict --scene tools/helipad_light_far.pipe --out environment/helipad_light_far.glb`. Bob 1.3.1 found two closed parts with no non-manifold edges. The twelve fixtures use 1,152 source triangles at distance instead of 13,536 before engine LOD. Two independent visibility ranges drew both batches at exactly 16 m. A visibility parent now selects only one batch. Moving the camera in both directions yielded three fixture draws at 15.999 m and two at 16.000 and 16.001 m.

[City captures](../verification/helipad-grip.jpg) show the empty deck, landed aircraft, wet skid contact and night lighting. Pinned Godot NG 26443087b passed graphical and headless medical flight checks, including the two skids, repeated approach, departure, rotor audio, displays and boarding exclusion. Hospital handoff and doctor car scenarios passed.

Isolated deck on Linux Compatibility, eight llvmpipe workers at 960 × 760, excluding windsock fabric. Each pass used four settling frames and 32 measured frames per block. Values are the median of four block means in ms/frame for each variant, comparing b74ca651 with the final version. The second pass reversed both view and variant order.

| View | Draws | ABBA BAAB | BAAB ABBA |
| --- | ---: | ---: | ---: |
| Overhead | 15 → 14 | 4.85 → 4.69 | 4.87 → 2.75 |
| Approach | 15 → 14 | 4.75 → 4.14 | 6.00 → 3.35 |
| Distant snow | 15 → 14 | 2.49 → 2.05 | 5.23 → 4.34 |
| Reduced sunlight | 15 → 14 | 5.53 → 5.15 | 5.27 → 4.50 |
| Wet centre | 14 → 14 | 7.49 → 7.01 | 7.89 → 7.33 |
| Perimeter | 12 → 12 | 7.13 → 7.76 | 8.10 → 7.51 |

Five views improved in both passes. The perimeter result changed sign. Timing varied substantially between runs. This isolates the deck and lights and cannot establish city-wide, hardware GPU or Windows performance.

## Roof duct connections

Each air handler now has two elbows running from its rear wall down to the roof curb. The bend and flanges follow [galvanized rectangular duct examples](https://www.detandt.com/GainesGalvaniseesRectangulaires.html?lang=fr). The feet take their shape from [Quality Duct Supply curb adapters](https://www.qualityduct.com/copy-of-capabilities). Placement and dimensions are artistic estimates. Bob 1.3.1 produced a 96-triangle elbow with four closed pieces and no nonmanifold edges.

```sh
bob eval --strict tools/hospital_duct.pipe --out environment/hospital_duct.glb
bob inspect environment/hospital_duct.glb
```

[In-game views](../verification/hospital-ducts.jpg) show the duct face, close connections, service side, night approach and enlarged views at 31.98 and 32.02 m. Both units retain their 3.42 × 4.86 m footprint and 1.69 m clearance height. Close geometry rises from 780 to 972 triangles per unit. The 436-triangle distant surface keeps the roof seams and uses single planes for the blades. Zinc texture and louvre shading visibly change at the switch. Flat access panels and missing service wiring still limit realism. Mapped zinc colour and roughness and connected ductwork raise materials and reference fidelity from 55 to 60 each. Provisional overall score **60/100**.

The hospital helicopter scenario passed headless and graphically, including clearance, three flight circuits (15.66 m minimum vertical or lateral separation), boarding exclusion and audio. The graphical run also checked that each elbow reaches both surfaces.

Isolated comparisons use A = 342e270d and B = this revision on pinned Godot NG 26443087b, Linux Compatibility, eight llvmpipe threads, 960 × 760. Each timing is the median of four block means in milliseconds per frame, with four settling frames and 24 measured frames per block. The second pass reverses view order as well.

| View | Draws | ABBA BAAB | BAAB ABBA |
| --- | ---: | ---: | ---: |
| Service corner | 8 → 7 | 2.29 → 2.64 | 3.64 → 4.86 |
| Cap | 8 → 7 | 3.03 → 3.61 | 5.08 → 5.51 |
| Opposite service end | 16 → 14 | 3.89 → 3.83 | 5.03 → 4.75 |
| Inlet | 8 → 7 | 4.32 → 3.81 | 5.06 → 5.31 |
| Duct side | 8 → 7 | 6.72 → 6.62 | 9.64 → 7.76 |
| Distant inlet | 8 → 1 | 2.00 → 1.87 | 2.50 → 1.83 |
| Distant service side | 16 → 2 | 1.79 → 1.82 | 1.50 → 1.70 |

Draw counts fell in every view. The distant inlet improved in both passes, while the service corner, cap and distant service side slowed down. These results establish no city-wide or Windows frame rate gain.

## West entrance wing

The indexed [Södersjukhuset photograph of the two hospital buildings](https://www.sodersjukhuset.se/for-vardgivare-och-myndigheter/nationell-hogspecialiserad-vard/) describes alternating green glass beside a light ward. The [image](https://www.sodersjukhuset.se/_next/image/?q=85&url=https%3A%2F%2Fwww.sodersjukhuset.se%2F499f33%2Fcontentassets%2F1b03d4a3383e4381acf325df5dd85825%2Fsos_exteriour__c0a4407-hdrweb_ppoint_mm_hd.jpg&w=1920) was available as an indexed description only. The game uses that contrast to identify the public entrance from the street. Its three green tones, proportions and arrangement are original choices. The two real buildings are represented by sections of one compact structure. The game still lacks the separate volumes and detailed glass reflections.

The entrance section wraps 36 bays around the west end. The new surrounds have 20 mm joints between bays and 10 mm clearance above and below each precast band. The 65 other bays keep their original matte colour and roughness. The 101 panels share one mesh with five visible faces. Removing the buried back faces reduces panel triangles from 1,212 to 1,010. The frame overlaps its backing by 2 mm. The glass panes, room lights, entrance layout and collisions are unchanged.

The first trial used linear tints in Compatibility and visibly darkened the service side. The revised shader receives sRGB and converts only when the renderer requires linear output. The handoff test checks the mesh, material, frame alignment, panel count, finish variants and remaining matte tint. The checks that read instance buffers require a graphical renderer.

[Before and after, left and right](../verification/ward-green.jpg). The paused city used pinned Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 960 × 760, 55° field of view and 95 m far plane. Each camera switched between the original box batch and the revised surrounds in ABBA BAAB order. Medians use four blocks per variant with four settling and eight measured frames per block.

| View | Draws before → after | Frame time before → after |
|---|---:|---:|
| Street | 1268 → 1268 | 111.80 → 112.95 |
| Public door | 655 → 655 | 44.50 → 40.74 |
| West | 651 → 651 | 66.72 → 70.00 |
| Rear | 720 → 720 | 83.29 → 74.13 |
| Service door | 1308 → 1308 | 95.27 → 90.74 |
| Intake | 814 → 814 | 67.34 → 64.53 |
| Street at night | 456 → 456 | 99.17 → 97.06 |
| West at night | 100 → 100 | 55.80 → 59.49 |

The service view changed by less than 0.006 on average per 8-bit channel, with a peak difference of 15. The handoff scenario ran concurrently on separate CPU cores during part of the comparison. The first street sample also overlapped the previous test process. Frame times varied by camera. These results do not establish a general frame rate improvement or Windows performance.
