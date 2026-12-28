# Gallery slots 21–28

Daylight comparisons use [road IDs 20–23](../verification/district-fleet-0.jpg) and [24–27](../verification/district-fleet-1.jpg), with the original signal positions. Source photographs establish class proportions and details. Different paint options are acceptable. The closed food truck view cannot establish serving hatch operation.

| Road ID | Reference | Assessment |
| --- | --- | --- |
| 20 | [Wheel loader](<https://commons.wikimedia.org/wiki/File%3AVolvo_front_end_loader.jpg>) | Strong bucket tooth spacing, exposed hydraulics and access steps. The bonnet has broad uniform yellow highlights. Original signals missed the body on both ends. |
| 21 | [Farm tractor](<https://commons.wikimedia.org/wiki/File%3AValtra_tractor.jpg>) | Glazing, rear linkage, wheel sizes and cab mirrors read clearly. The bonnet is more bulbous than the reference and tread edges blend together at distance. |
| 22 | [Burger truck](<https://commons.wikimedia.org/wiki/File%3AAioli_Burger_Food_Truck.jpg>) | The service hatch, signage and vent establish the role. The black panel edges are hard to distinguish and the rear doors need more visible fittings. |
| 23 | [Front deck mower](<https://commons.wikimedia.org/wiki/File%3AHusqvarna-Rider.jpg>) | Good deck roller placement, tread and contrasting orange covers. The centre column looks oversized. Check the hands against the wheel during steering. |
| 24 | [Refuse body](<https://commons.wikimedia.org/wiki/File%3AWaste_collection_vehicle-Thai.JPG>) and [lifting gear](<https://commons.wikimedia.org/wiki/File%3AOrange_refuse_collection_truck_parked_on_a_city_street_beside_a_building.jpg>) | The rear platform and arms read well. The cab front looks flat with little separation around lamps and grille. The green body needs material variation. |
| 25 | [Shopping trike](<https://commons.wikimedia.org/wiki/File%3ANorsjoShopperRed01.JPG>) | Persuasive sloping nose, single headlight, small roof and basket. The broad red panels look uniformly dull. The screen surround and edges of the seat are thick. |
| 26 | [Crew cab pickup](<https://commons.wikimedia.org/wiki/File%3ADodgeRam1500_crewcab.jpg>) | Clear bed liner, side steps and rear lamp segmentation. The bonnet scoop and very narrow front lamps differ from the pictured generation. |
| 27 | [Rally coupe](<https://commons.wikimedia.org/wiki/File%3AAudi_Quattro_Red.jpg>) | Angular roof and flared arches match the period. The spoiler sits high, the grille reads as a dark rectangle and the glass lacks depth. |

## Wheel loader indicators

[Revised front and rear views](../verification/loader-indicators.jpg) show the right indicators lit. The front pair now move with the articulated wheel guards, independently of the bucket. The rear pair sit on the outer ends of the combination lamps. The pinned Linux gallery test selected both directions and confirmed each centre was within 2 mm of the imported mounting surface. All 77 road selections and three special launches passed. The separate gravel test covered pickup, reload, unloading and receipt creation.

## Refuse truck intake and enamel

The [front reference](<https://commons.wikimedia.org/wiki/File%3AMercedes_Econic_2630L_Refuse_Truck.jpg>) and [oblique reference](<https://commons.wikimedia.org/wiki/File%3ANorse_Mercedes_Econic_2629_Refuse_Truck.jpg>) show a wide upper inlet tapering toward the bumper. The game keeps its own green finish, separate lamp pods and unbranded front. [Matched Godot views](../verification/refuse-intake.jpg) show the old model on the left. The right uses five folded blades, a rolled surround and darker enamel with roughness raised from 0.29 to 0.38 and metallic reduced from 0.35 to 0.24. The grille has clearer depth. The broad side panels still lack convincing surface variation. Detail rises to 65, likeness to 60 and material response to 50.

The initial unrestricted rebuild lost the newer dashboard and handle locks. The dashboard test caught it. The generator now reads the tracked assembled GLB and transfers only the intake and enamel. Keep that GLB as a build input. An independent rebuild matched positions, normals and indices. Two grille UV streams differed. All mesh streams outside the intake match the original. The Blender game profile on the procedural cab shell and intake passed with n-gon and unused material warnings. Its ground check covered the cab alone. Reimport of the assembled GLB found 568 UV-equipped meshes and no degenerate triangles, down from 572 meshes and 137,528 triangles to 136,024 triangles. No FPS inference follows.

The pinned Linux dashboard test passed ten sight lines for both drivers. Minimum seated roof clearance was 224 mm for Axel and 332 mm for Alma. The fixed geometry test retained 87 LOD levels.

[Assembled daylight views](../verification/refuse-city.jpg) include the town lettering, right signals and driver. The route test passed interrupted lift recovery, all villa pickups, unloading and payment.

## Ride-on mower controls

[Both riders at entry and opposite steering limits](../verification/mower-riders.jpg) follow the [front-deck reference](<https://commons.wikimedia.org/wiki/File%3AHusqvarna-Rider.jpg>) for the angled column and wheel position. The original entry pose missed the grip targets by 646 mm for Axel. Once driving, the original far palm reached 1.08 units per unit of driver scale for Alma, exceeding the combined 0.74 sleeve length.

The revised player rig keeps the column foot fixed and raises the hub 165 mm while moving it 177 mm toward the seat. The steering wheel turns up to 33 degrees each way. This changes neither road steering nor the cutting deck. Wrists rotate with the rim. The mower perimeter test checks the actual rim at entry, both limits and centre with each driver. It requires palm error under 5 mm, column endpoint error under 2 mm, aligned axes and reach within the sleeve length. The mower completed the meadow in seven passes and stayed within both play areas. Integration rises to 75. The material score still limits the overall estimate to 55.

## Refuse truck wheel hardware

[Matched views](../verification/refuse-wheel-trim.jpg), original left, revision right. The [side reference](https://commons.wikimedia.org/wiki/File%3AWaste_collection_vehicle-Thai.JPG) gives context for wheel proportions. The eight-bolt pattern follows the assembled asset. Chamfered steel hex nuts sit over darker washers with a projecting centre stud. Surface finishes are artistic choices. The hub cover and tyres still lack detail. Material response rises from 50 to 55. Overall provisional 55.

The [runtime fitting](../../scripts/refuse_wheel_trim.gd) replaces 96 separate meshes with six instances of one two-surface mesh. Fastener geometry falls from 16,896 to 4,320 triangles. The GLB is unchanged. The gallery test checks shared geometry on parked and active trucks, attachment to each rotating wheel, orientation and 576 washer perimeter samples against the six rim meshes. The route test also passed.

Godot NG 26443087b, Linux llvmpipe with shadows, isolated truck and moving camera, ABBA BAAB with 144 measured frames per variant per view. At 1.5, 6, 18 and 4 m lateral offsets, last view dim, mean milliseconds per frame changed from 20.77 to 20.29, 22.43 to 20.92, 14.19 to 13.12 and 22.12 to 21.21. Corresponding p95 changed from 22.84 to 22.17, 24.06 to 22.22, 14.92 to 13.75 and 23.88 to 22.86. Final frame draws fell by 112, 162, 210 and 112. These numbers do not establish city or Windows performance.
