# Aviation museum scale gallery

Enter the hangar from the visitor car park and look left along the marked aisle. Five Tripo aircraft face the aisle on individual plinths. Each plaque gives the aircraft type and the scale of the display. The original eleven aircraft keep their locations.

The [SFO Museum model gallery](https://www.sfomuseum.org/exhibitions/cut-above-airplane-models/gallery) includes aircraft at 1:10. The [Canadian Museum of Flight](https://canadianmuseumofflight.ca/2022/05/13/model-aircraft-on-display/) shows how models can share a hangar with larger aircraft. Here the plinths use the hangar's navy and copper palette, with a pale top for contrast. The inset base, clipped corners, trim and top share one mesh surface per stand.

## Measurements

The loader applies a uniform factor of 0.1 to each fitted mesh. The label describes this conversion. The aircraft are generic reconstructions with several remaining differences from the historical examples. All dimensions below are in metres, in span × height × length order.

| Aircraft | Fitted GLB | Displayed span | Triangles | Minimum mask IoU |
| --- | --- | ---: | ---: | ---: |
| [Propeller fighter](../../vehicle_bodies/museum_chin_fighter.glb) | 11.540 × 4.396 × 9.783 | 1.154 | 35,000 | 0.99254 |
| [Camouflaged jet](../../vehicle_bodies/museum_camo_jet.glb) | 10.645 × 5.477 × 14.935 | 1.064 | 34,994 | 0.98378 |
| [Silver jet](../../vehicle_bodies/museum_silver_jet.glb) | 9.570 × 4.559 × 14.935 | 0.957 | 34,996 | 0.99218 |
| [Twin-tail bomber](../../vehicle_bodies/museum_twin_tail.glb) | 31.090 × 4.896 × 20.238 | 3.109 | 34,994 | 0.99211 |
| [High-fin bomber](../../vehicle_bodies/museum_tall_tail.glb) | 23.216 × 6.249 × 22.657 | 2.322 | 34,976 | 0.99173 |

The fixed orthographic masks compare the reduced models with their fitted 100,000 or 120,000 triangle predecessors. They measure silhouette retention during reduction. Each delivered model uses one material, a 1024 px colour map and 512 px normal and packed surface maps.

Four models rest on three wheel contacts each. The twin-tail bomber has retracted main gear, so two turned metal posts support its underside. Its lowest point sits 80 mm above the plinth. The two support centres match the fitted mesh vertices to within 0.001 mm at display scale.

## Reference comparisons and remaining work

- Compare the chin radiator and wing tips with the [Typhoon](https://heritage.baesystems.com/page/hawker-typhoon) and [Tempest](https://heritage.baesystems.com/page/hawker-tempest). The lateral correction leaves some tail skew, incomplete roundels and a canopy gap.
- The [Västerås Flygmuseum jet](https://www.flygmuseum.com/en/saab-j32lansen) provides a shared length benchmark of 49 ft. Both generated jets have narrower spans than its 42.7 ft. Check the camouflaged aircraft's staggered main gear, silver aircraft's opaque canopy and the numbers on both tails.
- The twin-tail model matches the [Lancaster span](https://heritage.baesystems.com/page/avro-lancaster). Compare the propeller blade widths, dark underside and tail wheel again in daylight.
- The high-fin model is 8.407 m narrower than the 31.623 m span in the [EAA B-17 guide](https://www.eaa.org/~/media/files/eaa/about/media_downloads/b17/2016%20b-17%20materials/2016%20b17%20chapter%20manual.pdf#page=17). Correct the outer wing geometry separately to preserve the engine spacing and painted insignia.

## Game checks

Run [the aviation museum scenario](../../tests/aviation_museum.gd) with `HARBORTOWN_VEHICLE_BODIES=res://vehicle_bodies` and again with fitted assets disabled. The fitted run checks the scale, wheel and mount contacts, sign placement and translation, plinth collision, visitor clearance, separation from other aircraft and hangar lighting. The ten original procedural displays remain available in the stock comparison.

On Linux the pinned engine passed 16 exhibits with fitted bodies and ten without. Six in-game views on NG e6772c032 confirmed the aisle, five Swedish labels, top surfaces and supports. The twin-tail propeller blades appear fused in the visitor view.

## Aircraft plaques

The eleven established aircraft use their historical names on the museum plaques. The [airframe review](aviation-airframes.md) records the references for the original ten aircraft. The [Swedish Air Force Museum](https://flygvapenmuseum.se/kalender/tacka-av-sk-60/fakta-flygplanet-sk-60/) documents the Saab 105 and SK 60 designations, and the [red triplane review](museum-triplane.md) covers the Fokker Dr.I. The five smaller aircraft retain descriptive labels while the specific types remain uncertain. The vehicle selector and saved IDs are unchanged.

## Military vehicles

Four olive and brass plinths flank the rear of the main aisle. All four are static 1:10 displays. Their fronts face the entrance. The two outer plinths and the two inner ones leave clear viewing positions along the back of the gallery. The red civilian tractor unit stays outside this collection.

| Exhibit | Display length × width | Reference |
| --- | --- | --- |
| [Military tanker](../../vehicle_bodies/display_tanker.glb) | 701 × 276 mm | [US Army tank truck illustration and dimensions](https://www.chartertoconductor.com/wp-content/uploads/2020/02/1999-US-Army-DIRECT-TANK-VEHICLES-66p.pdf#page=24) |
| [Patrol launch](../../vehicle_bodies/display_launch.glb) | 1,590 × 380 mm | [Swedish Armed Forces boat photographs and dimensions](https://www.forsvarsmakten.se/siteassets/3-aktuellt/forsvarets-forum/2020/forum_2004_webb_lowres-2.pdf#page=15) |
| [Tracked carrier](../../vehicle_bodies/display_tracks.glb) | 690 × 210 mm | [Personnel carrier views](https://www.modsurplus.com/index.php/search-by-description/50392-hagglund-bv206-personnel-carrier) and [dimensions](https://hagglunds.bv206.co.uk/hagglunds-bv206-specifications/) |
| [Infantry fighting vehicle](../../vehicle_bodies/display_armour.glb) | 655 × 317 mm | [Swedish Armed Forces vehicle comparison](https://www.forsvarsmakten.se/siteassets/3-aktuellt/forsvarets-forum/2014/forsvarets-forum-nr4-2014-2.pdf#page=25) |

The mounts scale length and height together and adjust width independently. The truck and carrier include estimated clearance for mirrors beyond the nominal body widths. The infantry vehicle uses the shorter variant as a size guide. Exact variants, antenna heights, decals and registration marks remain uncertain.

The truck's six wheel patches and both sides of each tracked model make contact within a 2 mm seating allowance. Two turned metal supports meet the underside of the patrol boat, with the keel 80 mm above the stand. A local material changes the carrier's upper panels to olive and masks out the running gear and bright glazing. It reuses the fitted normal and packed surface maps.
