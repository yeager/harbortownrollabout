# Everyday cars and local traffic

The table and geometry counts below describe the original build. See the [large estate revision](road-fleet.md#large-estate-revision) for the current road ID 71 body and the current [mesh register](../ModelRegister.md) for counts.

## Source and form

The ten road models use original meshes, paint and instruments. The design references below are Wikimedia Commons photographs and galleries. No third-party photos or badges ship in the cars or menu. Dimensions include game-specific clearance for the full walking avatars. They are not manufacturer specifications.

| Road ID | Model | Shape reference | Characteristic | Wheelbase, m |
|---|---|---|---|---:|
|66|Fait Pinna|[Fiat Panda](https://commons.wikimedia.org/wiki/File%3ALe_tre_Fiat_Panda.jpg)|Short high roof, almost upright tail, raised rails, [Cross dimensions](road-fleet.md#city-hatchback-dimensions)|2.300|
|67|Renaud Tindra|[Renault Twingo](https://commons.wikimedia.org/wiki/File%3ARenault_Twingo_3.jpg)|Short hood, two-tone dome and large round lights|2.580|
|68|Toya Ylva|[Toyota Yaris](https://commons.wikimedia.org/wiki/File%3AToyota_Yaris_XP210.jpg)|Tapering five-door shell and steep backlight|2.674|
|69|Voksmark Glimt|[Volkswagen Golf](https://commons.wikimedia.org/wiki/File%3AVolkswagen_Golf_VIII_IMG_3829.jpg)|Broad low grille, upright hatch and thick rear pillar|2.780|
|70|Pejo 38 Tour|[Peugeot 308 SW](https://commons.wikimedia.org/wiki/File%3A2021_-_Peugeot_308_III_%28C%29_SW_-_04.jpg)|Long compact estate, extra side window and rails|2.976|
|71|Skova Otta|[Škoda Octavia](https://commons.wikimedia.org/wiki/File%3ASkoda_Octavia_IV_1X7A6024.jpg)|Shallow liftback slope over a short deck|2.916|
|72|Volva Säl|[Volvo S60](https://commons.wikimedia.org/wiki/Category%3AVolvo_S60_%283rd_generation%29)|Long front, set-back cabin and separate boot|3.128|
|73|Nissla Juni|[Nissan Juke](https://commons.wikimedia.org/wiki/File%3ANissan_Juke_%28F16%29_Auto_Zuerich_2021_IMG_0561.jpg)|Raised waist, contrasting roof, round headlamps|2.824|
|74|Dassa Dunge|[Dacia Duster](https://commons.wikimedia.org/wiki/File%3ADacia_Duster_2025_Front_1_%28cropped%29.jpg)|Upright crossover, large wheels and dark sill protection|2.874|
|75|Citron Brygga|[Citroën Berlingo](https://commons.wikimedia.org/wiki/File%3ACitro%C3%ABn_BERLINGO_MAX_BlueHDi_%283DA-K9CYH01%29_front.jpg)|Tall passenger van, short tapered front, extended roof|2.975|

Additional visual references for the revised bodies informed the following details.

- [Pinna](https://commons.wikimedia.org/wiki/File%3A2015_Fiat_Panda_Cross_TwinAir_900cc_Front.jpg) has an upright windscreen, square-rounded lamps, separate roof rails and vertical rear lenses.
- [Tindra](https://media.renault.com/renault-twingo-e-tech-electric-prototype-the-emblematic-twingo-rebooted/?lang=en) has a continuous rising hood line, short cream dome and round main lights.
- [Ylva](https://commons.wikimedia.org/wiki/File%3AToyota_Yaris_2020_%28XP210%2C_Japan%29_rear_view.jpg) has a high rear shoulder, tucked-in glass, swept lenses and flared rear corners.
- [Glimt](https://commons.wikimedia.org/wiki/File%3AGolf_8.jpg) has a lower, longer roof, broad rear pillar and a full-width lower intake.
- [Tour](https://commons.wikimedia.org/wiki/File%3A2022_Peugeot_308_Allure_Premium_SW_PureTech_S%26S_Automatic_1.2_Rear.jpg) has long roof rails, a third side window, vertical front light strips and three rear light fingers.
- [Otta](https://commons.wikimedia.org/wiki/File%3ASkoda_Octavia_IV_1X7A6024.jpg) has the longest sloping backlight, a short liftback lip and a tapered upright grille.
- [Säl](https://commons.wikimedia.org/wiki/File%3A2019_Volvo_S60_R-Design_Edition_T5_Automatic_2.0_Rear.jpg) carries its cabin further back, with a pronounced boot lid and hooked tail lamps.
- [Juni](https://commons.wikimedia.org/wiki/File%3ANissan_JUKE_16GT_%28F15%29_front.JPG) has the highest rising waist, a pinched dark roof, thick wheel surrounds and upper lights separate from low round lamps.
- [Dunge](https://commons.wikimedia.org/wiki/File%3ADacia_Duster_2025_Front_1.jpg) has high shoulders, protective dark arch bands, a flat-topped grille and forked lights.
- [Brygga](https://commons.wikimedia.org/wiki/File%3A2019_Citro%C3%ABn_Berlingo_XL_%28front%29.jpg) carries the tall, extended roof, split headlamps and near-vertical rear glass of a passenger van.

Run `blender -b -P tools/build_everyday.py` with Bob installed and the shared `specialist_parts.py` and `ice_geometry.py` helpers present. Each of the ten Bob cheek profiles includes the wheel openings. The builder checks closed positive-volume Bob parts and uses both cheeks on the final body. The imported GLBs use generated mesh LODs, one shared wheel mesh per car, a separate enamel finish and opaque face colours for the fixed trim. Tyres, glass, lamps and seats remain separate from the workshop finish. Hinged door animation is not used. Boarding and leaving use the standard on-foot action at the front door.

Run `python3 tools/build_horns.py` with the ten filename stems as arguments to rebuild only these horns. Engines reuse recordings already in the game. The six translations preserve the model designations. Render menu artwork with Godot NG and `--script res://tools/capture_everyday.gd` from the project root. This takes actual road portraits with the seated player and native scenery. Set `EVERYDAY_REVIEW` to an existing absolute output directory for larger front, side and rear review views.

## Geometry review

Blender 5.3.1 game-profile QA passed all ten. Random-colour and wire sheets were inspected from the front, side, top and three-quarter views. The wheel wells have recessed dark liners and rolled arch surrounds. The roof follows the curved side glass and tapered pillars. Revised wiper mounts and lamp bezels remove visible coplanar faces. Game-profile QA reports only hidden back-to-back contacts within fittings and at the glazing seams of Tour and Otta. All cars rest on the ground plane without detached parts.

Run `blender -b -t 3 --python-exit-code 1 -P tools/everyday_clearance.py` for the tyre check. A 48-segment envelope using the tread and sidewall profile is checked against the fixed mesh triangles at every whole degree from −33 to +33 for both front hubs and at straight ahead for both rear hubs. All 1,360 checks passed.

Each source car has eleven mesh surfaces. Four wheel instances use the per-wheel figure below. The steering rim adds 416 triangles, reverse lights 40 and glass 512 on every model. Minimum LOD sums the smallest imported index buffer on each surface in the Godot model. The near-traffic column includes the assigned character and live fixtures at full mesh detail, with 51 visible mesh surfaces per actor in the initial scene. Surface counts describe source geometry. Actual draws depend on visibility, batching, LOD and shadow passes.

|Model|Each wheel|Enamel|Tail lights|Headlights|Fittings|Total car|Minimum LOD|Near traffic|
|---|---:|---:|---:|---:|---:|---:|---:|---:|
|Pinna|860|2628|64|88|7912|15100|474|168560|
|Tindra|880|2728|88|152|8104|15560|482|169020|
|Ylva|900|2864|88|88|7508|15116|472|566|168576|
|Glimt|920|3212|64|88|7004|15016|744|169624|
|Tour|860|3212|184|104|7208|15116|472|566|169724|
|Otta|880|3212|64|64|6800|14628|484|168088|
|Säl|900|3212|104|104|6824|14812|458|169420|
|Juni|920|2144|88|216|8860|15956|444|169416|
|Dunge|860|2628|104|104|7884|15128|468|169736|
|Brygga|880|2628|64|216|8468|15864|474|170472|

## Integration and checks

The old road IDs and the three legacy activity tiles stay in place. The ten road cards follow the entire workplace list. Buttons carry road IDs and the checkpoint layout continues to resolve filename keys, including when a stored numeric index is stale. A dedicated row of home bays shared with the electric golf cart uses the neighbourhood parking system. The model previews and radio follow the existing road APIs.

Six new models run on city loops and four on the two avenue lanes. They replace five moving SUV instances and add five actors. A per-session palette rotation avoids duplicate colours without altering player paint. The avenue checks the measured vehicle widths and permits a partially pulled-over driver to continue under the existing collision sweep until there is room to yield. The tractor starts earlier on its circuit to separate it from the patrol SUV at the north bridge junction.

Checks used the pinned 4.8 Godot NG build 2, revision `26443087b`, isolated XDG roots and the archived `8e4b1a38` base. Godot compatibility rendering on llvmpipe supplied the menu artwork. A tram obscured a first capture and two early compositions included the rail reservation. The final screenshots use unobstructed road lanes.

- `tests/everyday_cars.gd` passed both players at their normal 1.0 and 0.88 scales. Cushion alignment, palm contact at three steering positions, roof margin, isolated paint, motion, checkpoint key resolution and resume, exit and reboarding at all ten home bays passed. The revised clearance test casts nine upward rays around the highest visible head mesh and compares the lowest ceiling hit to the top of its bounds. The measured minimum for the ten cars was 131 mm in Glimt. The cart had 130 mm of clearance.
- `tests/everyday_traffic.gd` measured 489.8–685.7 m of travel per new car in 120 seconds at 20 Hz. All ten steered, with ten distinct finishes. Every fifth frame, the new cars were checked against nearby parked and moving footprints. No overlap was observed. A separate forced sweep of both bridge roads produced 16,000 wheel contacts with a maximum sampled gap of 0.014 mm using the local road normal.
- `tests/vehicle_gallery_drive.gd` passed 77 drivable selections, driving, steering, braking, reversing and the three legacy activities. The initial ten-car candidate also passed vehicle occupancy, vehicle audio, paint workshop, workplace selection, checkpoint vehicle IDs, published vehicle resume, fleet home registry, north parking, emergency traffic, junction queue, traffic turn indicators and 480 moving-route steps in traffic network contacts.
- `tools/everyday_cost.gd` measured full headless game update time in a seeded stationary scene, using 120 warm-up frames and 600 measured frames. On the earlier bodies in baseline/candidate/candidate/baseline order, medians were 2.870, 3.289, 3.194 and 2.451 ms. Corresponding p95 values were 3.775, 4.055, 3.752 and 2.710 ms. Some other tests ran on the workstation during this diagnostic. The traffic population rose from 15 to 20, including the scooter. Initial visible actor surfaces fell from 6,150 to 4,305 and full-detail triangles from 5,006,788 to 4,461,502. The revised cars retain 4,305 actor surfaces at 4,500,602 full-detail triangles. This adds 39,100 triangles across all ten cars, or 0.88% of the earlier traffic total. Two headless runs with the revised bodies on cores 24–27 recorded medians of 3.129 and 3.564 ms, with 3.994 and 4.653 ms p95. These runs are diagnostics with different system loads. The added simulation has a CPU cost. Hardware-rendered FPS remains to be measured.

## Combined current-main review

The ten revised car bodies and electric golf cart were composed with the new character anatomy onto main 93ad46f5. The separate wash, all legacy road/activity identities and native wheel controls are preserved. Root inspected 22 actual AMD driver captures and the original 30-view/wire silhouette sheets. Both avatars sit inside all eleven roofs with hands at the controls. Eight focused current-main integration scenarios and all six catalogs passed. See the [character integration review](character-anatomy-20261222.md#current-main-integration-review) for coverage and the rejected hardware comparison; these changes carry no general FPS claim.

The canonical everyday_traffic run also passed: all ten added traffic models travelled 489–686 m and turned through the live road loop, with ten paint colours and zero sampled moving or parked overlap. The 16,000 explicit bridge wheel-contact samples had maximum height error 0.0132 mm. These bounded samples do not prove every possible future traffic interaction.
