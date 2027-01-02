# Local Tripo vehicle review

Normal source launches and exported games use the reviewed models and portraits in [vehicle_bodies](../../vehicle_bodies). In the editor build, set `HARBORTOWN_VEHICLE_BODIES` to an absolute directory to test a different set, or to an empty string for stock vehicles. Standalone scripts opt in explicitly. Exported games ignore this environment variable. Original downloads, private project links and working files stay outside Git.

The collection covers 96 downloaded vehicle projects. The first 62 comprise 49 road bodies shared across 50 choices, two helicopter bodies, the combine and ten museum aircraft. The [3D viewer](model-gallery.md) adds 34 more, including four military exhibits and [two vessels](fitted-vessels.md). Lotten has a separate fitted shell for gameplay. The 97 GLBs and 50 road portraits occupy about 670 MiB. The portraits include a separate police SUV view. The conversion retains generated-content provenance and uses generic node names in place of source UUIDs. The roadside carrier and museum twin had non-unit vertex normals. After normalization, the Khronos validator reported zero errors across the original 48 models. For 41 of those models it warns that the renderer generates tangents for the normal maps. Check shading again before changing rendering backends.

## Fitted fleet exports

The runtime loads GLB and PNG bytes directly. Keep the directory excluded from automatic resource imports with `.gdignore`. The [export plugin](../../addons/fleet/plugin.gd) includes 147 fleet paths from the [catalog](../../scripts/vehicle_body_catalog.gd). The civilian and patrol cards share the X5 mesh and use different portraits. Existing IDs and mechanical rigs stay in place. The catalog adds approximately 670 MiB to a full pack.

On Linux, run `tests/vehicle_body_catalog.gd` to check the required files. Run `tests/vehicle_gallery_drive.gd -- --local-bodies` with `HARBORTOWN_VEHICLE_BODIES=res://vehicle_bodies` to exercise the same paths used by exports. Use fresh XDG directories per run.

[Linux debug export](../verification/fitted-linux.jpg) with the pinned 26443087b build and Compatibility renderer at 960 × 760. The pack audit validated 5,294 entries and counted 96 catalog files. A separate minimal export decoded all 51 GLBs and 45 PNGs. With an empty environment override the exported game still selected the fitted police SUV, displayed the alternate body selector and showed the fitted exterior on the road. This check covers Linux only.

The 28-card driving check ran on Linux with 28e967b39 in two batches of 28 and 17 choices after a single run reached the memory reserve on exit. All 45 choices started, moved, steered, braked and reversed. Both batches checked 22 parked bodies. The catalog check verified raw file headers. The inventory includes 44 unique road meshes because the two SUV variants share one.

## Replacement cards

The local gallery offers 50 fitted road choices across 32 cards. All 32 cards drop their original exterior from selection when the local replacement is available. The arrow appears only when at least two choices remain. Each fitted road GLB needs a matching PNG.

| Local menu | Cards |
| --- | --- |
| Single replacement | Ambulance, Emergency doctor SUV, Monster truck, Classic cruiser, Rally coupe, Family hatchback, Classic pickup, Small convertible, A-tractor, Garbage truck, Family estate, Ladder truck, Vacuum truck, Supercar, V12 grand tourer, Stainless coupe, Golf cart, Long-nose truck, Compact crossover |
| Multiple local choices without the original | Pickup truck, Sports sedan, Electric sedan, Family sedan, Fire engine, Luxury SUV, Police SUV, Track coupe, Camper van, Classic estate, Classic fastback, Farm tractor, Muscle coupe |

Vehicle IDs, favorites, save files, physics and missions stay on the host. A card with no usable local pair keeps its original preview and vehicle. The original assets also supply the cockpit, equipment locker and certain winter implements. The station display and emergency response SUV use the default local patrol shell. The [parking system](#background-parking-bay-assembly) fits supported bays separately. Traffic retains its original meshes.

Godot NG 26443087b on Linux passed the picture menu drive for all 34 local choices and a separate run with local bodies disabled for 86 road IDs and three special activities. Each driven local wheel must have visible mesh geometry covering at least 85% of its nominal diameter during the forward roll check. The Swedish emergency tab at 960 × 760 showed the ambulance without a body switch and retained the fire and police switches. This verifies selection and wheel attachment. Verify cabin fit, lamp placement and dimensions separately for each model.

## Police SUV variants and exterior markings

The first choice is the local patrol body. The second uses the civilian SUV with a separate police preview, localized door lettering, a roof bar and a blue and yellow wrap. Cycling again returns to the first patrol body. A missing variant preview skips that choice. Exterior wheel centres on the refitted second choice are 2.972 m apart along the vehicle. Cockpit view restores the host wheel setup. The yard and response vehicles reuse the patrol mesh with separate lamp parameters.

Visual references include the [Swedish police SUV](https://www.sverigesradio.se/artikel/kameror-inne-och-ute-sa-ser-polisens-nya-bilar-ut), [civilian SUV proportions](https://www.cars.com/research/bmw-x5_m-2020/) and the vehicle families below. The private review covered 28 local models in front, rear and side views. It removed visible manufacturer markings from 24 working copies, including the raised grille emblem on the patrol body. Service markings and ARASH plates remain. All 26 road previews were rendered again with environmental occlusion disabled. Small markings on hidden faces and interiors remain unverified.

Linux Godot NG 26443087b passed the local gallery drive, station gates, display distance and seven-language vehicle checks. Display distance and vehicle localization also passed without local bodies. Software-rendered views are visual evidence only.

## Visual review

Provisional human estimates out of 100. The lowest dimension sets the overall score. References are visual comparisons by vehicle family, without calibrated photo overlap. The scores cover fitted exteriors and their operation. They do not certify production quality.

| Key and reference | Shape | Detail | Colour | Material | Likeness | Integration | Score | Change and remaining work |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| [display_racer](#additional-models) | 78 | 69 | 80 | 71 | 74 | 70 | 69 | Rear wing edges. |
| [display_scarlet](#additional-models) | 83 | 74 | 86 | 75 | 81 | 70 | 70 | Door graphics. |
| [display_circuit](#additional-models) | 81 | 72 | 78 | 73 | 76 | 70 | 70 | Side stripes. |
| [display_boxvan](#additional-models) | 80 | 66 | 75 | 65 | 74 | 70 | 65 | Box seams under bright light. |
| [display_hauler](#additional-models) | 76 | 68 | 73 | 67 | 73 | 70 | 67 | Tarpaulin folds. |
| [display_worktruck](#additional-models) | 79 | 71 | 82 | 71 | 76 | 70 | 70 | Tipper latches. |
| [display_logs](#additional-models) | 78 | 73 | 74 | 69 | 75 | 70 | 69 | Log ends and straps. |
| [display_antique](#additional-models) | 75 | 65 | 70 | 63 | 71 | 70 | 63 | Open cab and radiator. |
| [display_telescopic](#additional-models) | 79 | 68 | 84 | 71 | 77 | 70 | 68 | Thin fork tips. |
| [display_lift](#additional-models) | 74 | 68 | 78 | 66 | 72 | 70 | 66 | Mast channels. |
| [display_compactlift](#additional-models) | 83 | 76 | 84 | 75 | 80 | 70 | 70 | Roll cage joints. |
| [display_electric](#additional-models) | 84 | 72 | 79 | 70 | 79 | 70 | 70 | White panel separation. |
| [display_mobilecrane](#additional-models) | 73 | 65 | 81 | 66 | 72 | 70 | 65 | Hook block and cables. |
| [display_dozer](#additional-models) | 73 | 61 | 77 | 62 | 70 | 70 | 61 | Track links blend together. |
| [display_dumper](#additional-models) | 81 | 71 | 82 | 70 | 77 | 70 | 70 | Hinge clearance. |
| [display_loader](#additional-models) | 79 | 70 | 79 | 68 | 77 | 70 | 68 | Bucket teeth. |
| [display_digger](#additional-models) | 81 | 73 | 82 | 72 | 79 | 70 | 70 | Hydraulic lines. |
| [display_crawler](#additional-models) | 82 | 73 | 83 | 74 | 79 | 70 | 70 | Cab glazing. |
| [display_shovel](#additional-models) | 81 | 70 | 79 | 72 | 78 | 70 | 70 | Boom pivots. |
| [display_tanker](#additional-models) | 80 | 73 | 76 | 71 | 78 | 78 | 71 | Tank clamps. |
| [display_school](#additional-models) | 82 | 75 | 87 | 73 | 81 | 70 | 70 | Window dividers. |
| [display_patrolboat](#additional-models) | 80 | 72 | 84 | 69 | 78 | 82 | 69 | Glazing and lettering. |
| [display_bike](#additional-models) | 83 | 74 | 81 | 74 | 79 | 70 | 70 | Spokes and brake rotors. |
| [display_longnose](#additional-models) | 78 | 70 | 81 | 72 | 76 | 70 | 70 | Rear chassis rails. |
| [display_launch](#additional-models) | 78 | 71 | 76 | 70 | 75 | 78 | 70 | Railings and aerials. |
| [display_tracks](#additional-models) | 78 | 68 | 74 | 67 | 76 | 78 | 67 | Articulation coupling. |
| [display_armour](#additional-models) | 79 | 70 | 76 | 69 | 77 | 78 | 69 | Track shadow. |
| [display_ferry](#additional-models) | 81 | 74 | 84 | 73 | 80 | 70 | 70 | Upper railings. |
| [display_camper](#additional-models) | 83 | 75 | 79 | 76 | 81 | 70 | 70 | Window reflections. |
| [display_caravan](#additional-models) | 84 | 73 | 80 | 72 | 81 | 70 | 70 | Tow hitch. |
| [display_classicblue](#additional-models) | 82 | 70 | 73 | 66 | 78 | 70 | 66 | Dark body edge separation. |
| [display_veteran](#additional-models) | 85 | 78 | 84 | 77 | 82 | 70 | 70 | Spare wheel mount. |
| [display_cabover](#additional-models) | 80 | 71 | 76 | 71 | 77 | 70 | 70 | Grille and graphics. |
| [display_blackcab](#additional-models) | 81 | 74 | 78 | 72 | 79 | 70 | 70 | Cab steps. |
| [lotten_fit](#additional-models) | 79 | 75 | 86 | 73 | 77 | 87 | 73 | White shell fitted to playable deck. Review scale and window surrounds. |
| [trail](#classic-crossover) | 79 | 72 | 80 | 69 | 75 | 84 | 69 | Rebuilt cabin and wheel wells. Improve mirror edges, wipers and small markings. |
| [midsize](#midsize-pickup) | 79 | 73 | 80 | 68 | 76 | 84 | 68 | Working instrument cluster, steering and lamps. Refine the door highlights, mirror glass and wheels. |
| [sleeper](#sleeper-tractor) | 77 | 71 | 72 | 66 | 72 | 84 | 66 | [Moving gauges and seated fittings](#sleeper-instruments-and-supports). Refine the grille, mirror glass and service connections. |
| [cart](#electric-golf-cart) | 78 | 71 | 72 | 68 | 73 | 82 | 68 | [Paired mirrors](#golf-cart-mirrors) and steering controls. Refine the moulded dash and dark roof lining. |
| [steel](#stainless-coupe) | 80 | 70 | 74 | 66 | 77 | 83 | 66 | New cabin, glazing, radial wheels and light circuits. Smooth the sill reflections and refine the dashboard. |
| [museum_mustang](#tripo-aircraft) | 82 | 76 | 75 | 69 | 73 | 82 | 69 | The scoop, spinner and exhausts read clearly. Refine the lettering and reflective skin. |
| [museum_spitfire](#tripo-aircraft) | 80 | 75 | 74 | 68 | 72 | 81 | 68 | The elliptical tips and glazing improve the silhouette. The markings disagree between sides. |
| [museum_transport](#transport-cabin-and-exhibit-code) | 74 | 72 | 72 | 67 | 68 | 79 | 67 | Aligned the cabin and varied the metal finish. Refine the wing taper and tail highlights. |
| [museum_triplane](#red-triplane) | 78 | 64 | 75 | 68 | 68 | 75 | 64 | [Red fabric finish](museum-triplane.md#red-fabric-finish). Check thin struts, the cockpit rim and the painted insignia at close range. |
| [museum_chin_fighter](#museum-annex) | 65 | 60 | 69 | 65 | 60 | 77 | 60 | Tail skew, canopy gap and uneven markings. |
| [museum_camo_jet](#museum-annex) | 67 | 62 | 73 | 65 | 62 | 76 | 62 | Staggered gear and distorted numbers. |
| [museum_silver_jet](#museum-annex) | 68 | 64 | 74 | 64 | 62 | 76 | 62 | Short wings and opaque cockpit. |
| [museum_twin_tail](#museum-annex) | 72 | 60 | 71 | 66 | 65 | 78 | 60 | Propeller blades appear fused. |
| [museum_tall_tail](#museum-annex) | 59 | 65 | 70 | 66 | 55 | 77 | 55 | Span too short compared with the reference. |
| [museum_twin](#twin-engine-exhibit) | 81 | 70 | 72 | 66 | 74 | 82 | 66 | Refine the cloudy canopy, uneven wing seams and distorted fuselage markings. |
| [roadster](#roadster-coupe-and-a-tractor) | 78 | 75 | 80 | 71 | 66 | 83 | 66 | [Bound the roof opening and centred the front plate](#roadster-canvas-and-two-door-trim). Mixed front and rear styling and a small rear window remain. |
| [yellow](#roadster-coupe-and-a-tractor) | 82 | 75 | 72 | 68 | 77 | 84 | 68 | [Three-spoke wheel](#yellow-coupe-steering-wheel). Soft side mouldings and pale highlights. Refine the metallic finish. |
| [farmcab](#farm-pickup-bed) | 79 | 72 | 78 | 68 | 74 | 81 | 68 | Revised reflector and textured rails. The wheel boxes and the rear window seal need work. |
| [rtea](https://www.tamarvintagetractors.co.uk/product-page/massey-harris-22-2) | 78 | 70 | 81 | 66 | 73 | 68 | 66 | [Rebuilt wheels](#vintage-tractor-wheels). Inspect pedal reach and aged paint. |
| [monsterst](https://bigfoot-4x4.myshopify.com/pages/bigfoot-19) | 72 | 78 | 84 | 67 | 72 | 75 | 67 | [Rebuilt paint and grille](#blue-pickup-paint). [Fitted moving dampers](#blue-pickup-suspension). [Fitted grille and bumper](#blue-pickup-grille). Review the tall cab and roof lamps. |
| [redx9](https://via.tt.se/pressmeddelande/537473/vagassistans-i-stockholm-firar-20-ar) | 75 | 77 | 81 | 69 | 69 | 67 | 67 | [Connected driving lights](#roadside-driving-lights). [Straightened the side checks and repaired the glass](#roadside-cab-and-lockers). The [warning board](#roadside-warning-board) works, but tasks are still shared with the fire service. |
| [redg9](https://www.flickr.com/photos/34249366%40N03/8715311203/) | 72 | 81 | 79 | 68 | 72 | 69 | 68 | [Fitted front lights](#pump-engine-front-lights). [Stabilized side markings](#projected-marking-stability). [Rebuilt pump controls](#pump-console). Refine the lower hose connections and window seals. |
| [fireiq](https://salabrand.se/leverans-av-stegbil-typ-magirus-m32l-as-till-raddningstjanst-sydost-kalmar/) | 73 | 76 | 78 | 68 | 71 | 76 | 68 | [Fitted aluminium shutters and a divided deck](#ladder-truck-rescue). Smooth the roof corners and straighten the painted checks over the rear wheels. |
| [rallyec](#rally-coupe-cabin) | 79 | 78 | 77 | 68 | 70 | 80 | 68 | [Wheel houses](#rally-coupe-wheel-houses), six panes, seats, cage and wing lip. Refine the blistered wing ends, auxiliary lamps and mudflaps. |
| [e30](https://player.hu/auto-motor-2/bmw-m3-e30-sport-evolution-1990-red) | 80 | 72 | 74 | 68 | 77 | 83 | 68 | [Glazing and smoother sills](#red-coupe-cabin), [fitted wheels](#red-coupe-wheels). Refine arch lips, bumper edges and [paint](#red-coupe-paint) highlights. |
| [combine](https://www.claas.com/fr-fr/machines-agricoles/moissonneuses-batteuses/trion-600) | 77 | 72 | 81 | 70 | 68 | 81 | 68 | [Rebuilt side covers](#combine-side-covers) with clean returns and matching enamel. Check the grain tank and rear running gear. |
| [gtpy](https://www.fendt.com/at/landmaschinen/traktoren/fendt-700-vario-gen6) | 74 | 72 | 78 | 67 | 69 | 76 | 67 | [Glazed cab](#green-tractor-cab) and [winter equipment](#green-tractor-in-winter). Refine the lower doors and linkage surfaces. |
| [response](#emergency-doctor-suv) | 80 | 73 | 82 | 70 | 77 | 82 | 70 | Refine rear chevron seams, cabin trim and headlamp depth. |
| [medkl](https://www.regionstockholm.se/nyheter/2025/07/laget-i-ambulanssjukvarden3/) | 75 | 76 | 80 | 71 | 75 | 82 | 71 | [Separated the four roof lenses and repaired the front lettering](#ambulance-roof-circuits). [Stabilized side markings](#projected-marking-stability). [Fitted a transparent cabin and corrected the roof beacons](#ambulance-cabin). Refine arch lips, small lettering and dash instruments. |
| [fire](https://salabrand.se/slackraddningsbil-typ-bas-4-levererad-till-ornskoldsviks-raddningstjanst/) | 77 | 76 | 81 | 68 | 74 | 84 | 68 | [Working right shutter](#working-pumper-locker). Refine the fixed bays and cab glazing. |
| [orange](https://www.jpfrazier.com/vehicles/1006/1991-saab-900-turbo-convertible) | 80 | 79 | 78 | 68 | 78 | 76 | 68 | [Replaced distorted registration marks](#grand-tourer-glass-and-fastback-plates). [Fitted alloy wheels and arch liners](#orange-fastback). [Revised grille, lamps and windscreen](#orange-fastback-optics). Refine side openings and overhangs. The linked convertible covers the lamp family only. |
| [touring](https://www.mercedes-benz.de/passengercars/services/manuals.html/gle-suv-2023-09-v167-mbux/fahrzeugdaten/fahrzeugmae) | 79 | 75 | 76 | 68 | 72 | 80 | 68 | [Touring SUV](#touring-suv). Refine the arch ends, panel reflections and cabin trim. |
| [x5](https://www.press.bmwgroup.com/united-kingdom/photo/detail/P90400100/BMW-X5M) | 84 | 76 | 74 | 68 | 76 | 81 | 68 | [Refitted civilian and police SUVs](#shared-luxury-suv). Refine the textured bumpers and rippled sill trim. |
| [patrol](https://commons.wikimedia.org/wiki/File:Stockholm,_Polis_31-9340_Volvo.jpg) | 84 | 77 | 79 | 69 | 77 | 84 | 69 | [Revised patrol cabin](#default-patrol-cabin), dimensions, rocker stripe, warning bar and split spokes. Refine the bonnet, bumper seams and crest. |
| [red](https://www.iconicauctioneers.com/1995-bmw-850-csi-rec12760-1-silverston-0823) | 80 | 75 | 79 | 68 | 77 | 72 | 68 | [Refinished glazing and rear registration](#grand-tourer-glass-and-fastback-plates). Glass remains opaque. Reduce baked reflections on the bonnet. |
| [helicopter](https://www.aftonbladet.se/nyheter/a/0VlnK2/helikopter-forsvunnen-sju-ombord) | 78 | 79 | 81 | 67 | 77 | 78 | 67 | Removed baked blades and retained both animated rotors. [Refitted both landing lights](#patrol-landing-lights). [Repainted registration and unit numbers](#patrol-fuselage-markings). Smooth the nose paint and inspect the skid mounts. |
| [blower](#supercharged-coupe) | 85 | 76 | 82 | 67 | 77 | 81 | 67 | Fitted dark panels, period wheels and four headlights. Improve the windscreen reflections and underside. |
| [stripes](#striped-fastback) | 87 | 76 | 81 | 68 | 75 | 86 | 68 | Clean the sill trim, improve glass and match the alloy wheel pattern. |
| [closedhood](#closed-hood-coupe) | 86 | 74 | 81 | 66 | 76 | 81 | 66 | Separate recessed bonnet, antenna and lamp layout. Refine the arch trim and glass. |
| [crew](#crew-cab-pickup) | 79 | 75 | 74 | 68 | 74 | 82 | 68 | Separate windows, steering gear and matching plates. Improve the arch trim and glass reflections. |
| [pearl](#pearl-electric-sedan) | 82 | 76 | 77 | 69 | 69 | 83 | 69 | [Rebuilt cabin and glazing](#pearl-cabin). Refine the older rear lamp outline and front arch lips. |
| [graphite](#graphite-electric-sedan) | 85 | 78 | 77 | 69 | 77 | 85 | 69 | Eight transparent panes and a fitted interior. Refine the bright pillars, baked paint highlights and jagged sill edges. |
| [citrine](#yellow-track-coupe) | 82 | 76 | 77 | 69 | 76 | 85 | 69 | Fitted six clear panes, bucket seats and the steering wheel. Refine the creased bonnet, lower arch edges and rear paint. |
| [bluewing](#striped-track-coupe) | 85 | 76 | 84 | 68 | 78 | 80 | 68 | Separate silver and blue body. Improve the bumper highlights, stripe edges and glass. |
| [executive](https://www.mercedes-benz-mena.com/ksa/en/services/manuals/s-class-saloon-2024-03-z223-mbux/vehicle-data/vehicle-dimensions/) | 79 | 77 | 77 | 68 | 75 | 80 | 68 | [Executive saloon](#executive-saloon). [Blended the wing, pillar and sill finishes](#executive-saloon-side-finish). Refine handles and front lamps. |
| [tridem](https://ats.no/en/item/23514) | 74 | 81 | 71 | 68 | 73 | 79 | 68 | [Four-axle vacuum truck](#four-axle-road-integration). Improve the tank edge, pipe bends and pump panel. |
| [slate](#grey-sports-sedan) | 83 | 76 | 77 | 67 | 74 | 79 | 67 | Restored the registration and reduced paint speckle. Improve opaque glazing, rear panel shading and the front badge recess. |
| [hatch](#classic-red-hatchback) | 81 | 73 | 77 | 66 | 75 | 78 | 66 | Fitted split-material cross-spoke wheels and four headlights. Improve the windscreen, side opening and lower arch returns. |
| [sun](#yellow-supercar) | 82 | 74 | 74 | 66 | 73 | 81 | 66 | [Twin outlets and rear lights](#supercar-rear-lights-and-exhaust). Refine the opaque windows, sill and wing edges. |
| [wing](#winged-track-coupe) | 84 | 73 | 79 | 67 | 79 | 78 | 67 | Fitted working wheels and light masks. Soften the bonnet patch, open the glazing and refine the mirrors. |
| [wagon](https://commons.wikimedia.org/wiki/File%3A2017_Volkswagen_Passat_Estate.jpg) | 82 | 73 | 81 | 66 | 78 | 77 | 66 | Fitted both ARASH plates. Smooth hood edges and improve dark windows. |
| [medical](https://news.cision.com/se/airbus/r/svensk-luftambulans-far-forsta-leveransen-av-tre-nya-airbus-h145-helikoptrar%2Cc3382939) | 82 | 74 | 84 | 66 | 76 | 78 | 66 | [Closed the nose and renewed the livery](#air-ambulance-nose). Improve the opaque cockpit glazing and skid attachments. |
| [vanp](https://www.classic.com/s/pedersons-classics-mWjkZ7p/lots/1989-chevrolet-g20-conversion-van-pGJM2bW/) | 78 | 76 | 77 | 67 | 76 | 75 | 67 | [Recessed rims, lined arches and reflected windows](#conversion-van-wheels-and-glazing). [Separate rear panes and smooth the bumper reflections](#conversion-van-rear-doors). Refine front glazing and uneven lower skins. |
| [vang](https://www.bidspotter.co.uk/en-gb/auction-catalogues/hfinternationalltd/catalogue-id-h-and-10116/lot-9f07fbe1-47a9-47f2-a35e-b153013c576b) | 82 | 76 | 75 | 68 | 76 | 79 | 68 | [Panel van glazing and cargo doors](#panel-van-glazing-and-cargo-doors). Clean the lower sills and rear doors. |
| [refusev](https://zaozst.ru/catalog/musorovozy-gpm/) | 75 | 74 | 76 | 66 | 72 | 77 | 66 | [Refitted the visor, wipers and grille](#rear-loader-wipers-and-visor). Refine the mud flaps and door seals. |
| [car1w](https://bilwebauctions.se/majauktion-2-2023/volvo-242-dl-b20-51896) | 79 | 76 | 80 | 67 | 79 | 76 | 67 | [Rebuilt the grille finish and side mouldings](#roadster-canvas-and-two-door-trim). Refine the arch and sill geometry around the [steel wheels](#classic-two-door-steel-wheels). |
| [silverm](https://autocatalogarchive.com/wp-content/uploads/2019/07/Volvo-Range-1988-USA.pdf#page=14) | 80 | 78 | 79 | 68 | 80 | 83 | 68 | [Glazed cabin, plates and liners](#silver-sedan-cabin). Refine the arch lips, grille texture and window seals. |
| [turboj](https://www.caranddriver.com/news/a46343396/1978-saab-99-turbo-bring-a-trailer-auction/) | 79 | 75 | 78 | 68 | 71 | 82 | 68 | [Glazed cabin](#turbo-saloon-cabin) and [stepped alloys](#turbo-saloon-wheels). Refine side highlights, bonnet glare and bumper edges. |
| [classs](https://www.mecum.com/lots/1159851/1956-chevrolet-bel-air-custom/) | 79 | 72 | 76 | 67 | 75 | 77 | 67 | [Recut the arches](#classic-coupe-paint-and-wheel-arches) and [glazed the cabin](#classic-coupe-glazing). [Rebuilt rear lamps and bumper](#classic-coupe-tail). Refine boot seams, pillar corners and upholstery. |
| [muscleb](https://www.autoevolution.com/news/this-1972-chevy-nova-underwent-a-full-restoration-will-sneak-up-on-you-with-mystery-v8-223551.html) | 80 | 76 | 80 | 67 | 78 | 78 | 67 | [Fitted grille and lamps](#blue-coupe-optics). Recut the arches, fitted stamped wheels and separated enamel from chrome. Blend the old flare texture and check exhaust alignment. |
| [muscleh](https://www.mecum.com/lots/1159512/1977-pontiac-trans-am-se/) | 82 | 79 | 78 | 68 | 80 | 78 | 68 | [Rebuilt the scoop and reduced glass glare](#black-coupe-scoop). The panes remain opaque. Clean up the seal and pillars. |
| [truck2](https://classiccardb.com/ford/251140-1956-ford-f100-custom-cab-big-window-original-owner-ca-survivor-034-barn-find-034.html) | 79 | 78 | 78 | 68 | 76 | 84 | 68 | [Glazed cab, steel wheels and pressed tailgate](#short-wheelbase-pickup). Blend the tailgate finish and refine the grille. |

### Tripo aircraft

[Installed comparison](../verification/aviation-tripo.jpg) in the source game on Linux. Use the normal local launcher. Each fitted airframe replaces its entire stock exhibit independently. The procedural version remains available for absent assets. The existing fitted Mosquito stays in place. The other six aircraft retain their original displays.

| Source export | Reference for span × height × length in metres | Triangles |
| --- | --- | ---: |
| P-51 Mustang | [Tennessee Museum of Aviation](https://www.tnairmuseum.com/aircraft/north-american-p-51d-mustang/) 11.28 × 4.08 × 9.83 | 31,992 |
| Spitfire fighter plane | [Italian Air Force, Mk V](https://www.aeronautica.difesa.it/en/2023/05/26/spitfire-v-ix/) 11.23 × 3.02 × 9.12 | 31,998 |
| Vintage airplane | [Smithsonian DC-3](https://artsandculture.google.com/asset/douglas-dc-3/gAHR5B_oYMDm-w?hl=en) 28.96 × 5.16 × 19.66 from imperial dimensions | 31,982 |

The silver twin matches the DC-3 family in wing layout and cabin profile. [VH-AFA photographs](https://edcoatescollection.com/ac1/austa/VH-AFA.html) support that interpretation. The generated codes do not establish an individual airframe. The four-engine bomber, swept jet with rear stabilizers and second unconfirmed propeller fighter have no confirmed matches.

Converted local Tripo review meshes with meshoptimizer, protecting UV seams and extrema. Retained provenance and reduced textures to 2048 pixels. Corrected the Mustang tailwheel by 38 mm and pitched the DC-3 onto its tailwheel before fitting the outer wing span. All three pass Khronos validation with one generated-tangent warning each. Bob reports zero boundary edges but 272, 75 and 560 non-manifold edges respectively. The displays use separate walking outlines.

The pinned aviation museum scenario passed with stock, mixed and complete local assets. It checks fitted dimensions, three tyre contacts on each parked model, cable endpoints on the suspended mesh, exhibit separation and visitor routes. West wall clearance is 2.20 m and minimum suspended clearance is 5.58 m.

The picture uses software OpenGL. The timing check used the integrated Radeon on Linux with Compatibility at 960 × 760. A paused daylight scene alternated all three replacements against stock in matching moving views. After one warm-up pair, each median uses four 48-frame blocks per version with 16 settling frames per switch. Other GPU activity and large timing swings limit the comparison. Draw calls fell but GPU time increased in each view. Repeat under isolated load before drawing FPS conclusions.

| View | Draw calls | Wall ms/frame | GPU ms/frame |
| --- | ---: | ---: | ---: |
| Mustang | 1069.25 → 967.62 | 38.87 → 43.84 | 12.43 → 13.89 |
| Spitfire | 859.75 → 760.00 | 36.17 → 34.61 | 11.22 → 13.81 |
| DC-3 | 583.78 → 474.91 | 28.52 → 37.91 | 8.05 → 10.97 |

### Transport cabin and exhibit code

[Before and after](../verification/transport-cabin.jpg) from both sides and two oblique views. The [Australian National Aviation Museum aircraft](https://commons.wikimedia.org/wiki/File:ANAM_Ansett_DC-3_1a.jpg) and [archival photographs](https://edcoatescollection.com/ac1/austa/VH-AFA.html) guide window spacing and trim. HT-03 is a fictional exhibit code. The original model had conflicting registrations and distorted text. The new cabin has seven framed windows per side with a darker lower edge.

Starting from the fitted mesh at d55bb396, project the skin onto the longitudinal axis and height corrected by 0.19 times local Z. Window centres start at −4.35 m along Z with 1.004 m spacing. Bake the trim, lettering and glazing into the three existing 2048-pixel maps, including the normal and roughness response. This retains a single material and requires no runtime shader changes.

The model still has 31,982 triangles. Godot NG 28e967b39 on Linux returned identical vertices, normals, texture coordinates and indices. Khronos validation reported zero errors and one generated-tangent warning. The gallery capture produced eight identical frames on repeat after moving shutdown to the process frame. The museum scenario passed on both 28e967b39 and the pinned 26443087b build with the fitted fleet, including wheel contacts, exhibit separation, shadow transitions and walking routes. The provisional minimum rose from 62 to 65. The metallic finish still limits the rating.

#### Brushed wing panels

[Original at left and revised at right](../verification/transport-metal.jpg). The [Daisy side view](https://commons.wikimedia.org/wiki/File:Douglas_DC-3_Daisy.jpg) and [Söderhamn photographs](https://www.svt.se/nyheter/lokalt/gavleborg/deltog-i-invasionen-av-normandie-dc3an-daisy-flog-over-soderhamn) informed the silver finish and darker belly. The first metallic trial reflected too much yellow from the ground. The softer trial kept the belly legible but left white wing panels in sunlight. The final maps raise roughness on broad wing sheets, distinguish adjacent panels and keep the markings and windows separate from bare metal.

Compared three studio and five museum angles at 960 × 760 on Linux Radeon Compatibility, 84f437b4b. The proportion of pixels with all three channels at least 250 fell from 99.90% to 0% in the distant wing crop (5,391 to 145,421 exclusive) and from 74.68% to 24.54% in the close crop (190,570 to 515,655). The tail still catches strong highlights. Material rose provisionally from 65 to 67. Geometry and material bindings matched byte for byte and by declaration respectively. The file shrank from 3,621,416 to 3,484,356 bytes. Khronos validation retained one generated-tangent warning and zero errors. The museum scenario passed with the full fitted fleet on both 84f437b4b and 26443087b.

### Twin-engine exhibit

The [mounted aircraft](../test-reviews/aviation-walls.md#twin-engine-exhibit) retains the tapered wings, raised cockpit and twin nacelles visible in the [museum photograph](https://www.demobbed.org.uk/aircraft.php?type=781). The photograph shows a different finish. The colour estimate covers paint consistency and legibility of the markings. No exact livery match is claimed.

### Executive saloon

Card 72 keeps the shorter sedan first. The second local option has separate glazing, seats, dashboard, steering rim, two-tone paint and five-slot wheels. The [wheel design](https://cargym.com/products/20-mercedes-benz-maybach-5-holes-oem-complete-wheel-set) uses the [255/40 R20 option](https://www.kunzmann.de/produkt/20-inch-wheels-s-class-maybach-z223-dark-platinum-gloss-genuine-mercedes-benz%2C29487%2CBR223Maybach_04-09.pdf#page=3) on both axles. Hub centres are 1.825 m ahead and 1.571 m behind the origin. Track and seat positions are estimates.

The gallery test checks body dimensions, wheel travel and steering, both drivers and glazing. Fixed front and rear views showed separate indicator sides, paired driving and brake lights and rear-only reversing lights. Across six fixed views the final paint, wheel and bonnet changes retained at least 0.9996 silhouette IoU against the first fitted version. This measures stability, not photographic accuracy. The city preview uses Linux software rendering. No hardware frame-rate claim.

### Luxury vehicle prototypes

Initial private comparison before fitting either vehicle. The styling suggests the [V167 SUV](https://www.mercedes-benz.de/passengercars/services/manuals.html/gle-suv-2023-09-v167-mbux/fahrzeugdaten/fahrzeugmae) and [Z223 saloon](https://www.mercedes-benz-mena.com/ksa/en/services/manuals/s-class-saloon-2024-03-z223-mbux/vehicle-data/vehicle-dimensions/). Exact trims remain uncertain. Using steel suspension and non-hybrid reference figures respectively, the fitted lengths, widths across mirrors, heights and wheelbases are 4924 / 2157 / 1797 / 2995 mm and 5469 / 2109 / 1510 / 3396 mm. Measured axle spacing from 80 horizontal slices per tyre, rounded to millimetres. Scaling by length alone left the saloon axles about 46 mm too close.

| Candidate | Shape | Detail | Colour | Material | Likeness | Remaining issues |
|---|---:|---:|---:|---:|---:|---|
| SUV | 78 | 72 | 77 | 67 | 72 | Reflective opaque windows and baked wheels |
| Saloon | 74 | 65 | 69 | 61 | 70 | Bronze paint improved panel visibility from a material score of 44. Dark wheel faces and opaque glass remain. |

These provisional exterior ratings omit driving integration. Both still had badges at this stage. Reducing the SUV from 609,204 to 74,996 triangles and the saloon from 715,228 to 75,000 retained at least 0.9969 and 0.9988 silhouette overlap across five fixed views. The saloon material adjustment preserved all five silhouettes. Both GLBs passed validation with a generated tangent warning.

At 960 × 760 on Linux llvmpipe the median side-view frame time dropped from 86.39 to 24.94 ms for the SUV and 82.11 to 17.38 ms for the saloon before recolouring. Four sequential blocks per version used six warm-up frames and 18 timed frames each. Load varied. Repeat with the completed rigs in the city on hardware before drawing gameplay conclusions.

## Touring SUV

The second luxury SUV option keeps the first civilian choice and the two police choices intact. The optional exterior shares the existing host controls, collision shape and audio. Cut the four wells, fitted recessed liners and replaced the fixed wheels with independent split-spoke assemblies. The [V167 tyre table](https://www.kunzmann.de/produkt/amg-22-inch-forged-wheel-set-gle-v167-cross-spoke-genuine-mercedes-amg%2C35711%2CBR167_20-24.pdf#page=6) lists 275/45 R21 front and 315/40 R21 rear. These give rolling radii of 390.45 and 392.7 mm before tyre deflection. The offsets fit the arches and do not establish factory track widths.

The three-surface shell has 40,900 triangles excluding wheels and occupants. Separate glazing, seats, console and dashboard expose the host steering wheel. A slatted grille replaces the front emblem. Reworked the rear and side markings and fitted two matching fictional plates. Some panel transitions and the upper windscreen edge still need refinement.

Checked both drivers through the front and side glass, passenger headroom, palm contact through turns, the 33° steering sweep, cockpit radius restoration and parking. Direct front and rear captures separately exercise dipped beams, brake lights, reverse and each indicator. Triangle reduction excludes independent moving parts. No in-city performance claim.

## Grey sports sedan

The [grey finish reference](https://www.carpaints.co/uploads/detail/grigio-telesto-bmw-m5-g90) informed the smoother bonnet, roof and boot. The revised base colour, roughness, metallic and normal maps retain the edge transitions. Both plates read AHT 065, verified against both ends of the stock vehicle and the lettering generated by `tools/build_everyday.py`. The two plate frames share a single textured surface with 20 triangles. Both original primitives retained their attributes and indices. Bob still reports open boundaries and non-manifold edges on the body. The glTF validator reported zero errors and the existing tangent generation warning.

[Before, after and absolute pixel differences](../verification/slate-plates.jpg) show the isolated shell without the host wheels. Six locked 960 × 760 Linux Compatibility views included two oblique checks under alternate lighting. OpenCV silhouette overlap with the previous model was 99.976% or higher. In the front view the standard deviation of the greyscale residual against a 9 × 9 Gaussian blur (sigma 2) fell from 2.94 to 0.37 levels on the bonnet (x 366–587, y 432–497). This measures local surface noise, not likeness. The material score rises from 64 to 67. Opaque glass and uneven reflections still limit the result. The [replacement portrait](../../vehicle_bodies/slate.png) shows the assembled car on the street.

The grey sports sedan is the first fitted choice on card 72. The executive saloon is the second. The supplied grey model has a twin grille, slim lamps and four exhaust tips. The [M5 Saloon specifications](https://www.bmw.co.uk/en/all-models/m-models/m5-series/bmw-m5-saloon-technical-data.html/bmw-m5-saloon.bmw) provided the dimensions. Exact trim is uncertain. Track, 275 mm tyres and cross-spoke wheels are visual approximations. The cockpit, collision bounds, motion and save ID come from the original car.

Replaced the static wheels with working steering and rolling parts, lined the arches, removed badge graphics and garbled plate text, and separated the rear lamp zones. The first driver fit exposed hair above the roof and the next exposed shoes underneath. The revised fit uses a bent-leg pose. Tests check both drivers, including hand contact, boot height and clearance at three points across the head. All 30 local gallery choices passed the drive. The original and fitted sedan reached 2.789 m/s after one second and 8.333 m/s peak in gentle mode, 7.172 and 22.000 m/s otherwise.

The source had 4,936,416 triangles. The road shell has 48,000 plus 1,056 for liners. The GLB validator reported zero errors and one runtime tangent generation warning. OpenCV silhouette overlap with the 498,904-triangle fitted comparison ranged from 99.93% to 99.97% in eight fixed views. Two closer views and two lamp views showed the remaining bright windscreen reflections and a dark recess where the bonnet badge was. This measures shape retention only.

### Sports sedan rendering cost

Linux Godot NG 26443087b, Compatibility, 960 × 760, llvmpipe with five workers. Two runs reversed the order of the [32 measured blocks](../test-reviews/sports-sedan.csv). In each block four settling frames preceded 14 moving frames. The reduced version won all 16 adjacent comparisons. Rear view mean times fell from 147.58 to 51.82 ms and from 122.92 to 47.34 ms. Front view means fell from 147.77 to 59.62 ms and from 150.79 to 53.98 ms. Draw totals stayed at 352 and 378 respectively. The front view cropped the nose at the end of the motion in both versions. These isolated results cannot establish city FPS, hardware GPU speed or Windows performance.

## Classic red hatchback

Select the second body on card 69. The modern hatchback remains the default. Used the [period exterior](https://www.carandclassic.com/car/C1755779) and [factory ranges](https://www.volkswagen-newsroom.com/en/vehicle-data-golf-2-gti-profile-19503) for the four round lamps, black trim and proportions. The year and trim are uncertain. The 185 mm wide tyres and tracks are visual fits. The [measured dimensions](vehicle-dimensions.md#optional-road-bodies) include a 2,475 mm wheelbase. Cockpit view restores the original 2,780 mm span and 388 mm rolling radius.

The first fit put the alloy faces inside the arches and both drivers above the roof. The revised fit uses outward-facing alloys and a lower seated pose. Vertical rays at the hair centres gave 77 mm clearance for Axel and 126 mm for Alma. The gallery checked grip contact, boots, rolling radius, liners and tyre sweep through 33 degrees of steering each way. All 29 local choices passed and the stock everyday scenario reported zero failures. Gentle and regular modes matched the original acceleration after one second and peak speeds over six seconds.

The fitted dense shell had 562,712 triangles. The reduced version has 43,055 including the liners. Colour, surface and tangent normal maps use a new atlas. Validation reported no errors and a generated tangent warning. Eight fixed views, two close-ups and two lamp views showed 99.86–99.97% silhouette overlap between these versions. The bright windscreen, open side window and rough arch edges still limit the score. The overlap measures preservation during simplification only.

### Classic hatchback rendering cost

Repeated the [isolated coupe procedure](#isolated-rendering-cost) on Linux Godot NG 26443087b. The reduced model was faster in all 16 adjacent comparisons with the same draw totals per view. The [32 timed blocks](../test-reviews/classic-hatchback.csv) include some concurrent scenario load. These results cover the two local shells on llvmpipe only. City FPS, stock comparison, hardware GPU and Windows performance remain unmeasured.

| Linux llvmpipe mean ms/frame | Dense | Reduced |
|---|---:|---:|
| Rear quarter | 145.79 | 45.61 |
| Front quarter | 192.08 | 66.87 |
| Reverse order, rear quarter | 144.33 | 40.35 |
| Reverse order, front quarter | 179.43 | 62.57 |

## Yellow supercar

Compared the [manufacturer photos](https://www.lamborghini.com/en-en/history/aventador-svj) and [technical dimensions](vehicle-dimensions.md#optional-road-bodies) with the local body on card 45. The initial central exhaust group differed from the reference pair of high outlets. The trim level of the download is uncertain. Kept the generic name, host handling and stock cockpit. The first reduced exterior had 48,000 body triangles and 1,056 wheel liner triangles. Rebuilt the texture atlas and baked colour, surface and tangent normal maps. The validator reported zero errors and one warning about runtime tangent generation.

Godot NG 26443087b on Linux measured 1,226 mm front and 1,017 mm rear overhangs. Both stock and fitted versions reached 2.786 m/s at one second and 16.717 m/s peak in gentle mode, 7.165 and 42.988 m/s otherwise. All 28 local gallery choices passed. The supercar test checks the wing orientation, body dimensions and tyre clearance through 33 degrees of steering in each direction.

OpenCV alpha mask overlap against the fitted dense body ranged from 99.63% to 99.90% across eight fixed views. Two close-ups and two lamp views showed the softened bonnet patch, darker arch liners and separate lamp zones. The side glazing still catches excessive white highlights. Silhouette preservation does not measure likeness to the original car.

### Yellow supercar rendering cost

Used the [isolated coupe procedure](#isolated-rendering-cost) with identical host wheels and motion. The 49,056-triangle version took less time than the 501,194-triangle fitted baseline in all 16 adjacent comparisons with equal draw totals per view. The [32 timed blocks](../test-reviews/yellow-supercar.csv) cover software rendering on Linux only. Other test processes ran during parts of the samples. The measurements do not establish city, stock vehicle, hardware GPU or Windows performance.

| Linux llvmpipe mean ms/frame | Dense | Reduced |
|---|---:|---:|
| Rear quarter | 142.98 | 53.27 |
| Front quarter | 172.30 | 69.42 |
| Reverse order, rear quarter | 143.46 | 54.42 |
| Reverse order, front quarter | 177.30 | 74.64 |

## Winged track coupe

Use the [side profile](https://newsroom.porsche.com/dam/jcr%3A46a23375-e7ee-4507-a577-d9761b784d33/992%2520911%2520GT3%2520RS%2520Press%2520Kit%25201.pdf#page=1) for the red wheels, twin wing supports and side stripe. The [technical sheet](https://download.newsroom.porsche.com/dam/jcr%3A1d390f77-93c3-49c0-89c7-634f5f02b26a/S22_3515_en.pdf#page=3) gives 1,630 and 1,582 mm tracks. Card 13 defaults to the fitted coupe locally and retains the original option. Both share the original save ID, powertrain, steering, discs and ten-spoke rims. The cockpit restores the original pivots. The rear tyres retain the host width of about 314 mm versus 335 mm nominal.

The 788,472-triangle intermediate model had fixed wheels. Cutting the arches, simplifying the welded shell and rebaking colour, surface and tangent normal maps on a new UV atlas brought the body to 67,999 triangles plus 1,056 for the liners. The GLB validator gave zero errors and one warning for generated tangents. The front now faces −Z in vehicle space. An early reversed fit passed wheel placement alone, so the gallery test checks the high wing behind the cabin as well as the four wheel positions, cockpit restoration, liner coverage and steering sweep.

In Godot NG 26443087b on Linux, all 27 private choices drove from the gallery. The stock and fitted track coupe acceleration and speed tests agreed. Eight fixed views plus two light checks gave 99.90–99.98% silhouette overlap with the dense fitted version. OpenCV differences showed the revised stripe and small changes at the grille and wing. This measures shape preservation only. The opaque glass, dark bonnet patch and unfinished underside still limit quality.

### Isolated rendering cost

Compare the 552,179-triangle dense exterior and 69,055-triangle reduced exterior with the same host wheels, liners, light shader, camera positions and scripted motion. Hide the surrounding city geometry. Use Compatibility at 960 × 760, V-Sync off, fixed simulation at 60 Hz and fresh profiles. Each view alternates ABBA BAAB with four settling frames and 14 timed frames per block. Reverse the order in a second process. See the [32 blocks](../test-reviews/winged-coupe.csv).

| Linux llvmpipe mean ms/frame | Dense | Reduced |
|---|---:|---:|
| Rear quarter | 182.56 | 81.41 |
| Front quarter | 216.15 | 102.36 |
| Reverse order, rear quarter | 169.01 | 89.75 |
| Reverse order, front quarter | 191.02 | 96.86 |

The reduced version was faster in 16 of 16 adjacent pairs with equal draw totals per view. The hardware run stalled before measurement. These software results apply only to the fitted variants in isolation. Whole-city FPS, performance against the stock car and Windows performance remain unmeasured.

## Checks

The [dimension audit](vehicle-dimensions.md) covers 86 stock road vehicles, 28 fitted road bodies and 24 further assemblies. Seven classic exteriors share five cards. The silver sedan is an alternative on card 7. Card 18 keeps its converted pickup bed.

Run the following with the complete private set and the pinned Linux editor from the project root.

```sh
export HARBORTOWN_VEHICLE_BODIES="$(realpath ../Vehicle-body-reviews/Road)"
python3 tools/run_godot_scenario.py --timeout 220 -- godot-4.8 --headless --script res://tests/vehicle_gallery_drive.gd -- --local-bodies
```

Godot NG 26443087b on Linux tested selection, motion, steering, braking and reverse. In AMD Compatibility captures each road body showed changed red pixels on both rear sides when braking with a turn signal. This check cannot prove exact lamp alignment. Inspect day and night views as well. Front and rear estate views show readable ARASH lettering. Harvest delivery and hospital helicopter scenarios passed. The game rendered the new panels in the field and the police fuselage in flight.

Blender reimported reduced inputs and fitted GLBs. All fitted files contain finite vertices. Open boundaries and non-manifold edges remain, including cut wheel wells. Clean the baked badges, plates and distorted text, restore transparent cabins, check for intersections and review redistribution rights before considering public assets. No frame rate claim follows from these checks.

The ambulance helicopter retains its animated rotors, landing gear, beacon and lamps. The first local adaptation removed the tail lettering. See the [subsequent nose and tail review](#air-ambulance-nose).

### Air ambulance nose

A front view exposed the sky through the lower nose. The landing gear cut had removed part of the fairing. Restoring the entire cut brought back a distorted frame below the windscreen. The fitted repair reuses 76 source triangles, closes six remaining openings, removes coincident faces and separates intersecting edge connections. It preserves the visible mesh bounds. The installed exterior has 35,499 triangles and 24,141 vertex entries after compaction, tangent generation and meshoptimizer reordering. The glTF validator returned zero errors and zero warnings.

The [Swedish air ambulance photograph](https://www.kuriren.nu/nyheter/norrbotten/artikel/nya-ambulanshelikoptern-klarar-inte-sno-sjuktransport-i-norge-var-nara-krasch/l71wk5xl) guided the green roof, stripe, yellow tail and flag placement. H-05 is a fictional unit code. Removed distorted roof lettering. The cabin glass still has baked reflections.

Eight fixed Linux Radeon views included both sides of the tail and two alternate lighting angles. OpenCV found three enclosed background regions of 1,188, 148 and 4 pixels at the nose before repair and none afterward. Beyond local Z 3.22 m, the original had 82 single-face edges and 15 with more than two faces. All 3,546 measured edges now have two faces. The rest of the shell still has 805 boundary edges and 117 edges shared by more than two faces, including cuts around the moving assemblies.

The hospital scenario rejected the original local mesh. It passed with the revised shell and separately with the stock helicopter. The two landing lamp lenses clear the repair. Three circuits retained at least 15.54 m of vertical or lateral separation with local aircraft and 15.66 m with stock aircraft. Landing, liftoff, audio, pause, flight displays and refusal of boarding passed.

The city comparison swapped the two bodies on the same actor at four fixed poses. Godot NG 26443087b Compatibility on Linux Radeon ran at 960 × 760 in ABBA BAAB order with ten settling and 32 measured frames per block. Median block means in milliseconds were 18.78 to 18.83 on the pad, 7.25 to 6.81 on approach, 7.48 to 7.22 climbing and 16.55 to 14.81 facing the nose. These results vary by view and do not establish a general gameplay or Windows speed gain.

## Vintage tractor

The original 46/100 fit reused wide modern tyres and a rigid steering wheel. Four separate red wheels now roll at the fitted radii. The steering column and rim move with the driving position. Cockpit and winter modes restore the stock running gear. Recheck pedal travel and seat contact with both driver sizes.

Linux Radeon Compatibility, pinned editor, 960 × 760, paused city, 14 m camera range. Alternating old and revised bodies in ABBA BAAB order, each view had 15 settling frames and 101 measured frames per run. Values are medians of four run medians. These figures describe close views only.

| View | Original ms | Revised ms | Draw calls |
|---|---:|---:|---|
| Side | 6.268 | 5.733 | 168 → 140 |
| Front quarter | 5.789 | 5.667 | 277 → 249 |
| Rear quarter | 4.999 | 4.759 | 202 → 174 |

Two additional night views were checked alongside daytime comparisons and OpenCV difference images. The 18-body driving test, tractor grit and refuse collection scenarios passed. The first van light probe exposed missing native brake materials. The fitted vehicles now use brake and reverse signals even on hosts with painted lamps. Repeated rear captures showed red changes on both sides of both vans and the refuse truck.

### Vintage tractor wheels

The previous left and right rear shells had different openings on their inner faces. Pieces of the steering assembly also turned with the front tyres. The [Tamar Vintage reference](https://www.tamarvintagetractors.co.uk/product-page/massey-harris-22-2) guided the narrow front profile, recessed red wheel centres and rear tread. The private replacement uses ribbed fronts and 32 alternating traction bars per rear wheel. Six front and eight rear steel fasteners per hub share a material separate from the enamel and rubber. Recess shading follows the wheel profile. The solid centres are a design choice. Exact hub dimensions and original bolt patterns remain estimates.

The GLB contains 56,937 triangles, down from 56,951. The four wheels now use twelve material surfaces rather than four. The validator reported zero errors and one tangent generation warning on the unchanged body. Straight-on OpenCV masks measured the background visible inside 96% of the rolling radius. This included intentional gaps around the old centres. On the right rear inner face the background fraction fell from 29.04% to below 0.01%. The revised mesh bounds match the 0.604 m and 0.969 m rolling radii within 1 mm. The higher material score reflects the separate finishes. The earlier frame timings above predate this change.

The pinned Linux editor loaded the final GLB on the tractor. Eight matched views included both sides, a low view at 0.56 radians of steering and two rear views. Silhouette IoU against the previous fit ranged from 0.949 to 0.980. This checks the extent of the change, not photographic likeness. The 26-choice drive scenario checked the rolling pivots and cockpit restoration.

## Blue monster truck lighting

The fitted shell has a tailgate offset from the mesh centre and a grille offset in the opposite direction. Measured each side separately in orthographic views. The previous left indicator extended above the housing onto the blue bed and the reverse mask missed the white strip. One front headlamp was painted red. Both front lenses now use the same fluted glass finish with amber indicators underneath.

Godot NG 26443087b on Linux, Radeon OpenGL Compatibility at 960 × 760. Checked the fitted shell from the menu, cockpit return, front and rear signals, combined braking and left turn, right turn alone, both reverse strips and two oblique views under changed lighting. A second pickup retained the standard shader path. The local gallery scenario drove all 25 road bodies. The score reflects lamp integration only. The BIGFOOT family reference does not establish an exact year or lamp layout for this shell.

## Blue pickup wheel clearance

The [team specifications](https://bigfoot-4x4.myshopify.com/pages/bigfoot-19) give a 66-inch tyre diameter and 43-inch width. Those are the fitted tread dimensions to the nearest millimetre. The exact pickup variant remains unidentified. Before the [rim revision](#blue-pickup-rims), the [assembled envelope](vehicle-dimensions.md) exceeded this comparison truck by 544 mm in width including hub caps and 822 mm in height. The reference gives no wheelbase.

The steering tyres overlapped the old lower frame at full lock. The fitted shell now narrows below the bodywork. The axles follow the hubs, and the seat, wheel and footboard move with the cab. The cockpit restores the original assembly.

- Sampled both ramp lanes every half metre from 2 m before to 14 m beyond each ramp. The largest measured vertical offsets were −341 and +284 mm, with less than 96 mm longitudinal travel.
- A local geometry check compared every shell triangle with the swept rubber profile. For each separating axis it maximised the projected radius over wheel roll and front steering up to ±33°, allowing vertical travel from −360 to +300 mm and ±100 mm longitudinally. Every triangle cleared all four tyre envelopes by at least 35 mm. This covers the measured range and excludes rims and suspension links.
- Reviewed matching side, turned front, straight front and night rear views with Linux OpenGL software rendering. No frame rate inference. Godot NG 26443087b passed the stock monster course and the fitted run with the local body directory configured and `-- --local-pickup` after the script. Both runs checked driver contact, suspension, jumps, race progress and save reload. The local gallery drive passed all 25 bodies.

## Hidden body movement

With a local exterior selected, the original geometry still used transform notifications despite its zero layer mask. Skip these notifications only on suppressed geometry. Keep steering, wheels and exposed parts live. When the original body is needed again, restore its notification state and send its current transform before restoring the render layers. This also covers a parked vehicle switching to the cockpit without another movement.

Measured with Godot NG 26443087b on AMD Linux, OpenGL Compatibility under Xvfb and llvmpipe at 960 × 760. The ordinary headless run was paced at 6.9 ms and excluded. For the movement comparison, disable viewport 3D drawing, freeze game logic and use a fixed simulation step of 1/60 s. Toggle notifications on the same stock geometry in ABBA BAAB order. After 12 warmup frames per block, sample 120 frames with yaw increasing by 0.004 radians and position changing by (0.01, 0, −0.045) metres per frame. Reverse both orders in run two. Entries are median block times in microseconds per frame, enabled → suppressed.

| Exterior | Suppressed parts | CPUs 0–7,16–23 | CPUs 8–15,24–31 |
|---|---:|---:|---:|
| Yellow truck | 1090 | 2579 → 1991 | 10075 → 7500 |
| Blue pickup | 196 | 2008 → 1817 | 5234 → 4585 |
| Estate | 453 | 2257 → 1842 | 10179 → 7748 |
| SUV | 242 | 1991 → 1826 | 5636 → 5661 |

The second CPU group had high timing variance. SUV results were mixed. This isolates movement and engine overhead. City FPS, Radeon rendering speed and Windows performance remain unmeasured.

Before the separate light change, displaced each vehicle by (19, 5, 21) metres with yaw 1.1 radians, switched to the fitted shell, returned it to the original pose and stopped. Captured both the shell and the restored host from the same external camera. All eight RGB pairs matched exactly with notifications on versus suppressed. The local gallery test checks the layer and notification state through both switches on all 25 exteriors.

## Blue pickup dipped beams

The stock spotlights illuminated the road while the fitted lenses stayed dark. The fitted glass now follows the daylight value and high beam group, with a bright centre and ribbed edges. The isolated front camera at 960 × 760 compared the same pose with lens emission disabled and enabled. Daylight RGB matched exactly. At night the amber indicator remained separate. In two 18 × 40 pixel windows centred at (323,324) and (595,324), the fraction of pixels with all three channels at least 254 fell from 97.5% in the first uniform-looking trial to 27.3% on dipped beams. High beams reached 48.8%. These are display values. They do not measure beam intensity on the road.

The fitted monster course checks daylight, dusk, night, high beams and return to daylight. Both the course and 25-body gallery drive passed. The distorted grille, hub width and roof height still limit the provisional rating.

## Front lighting on the local fleet

The blue pickup was the only fitted exterior whose glass followed the dipped and high beams. The other 24 now use individual lens centres and radii on the existing shader. The two four-lamp cars have a second pair. The green tractor uses its bonnet projectors and separate indicators on the cab arms. The vintage tractor shares a lamp between white and amber. The red grand tourer uses the lower front clusters while its pop-up covers remain closed.

Used the private fitted models as placement references. Rendered unshaded front elevations and a depth pass at an 800 × 600 crop in body coordinates, then compared the paint, bezels and lamp depth on both sides. The vehicle-family references above still apply. The offsets describe the fitted meshes, without implying factory photometry or an exact trim match.

With Godot NG 26443087b on Linux software OpenGL, compared 960 × 760 front frames with lens emission off, dipped beams, left turn and right turn. The camera and scene lighting were fixed within each set. Counted connected areas above 25 pixels with all three channels rising by more than 32 for dipped beams, or red minus blue increasing by more than 55 for amber. Also inspected the front at an angle with high beams and the opposite signal to the contact sheet. This checks light placement only. The existing road projectors and vehicle physics are unchanged.

Across the final 100 straight-on frames, 23 bodies showed two white regions and two showed four. Every body produced a single amber region per direction. The initial sedan trial passed the counts while illuminating the lower parking lamps. After moving the white mask to the upper wings, the main lens centres were 114 pixels above the indicators. The 25 angled checks confirmed the revised round lights and the separate amber positions on the trucks. The local gallery drive verified dusk, high beam and return to daylight on all 25. The fitted pickup passed the course and save reload.

Provisional integration changes reflect visible signals and working low and high beams. The yellow truck rises from 50 to 53, the US pumper from 52 to 55 and the ladder truck from 53 to 55. The yellow truck still takes fire missions, the pumper lettering is distorted and the ladder remains fixed. No frame rate measurement was made for this shader change.

## Rear lighting on the local fleet

Mapped three independent regions for each of 24 rear assemblies using unshaded 800 × 600 elevations and a depth pass of each private model. Kept the blue pickup's existing vertical lens pattern. The previous common subdivision put light on the parcel van doors, across the yellow truck bumper and over a ladder rail. The US pumper now uses separate stacked lenses. The ladder truck, vintage tractor and refuse truck use shader housings on existing surfaces. The refuse lift hid the reversing lamps, so both clusters now sit on the header. These placements use the fitted body geometry and are provisional where there is no corresponding painted lens.

Godot NG 26443087b on Linux, OpenGL Compatibility under Xvfb with llvmpipe at 960 × 760. For each of 25 vehicles, repeated the same straight rear night camera before and after the edit. Captured running lights, then braking and reversing together with a steady left or right indicator. In the final images all 25 showed red and white regions in both halves. Switching directions increased green by over 55 on a red channel above 200 only in the selected half. The refuse truck went from zero detected white pixels on either side to 414 per side using RGB above 220 and blue gain above 45. Also checked 25 views using the snapped driving camera. Small lenses are harder to distinguish at that distance. These checks cover light placement at rest, without a moving camera or a raised bin in the foreground.

The local gallery test checks that the three regions fit and stay separate through body changes. The fitted pickup course and refuse collection route passed, including save recovery. Provisional integration scores reflect better signal placement. The ladder truck and refuse truck remain limited by their materials. No performance gain was measured for this change.

## Rally coupe rear panel

The [rear view of BC-S1-01](https://www.classic-racecars-sales-events.com/classic-race-sport-cars-sales/audi-sport-quattro-s1-e2/) and [1985 works car photographs](https://supercarnostalgia.com/blog/one-to-buy-epic-1985-audi-quattro-sport-s1-e2) give a closer comparison for the short, winged car than the road coupe. The rear wing, panel above the paired openings and outboard lamps guided placement. HRB 085 and the chequered 27 graphic are original game artwork for road ID 27. The number identifies the card, without claiming a particular race entry.

The local shell uses a mipmapped 800 × 350 panel on the existing rear material and separate amber, red and clear lens bands within each dark housing. Geometry, collision, lamp switching and the original local files are unchanged. Score estimates for detail and materials reflect clearer plate strokes and visible lens divisions with the lamps off. Side lettering, the top wing edge and opaque windows still limit quality.

Godot NG 26443087b on Linux, Xvfb, llvmpipe Compatibility, 960 × 760. Compared the original and revised materials on the same fitted shell under seven fixed cameras. The rear night view includes lights off, brakes, reversing with left indicator and right indicator alone. For each active state, threshold the largest positive RGB change from the corresponding unlit image above 80. All three masks had intersection over union 1.0 against the original active regions. This checks lamp placement, without measuring similarity to a photograph.

OpenCV differences exposed colour spilling onto the front of the wing. Restricting the projection by depth and rear-facing normals reduced the front-quarter count of pixels with any channel changing by more than 10 from 578 to zero. The side view fell from 589 to 67, including the visible corners of the lights. The plate background has small edge irregularities where the wing supports curve. All ten before and after pairs retained their draw counts. The extra texture and shader work were not timed. The gallery drive passed all 25 fitted road bodies, including the panel assignment and lens containment checks.

## Classic coupe paint and wheel arches

Use the [Hot Rod side profile](https://www.hotrod.com/features/americas-favorite-the-classic-55-57-chevy-july-1979-982-1142-92-1) and [RM Sotheby's yellow coupe](https://rmsothebys.com/auctions/af10/lots/r821-1956-chevrolet-bel-air/) for trim placement and the two-tone finish. These photographs do not establish an exact paint match. The [factory drawing](https://over-drive-magazine.com/wp-content/uploads/2023/05/1956-Chevrolet-Factory-Specifications-1-54.pdf#page=6) lists 60.7 inches for the unloaded roof. The symbol following the 7 refers to the convertible footnote. Correcting both tracks from 1,582 mm to 1,473.2 mm front and 1,496.1 mm rear brings the wheels inside the body. The assembled car now measures 5,017 × 1,872 × 1,542 mm with a 2,921 mm wheelbase.

The private replacement GLB has trimmed openings, recessed liners and rounded trim using the existing atlas. Rebuilding the mesh removed unused vertices. Triangle count rose from 48,844 to 50,561. Blender 5.3.1 validated the import without repairs. The shell still has open edges. In side projection, test triangles reaching beyond 650 mm from the centreline against each 350 mm tyre radius. The worst overlap was 10.2 mm front and 36.9 mm rear. Minimum clearances are now 28.1 mm front and 22.0 mm rear with wheels straight.

Godot NG 26443087b on Linux, Compatibility renderer at 960 × 760. The finish uses the colour and metallic textures to distinguish the windscreen, side trim and enamel. In the fixed sunlit side view, pixels with all three channels at least 250 fell from 96.1% to 4.6% on the roof (x 330–495, y 286–296) and from 91.5% to 10.4% on the rear fin (x 233–336, y 360–390). This measures washed-out highlights only. All 25 local exteriors passed the driving scenario, including the new track and finish checks. The shader comparison kept the same draw counts within each view. Scene counts varied between runs. No frame rate claim.

### Classic coupe steering clearance

At 32° the front wheels cleared the private shell. At 33° the tyres reached 2.9 mm into the liners. Recessing the front backing panels by 31 mm kept the arches, steering limits, wheel positions and triangle count unchanged. Blender triangle intersections on the assembled Godot meshes dropped from 21–25 pairs per wheel at either lock to zero. Checked both sides at −33°, 0° and +33° in the game.

Run `tests/vehicle_gallery_drive.gd` with `--local-bodies` and the revised private GLB. The test bounds the spinning wheels at all steering angles through ±33° using maximum lateral reach and distance from the hub. Each shell triangle must clear that envelope by 5 mm along at least one tested axis. A failure flags a possible collision for mesh inspection. The previous shell failed on triangle 50273. The revised shell passed with all 25 fitted road vehicles.

## Roadside assistance warning panels

The [Stockholm service photograph from Trafikverket](https://www.trafikverket.se/om-oss/nyheter/lansnyheter/stockholm/20262/2026-05/vagassistans---vagens-hjaltar-i-30-ar/) shows a fluorescent yellow cab, red and blue blocks, a dark windscreen and warning lights. It depicts another chassis. Keep the existing amber response colour and use original spanner graphics and rear chevrons. The image provides a visual reference only.

On the private redx9 body, the old front flash covered the yellow paint above the lights. The rear header had no working warning lamps. Project the two ends of the vehicle separately onto the existing material using a mipmapped SVG. The 560-unit drawing uses a scale of 190 units per metre about the shell centre. The cab faces the opposite direction to the rear, so reverse its horizontal mapping. The rear header occupies the lower part of the drawing with a vertical offset of 350. Keep the service compartment and lower brake and direction lamps clear.

Remaining issues include distorted markings on the ladder side, a rough roof attachment and the fire appliance equipment and missions inherited from card 2. The exact dimensions remain unconfirmed.

Godot NG 26443087b on Linux Compatibility, software OpenGL, 960 × 760. The original front flashes were centred 24 pixels above the new lenses on the orthographic drawing. With a difference threshold of 12 on any RGB channel, all changed pixels in the final orthographic flash pairs were inside the four light apertures. The in-game night views showed 2,124 changed pixels at the front and 2,327 at the rear in steady mode. For each end, the alternating masks had zero overlap and their union matched the steady mask exactly. Paired draw counts stayed equal. No FPS claim.

Both side views and the front and rear obliques were inspected with the vehicle assembled. A wall obscured the initial side view. The repeat used identical near clipping for both versions, clear of the truck. Check rear wheel clearance separately. All 25 local menu selections passed vehicle_gallery_drive, including the roadside warning phase, calm mode and steady mode checks.

## Truck wheel clearance

Use the [Sala Brand BAS 4](https://salabrand.se/slackraddningsbil-typ-bas-4-levererad-till-ornskoldsviks-raddningstjanst/) and [Los Angeles Engine 27](https://5280fire.com/home/other-states-fire-apparatus-stations/california/los-angeles-fire-department/los-angeles-station-27/) to compare the painted and bright arch edges. The [Trafikverket roadside truck](https://www.trafikverket.se/om-oss/nyheter/lansnyheter/stockholm/20262/2026-05/vagassistans---vagens-hjaltar-i-30-ar/) shows the yellow cab and dark front wheel opening. These photographs establish appearance only. All three still use the same 4865 mm game wheelbase.

The rear lockers cut through the rims. Move the rear openings back by 410 mm on fire, 420 mm on redg9 and 360 mm on redx9. Move the front openings forward by 86, 110 and 86 mm respectively. Carry the locker seams with the arch to prevent the slant seen in the first pass. Add charcoal liners using the existing material. The side panels still show texture distortion and the materials limit the scores.

On Linux with Godot NG 26443087b, compare both sides at fixed camera positions. Blender triangle overlap counts summed across straight rear wheels and front wheels at −33°, 0° and +33° fell from 1683, 2073 and 1616 to zero respectively. Six OpenCV silhouette comparisons per body gave 0.964–1.000 overlap against the previous mesh. This measures the extent of the edits, without scoring photographic likeness.

The local gallery test now checks at least 5 mm of separation around all four truck wheels throughout rolling and steering. The original fire body failed on triangle 2902. All 25 revised-set driving cases passed. The private meshes remain outside exported builds.

## Red coupe paint

The red side view in the [Autoweek gallery](https://www.autoweek.com/car-life/g2149886/gallery-legendary-bmw-e30-m3/) shows the continuous body colour across the door and rear wing. The local e30 had pale pink doors and a nearly white bonnet in daylight. Reworked the base colour and packed roughness and metallic texture offline, protecting the lamps and plate areas. The second pass extended the roof mask and reduced saturation in shadow. No new runtime shader work. The GLB grew from 4,757,432 to 5,004,244 bytes. Normal map, vertices, UVs and indices matched byte for byte.

Compared five daylight views and two additional evening angles with fixed cameras in Linux Godot NG 26443087b Compatibility. Median HSV saturation in the same sunlit door patch rose from 40% to 87.5% and on the bonnet from 7.8% to 52.9%. These are diagnostic readings, not a calibrated reference match. The rear bumper still has uneven highlights and a pole partly obscures one evening view.

Blender validated the delivered mesh. All 25 local driving cases passed. Regenerated the 256 × 105 menu image with the fitted wheels and verified switching away and back on card 6. The provisional score moves from 55 to 59, limited by detail.

## Ladder truck rescue

The [Kalmar truck](https://salabrand.se/leverans-av-stegbil-typ-magirus-m32l-as-till-raddningstjanst-sydost-kalmar/) informed the side markings and the [Schlaubetal delivery](https://www.magirusgroup.com/de/en/serving-heroes/deliveries/detail/delivery/m32l-as-for-brandenburg-schlaubetal-08-2023/) informed the deck and equipment compartments. The private body now has four ribbed shutters with grab bars, steps, deck panels, marker inserts and roof ribs. Removed mirrored lettering from the cab. The aluminium uses a separate vertex-coloured surface so the lamp shader stays on the paint. This adds 3,576 triangles to the original 22,812. The GLB validator reported zero errors and one generated tangent space warning.

Eight fixed-camera Linux comparisons with the ladder mounted showed silhouette overlap of 97.9–100% against the previous body. This measures shape preservation only. The new hardware improves detail and the material score rises from 60 to 68. The roof edge remains square and parts of the original rear chequer pattern are warped. Updated card 36 and drove all 26 local choices. The rescue scenario passed with both stock and local bodies, including deployment, stowing and replay. No frame rate claim for the new mesh.

The [Magirus three-axle reference](https://interschutz.magirusgroup.com/en/products/m42l-as-sc) shows the rescue cage above the cab, open metal truss, rear turntable and tandem axle layout. Use it for proportions and materials. The game version is shorter and has a crew cab.

At the café the helper appeared above an invisible basket. The imported shell had a fixed ladder and hid the moving parts. Removing the whole shell during the rescue changed the cab and markings. The revised private mesh named `Aerial chassis` keeps the cab, closes the roof and deck, and uses the host's moving metal rails, basket, lift, cradle and turntable throughout. Its lamp masks retain the original coordinate frame. Older shells still switch to the working stock truck while deployed.

The front arches moved forward 153 mm. The middle and rear openings moved back 186 and 67 mm respectively. Blender triangle intersections against the fitted wheels fell from 1,245 to zero across both front wheels at −33°, 0° and +33° and four straight rear wheels on level ground. The gallery checks a 5 mm margin around each rolling envelope. Uneven ground and suspension extremes remain unmeasured.

Godot NG 26443087b on Linux passed the stock, legacy and revised rescue scenarios and all 25 fitted road drives. Run `tests/pancake_rescue.gd` with `-- --local-bodies` and the local body directory configured to require the articulated version. Fixed-camera captures confirmed the helper stands in the basket and the same cab remains after stowing. Card 36 restored the new 256 × 139 picture after cycling. The private shell shrank from 53,534 to 22,812 triangles, but the assembly now shows 174 additional host pieces. Frame cost has not been measured.

## Combine side covers

The [CLAAS photographs](https://www.claas.com/en-gb/agricultural-machinery/combine-harvesters/trion-600) and [brochure cover](https://cdn.claas.com/app/2021/trion/download/trion-600_no-no.pdf#page=1) show a pale forward cover and green pressed body above the red wheels. Use them as family references. The game combines a custom header, cab and tank. The vent spacing and catches are interpretations.

The cropped input had torn edges, fragments below the chassis and distorted text. In Blender, sample the lower lip on both sides at nine stations and rebuild the returns around the host arches. Share the existing enamel, grain and normal map. Restore the original pale cover, seam and latch. Keep the hatch hidden for earlier exports that already contain one. The local review folder `Tripo-20261231/combine-covers` preserves the old GLB, builder, diagnostic scripts and both passes. The models stay outside Git.

The first export lost the dark recess finish. The second used explicit material inputs and simpler bevels. Bob reported closed surfaces with no boundary or non-manifold edges. The local GLB fell from 6794 to 3544 triangles and 5215252 to 128232 bytes. The restored host pieces add 368 triangles. Surface count increased, so these reductions alone establish no frame rate gain.

Godot NG 26443087b on Linux, Compatibility with llvmpipe at 960 × 760. Fixed orthographic size 8, five inspection angles and two reserved obliques with changed lighting. OpenCV compared alpha above 127 against the stock silhouette, a check for hanging fragments and lost coverage. Side overlap rose from 0.97884 and 0.97978 to 1.0. Across seven views at most five silhouette pixels per view differed from stock. This does not measure agreement with photographs. All seven integrated renders matched the final candidate exactly. Two additional views at the farm showed the vents, service door and folded discharge pipe. Provisional score 56 → 68. The tank outline and rear undercarriage still look simplified.

The harvest scenario passed with the rebuilt panels, archived input and stock body. It covered boarding, forward and reverse travel, harvesting and delivery. The local gallery scenario also drove all 25 road variants.

## Blue pickup paint

The [team photograph](https://cdn.shopify.com/s/files/1/0022/6469/4854/files/bf19-2025.jpg?v=1739997677) shows a gold grille, a continuous waist stripe and gold wheels. The [team dimensions](https://bigfoot-4x4.myshopify.com/pages/bigfoot-19) describe a different build. The local truck retains its own cab, twin intakes and light bar. The 822 mm height difference and the sparse chassis still limit likeness.

Earlier badge removal left rectangular patches over the bed sides, doors and rear lamps. Rebuilt those regions using body coordinates across UV seams. Added diagonal door bands, a grille grid, a tailgate recess and a bumper strip. The ring and recessed wheel dish now share gold paint. The wheel change is in source. The body maps and new menu picture are private local files on card 17. The provisional score rose from 61 to 65. The grille and bumper still rely on texture detail.

Godot NG 26443087b on Linux Compatibility, llvmpipe at 960 × 760. OpenCV found identical alpha masks across eight fixed views. The first pass painted across the grille. After correcting that and removing residual red areas, three additional dusk views showed the front beams, brake lamps, reverse strips and turn signal. No geometry, UV or index changes in the shell. The validator reported zero errors and the same runtime tangent warning. Stock and local monster courses passed both jumps, twelve checkpoints, the prize and save reload. The local gallery passed all 30 drives.

The colour atlas stays at 2048². The surface and normal maps now use 1024², reducing the file from 17,365,704 to 10,410,476 bytes. With two warmups per order and [eight measured loads per version per order](../test-reviews/blue-pickup-load.csv), median headless shell load time fell from 133.92 to 75.87 ms and from 137.13 to 78.44 ms. These timings exclude fitting, rendering and the rest of vehicle selection. Gameplay FPS and Windows performance remain unmeasured.

## Blue pickup rims

Compare the [team dimensions](https://bigfoot-4x4.myshopify.com/pages/bigfoot-19) and [blue truck gallery](https://monstertruck.fandom.com/wiki/Bigfoot_19). The game truck has a different cab and paint scheme. The team lists a 25 inch rim and 43 inch wide tyre. Choosing the corresponding 635 mm bead seat and moving each wheel inward by 135.4 mm brings the outside width from 4125 to 3581 mm. The single shared mesh includes a recessed disc, eight studs, red retaining ring and sixteen ring bolts. Their pattern is an interpretation. The cab still exceeds the reference height by 822 mm. Provisional score 57 → 61.

A first trial left the rubber caps over the new rims. Opening the outer cap exposed the centre but initially dropped the separate tread surface. Preserve every additional surface and the native levels of detail. Bob checked Godot's runtime triangles. Each sampled face assembly has 2784 triangles and no boundary or non-manifold edges. The tyre has 48 intentional boundary edges at the rim. The cockpit restores all twelve original pieces per wheel and the closed tyre.

At rest there were no shell intersections in Blender across 23 front steering positions from −33° to +33° and four roll angles per wheel. Allowing suspension movement exposed five left rear shell triangles without proven clearance. Raised the lower frame transition by 130 mm. For each triangle, test separating directions against the full wheel profile including the rim, rounded outward to 0.1 mm. Maximise the projection over continuous wheel roll and front steering. Allow −360 to +300 mm vertical and ±100 mm longitudinal movement. The smallest certified gap was 45.6 mm at the left rear. This covers the measured jump range and excludes suspension link clearances.

Godot NG 26443087b on Linux. Reviewed five fixed views and two night views with OpenCV difference maps at 960 × 760 on llvmpipe. Recaptured the private menu card on Radeon. Both stock and local course tests passed, including two jumps, twelve checkpoints, prize and save reload. The local run also checked the camera round trip. Stock tread, cushion party and all 25 local gallery drives passed.

### Wheel rendering cost

Held the revised track and frame fixed while switching between the twelve original fittings per wheel with closed tyres and the shared rim with open tyres. Used the integrated Radeon, Linux OpenGL Compatibility, 960 × 760, Weston and Xwayland, VSync off and a fixed 60 Hz simulation step. Seed 74, frozen city, camera field of view 46°, far plane 30 m. Rotate the wheels by 0.04 radians per frame and steer the front pair through a sine cycle of amplitude 0.57 radians. In each view use four ABBA BAAB cycles, then repeat in a fresh process with reversed order. Each block has 12 warmup and 48 measured frames. All four corresponding capture pairs matched across runs.

| View | Draws per frame | FPS forward order | FPS reverse order |
|---|---:|---:|---:|
| Front quarter | 500 → 412 | 196.64 → 197.73 | 197.22 → 198.80 |
| Side | 572 → 484 | 141.65 → 141.75 | 133.77 → 134.33 |

Over 6144 measured frames the pooled rate was 162.00 → 162.69 FPS. Resampling paired eight-block cycles within each view and order 10000 times with NumPy default_rng seed 744 gives a middle 95% change range of −0.23% to +0.96%. The draw reduction is consistent. No reliable FPS increase established. The scripts, timing logs, geometry, comparisons and menu card remain in the private review folder `Tripo-20261231/blue-rims`.

## Coupe footwells

The [1972 Nova interior](https://journal.classiccars.com/2025/07/31/pick-of-the-day-1972-chevrolet-nova-ss-3/) and [1977 Trans Am gallery](https://sandboxmotors.com/stock/details/1977-pontiac-firebird-trans-am-y82/1047) provide visual references for wheel placement relative to the front seats. The fit uses game geometry. Neither photo provides calibrated seat measurements.

Lowering the entire driver to clear the roof put the boots below road level. Both local exteriors now use bent knees, higher hips and a closer wheel. The exterior driver rig is scaled to 67% for muscleb and 61% for muscleh, with a further factor of 0.94 for Alma. This remains a visual compromise. Check torso proportions again when revising the cabins.

Compared seven fixed Linux views per body with OpenCV differences. The boots disappeared from beneath both sills. The local gallery test checks both drivers' boot and hair bounds and requires each palm to be within 5 mm of its grip at startup. All 25 local road variants passed the driving scenario. Integration rose from 64 to 72 for both. Materials still set the overall scores.

## Blue coupe wheels

Used the [factory dimensions and track options on page 14](https://news.chevrolet.com/content/dam/company/no_search/heritage-archive-docs/vehicle-information-kits/chevrolet/1972-Chevrolet-Nova.pdf#page=14) and the [six-hole wheel photograph](https://digital.allchevyperformance.com/assets/2024/06/acp-aug2024-rolling-stock-img-11.jpg) in the [steel wheel guide](https://digital.allchevyperformance.com/issue/august-2024hf/history-and-guide-to-chevy-steel-wheels/). Selected the 14 × 6 option for muscleb. Original trim is uncertain. Front and rear tracks changed from 1359.6 mm to 1506.2 and 1498.6 mm respectively. The 352 mm rolling radius and 2819 mm wheelbase remain unchanged.

The private shell has recessed liners and rounded lips. Use the revised shell and menu image together. The original download has uneven openings that cut through the tyres. The shared mesh uses bevelled dark discs to suggest stamped openings. The driven exterior uses a blue paint mask to separate enamel from plated metal. Cockpit view restores the host wheels.

On Linux with Godot NG 26443087b the exported runtime triangles cleared the rolling wheel envelopes by at least 25.0 mm at the front through ±33 degrees and 19.3 mm at the rear. The local driving test checks the four hubs, clearance, material selection and cockpit round trip. Seven fixed OpenCV comparisons showed the repaired front opening and unchanged draw counts. Each wheel now has 1934 triangles, up from 1196. No FPS gain established.

The provisional score rose from 57 to 65. The main remaining material issues are a shadow from the old opening in the front wing texture and blown highlights on the bonnet. The shell still has open boundaries and non-manifold edges.

## Black coupe wheels

The [1977 factory brochure](https://xr793.com/wp-content/uploads/2019/05/1977-Pontiac-Firebird.pdf#page=7) gives front and rear tracks of 61.2 and 60.3 inches for the Trans Am. Page 2 shows the black and gold finish. Use the [15 × 7 wheel photograph](https://www.finishlinewheels.com/products/pontiac-trans-am-15x7-oem-alloy-rim-1977-1979-a-1118-lg07-ma) for the machined lattice over recessed gold faces. Trim choice is an interpretation.

The fitted muscleh tracks changed from 1370.0 mm to 1554.5 mm front and 1531.6 mm rear. Recut the four arches and fit curved mouldings and recessed liners on the private shell. The assembled dimensions remain 4999 × 1854 × 1260 mm with a 2746 mm wheelbase. The rolling radius remains 352 mm. Projecting the exported Godot triangles against the swept wheel profiles gave lower bounds of 24.4 mm front through ±33 degrees and 19.4 mm rear. The driving scenario checks the four hubs, wheel clearance, paint and cockpit mesh restoration.

Seven fixed 960 × 760 Linux Compatibility views with Godot NG 26443087b had identical draw counts before and after. Each wheel now uses 2100 triangles. No FPS gain established. With a 46° vertical field of view, camera at (−4, 1.95, −5) looking at (0, 0.68, 0) in vehicle coordinates, the bonnet sample at (230, 377) of size 110 × 36 dropped from 3009 to 1204 pixels with all three RGB channels above 240. The two dusk angles retained visible gold wheels.

Provisional score 58 → 64. Sun glare still obscures the scoop and glass. The lower doors have uneven colour and the shell still has open boundaries and non-manifold edges. The local menu image and fitted GLB stay outside Git.

## Black coupe scoop

Page 2 of the [1977 factory brochure](https://xr793.com/wp-content/uploads/2019/05/1977-Pontiac-Firebird.pdf#page=2) shows the dark raised housing against the bonnet. The [period parts discussion](https://forums.maxperformanceinc.com/forums/printthread.php?t=457594) describes two profiles. I chose the taller version and used the reported 1½ inch rear recess as a guide. The centre section from lip to sill spans 49 source millimetres, or 38.2 mm after vertical scaling. The remaining contours are estimates.

Export both parts with `bob eval --scene --out scoop.stl tools/black_coupe_scoop.pipe` using Bob 1.3.1. The fitted shell lowers 164 vertices beneath the new housing. The loft and seal add 386 triangles, bringing the exterior to 50,483. Both use the existing atlas. All three embedded textures, materials and original triangle indices matched the previous file. Khronos validation reported zero errors and the existing tangent generation warning.

The scan assigned metallic highlights to sky reflections on both panes. Reduce that response only on the black coupe and convert the glass tint for Compatibility. The first attempt made the night view too dark. The final pass also treats the rear pane. The opaque glass still obscures the driver from the front. The seal needs a smoother transition into the bonnet, and reflections remain uneven at the pillars. The provisional material score rises from 64 to 68 and still limits the overall score.

![Original, revised and OpenCV difference heatmap in seven views](../verification/black-coupe-scoop.jpg)

Godot NG 26443087b on Linux with llvmpipe Compatibility, 960 × 760, perspective 46°. Hold the camera and lighting fixed within each pair. The last two rows use night lighting. Pixel differences include minor changes in the wheel shadows. For the windscreen, count grayscale values at or above 245 in the original frames using OpenCV.

| View | Left, top | Width × height | Bright pixels before → after | Median before → after |
| --- | --- | --- | --- | --- |
| Front | 432, 301 | 96 × 39 | 1263 → 0 | 242 → 113 |
| Three-quarter | 445, 312 | 80 × 40 | 2216 → 0 | 255 → 163 |

The assembled envelope remained 4999 × 1854 × 1260 mm with a 2746 mm wheelbase. Draw counts matched in every pair. In image order they were 266, 387, 446, 383, 199, 218 and 208. This checks submission counts only. There is no FPS claim.

## Rally coupe side panels

Compared the [right-facing short rally car](https://commons.wikimedia.org/wiki/File:W-Roehrl_(7).jpg) and the [opposite side at the Ignition Festival](https://commons.wikimedia.org/wiki/File:1985_Audi_Sport_Quattro_S1_E2.jpg). Both have a warm yellow belt, a competition number towards the front of the door, a graphic behind it and a dark inlet ahead of the rear arch. The harbour pennant, chequers and 27 are original game graphics. The references illustrate different entries.

Extended the rear texture to 800 × 512 with a side elevation below the original panel. Reverse only the number field across the car so both doors read 27. The side glass has a separate tint and roughness response. The first attempt cut across the narrowing cabin. The second follows the sill, pillars and roof. The panes remain opaque. The inlet is painted. The local menu thumbnail uses the fitted exterior.

### Linux visual checks

Godot NG 26443087b, Compatibility, AMD Raphael at 960 × 760, seed 74. Compare the same fitted shell on card 27 before and after the change. Centre two orthographic cameras on the shell bounds from ±6 m along X with 3.8 m vertical span. Also check the rear with four lamp states, the front and six perspective angles including two at dusk.

- Compare dark strokes with every channel below 60 in 84 × 52 crops at (494,386) and (382,386). Before, neither side had a number. The final masks have IoU 0.970 without flipping. This measures agreement across doors only.
- In the 95 × 41 window crops at (405,288) and (460,288), the worst adjacent row mean change fell from 56.5 and 49.6 levels in the first attempt to 2.4 and 1.7. The original had 14.3 and 14.2.
- For brakes, reverse with left signal and right signal alone, the rear lamp masks against the original each retained IoU 1.0 at the previous threshold. Whole-scene draw counts varied across launches. No performance gain established.

The provisional score rose from 57 to 63. Light still shows through the open arches and the windscreen has baked lettering.

## Rally coupe wheel houses

The [1985 test car](https://commons.wikimedia.org/wiki/File:1985_Audi_Sport_Quattro_S1.jpg) and the [short rally car in profile](https://commons.wikimedia.org/wiki/File:W-Roehrl_(7).jpg) show dark recesses above the tyres. Use the existing hub positions for the fitted shell. The first return projected below the sill. Recess the flange and trim the bottom to 216 mm above the road. Keep the 4223 × 1880 × 1333 mm envelope and 2224 mm wheelbase. The private mesh grew from 39,624 to 40,964 triangles within the same surface. Bob still reports open and non-manifold edges.

Repeat the ten Linux views above against c3f87e2a. In the positive X side view, sample the upper half of the 60–81 pixel annulus at (258,463) and (702,463). Count pixels within two levels per channel of the sky at column 920 on the same row. The counts fell from 2573 and 2300 to zero each. All three active lamp masks retained IoU 1.0. Draw counts matched in all captures. No frame rate claim.

The exported runtime triangles cleared the spinning wheel envelopes by at least 26.9 mm at the front through ±33 degrees and 18.4 mm at the rear. The local gallery scenario checks clearance and casts rays towards the backing and roof at three stations per wheel. The old shell failed the new check. The material score still limits the overall rating to 63.

## US pumper side panels

Used the [Engine 27 side photograph](https://www.flickr.com/photos/34249366@N03/8715311203/) for the cab script, Class 1 band and shutter layout and the [opposite rear quarter](https://www.flickr.com/photos/navymailman/5489737295/) for number placement and trim. The local truck retains its own number 5 and narrower aft locker. These photographs establish appearance only. The [Los Angeles City order](https://www.fireengineering.com/fire-apparatus/kme-awarded-contract/) describes a short wheelbase without a measurement. The county specification in the [dimension review](vehicle-dimensions.md) cannot confirm the city truck's wheelbase. The fitted length, full width, height and wheelbase remain 7453, 2940, 2931 and 4865 mm.

Drew block lettering, handles, ribs and the stripe directly in SVG. The pumper and roadside truck share a sampler slot. Only the text and numerals reverse on the opposite side. These are surface details. The locker doors do not open. The first pass left a rectangular step in the stripe. The second follows the diagonal in the photograph and reduces the red highlights.

Compared 11 fixed Linux Compatibility views before and after each pass, including night and both elevations. OpenCV compared each active state to lights off at the same end, using a channel increase above 80. All six nonempty front and rear masks matched the baseline exactly. The other two remained empty. The driving scenario passed all 25 local bodies. Whole-scene draw counts varied between runs. No speed gain is claimed. Provisional score rises from 58 to 63. The distorted pump panel and window seals still limit close views.

## Silver sedan rear lamps

The [silver 1988 auction car](https://auctionet.com/en/1409231-volvo-740-gl-1988/images) also shows the dark side strip and upright rear pillar. [Volvo Cars](https://www.volvocars.com/en-ca/cars/legacy-models/740-sedan/) confirms the fitted 4785 mm length and 2770 mm wheelbase.

Photos 3–6 of the [Swedish 1988 GL](https://bilwebauctions.se/juliauktion-2-2023/volvo-740-gl-b23-52126) show one clear upper middle lens on each side, amber outer corners and a red lower row. The original scan had two clear inner cells stacked vertically. The revised shader gives each cluster six ribbed cells and keeps the original side wrap. The first projection darkened the quarter panel. Rejecting surfaces with a rear normal component below 0.55 reduced side pixels changing by more than ten channel levels from 528 to 52. A small uneven edge remains at the corner.

Linux Godot NG Compatibility on AMD, 960 × 760. Compared seven fixed cameras including two higher rear views under different lighting, plus three signal pairs. OpenCV found two 44 × 27 reversing regions above the brake row, replacing two 35 × 50 regions that crossed both rows. Each indicator illuminated only its intended side. The front oblique had no changes above the same threshold. All ten pairs retained their draw counts. Frame time was not measured. The local gallery scenario passed all 25 bodies and checks the sedan assignment, housing bounds and signal order. The provisional material score rises from 60 to 62 for the lens finish. Glass, distorted lettering and uneven bodywork still limit the result.

## Silver sedan cabin

The [1988 brochure](https://autocatalogarchive.com/wp-content/uploads/2019/07/Volvo-Range-1988-USA.pdf#page=14) and [Swedish GL gallery](https://bilwebauctions.se/juliauktion-2-2023/volvo-740-gl-b23-52126) are period references for the window divisions and boxy silhouette. Upholstery, slotted headrests and the fictional HBR 740 registration are game interpretations. The revised private mesh separates ten panes, seats, dashboard, column, liners and both plates from the painted shell. It keeps the [six-cell lamps](#silver-sedan-rear-lamps). Material quality remains provisional at 68 due to uneven highlights, rough edges and residual scan defects.

The first seat position left only 17 mm between the eyes and the bottom of the windscreen. Raising the driver 115 mm and moving the seat back 115 mm puts the eyes at 1.158 m. The rim moves back with the seat and down 55 mm from the original host position. The plate sits in a recess to retain the 4,785 mm length. Body width below the mirrors is 1,750 mm, height 1,410 mm and wheelbase 2,770 mm. The first cabin intersected the rear wheel envelope. The revised floor, door cards and rear seat stop short of the tyres. Three existing triangles at the left rear arch also needed adjustment.

The installed fleet passed all 38 driving choices and 18 parked setups. The sedan checks cover both drivers, forward and lateral sightlines, hand contact, roof clearance, dimensions and a 5 mm margin around the wheel envelope up to 33 degrees of steering. The new menu picture shows the car on the road by the waterfront.

OpenCV comparisons across six fixed views gave silhouette IoU of 0.9672–0.9995 against the previous body. The visible changes include openings between pillars, closed wheel wells and both plates. The mesh grew from 44,654 to 48,418 triangles. The GLB validator reported one tangent warning and zero errors. Bob still reports non-manifold edges in the scanned shell and glass.

An isolated Linux Compatibility replay used llvmpipe with eight workers at 960 × 760. Four runs per version in ABBA BAAB order used eight settling frames and 20 timed frames each. Median block means increased from 28.91 to 35.99 ms at the front quarter and 33.57 to 35.54 ms at the rear quarter. The spread was large and draw calls rose from 153 to 157. Check the glazing cost on hardware before expanding this treatment. This measurement excludes the city and does not establish Windows performance.

## Medium panel van

The low headlamp clusters with amber strips, short bonnet and side recesses fit the [2007 van](https://www.njuskalo.hr/dostavna-vozila/renault-master-dci-120-oglas-27003556) better than the later long high-roof proxy. Treat this as a family match. The wheelbase to length ratio in the source side view is 258/392, closer to the [medium 3578 mm wheelbase](https://www.caradisiac.com/VUL-Renault-Master-la-fiche-technique-28776.htm) over 5399 mm than the long model. Use the [2007 dimensions](https://www.carexpert.com.au/renault/master/2007-2-5l-panel-van-fwd-diesel-manual-joaoo5am20080814) for the front and rear overhangs of 862 and 959 mm and tracks of 1740 and 1725 mm. Godot reports a roof at 2488 mm and tyre bottoms at 2 mm. Keep the host rolling radius and driving physics. Earlier downloads keep their original fit.

The private medium-van recipe adjusts the overhangs and the panel between arches independently. It preserves the lower shell height through 850 mm and adds four recessed liners in the same surface. Bob reports 51,397 triangles, 425 boundary edges and 169 non-manifold edges. The revised return sits 81 mm further inboard than the first trial to keep it behind the sill. The steel faces have twelve simulated vents. One shared mesh replaces the five spokes, hub and rim parts at each pivot. Door seams, white glare and opaque glass still limit the rating.

Checked seven fixed game views at 960 × 760 and both ends with active lamps. At the side camera's 760/5.3 pixels per metre, sample the upper half of the 368–397 mm ring around each hub. OpenCV grayscale values above 120 dropped from 493 front and 464 rear to zero and one. The local gallery passed all 25 selections with both the original and revised van, including cockpit switching. The revised body also passed the 5 mm wheel envelope check through ±33 degrees and backing and roof ray tests.

Linux Radeon Compatibility comparison on the same revised body, switching only between camper and steel rim parts. Four fixed views, eight interleaved blocks per view, 18 warmup and 64 measured frames per block. Reversed the order for the second run. The two runs total 4096 measured frames. Draw counts fell by 70 side-on and 56 elsewhere. Rendered primitives increased by 484–2480 per view.

| View | First median ms, camper → steel | Reversed median ms, camper → steel |
| --- | ---: | ---: |
| Side | 6.420 → 6.415 | 6.503 → 6.416 |
| Front oblique | 8.484 → 8.389 | 8.386 → 8.326 |
| Rear oblique | 7.722 → 7.699 | 7.704 → 7.686 |
| Opposite side at night | 8.973 → 8.929 | 8.955 → 8.918 |

The first side mean increased from 6.208 to 6.273 ms. The other seven means fell. These small differences do not establish an improvement on a moving route or on Windows.

## Glazed rear loader

The [Belgrade municipal truck photo](https://commons.wikimedia.org/wiki/File:MAN_TGS_26-320_JKP_Gradska_%C4%8Disto%C4%87a_Beograd_458.jpg) shows the broad windscreen and angled door glass. Keep the local green paint. The [Terberg OmniTRADE brochure](https://www.terbergenvironmental.com/globalassets/te/portals/shared/sales/brochures/bin-lifts/omnitrade_en_2024---te.pdf#page=1) illustrates the relationship between the comb and hopper. The exact chassis and lift remain unidentified. The [dimensions](vehicle-dimensions.md) still differ from the longer comparison vehicle.

The private replacement has three transparent panes, dark seals, seat and steering details, six lined wheel wells, a recessed hopper, pivot supports and a steel lip. The game retains the dashboard, moving wheel and seat back for this shell. Narrower light masks keep the indicator off the wheel arch. The older opaque shell still works. The local model increased from 46,267 to 46,479 triangles. Roof distortion, rough mud flaps, uneven paint around the seals and open mesh boundaries remain. The provisional score rose from 58 to 64.

The local gallery test samples eight sight lines and checks cabin controls. It checks all six wheel envelopes with a 5 mm margin including front steering to ±33°. The lift test samples 21 positions across the carrier at every degree from 0 to 145 against the painted shell and steel. It covers the crossbar only. The previous shell intruded by up to 146 mm at full lift.

Two Linux Mesa Compatibility runs on the AMD integrated GPU used four fixed views at 960 × 760 with spinning wheels. Each view alternated eight blocks of 12 warmup and 48 measured frames, reversing the sequence in the second run. The first run may overlap scenario tests. Both runs showed the same direction of change. Median frame times in the isolated repeat were as follows.

| View | Previous (ms) | Glazed (ms) |
|---|---:|---:|
| Side | 6.56 | 6.52 |
| Front quarter | 7.70 | 7.97 |
| Rear | 7.57 | 7.40 |
| Night | 8.28 | 8.55 |

The new model added 20–24 draws. The cab is a visual improvement with a cost in two views. These measurements do not establish an overall frame rate gain or Windows performance.

## Orange fastback

The [hatchback dimensions on page 1](https://z90.pl/saab/pdf/SAAB%20900%2079-88/0%20-%20Technical%20Data.pdf?download=1) set the roof height, width, wheelbase and front and rear tracks. The [three-door photos](https://www.usedcarsaustin.com/vehicle/used-1983-saab-900-turbo-sedan-3dr-sedan-turbo-5-spd-5180936) and [period alloy reference](https://www.caranddriver.com/news/a46343396/1978-saab-99-turbo-bring-a-trailer-auction/) inform the profile and wheel design. Exact year and trim remain uncertain.

The local card 8 variant now uses the shared stepped alloy wheels instead of the flat host faces. Only the revised shell opts in. The private model has smoother door normals, four recessed wheel housings and smaller texture maps. The first lining left jagged openings. The second trim widened the car to 1,708 mm. Recessing the wings under the lip brought it to 1,690 mm. The assembled car measures 4,453 × 1,690 × 1,419 mm with 2,517 mm between axles and tracks of 1,437 and 1,440 mm. Length is still 234 mm short. The driver appears low through the side opening and the windscreen highlights remain uneven.

Godot NG 26443087b on AMD Linux, Compatibility via llvmpipe. Compared twelve fixed views at 960 × 760 including two lamp views, two wheel crops and two reserved oblique views. OpenCV silhouette overlap with the previous model was 89.2–95.9%, including 95.1% and 95.8% in the reserved views. These measure the extent of the reshape, not photographic likeness. The GLB validator found no errors and warned about runtime tangent generation.

The local gallery scenario passed all 30 drives, including a 5 mm clearance margin through ±33 degrees of steering against the shell and rear light clusters. Stock and fitted speeds matched after one second and at peak over 360 steps in gentle and normal driving.

The file shrank from 13,646,804 to 8,030,840 bytes. Two headless runs timed _load_shell on CPUs 0–7 and 16–23. After one warmup per model, alternate ABBA BAAB for 12 loads each and reverse the order for the second run. Median load times fell from 111.95 to 57.86 ms and from 111.14 to 57.30 ms. This measures local shell loading only. Gameplay FPS and Windows performance remain unverified.

## Turbo saloon wheels

The [1978 Turbo brochure](https://www.vintagesaabmanuals.org/uploads/1/9/1/5/19154273/1978_saab_99_turbo_brochure.pdf.pdf) shows the cast wheel on both covers and page 4. The catalogue car is a hatchback. The private model has a separate boot, so this is a period comparison with uncertain market and trim. The [auction photos](https://www.caranddriver.com/news/a46343396/1978-saab-99-turbo-bring-a-trailer-auction/) also show a red hatchback with this wheel design.

- Used the front and rear tracks of 1,410 and 1,430 mm from page 15. Both previously measured 1,272 mm. Kept the 2,473 mm wheelbase. The nominal 175/70 R15 tyre would measure 626 mm across. Kept the host's 640 mm rolling diameter for ground contact and handling, with 175 mm section width and a 15-inch bead seat.
- Replaced six separate pieces per wheel with one shared mesh containing 1,680 triangles. Four stepped groups surround a raised centre cap and four fasteners. The recesses are shaded details. Rubber and alloy share one material, limiting the contrast in surface finish. Restored stock wheels in cockpit view and kept the earlier shell compatible.
- Reprofiled the private arches and added recessed liners. Bob counted 49,668 shell triangles, up from 48,772. Open edges and non-manifold geometry remain. Side highlights, sill distortion and the uneven front bumper still need work.
- Godot NG 26443087b passed all 25 local gallery drives. The scenario checks all four hub positions to 0.5 mm, the tyre dimensions separately from the cap, three liner sections per wheel and a conservative 5 mm clearance margin through ±33° steering. The runtime wheel triangles had a minimum area above 10 mm².

OpenCV checked the upper front arches in matched 960 × 760 orthographic views. In the 330–353 mm radial band above 120 mm relative to the hub, pixels with every channel above 60 fell from 2,011 and 3,160 to zero on both sides (9,113 sampled per view). This detects bright background showing through the arch in these views only. Inspect the low driver position and side paint next. The provisional score rose from 58 to 63.

Two interleaved Linux Mesa Compatibility runs on the AMD integrated GPU reversed the order of the variants. Each run covered side, front quarter, rear and night views with spinning wheels, eight blocks per view, 12 warmup and 48 measured frames per block. The fitted version saved 40–44 draws and 6,612–8,660 submitted primitives in each matched view. Concurrent workloads varied substantially. For example, the rear view went from 15.9 to 16.2 FPS in one run and 89.5 to 69.1 in the other. The draw reduction is repeatable. Frame rate improvement is unproven.

## Roadside warning board

The [Trafficon road protection vehicle](https://trafficon.se/bilder/galleri1.jpg) shows a dark warning board, diagonal red and yellow edges and high-mounted lights. The [Stockholm assistance photograph](https://www.trafikverket.se/om-oss/nyheter/lansnyheter/stockholm/20262/2026-05/vagassistans---vagens-hjaltar-i-30-ar/) informed the side colours. This is a fictional service vehicle. The illuminated cross avoids directing players into a specific lane.

The new private carrier replaces the exposed pump, ladder and distorted roof attachment with a recessed board, two lower lockers, vents and warning lights. Kept the original bumper, road lights and vehicle envelope. The first rail obscured three rows of the lower lenses in the night view. Raising its lower edge to 791 mm restored the full nine sampled rows. The side stripe now meets the roller doors at about 1.43 m. The existing card still shares fire missions and switches back to the original body for the cockpit and open equipment locker. Cab lettering on the sides, panel waviness and the menu thumbnail need further work.

The board has its own material. UV.x selects the steady cross or a roof beacon and distinguishes the bright centres. It shares the cab warning state. The earlier shell still uses the original header. The gallery test checks seventeen cross positions, both roof lenses, mounting height and six state transitions. A long vertical face exposed a false positive in the tyre test. A triangle wholly beyond the longitudinal extent of the swept wheel plus 5 mm now passes by separation on that axis, with the same clearance requirement.

Bob counted 37,674 shell triangles and 1,660 module triangles versus 53,981 previously. Open boundaries remain, including the flat lens faces. The module adds a material pass. Lower triangle count alone does not establish a frame rate improvement.

Godot NG 26443087b passed all 25 local gallery drives. OpenCV counted 0, 18, 18, 19 and 19 lit lenses across the off, alternating, steady and calm game captures. The two steady settings produced identical frames. The provisional score increased from 58 to 64.

On Linux with Mesa llvmpipe at 960 × 760, the rear, rear quarter and night rear views each used two more draws and submitted 29,294 fewer primitives. Each view used eight alternating blocks with four warmup frames and twelve measured frames. Median frame times changed from 118.7 to 112.6 ms, 121.1 to 84.6 ms and 120.4 to 110.0 ms respectively. These software results do not predict hardware or Windows performance. The AMD run started during development, before the final shader revision, and reached the 480-second timeout. Its timings are excluded.

## Classic two-door steel wheels

The [1975 orange car](https://bilwebauctions.se/majauktion-2-2023/volvo-242-dl-b20-51896) and [rear wheel detail](https://d1d5up1bxajdjs.cloudfront.net/600x400/object/35Nct0j2dGUk7fmYpQiXE4OWsKIrhn1H.JPG) show a steel dish, five oval vents, exposed nuts and a bright outer ring. The [1975 US catalogue](https://www.auto-brochures.com/makes/Volvo/240/Volvo_US%20240_1975.pdf#page=18) specifies 175SR14 for the two-door car. Follow the photograph for the black sidewall. [FIA form 5626, page 5](https://historicdb.fia.com/sites/default/files/car_attachment/1601043001/homologation_form_number_5626_group_1.pdf#page=5) gives 1420 mm front track, 1350 mm rear and 2640 mm wheelbase.

The previous host wheels measured 1351 mm between centres at both axles and used eight protruding alloy spokes. The revised fit uses the reference tracks, retains the wheelbase and 640 mm rolling diameter, and narrows the tyre from 210 to 175 mm. Rubber and steel have separate roughness and metallic values. The vents have shaded bottoms and raised edges. The bright ring shares the steel finish. Door seams and the jagged rear arch still need work.

Each wheel now uses one shared mesh with two surfaces and 2800 triangles, down from eleven pieces and 6872 triangles. All normals face the expected side of their triangles. The smallest triangle measures 7.8 mm². Bob counted 47,755 → 48,651 triangles on the private shell after reshaping the arches and adding liners. The shell still has open boundaries and 78 non-manifold edges. Only the local shell named `Classic two-door` selects this wheel. Older shells and the stock estate keep their original wheels.

### Clearance and visual review

The first close-ups showed the street through the wheel wells. Extending the liners closed the view through the car but left dark ends below the sills. The final liners stop at 234 mm above ground. A stronger smoothing pass reversed two of the old triangles. The retained revision tapers the adjustment near the seam. Comparing the cross products of all 47,755 corresponding original triangles gave a minimum normalized dot product of 0.712. The added liner triangles are outside this comparison.

The local gallery test measures track and wheelbase at each hub, clearance against a conservative tyre envelope through ±33 degrees of steering, backing and roof intersections at three sections per arch, steel and rubber material separation, and cockpit restoration. The host driving constants are unchanged.

### Rendering checks

Pinned Godot NG 26443087b on Linux Compatibility, Mesa llvmpipe with eight workers, 960 × 760. Compared eight fixed views in the running game, including each wheel and two changed sun angles. The new openings follow the tyre more closely, and the rear arch still has a visible kink near the lower edge. The score rises from 59 to 64 because the chrome lip, raised fasteners, rubber and steel now reflect light differently. The door seams still look uneven.

Alternate the original shell and host wheels (A) with the revised shell and fitted wheels (B) at fixed camera and time, seed 74. Sample BAAB ABBA then reverse the order in a second launch. Each block has five settling frames and twelve measured frames. The camera looks at a point 710 mm above the vehicle origin with a 46-degree vertical field of view.

| Camera offset in metres | Draws A → B | Repeat draws | Median ms A → B | Repeat ms |
| --- | ---: | ---: | ---: | ---: |
| Front quarter (−4, 1, −5) | 433 → 361 | 317 → 245 | 113.4 → 117.5 | 132.3 → 127.9 |
| Rear quarter (3.2, 0.9, 5.6) | 331 → 259 | 243 → 171 | 106.1 → 103.6 | 95.7 → 102.4 |

Both views saved 72 draws and 4440 submitted primitives per frame in both runs. Concurrent load and memory pressure make the timings noisy. No consistent FPS improvement was measured. Hardware rendering and Windows performance remain unverified. All 25 local gallery drives passed.

## Red coupe wheels

The [1988 close-up](https://hypebeast.com/2020/7/bmw-m3-e30-8k-miles-auction-collector-car) shows a bright outer lip, narrow interlaced spokes and a small recessed cap. The old wheel bolts projected 91 mm beyond the tyre face. Daylight showed through all four arches. The replacement uses 16 pairs of crossed spokes, a dark recessed disc and separate rubber and alloy finishes. The first liner broke through the front wing. The second left gaps near the sill. The final liner widens toward the ends with a lower crown.

Using [BMW's base model data, page 1](https://www.ausmotive.com/downloads/BMW/M3-tech-specs-25yrs.pdf#page=1), shortened the overhangs and reduced the height about the axle line. Length went from 4553 to 4345 mm, roof height from 1429 to 1370 mm and wheelbase from 2560 to 2562 mm. Below 800 mm the mesh spans 1679.7 mm across the wings. Tracks changed from 1480 mm at both ends to 1412 front and 1433 rear. The tyre width is 205 mm. The game retains a 640 mm rolling diameter versus the nominal 606.5 mm for 205/55 R15.

Each wheel now uses two surfaces and 2472 triangles in one shared mesh, down from twelve parts and 7968 triangles. No reversed or zero-area wheel triangles were found. The local shell grew from 42705 to 43601 triangles. Bob still reports 198 non-manifold edges. Arch edges remain uneven close up and highlights break across the lower panels. Provisional score rose from 59 to 63.

Godot NG 26443087b on Linux passed the 25 local body drives, including the revised shell dimensions, axle positions, tyre size, liner rays, steering clearance through 33 degrees and cockpit switching. Compared front, oblique, side, rear quarter and four close views. Regenerated the private menu card from the fitted vehicle. The GLB and card stay local. Older shells retain the original wheels.

In a paused 960 × 760 Compatibility scene on Mesa llvmpipe, sampled four blocks of 12 frames per configuration per view, then reversed the order. The baseline uses the original body and wheels. Draw calls dropped from 441 to 361 front and 339 to 259 rear. Front quarter FPS rose from 10.1 to 11.2 and 9.5 to 9.7. Rear quarter FPS rose from 10.3 to 11.9 and 8.6 to 11.2. Front p95 frame time worsened from 118 to 122 ms in the first run and improved from 132 to 123 ms in the repeat. Background CPU load varied. These are isolated software rendering measurements. Live driving, hardware GPU and Windows performance remain unverified.

## Conversion van wheels and glazing

Photos 1, 3 and 6 in the [1986 conversion gallery](https://classiccardb.com/chevrolet/142254-1986-chevy-g20-gladiator-conversion-van-immaculate-low-mileage-survivor-loaded.html) show a dished silver wheel with a bright outer ring and dark glass that reflects trees. They inform the finish and wheel style. The conversion trim and model year of the local shell are uncertain.

The former five spokes began 7 mm outside the tyre face. Replaced them with recessed steel centres, five slots, hexagonal lugs and trim rings. The new tyre keeps the 232 mm width, 730 mm diameter and 2 mm resting gap. Two longitudinal grooves replace the costly block tread. Each wheel now uses two surfaces of one shared mesh with 3050 triangles instead of nine parts with 14320 triangles. Both surfaces passed winding and triangle area checks.

The original 48360 shell triangles retain their positions. Added 896 triangles for four open wheel well liners to stop the road showing through the arches. Bob reported 86 non-manifold edges both times and 430 boundary edges after the change, up from 270. Checked all four wells with three backing and roof rays each. The steering test uses the same 5 mm margin with a second separating plane for recessed corners. All 25 local body drives passed on Linux Godot NG 26443087b with the lined shell.

The first reflection bent across the uneven rear mesh. The final shader uses the door and side panel planes for the panorama and preserves the stripe. The windows remain opaque and cannot reflect passing traffic. The bumper still ripples, and the centre seam needs a separate sheet metal pass. Provisional rating rose from 59 to 65.

Compared four whole vehicle views, two wheel close-ups and two rear glass angles at 960 × 760 in Compatibility on Mesa llvmpipe with eight workers. For each timed view, alternated the original and revised assemblies in four 12-frame blocks each, then repeated in reverse order. Skipped five settling frames per block. Front quarter draws fell from 369 to 313 and rear quarter draws from 322 to 266. Front FPS rose from 9.8 to 10.8 and 10.2 to 11.5. Rear FPS rose from 15.3 to 18.1 and 13.2 to 15.7. All four p95 frame times improved. These paused scene measurements cover software rendering under variable CPU load. Windows and live GPU performance remain unverified.

## Ambulance cabin

Used the [Stockholm ambulance photo](https://www.regionstockholm.se/nyheter/2025/07/laget-i-ambulanssjukvarden3/) for the roof lenses and cab outline. The old beacon test missed the lenses completely. Both ends now light only blue lens pixels within the roof corners. Across four fixed views, switching from off to steady changed 958–2132 pixels per view above the comparison threshold, previously zero. Each alternating phase lit a different subset.

The private van now has a separate windscreen and side glass, two seats, dashboard, console and partition. Shortened the floor to clear the front tyres. Lowered the seats and driver by 65 mm to clear the window edge. Checked both drivers through three panes, roof clearance, the 18° grip while turning and all four wheel envelopes. Older single-surface vans retain their seat height.

The local GLB fell from 47,046 to 29,650 triangles. Six fixed views retained at least 0.9995 outer silhouette IoU against the previous mesh. This measures shape preservation only. Four alternating blocks per version on Linux llvmpipe at 960 × 760 gave median frame times of 27.16 → 22.53 ms and 24.29 → 22.47 ms at two oblique angles. Draw calls rose from 86 to 90. These isolated results do not establish city, Radeon or Windows performance. The provisional material score rises from 63 to 69. The cab is still missing instrument detail and exact conversion measurements.

## Ambulance van

[Region Stockholm’s ambulance photograph](https://www.regionstockholm.se/nyheter/2025/07/laget-i-ambulanssjukvarden3/) shows aligned green checks separated by a dark side strip, and the service name above them. Kept the local raised roof, existing medical symbols and registration. The side unit numbers now follow the readable 344-3030 on the roof. Both sides use one mipmapped sheet with lettering facing the reader. The sheet shares the existing service texture slot. The narrow text beside the medical symbol is still distorted.

In the original shell the upper front arch reached within 412 mm of a hub with a 470 mm rolling radius. Reshaped the wells about the existing pivots and added four recessed liners. All 46150 original face normals retained their orientation. Bob reported 47046 triangles, 119 non-manifold edges as before and 633 boundary edges including the open liners. The fitted shell keeps the 3820 mm axle span and the host's 307 × 940 mm tyres. The [base van dimensions](vehicle-dimensions.md#optional-road-bodies) remain a proxy for this conversion.

The four wheels went from 32 visible pieces with 58427 triangles to four instances of one eight-lug mesh with 13280 triangles in total. The original tread blocks and small valve parts are omitted. Checked all four wells with three rays each for the backing and roof, the steering sweep to 33 degrees with 5 mm clearance, tyre bounds, cockpit switching and the 25 local body drives. Only the revised shell selects the new wheels.

In two 960 × 760 side views, OpenCV sampled 14-pixel strips across the upper checks at 1.67 m behind centre, 0.55 m behind centre and 0.57 m ahead. The top edges spanned 8 and 10 pixels before the change and zero pixels in each revised view. This measures stripe alignment only. The arch lips remain jagged in close-up and the windows are opaque. Provisional rating rose from 59 to 63.

Extending the liner behind the rear tyre closed a daylight gap. A 35 × 42 pixel crop at (754, 455) in the side view had 373 pixels with all three colour channels above 126 originally, 283 on the shorter liner and zero on the final one. Reviewed both sides, front, rear quarter, wheel close-ups and the regenerated menu card. The GLB and card remain local.

Godot NG 26443087b on Linux, Compatibility with eight llvmpipe workers at 960 × 760. Alternated original and revised assemblies in a paused scene, four blocks of 12 frames each after five settling frames per block. Repeated with the order reversed. Front quarter draws fell from 312 to 264 and rear quarter draws from 208 to 160. Front FPS rose from 10.5 to 13.7 and 8.7 to 9.6. Rear FPS rose from 10.9 to 13.9 and 10.1 to 12.2. The p95 frame time decreased in all four comparisons. CPU load varied. These measurements do not establish live driving, hardware GPU or Windows performance.

## Green tractor in winter

Compared the [front plough](https://www.frankenpost.de/inhalt.lange-arbeitstage-unterwegs-mit-dem-winterdienst.cb0a53b6-e2e5-4dab-b77a-f11e69848ee8.html) and [rear spreader](https://www.matev.eu/de/winterdienst/sand-und-salzstreuer) with the two implements in the game. The [manufacturer dimensions](https://api.fendt.com/techdata/GB/en/1153736) give a 2783 mm wheelbase. The game retains its 2611 mm host wheelbase pending an arch and steering refit.

Winter previously switched the entire tractor back to the stock body. The green exterior now retains both working implements. Both blade pivot centres lie inside the angled crossmember. The lower hitch ends at 2.131 m in winter, leaving 399 mm along the vehicle axis to the disc centre and about 49 mm to its edge. Cockpit view and the vintage winter fallback retain stock equipment.

Before the cab rebuild, compared four exterior views and four attachment close-ups with OpenCV on Linux Godot NG 26443087b, Compatibility, llvmpipe, 960 × 760. The rear view has a foreground sign. With the scene paused, alternating the original stock fallback and fitted exterior reduced front quarter draws from 928 to 771 and rear quarter draws from 860 to 703. Two 48-frame samples per variant per angle gave 9.6 → 10.3 and 9.1 → 9.4 FPS at the front, 13.5 → 14.6 and 15.1 → 17.9 at the rear. Background test load varied. These are local rendering samples only. All 25 local driving checks and both stock and green winter grit scenarios passed.

## Green tractor cab

Used the [700 series cab photographs](https://www.fendt.com/uk/geneva-assets/widget/14291/592455-fendt700vario-2002-en.pdf#page=13) for the panoramic windscreen and split mirrors. The local shell now has twelve transparent panes, pillars, a wiper, work lights, a seat and controls. The game retains the animated wheel and column for this version. The older opaque variant keeps its existing behaviour.

Compared eight fixed views and two driver close-ups with OpenCV difference maps on Linux Godot NG 26443087b at 960 × 760 using Compatibility and llvmpipe. Exterior mask overlap with the old model ranged from 86.1% to 94.7%. Transparent glass changes the mask. This measures the extent of the edit, not likeness to the reference. The roof remains flatter than the reference and the lower doors and linkage need refinement. Provisional score rose from 60 to 67.

In driving mode the roof cleared Axel's hair by 31 mm and Alma's by 47 mm. Rays from both eye positions hit glass in all four horizontal directions. Both palms were within 1 mm of the intended grips. Winter gritting passed with and without the local tractor. The shell went from 37,890 to 33,476 triangles with two additional material surfaces. Frame rate impact is unmeasured.

## Classic coupe glazing

The [rear three-quarter photograph](https://www.mecum.com/lots/524994/) shows the rear window wrapping into the pillars. The [front view](https://collectingcars.com/for-sale/1956-chevrolet-bel-air) shows the dark perimeter and an unobstructed view of the steering wheel. Used these as shape references only.

Cut the opaque front and rear glazing out of the private shell. Separate curved panes with 0.33 alpha and rubber seals replace the baked reflections. Raising the driver 200 mm brings the eyes above the scuttle. The original steering rim, horn bar, hub and column are visible and repositioned on this shell only. The older GLB retains its prior fit. Blender 5.3.1 imported all 50,341 triangles without repairs after removing two repeated faces. Bob reports closed seals. The main body still has open edges and uneven trim at the pillars.

Godot NG 26443087b on Linux. For both drivers the first forward and rearward shell intersections from eye height were glass. The vertical gap above the hair bounds was approximately 154 mm after scaling. Both palm anchors met their grip targets within 5 mm. All 25 local road body driving checks passed. Compared four exterior views and four window details using fixed cameras and OpenCV. The two quarter views each added 12 draw calls including shadows and restored controls. Alternating 48-frame samples at 960 × 760 on llvmpipe gave opposite timing trends on a reversed repeat under varying system load. No speed gain established.

## Supercharged coupe

Use the fourth choice on card 81 with the optional local assets. Keep both earlier bodies and the original. The [Canadian brochure, page 5](https://kurumacatalog.com/wp-content/uploads/2021/05/1970_Dodge_Charger_catalog.pdf#page=5) shows the long rear quarters, divided tail lamps, chrome surrounds and stock dimensions. The private source adds a protruding intake and exposed headlights. The shell follows the stock envelope with 59.5 and 59.2 inch front and rear tracks. The 2,972 mm axle spacing is visual. Steering physics and save IDs remain unchanged.

Removed the fixed wheels, fitted separate spinning wheels, lined the arches, cleaned the grille and tail script and reduced baked reflections in the dark paint. The first clearance check found triangles bridging the front recesses. Trimmed the bridges and rechecked the tyre sweep through 33 degrees each way. The rear indicator now occupies a separate strip outside the brake region. The local gallery scenario also checks the cabin roof above both drivers, boot height, hand grips and cockpit wheel restoration.

The original has 4,948,768 triangles. The road shell has 49,028 including liners, with three rebaked 2K textures. The glTF validator reported zero errors and a warning about generating tangents at runtime. Remaining issues include a bright reflection across the windscreen, broad underbody panels and the difference between the stock wheel style and the modified source.

Godot NG 26443087b on Linux passed all 31 installed local gallery choices. In six seconds of full throttle on an isolated straight, after one second and at peak the original and modified car both reached 2.773 and 8.333 m/s in gentle mode, 7.130 and 42.783 m/s otherwise. At 960 × 760, OpenCV alpha masks above 120 overlapped by 99.79–99.96% across eight fixed views, two wheel closeups and two lamp views against the fitted 4,138,435-triangle comparison. This measures silhouette retention. It cannot establish fidelity to a real car.

[Rendering comparison](../test-reviews/supercharged-coupe.csv) on Compatibility with five llvmpipe workers. After eight warmups, alternate the dense and road bodies in ABBA BAAB order and the reverse. Reset the pose, settle two frames and time five moving frames per block. Mean milliseconds per frame fell from 1396.52 to 81.76 and 1312.23 to 122.13 across two views, then 1380.45 to 71.35 and 1473.26 to 89.03 in reverse. Draw counts matched within each view. The first run preceded the final track adjustment. Other local tests overlapped portions of both runs. These are isolated software rendering measurements against an impractical reference mesh. They do not measure an FPS change against the previous game or on Windows.

## Closed hood coupe

The fifth choice on the muscle coupe card uses a separate scan with a longer rear overhang, hood recesses, red grille stripe and aerial. It shares the [factory axle and track measurements](https://kurumacatalog.com/wp-content/uploads/2021/05/1970_Dodge_Charger_catalog.pdf#page=5) with the supercharged version. The roof measures 1,359 mm and the aerial reaches 1,387 mm. The higher rear lamp strip and lower headlamp centres require different lens masks from the fourth choice.

The 4,974,514-triangle source retained its own body contours. Removed the fixed wheels, lined the arches, cleaned tail and grille lettering and reduced baked highlights. The converted shell with liners has 49,018 triangles. The glTF validator warned about generated tangent space. The isolated six-second acceleration check matched the original in both driving modes.

All 32 installed choices passed the Linux gallery drive with Godot NG 26443087b. OpenCV silhouette overlap with the dense fitted shell ranged from 99.69% to 99.95% over the same twelve fixed views as the supercharged version. The aerial, window trim and front wheel arches still show sharp transitions.

## Striped track coupe

The [heritage collection](https://www.nissan-global.com/EN/HERITAGE_COLLECTION/280_skyline_gt-r_v-spec_ii.html) and its [front three-quarter photo](https://www.nissan-global.com/EN/HERITAGE_COLLECTION/img/modelDetail/280/low.jpg) provide the standard proportions. The private scan has different bumpers, blue side graphics, bonnet stripes and a taller wing. Keep the existing winged car first on card 13.

Fit 245/40 R18 tyres to the track coupe pivots, with a 326.6 mm nominal radius, 1,480 mm front track, 1,490 mm rear track and 2,665 mm wheelbase. The first fitting showed the backs of the rims. The track coupe host has a different pivot basis from the sports sedan. Reorient the rims and check their outward axes in vehicle space. Return to the original pivots in the cockpit.

The 4,953,916-triangle model became a 49,011-triangle shell with separate wheel liners. Removed the fixed wheels, grille and boot markings and distorted plate lettering. Smoothed the raised metal behind the tail emblem. Both round lenses on each side brake together. The inside pair also signals turns. Separate rectangular reverse lamps sit below the boot. The glTF validator found no errors and warned about generated tangent space.

Godot NG 26443087b on Linux passed 33 installed exterior choices. With local assets disabled, all 86 road vehicles and three special activities passed. For both drivers the fitted car passed checks for foot placement, palm contact and roof clearance. OpenCV silhouette overlap with the dense conversion was 99.89–99.97% in 12 fixed views. In the straight acceleration test the stock and striped builds reached identical speeds at one second and peak, 8.505 and 25.000 m/s in gentle mode and 21.871 and 66.000 m/s in normal mode. Remaining visual differences include the cross-spoke wheels in place of five-spoke rims, blank plates and opaque glazing.

## Graphite electric sedan

The black four-door with gold wheels uses the existing Electric sedan card and save ID 9. The local card now cycles between graphite and pearl. Only the local installation supplies the GLB and matching preview. The [manufacturer’s dimension drawing](https://www.tesla.com/ownersmanual/models/en_us/GUID-91E5877F-3CD2-4B3B-B2B8-B5DB4A6C0A05.html) provides a family reference. The exact trim is uncertain. Target length, mirror width and height are 5,021 × 2,189 × 1,430 mm. The fitted shell measures approximately 5,018 × 2,203 × 1,430 mm. Axle spacing is 2,960 mm with 1,690 mm tracks.

The original 4,946,168 triangles include fixed wheels. The first fitted shell used 48,000 body triangles and 1,056 for four recessed liners, excluding the moving wheels. The rebaked finish replaces nose and tail badges and rear lettering with nearby paint. A shared bronze override leaves other vehicles’ alloys unchanged. Cockpit mode restores the original body and rolling radius.

Twelve fixed views on Linux with Godot NG 26443087b and llvmpipe Compatibility at 960 × 760 exposed inward-facing alloys, misplaced lamps and dark badge patches in early passes. The corrected views include a steering sweep and illuminated front and rear close-ups. The gallery scenario checks wheel clearance through 33 degrees each way, tyre size, hub placement, both drivers’ roof clearance and cockpit transitions. This first pass left the glass opaque and highlights baked into the paint.

The [manufacturer’s side view](https://www.tesla.com/en_AE/inventory/new/ms) informed the window line. The second pass cuts eight panes into the original surface and retains the pillars. Bob produced the dashboard, steering column, seats, headrests, centre console, floor and parcel shelf. Only the glazed versions retain the working steering wheel in exterior views. The new private menu image shows the cabin in daylight.

Meshoptimizer reduced the complete shell from 49,056 to 34,286 triangles including cabin and liners. The GLB validator reported zero errors and one warning for runtime tangent generation. Six fixed-camera OpenCV comparisons gave 0.99953 or better outer silhouette IoU including glass, relative to the old model. This checks silhouette preservation, not photographic likeness. The gallery checks both drivers’ forward and lateral views, roof clearance and hand contact while steering.

In isolated Linux Compatibility renders on llvmpipe at 960 × 760, four interleaved blocks per model and angle used eight warm-up frames and twenty measured frames each. Median front three-quarter frame time went from 30.39 to 25.72 ms and rear three-quarter from 26.94 to 28.33 ms. Primitives fell from 80,980 to 67,160 while draw calls rose from 118 to 124. Results varied under shared CPU load. City FPS, Radeon and Windows performance remain unverified.

The installed gallery passed all 34 local road choices. With the optional directory disabled, all 86 road vehicles and three special activities passed. OpenCV silhouette overlap between the first and final fit ranged from 0.99950 to 1.00000 across twelve views. This measures silhouette stability during corrections, without assessing photographic accuracy.

## Construction equipment

Seven private exports remain outside the game. These provisional exterior scores add five judgements out of 20 in order of shape, colour, material, detail and resemblance. The photographs guide comparisons by machine type. Exact scale, operation, driver fit and lighting remain unverified.

| Machine | Scores | Total | Reference and next correction |
|---|---|---:|---|
| Blue mobile crane | 14/13/10/12/12 | 61 | Replace garbled lettering and separate the hook block. The [folded boom](https://www.liebherr.com/en-int/mobile-and-crawler-cranes/mobile-cranes/ltm-mobile-cranes/ltm-1090-4-2-5387258) informs the layout only. The model has an extra axle. |
| Bulldozer | 15/16/14/14/13 | 72 | Preserve the worn cutting edge. Check the low tracks before adapting the [high sprocket layout](https://www.cat.com/en_US/products/new/equipment/dozers/medium-dozers/15969751.html). |
| Articulated hauler | 16/16/13/14/15 | 74 | Recover rear panel contrast. Compare tyre span and cab height separately from mirrors and beacon against [the dimension drawing](https://www.volvoce.com/-/media/aprimo/pdf/articulated-haulers/a40/product-guide-a40-stv-en-21-20064351-c.pdf?v=bIJ4Pw#page=9). |
| Wheel loader | 16/15/13/15/14 | 73 | Separate the steps from the [handrails](https://www.volvoce.com/-/media/aprimo/pdf/large-wheel-loaders/l120h/product-guide-l120h-t4f-en-22-20062971-e.pdf). |
| Crawler A | 15/15/13/14/14 | 71 | Check blade clearance and [boom hoses](https://www.volvoce.com/-/media/aprimo/pdf/crawler-excavators/ec220/product-guide-ec220-t3-en-a8-for-asia-20063554-c.pdf?v=Xsd1Pw). |
| Compact B | 15/15/10/13/14 | 67 | Reduce cyan reflections and verify the [compact cab and blade](https://www.volvoce.com/global/en/products-and-services/past-products/compact-excavators/volvo-c-d-d-pro-series/ec20d/). |
| Crawler C | 16/15/13/15/15 | 74 | Inspect the [track openings and hydraulic lines](https://www.volvoce.com/-/media/aprimo/pdf/crawler-excavators/ec220/product-guide-ec220-t3-en-a8-for-asia-20063554-c.pdf?v=Xsd1Pw) in motion. |

The initial review meshes had 261,042 to 664,122 triangles each. Reducing them to roughly 120,000 with permissive meshoptimizer collapses introduced dark streaks on the dozer blade and hauler. Protecting vertices with UV discontinuities removed those streaks. Rotating C’s node translation together with its geometry raised its minimum silhouette overlap from 98.565% to 99.738%. This measures agreement with the first review mesh across four fixed views, not resemblance to a real machine.

Godot NG 26443087b on Linux with eight llvmpipe workers in Compatibility at 960 × 760 alternated the isolated meshes in ABBA BAAB order. Each oblique block settled for three frames and measured eight. Across 224 frames per version the mean fell from 48.09 to 21.99 ms. C used a separate paired run after the translation fix. These numbers do not establish driving or Windows performance.

## Road lights and cockpit checks

All 34 fitted choices on 23 road cards now support a driver camera. The ambulance, police SUV, track coupe, monster truck, family hatchback and family sedan previously lacked this option. Switching views now changes the fitted exterior and host cockpit together. The dashboard and steering rig come from the host. This does not open or rebuild the opaque cabin of a downloaded exterior.

Eight choices on IDs 69, 72, 81, 82 and 84 previously projected a single dipped beam from between the lamps. Their host lens mesh combines two separate parts. At load time each half now supplies a centre in vehicle coordinates. Single central lamps retain their original centre.

On AMD Linux with Godot NG 26443087b the local vehicle gallery scenario drove all 34 choices, checking visible rolling tyres, front steering, steering-wheel rotation, dipped beams, brake, reverse and signal states and both driver cameras. With private assets disabled the gallery passed 86 road IDs and three special activities. The everyday car scenario reported zero failures. Twelve 960 × 760 cockpit views covered both drivers on the six newly enabled cards. The startup overlay temporarily overlaps the lower wheel in some views.

For each choice a separate graphical check isolated the fitted body and compared front off/on and rear off/brake/reverse/right signal frames. At 480 × 380, each expected half had at least 26 pixels differing by more than 28 channel levels. The right signal left the opposite half unchanged at that threshold. This measures working visible light zones, without certifying exact correspondence to the real lenses or full vehicle accuracy.

## Pearl electric sedan

The second local choice on card 9 uses the [smaller sedan dimensions](vehicle-dimensions.md#optional-road-bodies). The [visual comparison](https://recharged.com/articles/tesla-model-3-highland-vs-pre-refresh) shows the mismatch between the narrow front lights and earlier rear clusters. The first fit kept the original save ID and host cockpit. See the [revised cabin](#pearl-cabin).

The first private mesh had 48,000 body triangles and 1,056 liner triangles including 176 degenerate fan faces. Four invalid normals were repaired. Twelve fixed Linux camera comparisons gave 1.000 mask IoU across the badge and lighting changes. This measures silhouette stability only. Bob still reports 48 non-manifold edges on the body.

Godot NG 26443087b passed all 35 local selections. The new choice checks both driver crowns, tyre clearance, track, wheelbase and 235 mm tyres with 334.35 mm radius. Separate lamp captures across the fleet cover headlights, braking, reverse and one indicator direction. The initial overlapping rear zones were narrowed. On pearl, the paired lamps changed at least 72 pixels per side at 480 × 380 and the indicator changed 114 on one side.

## Crew cab pickup

Card 26 uses the existing pickup controls, suspension, steering and rolling tread. The private model follows the long four-door body, short open bed and tall dark grille in the [crew cab photographs](https://231cs.com/vdp/24601768/Used-2024-RAM-2500-Limited-Crew-Cab-SWB-4WD-for-sale-in-Lebanon-TN-37087). The [dimension comparison](vehicle-dimensions.md#optional-road-bodies) uses a related trim. The 1,732 mm track and 2,560 mm mirror span are fit estimates. The cockpit still uses the host interior.

The source has 4,971,602 triangles. The original local exterior had 43,921 plus 1,236 triangles for the liners and chassis rails. The first fit left fragments behind the tyres. A second cut clears the complete wheel sweep and adds inner arch returns. Removed the grille and tailgate badges, plate lettering and the baked building in the rear glass. Bob still reports 254 non-manifold body edges. Keep this score provisional.

Godot NG 26443087b on Linux passed 36 local gallery selections. Both pickup drivers clear the roof. The 33-degree steering sweep clears the liners and all four hub heights match their rolling radii. Across 12 fixed views the initial and revised silhouettes overlap by 98.56–99.56%. At 480 × 380, switching the headlamps changed 400 and 403 pixels, brakes 524 and 519, reverse 105 on each side and one indicator 211 on its side only. These checks cover operation and alignment. This first version had opaque glass.

### Crew cab glazing and seating

The [2024 interior photograph](https://jimgloverchevy.com/inventory/Used-2024-Ram-2500-Limited-3C6UR5SL9RG327475) informed the dark split front seats and console. Bob 1.3.1 built the front seats, headrests, rear bench, dashboard, door trim and mirror. Six transparent panes follow the original curved body surfaces. The exterior keeps the animated steering assembly and carries HTR 426 on both ends. The rear seat back is farther forward in this body, so passengers move 265 mm forward in exterior view and return to the original seats in cockpit view.

The first glazing pass obscured the driver behind a pillar. Moving the pillar, narrowing the window cuts near the mirrors and resizing the roof lining restored the side view and removed dark roof patches. In 14 fixed views, the opaque baseline and the new pickup with three rear passengers differed by at most one pixel per view in the nonzero alpha mask. At alpha above 120 the minimum overlap was 97.64% because windows now transmit light. Visual checks covered both plates, the glass and the seating. The new shell has 48,315 triangles including 1,792 for the cabin. The validator reported zero errors and a generated tangent warning. Bob reported 249 non-manifold edges on the body and seven on the glass. The interior alone is watertight. The new provisional score is 68/100, up from 61. The window finish and wheel arches still need work.

Godot NG 26443087b on Linux prepared 18 bays and passed all 38 installed driving choices. For both drivers, rays from the eyes hit transparent glass ahead and on both sides. Both palms were within 5 mm of their grips. A seeded free-drive check exercised rear seat placement through two camera changes.

Run the isolated pickup with identical passenger seeds in ABBA BAAB order on Linux llvmpipe at 960 × 760 with eight workers. After eight settling frames, measure 24 frames per block. Median block means changed from 42.96 to 43.62 ms at the front and from 39.80 to 39.47 ms at the rear. Primitives rose from 90,115 to 94,365 per frame. Block variation exceeded both timing changes. This test establishes no frame-rate improvement and does not measure city, Radeon or Windows performance.

## Yellow track coupe

The third body on card 13 retains the previous two choices. Use the [manufacturer drawings, page 4](https://www.press.bmwgroup.com/france/article/attachment/T0317563FR/461206#page=4) for the front and rear overhangs of 860 and 1077 mm and the tracks of 1617 and 1605 mm. The [wheel guide, page 7](https://www.bmw.com/content/dam/bmw/marketAU/bmw_com/all-models/specification_guide_2021/August/BMW_M4_Coupe_Specification_Guide-G82.pdf.asset.1629454606360.pdf#page=7) shows the dark double-spoke finish and 275/35 R19 front and 285/30 R20 rear tyres. The shared cross-spoke design approximates those wheels.

The front fenders were too narrow relative to the rear. Widened the shoulders without expanding the mirrors, removed the baked wheels, installed four liners and cleared the mirrored text, badges and duplicate plate. The first exterior retained opaque glass and the existing cockpit. Bob reported 90 non-manifold body edges at that stage. The twelve fixed camera comparisons retain 98.75–100% silhouette overlap after the changes. This measures the extent of the edit, not photographic likeness.

Godot NG 26443087b on Linux passed 37 road choices from the menu. Both drivers retained hand contact and roof clearance. Checked the swept tyre volume through 33 degrees of steering, separate front and rear sizes, axle positions and restoration of the host wheels in cockpit view. At 480 × 380 the headlamps changed 452 and 453 pixels, brakes 613 and 608, reverse 60 on each side and a single indicator 144 on the selected side.

### Yellow coupe cabin

The [coupe gallery](https://www.completecar.ie/car-news/article/10417/2021-BMW-M4-Coupe-image-gallery) and [bucket seat reference](https://www.autoscout24.ch/de/d/bmw-m4-competition-xdrive-coupe-20869588) guided the window outline and bolstered seat design. Bob produced the cabin around the measured steering centre at (−347, 865, −250) mm. Six panes replace opaque sections of the shell. The first cabin floor reached the rear tyre clearance margin. Moving its back edge from 1,116 to 1,057 mm cleared both wheels without moving the hubs. The stock cockpit remains available.

Meshoptimizer reduced the shell from 42,879 to 35,105 triangles including the new cabin and liners. Reordering preserved every oriented triangle and vertex attribute. The GLB validator reported one tangent generation warning and zero errors. OpenCV outer contour IoU including glass was at least 0.99961 across six fixed Godot NG views versus the previous body. The gallery checks both drivers' forward and side sightlines, headroom and hand contact, plus steering and wheel clearance. The menu uses a new daylight road capture.

In a Linux llvmpipe Compatibility replay at 960 × 760, the installed mesh used 60,609 primitives versus 67,951 and 92 draw calls versus 87. Four interleaved blocks per version per view used eight warm-up frames and twenty measured frames each. Median block frame time changed from 34.79 to 28.14 ms front three-quarter and 30.48 to 29.54 ms rear three-quarter. Shared CPU load varied. These isolated software results cannot establish city FPS or hardware performance.

### Yellow coupe steering wheel

[Comparison](../verification/yellow-steering.jpg) with the previous wheel on the left. The [interior photograph](https://hips.hearstapps.com/mtg-prod/65c4005284324000080beb15/2021-bmw-m4-interior-8.jpg) shows three spokes, paired switches, a padded center and small red controls. The game uses an unbranded center ring. The switches are decorative.

The new single surface replaces the two independently drawn parts. The imported pivot retains its 25° rake and the hand targets stay at 135.9 mm from the center with a 15 mm grip section. The 302 mm diameter matches the game's existing hand spacing. The first pass drew too many triangles through the windshield. The revised mesh uses a 0.15 detail bias. At full detail it has 1,336 triangles versus 1,308 originally. The old bar is excluded from drawing and shadows. Cockpit pillars and mirrors use a warm yellow default, with workshop paint taking precedence on the host.

[City replay measurements](../test-reviews/yellow-steering.csv) on Godot NG 28e967b39 with Linux Compatibility, integrated Radeon, 960 × 760, 52° field of view and seed 74. Each run compares the original and revised wheel in the same scene. Move the camera 32 cm at the front and rear of the stopped car. Each block settles for eight frames and measures 48. Exclude one warm-up pair per angle, then compare medians of eight block means per condition. The second launch reverses the order. The cockpit paint correction followed these exterior runs.

| Run | View | Frame ms before → after | Draws before → after | Primitives before → after |
| --- | --- | ---: | ---: | ---: |
| yellowBA | Front | 14.72 → 15.11 | 3443 → 3440 | 523254 → 521767 |
| yellowBA | Rear | 18.38 → 19.46 | 3713 → 3713 | 853133 → 852173 |
| yellowFinal | Front | 11.87 → 11.76 | 3443 → 3440 | 523255 → 521766 |
| yellowFinal | Rear | 15.70 → 15.88 | 3715 → 3711 | 853165 → 852141 |

The second capture process was terminated during shutdown after all samples and images were saved. All four comparisons submitted fewer primitives. The draw reduction is small and frame time varied between runs. No repeatable FPS gain is established.

The first two rows show close exterior views. The final rows use the game's driver camera with Axel facing forward and Alma steering. The first cockpit pass hid the instrument centers. Lowering the cockpit pivot 80 mm while retaining the exterior position lets the driver see the two central needles with the wheel centered. The rim still covers some tick marks, and spokes cross the instruments during turns. The gallery test casts a segment to each needle pivot for both drivers and checks grip section, finish, pivot axis and hub visibility across camera changes.

The fitted gallery drive passed for both variants on Godot NG 28e967b39 and 26443087b. The yellow coupe retained both drivers' grip to within 0.01 mm through alternating turns in a separate scripted run. A saved blue finish was restored on the host surfaces and removing it restored yellow, including the dirt overlay. The Tripo exterior texture remains fixed. Detail rises from 74 to 75. Metallic paint remains the limiting axis at 68.

### Triangle order on the yellow coupe

The 4,899,252-triangle input became 41,999 body and 880 liner triangles. Compare that same fitted mesh before and after meshoptimizer vertex-cache and fetch reordering with 16-bit body indices. All triangle records match including winding, positions, normals and UVs. The file shrank from 9,166,412 to 8,914,420 bytes.

Use the moving vehicle replay at 960 × 760 on Linux Radeon OpenGL Compatibility, vsync off and fixed 60 Hz simulation steps. Hold the city and move the coupe through the same 48 poses after 12 settle frames. Compare eight blocks per version per view in ABBA BAAB order repeated twice, then reverse the order in a fresh process. Values are median block means in milliseconds.

| Run | View | Original | Reordered | Draws per block for both |
|---|---|---:|---:|---:|
| First | Rear | 11.792 | 11.040 | 148368 |
| First | Front | 8.943 | 8.008 | 133822 |
| Reverse | Rear | 13.479 | 12.226 | 145728 |
| Reverse | Front | 12.831 | 11.412 | 131032 |

All eight paired start and end captures matched byte for byte. Scene draw totals varied between processes, so compare only within a row. This supports retaining the optimized coupe locally. Full gameplay and Windows performance remain unmeasured.

## Parking a fitted road vehicle

The player can leave a fitted car, pickup or van and see the same exterior in the parking space. The parking copy shares the body mesh and textures. It keeps the fitted wheels and the optional police roof bar, with independent lamp settings so braking or reversing cannot leave the parked lenses lit. The standard parking footprint and door logic remain in use. This applies after parking within the session. Bays show the original model until background fitting completes. See [restoring local vehicle choices](#restoring-local-vehicle-choices) for checkpoint behaviour. The ambulance, fire vehicles, tractors, refuse truck and monster truck retain the previous parking system.

On Linux with the private pairs installed, run the vehicle gallery with `-- --local-bodies`. It checks the parked mesh, wheel positions and idle lamps after both cockpit and exterior use. A separate street test exited from the cockpit and re-entered each of 28 choices on 18 cards at the same road position. Compare 56 pairs of driven and parked images in two fixed views. The retained police bar and estate lettering are visible. The idle images differ slightly from the driving views, including the rear lamps.

## Fleet mesh replay

Compare the existing and reordered first body surface for 34 local models across 35 road choices. The two SUV roles share one file. One earlier coupe was already optimized and a classic body had shared accessors, so both stayed out of this run. Compare sorted triangle records including winding, positions, UVs and normals on every primitive. Check embedded image bytes, materials, nodes and mesh assignments separately.

Run the pinned Linux build on Radeon OpenGL Compatibility at 960 × 760 with vsync off and fixed 60 Hz simulation steps. Hold the city still and replay 20 moving poses after six settle frames per block in ABBA BAAB order from front and rear angles. Compare median block means within each view. Require equal draw totals per view, identical start and end images, lower time in both views and at least 3% reduction across their combined times for every use of a file.

Sixteen files passed, saving 2,389,784 bytes. The median reduction across this selected subset was 8.2% (range 4.1–15.1%). The test does not measure citywide FPS or Windows performance. The shared SUV stayed unchanged because the police fit did not repeat the civilian gain. Three choices had capture differences and kept their originals. The private replay folder retains the source copies and individual results.

## Restoring local vehicle choices

Store the body choice for each multi-body card in the road checkpoint. Use the same stable vehicle key as the rest of the checkpoint and an installed body name. Neither the order of the previews nor the number of installed variants is a save identifier. Only names from the current card's installed list can be restored. An older save, missing model, wrong type or name from another card falls back to the first installed choice. With no local pairs the regular vehicle remains available.

Run `tests/profile_resume.gd` with `-- --local-bodies` in a fresh profile with the local pairs. Choose the second police SUV and third coupe, leave the coupe, save on foot, switch profiles and change the preview before continuing. Check the restored icon, counter, parked body, re-entry and invalid choices. Run the ordinary profile scenario without local assets as well.

Three separate Linux launches saved on foot beside the yellow coupe, restored it with the counter at 3/3, and reopened the same checkpoint with that GLB absent from a separate test directory. The first installed coupe appeared at 1/2. Both 960 × 760 captures showed the player beside the car.

This restores the gallery choices and the active vehicle on foot or behind the wheel. See [background parking bay assembly](#background-parking-bay-assembly) for the other bays.

## Background parking bay assembly

The optional editor fleet now fills visible parking bays in camera-distance order. A single worker decodes a GLB at a time. The main thread checks the selected key, bay visibility and distance culling again before installing the result. Unavailable bodies leave the existing vehicle usable. The game keeps the original host, door location, collision footprint and save ID. On entry, the driving rig uses its own steering and lights. Specialist rigs remain separate.

Use the private gallery driving scenario with `-- --local-bodies`. Check that loading the 18 parked cars leaves the active player model and its wheel nodes unchanged. Exercise all 38 road choices. In a separate graphical comparison, align each of the 28 supported variants with its driving rig and compare front and rear views. All 112 hub positions agreed within 1 mm. Capture differences include the driver and idle lamp state. The private checks do not qualify these assets for public distribution.

### Main thread assembly cost

Measure one main-thread installation per bay with the Linux Radeon Compatibility renderer, 960 × 760, vsync disabled, fixed 60 Hz simulation. Force all 18 bays visible. These figures exclude worker time and refer to the installation call, not the complete frame.

| Approach | Median ms | Maximum ms |
|---|---:|---:|
| Import on worker, create scene and rebuild host on main thread | 21.53 | 67.02 |
| Pack on worker, rebuild host on main thread | 7.44 | 65.96 |
| Pack on worker, reuse parked wheel geometry | 3.64 | 10.52 |

Generating extra mesh levels in the worker did not consistently improve the five parking views and was dropped.

Background imports cap parked textures at 1024 pixels and add mipmaps. Driving textures retain their original resolution. Five fixed views showed little visual change relative to full-size mipmapped textures. The final installation took 4.16 ms median and 11.73 ms maximum. A simplified shader helped only one view and was discarded.

### Parking rendering cost

Compare all original and all fitted bays in ABBA BAAB order. Each block settles for 12 frames and measures 32 frames. These are medians of four block means per condition on Linux, with the same renderer and all bays visible. Four views were slower despite fewer draw calls. Windows remains unmeasured.

| Camera | Original ms | Fitted ms |
|---|---:|---:|
| Civilian SUV | 10.33 | 10.07 |
| Police SUV | 10.00 | 11.89 |
| Wing coupe | 9.27 | 11.11 |
| Estate | 10.76 | 11.68 |
| Muscle coupe | 8.46 | 11.04 |

### Single-pass parking textures and distance detail

Only the background importer tags its GLTFState for smaller textures. A GLTFDocumentExtension builds the mip chain during decoding, before the first upload. Unmarked imports keep their original texture handling. Drain pending renderer work while joining the worker at shutdown. A blocked main thread could otherwise leave a worker waiting for the next frame. In a separate graphical shutdown replay, all 28 imports finished when stopped 30 ms into each job without another frame.

The pinned engine's ImporterMesh uses [meshoptimizer](https://github.com/zeux/meshoptimizer) to generate detail levels for the first mesh of each background car. Existing detail levels are preserved. Wheel assemblies, separate fittings and driving meshes keep their geometry. A car copied directly from the player on exit still shares the driving mesh.

The earlier five-view comparison against original vehicles could not isolate the effect of distance. These checks compare the same local bodies at full detail and at the renderer's selected detail. No source GLBs were changed.

- Linux headless, same five bodies in ABBA BAAB order. Across 20 calls per condition, median decode and pack time fell from 240.42 to 133.92 ms with single-pass textures alone. Repeating against the original importer with distance geometry included measured 255.33 to 195.84 ms. These are preparation times, not frame times.
- Compatibility with llvmpipe at 960 × 760. All 84 texture data hashes matched and five texture-only render pairs were byte-identical. Compare each of the 28 detached bodies at five fixed angles, with different light on the last two. At a 1 px threshold the lowest silhouette overlap was 99.96% in the near view and 98.94% across 140 pairs. The latter was the distant yellow sports car. This measures fidelity to the existing meshes, not to real vehicles.
- A separate row of five shells at 40 m dropped from 245,717 to 111,843 rendered primitives. Median frame time across four 12-frame blocks fell from 65.91 to 47.99 ms. At 7 m both drew 235,161 primitives with identical pixels and the second condition was slower (33.61 to 40.84 ms). The isolated row excludes the city and wheels.

In the full city, enable all 18 bays and shadows and compare just the primary panel at full detail (LOD bias 1000) with normal selection (bias 1). The camera, all other meshes and the 1 px viewport threshold remain fixed. On Linux llvmpipe with ten workers, alternate ABBA BAAB, settle two frames and measure eight per block. The table gives median block means. Differences exceeding 12 in any colour channel covered at most 0.023% of each frame.

| Camera | Full primitives | Selected primitives | Full ms | Selected ms |
|---|---:|---:|---:|---:|
| Civilian SUV | 774,782 | 774,782 | 142.72 | 148.83 |
| Police SUV | 958,202 | 782,494 | 131.02 | 134.92 |
| Wing coupe | 866,812 | 751,970 | 122.49 | 120.46 |
| Estate | 722,100 | 722,100 | 100.31 | 95.90 |
| Muscle coupe | 559,809 | 513,753 | 102.75 | 96.47 |

Frame times varied even at identical primitive counts. Both the shorter ABBA pass and the longer run reduced primitives in the same three views. The police SUV frame-time change reversed sign. These software measurements establish a geometry reduction and faster background preparation. Overall city FPS on the Radeon and Windows performance still need measurement.

The local gallery scenario verified 18 occupied bays and exercised all 37 road choices through selection, motion, steering, braking and reverse. With the parking hook registered, unmarked imports retained 27 paint maps at 2048 pixels wide and one at 1536.

## Striped fastback

The fifth local choice on the muscle coupe card uses the [1967 GT500 dimensions](https://www.ultimatecarpage.com/spec/204/Ford-Shelby-Mustang-GT500.html), [period specifications](https://www.1967shelbyresearch.com/reference/1967-shelby-gt-specifcations.asp) and [road test](https://www.caranddriver.com/reviews/a15142285/1967-ford-mustang-shelby-gt500-road-test/) as family references. The low driving lights and spoiler follow the [custom body](https://www.classicdriver.com/de/car/ford/mustang/1967/706184). The [period inboard lights](https://rmsothebys.com/auctions/as13/lots/r122-1967-shelby-gt500/) differ from this conversion.

Scaling the download by length alone produced a 2,015 mm wide, 1,412 mm tall car. The fitted shell measures 4,740 × 1,801 × 1,311 mm. The wheel pivots give a 2,743 mm wheelbase and 1,473 mm tracks. Separate rolling wheels replace the static tyres. Liners close the arches. The driver sits lower and keeps the moving steering wheel. Both sides have two brake cells, an outer indicator and a round reversing light.

Mesh simplification and rebaking colour, normal and metallic/roughness maps reduced a 4,961,632-triangle source to a 49,055-triangle fitted shell including liners. The GLB validator reported one warning about runtime tangent generation and zero errors. In twelve fixed Linux Radeon views, alpha-mask intersection over union against the dense fitted version ranged from 0.99157 to 0.99848. This measures simplification fidelity only. The visual score still reflects uneven lower trim, window edges and wheel design.

Godot NG 26443087b on Linux prepared 18 parking bays and passed selection, driving, steering, braking and reverse for all 38 installed choices. The fastback checks include both drivers, wheel clearance and the four pivot positions. The city thumbnail uses the clear side of the street by the pizzeria.

In a separate isolated vehicle replay, alternate the dense fitted shell and installed shell in ABBA BAAB order. Use Linux llvmpipe with eight workers at 960 × 760, settle eight frames and measure 24 frames per view per block. Median block means fell from 69.46 to 25.33 ms at the front three-quarter angle and from 68.88 to 22.85 ms at the rear three-quarter angle. The renderer reported 551,595 and 65,371 primitives per frame respectively for the dense and installed versions. These timings apply only to this vehicle comparison. Full city Radeon and Windows performance remain unverified.

## Working pumper locker

The driven local fire engine used to switch to the stock exterior as soon as the hose came out. The revised private body has a recessed right-hand bay. Thirty slats follow the original lift over 1.46 m and turn under the roof. The hose, equipment case and couplings sit behind the blind. Both work lights follow the original controller. Cockpit view restores the native positions. Older files keep their previous fallback. This change covers the default driven pumper only.

The [Sala Brand BAS 4 delivery](https://salabrand.se/slackraddningsbil-typ-bas-4-levererad-till-ornskoldsviks-raddningstjanst/) informed the silver shutter and compartment layout. The game keeps its coiled canvas hose and adds folded spares instead of reproducing the two high-pressure reels. The provisional score rises from 62 to 68. Surface finish remains the weakest aspect, especially around the windows and adjacent painted shutters.

Six fixed closed views gave silhouette IoU from 0.997144 to 1 against the previous body. The opposite side stayed identical. The closed frame after a full cycle matched the initial closed frame byte for byte. The new mesh has 53,484 triangles, up from 51,545.

### Locker rendering checks

Linux Godot NG 26443087b, Compatibility, llvmpipe with eight workers, 960 × 760. The camera kept the same orthographic framing at two distances. The city was frozen and masked. Each result is the median of four block means, alternating old and new in ABBA BAAB order with eight settling frames and 24 timed frames per state.

| View | Closed before → after (ms) | Open before → after (ms) |
|---|---:|---:|
| Near | 35.31 → 36.13 | 61.89 → 38.25 |
| Farther, clear of buildings | 38.47 → 37.05 | 63.95 → 37.08 |

Open draw calls dropped from 1,082 to 179 because the fitted body stays in place. Closed draws rose from 149 to 150 with no consistent timing gain. Two earlier distant runs at the station hid the rear wheel and hose even with occlusion disabled on the second attempt. Both were excluded. Moving both versions clear of the buildings restored the full truck at the same camera offset. These isolated software timings do not establish city frame rates, Radeon performance or Windows results.

The installed fleet passed all 38 driving choices and 18 parked setups. The gallery checks partial and full travel, work lights, equipment clearance, cockpit changes and closure. A separate local marina run opened the bay during the hose test and closed it after driving seven metres away. The stock locker scenario still passed. The shutter does not resolve the [reference dimension differences](vehicle-dimensions.md) or the existing non-manifold edges on the body skin.

## Short wheelbase pickup

The [museum pickup](https://www.thehenryford.org/collections/explore/artifact/366637) supplies a 110-inch wheelbase and the [1956 auction gallery](https://bringatrailer.com/listing/1956-ford-f-100-163/) provides a second period comparison. This is the short-bed 1956-style Tripo option on card 82. The original host remains a different pickup. The domed hubcaps, narrow ivory sidewalls and plain pressed panel are design choices. No lettering was copied.

The first version had open wheel wells, a distorted rear bumper and unreadable tailgate lettering. The revised bed has a rolled upper rail, hinges, a recessed centre and a rounded step bumper. Six transparent panes reveal a bench and instruments. The bench position and driver size keep both shoes above the footwell. The steering wheel moves 178 mm towards the seat and 44 mm up for the exterior. The original rim and seat positions remain available in the cockpit.

The old mesh failed 391 triangle checks against the conservative wheel envelope. This counts triangles inside the safety margin, not separate collisions. The revised arches have curved liners and recessed backing. The steel wheels use the existing rolling pivots. The first rim trial faced inward, so the gallery now checks which way the caps face.

Six fixed OpenCV comparisons gave silhouette IoU from 0.9190 to 0.9877 with the previous version. The frontal comparison includes the newly transparent glass and removal of the boots that previously extended below the cab. The GLB now has 49,730 triangles, down from 50,150. Validation found no errors and one generated-tangent warning. Bob reports residual non-manifold edges on the body and glazing. The replacement tailgate looks cleaner than the surrounding paint and the grille still needs work. Material quality limits the provisional score to 68.

Linux Compatibility with eight llvmpipe workers at 960 × 760, isolated truck, fixed lighting and ABBA BAAB order. Each view used eight settling frames and 20 timed frames per block. The median of four block means changed from 28.63 to 27.26 ms at the front quarter and 26.10 to 25.53 ms at the rear quarter. The changes are small compared with the timing spread. Submitted primitives dropped from 67,228 to 65,236 and draw calls rose from 53 to 56. This does not establish a hardware, city or Windows frame rate improvement.

The installed gallery passed all 38 driving choices and 18 parked setups. The pickup checks cover the 4,801 × 1,930 × 1,918 mm exterior, 2,794 mm wheelbase, 373 mm rolling radius, clearance through 33 degrees of steering, four sightlines per driver, both feet above the floor and both palms on their grip markers. A new menu image shows the finished truck at the crossroads.

## Panel van glazing and cargo doors

The [2007 reference](https://www.njuskalo.hr/dostavna-vozila/renault-master-dci-120-oglas-27003556) and [medium van measurements](#medium-panel-van) guide the revised camper option. The private model retains the 5399 mm length and 3578 mm wheelbase. Four pressed recesses replace the rippled side panels. A fixed sliding-door rail and handle sit on the passenger side. Five transparent panes reveal the seats, dash and moving steering wheel. Older single-surface bodies keep their previous steering visibility.

Six fixed Godot views at 960 × 760 gave silhouette overlap of 0.995 or better against the previous fit. In the sunlit side view, OpenCV measured the strongest downward grayscale drop in rows 270–295 at each column across each upper pressing. Edge height standard deviation fell from 0.65 to 0.40 px over columns 199–367 and from 0.84 to 0.50 px over 428–537. Both drivers had at least 290 mm of headroom, three clear sightlines and both palms within 5 mm of their steering targets. Lower sill shading and rear seams remain uneven.

The model dropped from 51,397 to 50,749 triangles. Validation reported zero errors and a generated tangent warning. In isolated Linux Compatibility renders on llvmpipe, draw calls rose from 86 to 91. Median front and rear oblique frame times changed from 37.02 to 37.53 ms and 33.04 to 39.76 ms respectively across four interleaved blocks per version and angle, each with eight warmup and twenty timed frames. This software run shows a cost and cannot establish Radeon or Windows performance.

## Pearl cabin

The locally installed white electric sedan keeps the [manufacturer dimensions](https://www.tesla.com/ownersmanual/model3/en_gb/GUID-56562137-FC31-4110-A13C-9A9FC6657BF0.html) within 2 mm. The three side panes per flank, windscreen and rear glass reveal two front seats, a rear bench, dash, display and steering column. The driver's steering wheel follows the original rig. The host cockpit remains available in first person. The rear lights still use the earlier outline described in the [reference comparison](#pearl-electric-sedan).

Bob supplied the cabin geometry. Removing 176 degenerate liner faces and simplifying the body and glass with [meshoptimizer](https://github.com/zeux/meshoptimizer) reduced the complete private mesh from 49,056 to 29,092 triangles. The wheel arches, mesh borders and dimension extremes were protected during simplification. Validation reported a generated tangent warning and no errors. Bob still reports 47 non-manifold body edges.

In six fixed 960 × 760 views the filled outer contours including transparent glass retained at least 0.9994 IoU with the original. With alpha above 0.4 the raw masks reached a low of 0.9582 in the front oblique view as the glass became transparent. This only measures changes from the earlier model. The gallery checked all 38 local selections, both driver sightlines, headroom and grip, including hand contact during steering and return to centre on the active driver.

The isolated Linux Compatibility view with llvmpipe submitted 61,966 primitives instead of 80,980, with 124 draw calls instead of 118. The short comparison (four interleaved blocks per version and angle, eight warmup and twenty timed frames) showed slower front and rear medians, 16.39 to 23.06 ms and 14.98 to 19.12 ms. Repeating on CPUs 8–15 with six software rasterizer threads, eight blocks per version and angle, twenty warmup and eighty timed frames gave 37.72 to 36.22 ms and 34.73 to 33.64 ms. The background workload varied. Neither comparison establishes a city driving, Radeon or Windows speedup.

## Shared luxury SUV

The local luxury SUV and the second police SUV share a body. The default police SUV and the station vehicle are unchanged. The [launch photo gallery](https://newsroom.bmwgroup.com/global/the-new-bmw-x5-m-and-bmw-x5-m-competition-the-new-bmw-x6-m-and-bmw-x6-m-competition), [2019 specifications](https://www.press.bmwgroup.com/global/article/attachment/T0301292EN/439567#page=1) and [dimension drawing](https://www.press.bmwgroup.com/global/article/attachment/T0301292EN/439567#page=7) guide this family match. The [updated measurements](vehicle-dimensions.md#optional-road-bodies) distinguish mirror width from body width. Both vehicles now use a 2972 mm wheelbase, 1699 and 1688 mm tracks, and 295/35 and 315/35 tyres with nominal radii of 369.95 and 376.95 mm. The split-spoke wheels share rubber and alloy surfaces across all four pivots. The cockpit restores the original wheels and controls.

The original civilian passenger followed the stock seat height and protruded above the roof. The revised exterior lowers the passenger group by the same 130 mm as the driver. New glass, Bob seats, console and dash reveal the steering rig. The police fit moves the driver back 87 mm and aligns the wheel with both drivers. The original police seat height adjustment put Alma's forward sightline below the new windscreen. The revised fit clears it. The roof bar now follows the taller body in driving and parked views.

The private GLB dropped from 36,750 to 27,789 triangles including the new lined arches and cabin. Meshoptimizer preserved borders while reducing body and glass geometry. The validator reported no errors and a generated tangent warning. Bob still reports 204 non-manifold edges on the main surface. The source grille, sill trim and bumper paint need further cleanup.

Godot NG 26443087b passed all 38 local selections and prepared 18 parked bodies. Checks include both drivers' forward and side sightlines, hand targets, passenger roof clearance, the roof bar location, and the tyre envelope with a 5 mm margin. In the fixed 960 × 760 right side view, count transparent pixels above the hubs within 68 px of (265,455) and (695,455), excluding rows 452 and below. The sum fell from 3,954 to zero on the civilian body and from 2,978 to zero on the police version. Across six views per variant, filled outer mask IoU against the old body ranged from 0.859 to 0.921. The corrected dimensions intentionally change the silhouette.

Before the final fender paint blend, the Linux Compatibility comparison used llvmpipe, fixed cameras and lighting, four interleaved blocks per body and angle, eight warmup and twenty timed frames per block. The civilian front and rear oblique medians fell from 45.16 to 34.12 ms and 46.03 to 32.47 ms, with 177 to 133 draw calls. The police medians fell from 37.26 to 32.89 ms and 36.91 to 31.17 ms, with 69 to 67 calls. Concurrent CPU load varied. These are isolated software renders. Full city, Radeon and Windows performance remain unverified.

## Default patrol cabin

Compared the default body with [Volvo’s dimensions](https://www.volvocars.com/uk/support/car/xc60/19w46/article/766ee075f0e03896c0a8015109ee0749/), [approved tyre sizes](https://www.volvocars.com/hk/support/car/xc60/18w17/article/73e14f8cc7f8d151c0a81f6f7932e5d8/60400669c7f94b23c0a81f6f6b2f876c/527f61159a2764efc0a80151360cbea0/) and [the Sveriges Radio patrol photograph](https://www.sverigesradio.se/artikel/kameror-inne-och-ute-sa-ser-polisens-nya-bilar-ut). The previous model measured 4923 mm long and 2297 mm across the mirrors. The new shell measures 4688 × 2117 mm, 1658 mm to the antenna and 1728 mm to the warning bar. The 19-inch setup uses 235/55 tyres, 1653/1657 mm front/rear tracks and a 2865 mm wheelbase. These are civilian reference dimensions. Exact police equipment and the wheel design remain approximations.

Bob supplied the fitted seats, headrest posts, dashboard, column and floor behind eight transparent panes. The exterior steering wheel moves with the seat. The emergency unit retains its crew and steering controls. The station display, response unit and player share split spokes and lined arches. Fixed the inward-facing station alloys found in the initial yard capture. The sill treatment follows the door slope. The warning bar now flashes at the actual roof position. In the fixed daylight view the two phases raised the blue channel by more than 45 levels in 51 and 237 separate pixels, with 288 in steady mode.

Meshoptimizer reduced the complete GLB from 49,252 to 37,589 triangles including the inset grille. GLB validation reported no errors and one runtime tangent warning. The six silhouette comparisons measure the intentional size change. They cannot establish likeness to a photograph.

The Linux Godot NG 26443087b Compatibility replay used llvmpipe at 960 × 760 with four interleaved blocks per model and view, eight warm-up frames and twenty measured frames per block. Primitives fell from 77,582 to 57,971 and draw calls from 67 to 65. Median block frame time changed from 37.81 to 26.03 ms front three-quarter and from 36.22 to 24.61 ms rear three-quarter. The smaller corrected body occupies fewer pixels at the locked camera and shared CPU load varied. These isolated results do not establish city FPS or Windows performance.

The first station run failed because the yard aligned the old tyres before replacing them. Installing the new wheels first restored asphalt contact within the unchanged 1 mm tolerance. The station gates, display-distance and 38-choice gallery scenarios passed with the installed private pair. The gallery checks all four wheel orientations and positions on player, yard and response models, emergency driver grip, player sightlines and steering clearance.

## Red coupe cabin

The [side reference](https://player.hu/auto-motor-2/bmw-m3-e30-sport-evolution-1990-red) and [Sport Evolution gallery](https://munichlegends.co.uk/item/bmw-e30-m3-sport-evo-73375/) guided the window surrounds and sill profile. The [interior notes](https://bmwmregistry.com/model_faq.php?id=8) give context for the sports seats. Retain the imported cabin, add two missing door panes and split the windscreen, rear screen and quarter windows from the opaque panels. Replace the fixed wheel with the working steering rig and a Bob column. The old one-surface body keeps its previous fit.

The first seat position left 23 mm above the hair. Lowering it by 49 mm gave both drivers about 72 mm. Both reached the rim within 5 mm and their forward and lateral eye rays hit glass. The steering sweep cleared all four arches. Of four city captures, the waterfront road kept the coupe clear of poles and traffic.

The RMS distance in width from the chosen sill cross section fell from 7.52 to 2.03 mm across the exported lower side vertices within 0.65 m of the centre along the car, 0.20 to 0.45 m high and over 0.73 m from the centreline. This measures smoothness against a design profile, not accuracy to factory drawings. Six fixed views retained at least 0.9988 outer silhouette IoU including glass. The private model went from 43,601 to 28,931 triangles with meshoptimizer. glTF validation reported zero errors and a warning about generating tangents at load time.

Godot NG 26443087b on Linux with llvmpipe at 960 × 760 drew 62,643 primitives instead of 76,581 and used 121 calls instead of 117. Four interleaved blocks per body and angle, each with eight warmup frames and 20 measured frames, gave median front three-quarter times of 35.28 to 29.97 ms and rear three-quarter times of 32.26 to 32.10 ms. Other tasks shared the CPU. The rear difference is inconclusive. These isolated views establish neither city frame rates nor Radeon or Windows performance. The material score rises from 63 to 68 for working glass but remains limited by mottled paint and bright window trim.

## Turbo saloon cabin

The [1977 model listing](https://www.carandclassic.com/l/C1943842) and the [period brochure](https://www.vintagesaabmanuals.org/uploads/1/9/1/5/19154273/1978_saab_99_turbo_brochure.pdf.pdf) informed the window shape. The exact trim and year remain uncertain. The private model had six open windows. In the pinned engine both characters' forward and lateral eye rays hit opaque body geometry. The revised fit raises the driver 221 mm and moves the seat 65 mm back. A Bob column connects to the animated steering wheel. The revised mesh replaces the fixed wheel, adds curved glazing, smooths hanging underside fragments and replaces lettering on the wings and grille with plain trim. The registration and wheel fit remain unchanged.

- The original shell let 30,695 rays escape from the revised driver position and 24,281 from the rear seat. The first panes missed four rays at the lower pillars. After extending the edges, all 125,280 samples hit the exported mesh. The sweep used half-degree steps around the horizon from −21° to +22° elevation. This checks sampled coverage only. Separate glass surface checks cover both drivers and all three rear panes.
- Both characters cleared the roof by about 148 mm in world space. Stationary grip error was below 0.01 mm. The gallery checks grip during turns and on returning to centre. Four city views exposed one obstructed shot and one with a vehicle behind the roof. The new card uses the unobstructed street view by the brick buildings.
- Six fixed views and OpenCV difference maps gave exterior silhouette IoU from 0.9845 to 0.9972 against the previous mesh. The underside changed deliberately. This measures shape retention, not similarity to a photograph. Material quality still limits the provisional score to 68 because of uneven rear quarter reflections and bright bonnet highlights.
- Meshoptimizer reduced the revised shell to 33,634 triangles including glazing and trim, down from 49,668 on the old model. Validation reported zero errors and a warning about runtime tangents. Godot NG 26443087b on Linux with llvmpipe at 960 × 760 submitted 62,702 primitives instead of 78,024 and 120 calls instead of 113. Four interleaved blocks per version per view with eight warmup and 20 measured frames gave median front three-quarter times of 26.96 to 25.92 ms and rear three-quarter times of 24.59 to 28.47 ms. The latter regressed in this run. Other work shared the CPU. Repeat on an idle Radeon before drawing conclusions about city performance. Windows remains unmeasured.

### Steering and road wheel rendering

The [brochure cover and wheel photographs](https://www.vintagesaabmanuals.org/uploads/1/9/1/5/19154273/1978_saab_99_turbo_brochure.pdf.pdf) show the stepped alloy ribs. Keep the 1,680-triangle close wheel and generate distance levels once for the turbo saloon and orange fastback. In the glazed turbo cabin, draw the three spokes and hub together on the rotating pivot. Keep the rubber rim independent for hand placement. Cockpit view restores the original parts. The gallery checks faces within 0.5 mm, materials and visibility before, during and after a camera switch for this assembly and the rally wheels. All 40 local driving choices passed.

Tested Godot NG 26443087b on Linux with Radeon integrated graphics, Compatibility at 960 × 760. The same loaded car alternated between original parts with full road wheels and grouped steering with wheel detail levels. A first pass added 288 primitives in street views. Using a 0.5 detail bias on the exterior steering assembly reduced both counts. In six isolated OpenCV comparisons, all silhouette masks matched and maximum channel change was 7/255. Front and rear street captures had 3 and 15 pixels respectively with channel differences over 10/255.

| Fixed street camera | Draw calls | Submitted primitives | Median ms before → after |
|---|---:|---:|---:|
| Front quarter | 807 → 801 | 412,826 → 412,738 | 11.207 → 11.073 |
| Rear quarter | 737 → 731 | 188,629 → 188,541 | 12.106 → 12.101 |

Each camera used ten alternating ABBA and BAAB groups, eight warmup frames per block and 20 measured frames per block. The revised car won five groups out of ten in each view. Background traffic was hidden and simulation stopped. These results establish a smaller rendering workload. They do not establish a reliable driving FPS gain. The earlier software run with repeated vehicle loading was slower, and switching in place gave mixed timings.

A longer isolated Radeon replay used 40 blocks per version and angle, 96 measured frames each. Median front quarter time went from 1.424 to 1.418 ms, rear quarter from 1.429 to 1.446 ms and distant rear from 1.197 to 1.167 ms. Calls fell from 120 to 117. Near primitive counts fell from 62,702 to 62,658 and distant counts from 54,826 to 51,400. The small rear-quarter slowdown warrants checking during normal driving. Windows remains unmeasured.

## Rally coupe cabin

The [museum entry](https://www.petersen.org/vehicle-spotlights/audi-quattro-s1-e2-9d5r4-ttnff-yw2fg), [profile](https://commons.wikimedia.org/wiki/File:W-Roehrl_(7).jpg) and [festival car](https://commons.wikimedia.org/wiki/File:1985_Audi_Sport_Quattro_S1_E2.jpg) provide period references for the competition cabin, glazing and raised wing. The trim and original game livery are interpretations. The wing ends, rough auxiliary light surrounds and thin mudflaps still limit the result.

The original cabin was empty. Split six panes from the opaque shell, fit two bolstered seats with runners, a dashboard and a braced hoop using Bob. Raise the driver 55 mm and retain the working host steering wheel. Tighten the seat joints after the first fit. Shape the trailing edge around a continuous rolled lip. The fitted envelope remains 4,223 × 1,880 × 1,333 mm to the nearest millimetre including the road clearance. The axle spacing remains 2,224 mm. Meshoptimizer reduced the body from 40,964 to 29,862 triangles including the cabin. The exported GLB validated with zero errors and one runtime tangent warning.

The gallery checks all six panes, both drivers’ sightlines and steering grip, the wing at 15 transverse stations, rolling tyres, wheel house coverage and steering clearance. Both drivers retained about 143 mm above their hair. The original host supplies the cockpit. Group the 15 spokes and five bolts on each hub into two surfaces using their active materials, with generated distance detail. The gallery compares every triangle vertex with the originals within 0.5 mm and verifies visibility before, during and after cockpit view.

### Rally rendering checks

Six fixed views with OpenCV heatmaps retained 0.9932 to 0.9995 exterior silhouette IoU including glass. This measures the change from the previous in-game model, not photographic accuracy. Four city views included one blocked by a sign and another with a cleaning vehicle behind the roof. Use the clear oblique view facing the waterfront.

The first version with separate spokes and bolts drew 204 calls. Grouping them cut that to 132 but initially discarded distance detail. Generating new levels on the two combined surfaces reduced submitted primitives from 77,718 to 70,678. Comparing these two versions across six 960 × 760 views, at most 45 pixels per frame changed by more than 18 channel levels. The close wheel comparison retained the spoke pattern.

Godot NG 26443087b on Linux with llvmpipe drew 81,020 primitives and 198 calls on the original shell. Four interleaved blocks per version and angle, each with eight warmup and 20 measured frames, gave a median 29.94 ms front three-quarter view on both versions. The rear view went from 29.08 to 25.78 ms. These are isolated views with other CPU work running. Earlier hardware trials before rebuilding the wheel detail levels were slower with the new shell. Another workload occupied the Radeon during final verification, so there is no verified hardware, city or Windows frame rate improvement.

## Four-axle vacuum truck study

The [tridem vacuum truck listing](https://ats.no/en/item/23514) gives a length of 10.80 m, width of 2.55 m and a steerable fourth axle. The local model uses that length and a 2.55 m equipment section. The reimported overall width including mirrors is 2.932 m. Height is an estimated 4.00 m. The [8x4*4 equipment sheet](https://www.scania.com/content/dam/scanianoe/market/fr/experience-scania/images-communiques/2018/intermat/10-Descriptif_vehicules-stand_Scania.pdf#page=6) informed the 385/65 R22.5 steering and 315/80 R22.5 drive tyre choices. The exact truck specification remains unknown.

Replaced the fused wheels with eight rolling hubs, twelve tyres and separate liners. Both steering axles turn about the midpoint of the two drive axles, with opposite steering directions. Left and right wheels have separate angles and rolling distances. The initial prototype had inward-facing hubs. Corrected the orientation and added the inner drive rims. Measured axle intervals on the fitted chassis are 4.36, 1.40 and 1.39 m.

- The assembled GLB passed validation with zero errors and zero warnings. Reimported wheel radii were within 0.05 mm of 536 mm. Sampled the body, arches and frame against tyre envelopes from −33° to +33° in 1° steps, excluding the intentional shaft joint. Smallest sampled margin was 22 mm at the rear steering axle.
- A temporary road 39 fixture in Godot NG 26443087b on Linux exercised the downloaded body with the original truck controls and seeded speeds. Forward and reverse changed wheel rotation in opposite directions. Left and right inputs reversed the steering on both ends. The standard three-axle truck still handles gameplay.
- Reviewed five fixed studio angles, turns and three city views. A first material correction removed mirror-like tank reflections but left the sunlit surface too bright. The final pass reduced pixels with all three channels above 245 from 18,418 to 7,721 in the same 427 × 222 front-quarter crop. The other two counts fell from 3 to 0 and 10 to 6.

Provisional exterior ratings out of 100 moved from 66 to 73 for shape, 54 to 68 for detail, 69 to 71 for colour, 43 to 60 for materials and 61 to 67 for likeness. The blurry pump fittings, opaque glass and uneven tank reflections remain visible. Do not count this as a fitted road choice until the cabin, lamps, collision footprint, working rear closure and suction equipment pass the driving and drain scenarios.

### Four-axle cab

The private prototype now has five transparent panes, two bolstered seats, a raised floor, a dashboard and cab lining. The [G-series brochure, page 9](https://manuals.plus/m/d92242853b7b553ad02665ba6106494d27ac9da2a3cc6dcd2cb73728fe5e2803.pdf#page=9) informed the interior colours and seat shapes. The driving position is fitted to the game characters. The city fixture moves the driver, steering column and wheel 0.84 m up and 0.74 m forward after character selection.

- On Linux with Godot NG 26443087b and software OpenGL, both drivers had clear forward and lateral sight lines through glass. Reviewed six cab views and three city views.
- Tested 17 steering positions per driver from −1.2 to +1.2 radians, two returns to centre and four driving inputs. Maximum palm target error across the 40 checks was 0.013 mm. This measures the grip points only.
- The 139,864-triangle export passed glTF validation without errors or warnings. The closest sampled wheel clearance was 22.1 mm. Eight fixed views retained at least 99.90% outer silhouette overlap with the unglazed chassis. This checks for unintended exterior changes, not accuracy against a photograph.

Provisional scores out of 100 are shape 73, detail 74, colour 71, materials 65 and likeness 70. Cab visibility and interior detail improved. Rough mirror edges, window surrounds and indistinct pump fittings remain. The fixture still supplies the native steering controls. Check live driver changes, lamps, collisions and collection equipment before enabling the model.

### Four-axle lamps

The private fixture adds a single indexed surface with 20 housing and lens sections. Placement follows the painted fittings on the source truck and the [tridem reference](https://ats.no/en/item/23514). The replacement rear clusters have matching red, clear and amber sections. Rear-facing amber lenses corrected a warning bar that initially lit only on the front.

- Compared six states from each end using fixed orthographic cameras. At 960 × 760, the brake test changed 1,979 pixels per side, reverse 565 per side and dipped beams 1,172 per side above the eight-level channel threshold. Indicator changes stayed on the requested side. Both halves of the beacon were visible from both ends.
- The city fixture ran driving and traffic updates together. The game supplied left, off and right indicator states, reverse energy 2.0 and brake energy 2.4. At midnight the steady beacon and dipped headlamps were visible. These checks cover lens response. Road illumination and driver placement after toggling the warning lights still need verification.
- Provisional detail rises from 74 to 77 and materials from 65 to 67. The roof housing, mirrors and pump fittings still look uneven. The model remains outside the selector. Software OpenGL captures provide no city frame rate measurement.

### Four-axle driving checks

The private city fixture now uses the game’s local body controller. A warning-light toggle previously reset a manually placed driver to the factory seat. With the seat offsets registered, six toggles per character preserved the fitted position. Four camera changes restored the original first-person cab and returned to the fitted exterior. Both hands tracked the wheel. The game intentionally hides the driver in first person.

- Moved the two dipped and two high beam origins 414 mm forward, 47 mm down and 29 mm outwards per side. The beam axes intersect level ground 8.51 m and 29.92 m ahead of the lenses respectively. The high beam check was geometric. Switching on the dipped beams increased mean grayscale values by 17.12 and 17.43 in two 120 × 400 road samples on Linux software OpenGL.
- The factory footprint ended 0.70 m short at the front and 0.53 m short at the rear. The fitted shell uses 5.40 m at both ends and a 1.467 m half-width including mirrors. Tested 20 mm gaps and overlaps on all four sides at 24 headings, once after fitting and after each camera change. All 960 planar overlap checks passed.

These results apply to the private fixture only. The original truck remains selectable. The open tank, hose, parking, bridge and drain scenarios still need testing on the fitted truck.

### Suction hose and drain alignment

The original truck stretched its metal coupling from 220 to 495 mm when the hose descended. The new hollow fitting has rolled lips and keeps its 220 mm length throughout the stroke. The flexible section takes up the difference, leaving the mouth 25 mm above the road at full extension. The [vacuum tube manual](https://www.vactor.com/hubfs/6860826/512374_TV_HXX%20manual_r14.pdf#page=93) is a component reference. The dimensions follow the existing game model.

- Checked the actual coupling bounds at 101 extensions and after retraction. Reviewed matching Linux city views before, during and after lowering with OpenCV difference images. The original door clearance, hydraulic motion and cached assembly scenarios passed.
- The mission marker uses the inlet location in truck coordinates and the intended approach direction of each bay. The standard drain scenario checked both targets with a temporary 850 mm extension, restored the original boom and completed the jobs.
- The private four-axle fixture mounts the inlet 5.58 m behind the origin. The rear reach with the attachment is 5.719 m. The fitted truck drove to the yard grate, cleared it again after rain and reversed to the junction drain. The scenario verified pause, pump sound, checkpoint water levels and three 15-coin rewards. The inlet was 50 mm from the yard target and 214 mm from the junction target, within the 450 mm gameplay tolerance.

The new boom still needs to swing aside for the service door. The static road markings and parking spaces need review with the attachment fitted. The original truck remains the playable model.

### Four-axle service door

The private fixture uses the [RAC vacuum and jetting truck](https://www.rac-germany.com/products/new_trucks/vacuumjetting_flushing_tank_truck.html) as a reference for the upper hinge and paired lifts. The dimensions are fitted to the imported tank. The original textured hatch now moves independently of the lights and bumper. The tank has a recessed bore, a seal and a separate inner door face. The 144,120-triangle GLB passed validation with zero errors and warnings.

- Moved the hinge up 75 mm after finding contact between the closed linkage and the tank. Triangle checks sampled 59 boom positions and 96 hatch positions through 95°. The exposed boom and moving hatch cleared the fixed shell and lamps. Separate cylinder checks covered both rams over the same angles. These checks exclude intentional pivot contacts.
- The city test moved the boom aside before raising the door and closed the door before returning the inlet. The first and last 960 × 760 frames matched pixel for pixel. The mechanism refused a service command with the hose lowered. The yard, rain refill and junction scenarios passed again.
- Eight fixed views of the closed model retained at least 99.92% silhouette overlap with the uncut cab export. The hinge and boom are runtime fittings. The raised pipe needs an overhead clearance check before selection.

**Rendering cost.** Grouping the fixed hardware removed 28 visible draw calls in each of six isolated views. In the stationary Linux Radeon yard replay, visible calls fell from 5,850 to 5,794. Each run used eight alternating ABBA/BAAB groups per pose with eight warmup and twenty measured frames per block. The second run reversed the pose order and first block. The grouping experiment won 12 of 32 paired groups. Median paired changes in frame time were +0.94% and −0.46% closed, +2.39% and +3.76% open. Keep this experiment out of production. These measurements do not establish gameplay or Windows performance.

Provisional scores out of 100 are shape 74, detail 81, colour 71, materials 68 and likeness 73. The service motion and visible bore improve the model. The uneven hatch edge, segmented pipe bends and blurry pump face still need work. The mechanism is operated by a test script and remains outside the selector.

### Four-axle road integration

The local replacement uses the existing vacuum truck card and save ID 39. The original six-wheel truck remains available without the private files. The new body carries eight rolling assemblies, twin tyres on both drive axles, counter-steering on the last axle, a raised driving position and separate lamp circuits. An independently loaded parked copy keeps the working lights off. The gallery test drove all 41 choices and prepared 19 parked replacements. Both trucks completed the yard and junction drain tests. The four-axle inlet moves both stopping targets by 0.85 m.

On Linux with Godot NG 26443087b, the first bridge sweep found up to 118.55 mm of tyre contact error. Increasing the suspension travel limit from 0.55 to 0.70 m for this rig reduced the maximum below 1 mm. The test samples eight wheel centres at 233 positions in each direction on two bridges. It compares the tyre contact point to the game surface. Radeon Compatibility captures cover both ramps and a crest.

The complete assembly measures 4.265 m high against a 4.65 m wash entrance. See [drain markings and wash clearance](#drain-markings-and-wash-clearance) for the driving checks. The cab and equipment still need surface refinement. The service hatch remains closed during driving. The earlier actuator sweep used the separate workshop fixture.

### Drain markings and wash clearance

With the four-axle inlet centred on either grate, the original stop stripe sat 1.65 m behind the front bumper. Both stripes now use the same stopping points as the mission marker after the selected body is fitted. The centre of the stripe sits 150 mm ahead of the front extent. The yard extends one metre farther north to carry the paint. The approach ends at the revised pavement edge and the snow lane stays in place. The vacuum drain scenario checks the two offsets and the pavement under the entire stripe.

In the Linux Radeon Compatibility run on Godot NG 26443087b the truck passed through the wash from both directions on the centreline. The lowest point of the retracted crown roller bounds was 4.700 m above world zero, leaving about 455 mm above the assembled truck on the apron at −0.020 m. The side brushes left over 700 mm per side. These measurements cover a straight pass with the boom stowed.

### Pump console

The driver's side of the US engine had a dark recess and distorted fittings. The [manufacturer's pump panel photo](https://www.piercemfg.com/july-2021) shows paired gauges, colour-coded discharge controls and a vertical level indicator. The [side elevation](https://www.flickr.com/photos/34249366@N03/8715311203/) informed the location behind the cab. The instrument layout is an adaptation to this truck's opening. The controls are static.

Bob built the gauge housings, controls, switch bank and supports. The private mesh combines these with individual ticks and needles in one vertex-coloured surface. The first fit left a gap above the shelf. The second added a lower flange and replaced the misshapen switches. The addition costs 6,180 triangles, bringing the exterior to 58,204. The fitted dimensions remain 7,453 × 2,940 × 2,931 mm with a 4,865 mm wheelbase. The validator reported zero errors and the same tangent generation warning on the original paint surface.

Compared 13 fixed Linux Radeon views including two close views, opposite sides and night. All eight front and rear light difference masks matched the baseline at a channel increase above 80, including the two empty masks. Provisional detail rises from 71 to 79. Material remains the limiting score at 65 because the lower fittings and window seals still have uneven surfaces.

### Parked coupe detail

Linux Radeon Compatibility, Godot NG 26443087b at 960 × 760. The stationary city replay waits for all 19 parked exteriors, enables their shadows, disables adaptive resolution and alternates ABBA BAAB. It measures the same five viewpoints as the earlier parking study. With 12 settling frames and 32 measured frames per block, changing the main panel from forced full detail to the default reduced median block time from 9.62 to 9.27 ms at the police SUV and 9.45 to 9.23 ms at the winged coupe. The other three views changed by less than 0.1 ms each.

Testing a 0.5 bias instead of 1.0 across all parked shells, with 48 measured frames per block and a second run in reverse order, produced mixed results. Changing one shell at a time isolated 69,056 primitives in the coupe view. Only the background-loaded winged coupe now uses the lower bias. Driving meshes, wheels and other variants retain their previous settings.

In two isolated comparisons the coupe stayed in the full city scene. Only its parked body changed. Each run used 16 alternating blocks in balanced order, with 12 settling and 64 measured frames per block. The second reversed the order and read the actual bias from the installed parked mesh. At the coupe camera, primitives fell from 718,790 to 649,734. The medians of the block means fell from 8.696 to 8.535 ms and from 8.986 to 8.856 ms. Each of the 16 adjacent pairs favoured the change. These local gains of 1.9% and 1.5% in equivalent FPS cover a stationary Linux camera only. Moving gameplay and Windows remain unmeasured.

OpenCV found differences above 12 in any colour channel in 0.158% of the city frame. Five detached views with two lighting directions gave silhouette overlaps of 99.927%, 100%, 99.643%, 99.698% and 99.607% against the previous bias. This tests preservation of the existing model, not photographic accuracy.

## Roadster, coupe and A-tractor

The white soft top replaces the small convertible locally. Its [early roadster dimensions](vehicle-dimensions.md#optional-road-bodies) fit the short overhangs, although the low grille and side vents resemble a [different roadster](https://www.treffseiten.de/bmw/info/daten_Z8.pdf). The white pickup with the slow vehicle triangle uses the A-tractor card and its existing speed limit. The yellow coupe shares the sports sedan card with the older red body. The red one remains first. All three keep the host cockpit and physics.

The original shells contained 4,983,046, 4,997,064 and 4,949,434 triangles respectively. The fitted versions use 56,855, 53,192 and 59,058 before moving wheel assemblies. All three passed glTF validation without warnings. Rebuilt wheel openings and liners let the steering pivots carry the new tyres. The roadster has no rear seats. The pickup moves the occupants forward and the coupe uses wider rear tyres. The measured axle tracks in millimetres are 1473/1523, 1460/1460 and 1508/1525.

Linux Godot NG 26443087b, Compatibility, 960 × 760. Fixed orthographic comparisons used both sides, front, rear and two oblique views plus illuminated front and rear views. OpenCV side silhouette overlap against each previous host was 77%, 72% and 78%. These values measure how much the profiles changed. They cannot establish accuracy against a reference photograph. The scores are provisional visual assessments against the original Tripo projections and published dimensions. The host cockpit, baked surface detail and mixed styling limit fidelity.

The first roadster brake mask reached the indicator. Narrowing the mask separated the signals. The side openings are unobstructed with the windows down. The pickup and coupe have transparent side panes. The yellow rear bench was narrowed to clear the wheel sweep. The gallery checks both drivers, steering contact, fitted hubs and lamp zones. The menu pictures use different streets and angles. Obstructed candidates were discarded.

The complete local gallery run passed all 44 choices and assembled 21 parked bodies. A separate run with local assets disabled passed the three affected stock cards.

## Source fleet verification

Godot NG 26443087b on Linux loaded the checked-in folder via HARBORTOWN_VEHICLE_BODIES. The vehicle gallery drove all 44 choices with 21 parked bodies. The aviation museum, hospital helicopter and harvest delivery scenarios passed with the same folder. Two fixed 960 × 760 views per repaired model showed no visible silhouette change after normalizing the normals. The largest mean absolute colour difference across these views was below 0.001 on a 0–255 scale, taking the maximum RGB channel per pixel. The gallery and three other scenarios verify the source configuration only.

## Projected marking stability

The [station approach](../test-reviews/police-station-radeon.md) exposed flicker on the fitted ambulance and vehicles across the road. Six frames at a fixed camera retained 29 unstable ambulance pixels with the original shader. Switching off anisotropic paint filtering or replacing the normal map left 30 and 29 respectively. Removing the side projection or sampling it before applying the side mask brought the count to zero. Restoring the original shader reproduced the variation.

The shared shader now computes texture gradients from the continuous body coordinates before testing individual panel boundaries. It passes those gradients at each projection scale to the five conditional lookups. The cutoffs and mirrored artwork remain in place. The texture atlas, body geometry and light controls are unchanged.

[Comparison crops and variation maps](../verification/vehicle-panel-stability.png) show isolated shells with the wheels and driving rigs excluded. OpenCV counts pixels where any RGB channel changed relative to the first of five frames. The maps show the largest absolute channel difference across those repeats, amplified six times. Counts cover the entire 960 × 760 view.

| Body | Original unstable pixels in five views | Revised maximum |
| --- | --- | ---: |
| Ambulance van | 69, 110, 260, 149, 59 | 0 |
| Fire engine | 123, 529, 607, 107, 279 | 0 |
| Roadside assistance | 0, 0, 0, 0, 0 | 0 |
| Rally coupe | 0, 0, 1, 0, 0 | 0 |

Baseline 619a1c2f, Linux Radeon, Godot NG 26443087b. Run with a fresh profile and a graphical display.

```sh
godot-4.8 --rendering-method gl_compatibility --resolution 960x760 --fixed-fps 60 --disable-vsync --script res://tests/vehicle_panel_stability.gd -- --save-views
```

The original shader failed the first ambulance repeat on Compatibility. The revised test passed all 20 views on Compatibility and Forward+. The fitted fleet passed the 44-choice gallery drive. Repeating the station profile with `--held` and the fitted fleet produced identical RGB images within every group of five, including both wall transitions, at all nine positions. The pose digest matched the previous run. This static check does not measure motion aliasing or FPS.

The ambulance and fire engine each gain one provisional material point for stable paint around the service panels. The other two retain their scores given the small or absent baseline variation. Arch edges, hose fittings and the other issues in the table remain open.

## Roadside cab and lockers

Use the [Stockholm roadside fleet photo](https://via.tt.se/data/images/00225/78c2f9ba-a5d9-4f0b-a471-65f17a17d423-w_960.jpg) from [Trafikverket](https://via.tt.se/pressmeddelande/537473/vagassistans-i-stockholm-firar-20-ar) for the yellow finish and two rows of red and blue checks. Keep generic tool badges. The first pass painted over part of a latch. The revised side drawing shares the existing 560 × 560 atlas and leaves the dark hardware and grooves visible.

[Shell close-ups before and after](../verification/roadside-detail.png) show the repaired window beside the mirror and the cleaned shutter trim. Replace a roughly 2 cm bump and its dark texture patch with three faces following the surrounding glass. The delivered GLB drops from 39,335 to 39,329 triangles with unchanged bounds. The glTF validator reports zero errors and the same generated tangent warning. Blender 5.3.1 still reports the same 13 errors on both GLBs, including 1,891 zero-area UV faces, three winding errors and 363 suspected coplanar overlaps. The material score rises from 64 to 67. Opaque glass and shared fire tasks limit the overall assessment to 66/100.

[Eight assembled views](../verification/roadside-checks.jpg) show the original, revision and OpenCV difference at fixed cameras on Linux Radeon Compatibility, Godot NG 26443087b. The side views clip foreground scenery. The rear view is pixel identical. With a channel difference threshold above 12, the front lamps cover 1,531 pixels in steady mode. A separate run driving the board material too gives 32,497 rear pixels including the shared cross. The two alternating masks combine to the steady mask at each end. The front comparison uses imported SVG textures. Loading the old SVG directly at runtime instead shifted the front mask edges slightly.

Both versions used two draws in each of six isolated views. Whole city draw counts varied across launches. No frame rate conclusion. All 44 local road entries passed the gallery drive. Four fitted shells held steady across five views each on both Compatibility and Forward+.

## Parked rear lenses

The grand tourer and orange fastback carry 36,136 and 10,960 triangles in the rear lamp assemblies alone. A first pass shared exact position and normal pairs with meshoptimizer 1.2.0, preserving every indexed corner. All 50 image pairs matched. Neither car improved median GPU time, so the original files stay intact.

The parked importer now generates distance detail on those two named assemblies in its background worker. This costs about 23 and 8 ms respectively in isolated generation. Driving meshes and cars transferred directly from the player keep full detail. Default selection visibly simplified close views. Bias 128 retains the ribs at walking distance.

[Full detail, selected detail and amplified absolute differences](../verification/parked-rear-lenses.jpg) show fixed crops from two sets of three 960 × 760 city views. Use Linux Radeon Compatibility on Godot NG 26443087b with 21 parked exteriors, shadows, a 1 px threshold and 48 degree field of view. Alternate only the target cluster bias between 10000 and 128 in ABBA BAAB order. Settle eight frames and measure 32 per block. Repeat in reverse camera, vehicle and condition order.

| Vehicle and rear offset | Fewer submitted primitives | Pixels changing by more than 12 in any channel | Frame ms, first run | Frame ms, reversed |
|---|---:|---:|---:|---:|
| Grand tourer 3 m | 0 | 0 | 11.81 → 11.64 | 12.50 → 12.66 |
| Grand tourer 10 m | 13,296 | 119 | 11.10 → 11.16 | 12.29 → 12.60 |
| Grand tourer 21 m | 24,616 | 62 | 10.03 → 10.12 | 8.96 → 8.66 |
| Fastback 3 m | 0 | 0 | 11.62 → 11.62 | 11.85 → 11.26 |
| Fastback 10 m | 6,736 | 62 | 11.74 → 12.12 | 12.31 → 12.20 |
| Fastback 21 m | 9,724 | 21 | 8.02 → 7.54 | 9.23 → 8.98 |

The 21 m fastback view improved in both orders. The 10 m grand tourer view was slower in both. Even the identical near controls varied. No general city FPS or Windows conclusion follows.

In a separate isolated shell replay at 24 m with a 42 degree camera, alternate 24 blocks of 120 measured frames after 12 warmup frames per block. Median block GPU times in ms for the grand tourer were 0.260 → 0.247 and 0.275 → 0.262 in reverse order. Fastback GPU times were 0.165 → 0.151 and 0.115 → 0.104. The local gallery passed 44 drives and checks distance levels on parked lens surfaces and their absence while driving.

## Grand tourer glass and fastback plates

Use [the auction gallery](https://www.iconicauctioneers.com/1995-bmw-850-csi-rec12760-1-silverston-0823) and [straight rear photograph](https://am-s3-bucket-assets.s3.eu-west-2.amazonaws.com/silverstone/prod/lot_images/large/rec12760-1/rec12760-1_39.jpg.webp) for the window outline, rear seal and recessed plate location. The [grand tourer comparison](../verification/tourer-finish.jpg) shows the original white reflections, revised view-dependent tint and OpenCV differences. The side windows, windscreen and backlight sample the existing panorama on separate planes. Fade the demister lines as their spacing approaches a pixel. Isolated 960 × 760 Compatibility renders reduced median grayscale in a central 360 × 75 window crop from 251 to 72 at the front and 237 to 95 at the rear. The material still hides the interior.

[HBR 084](../verification/tourer-plate.jpg) is a fictional local registration. Use the [Swedish plate proportions](https://www.transportstyrelsen.se/en/road/vehicles/registration-plates/) and a 520 × 110 mm white face. A first pass was hidden by a second layer of black trim. The carrier sat 2.3 mm behind that surround. Move its face 4 mm out in the vertex shader and reuse its draw. The lamp controller no longer treats the plate as a lens.

The [orange fastback](../verification/fastback-registration.jpg) had unreadable markings at both ends. [Close-ups](../verification/fastback-plates-detail.jpg) show the replacement HBR 008 artwork. Keep the same proportions while fitting 452 × 96 mm at the front and 419 × 89 mm behind the lamp surrounds. Use explicit texture gradients and dark trim outside the design to avoid bleeding at a distance. Window edges and overhangs remain open.

On Linux Radeon, Godot NG 26443087b passed 44 local drives and prepared 21 bays. The six isolated shells in vehicle_panel_stability repeated exactly at five angles on both Compatibility and Forward+. In the city, seven fixed angles per car plus brake, reverse and both signals at each end gave 30 before/after pairs per renderer. Draw counts matched in every pair. At a threshold above 12 in any channel all Compatibility lamp masks matched. On Forward+ only six pixels of the tourer brake comparison crossed the threshold, changing from 11–12 to 13–14 at x=582, y=426–431. No frame rate claim for the material changes.

## Roadster canvas and two-door trim

[Fronts of the three assembled cars](../verification/classic-fronts.jpg) in Compatibility and Forward+ show three different registrations. The first fastback design reused ERA 049 from the [two-door reference](https://bilwebauctions.se/majauktion-2-2023/volvo-242-dl-b20-51896). Keep that on the two-door and use HBR 008 on both ends of the fastback. Centre its letters between the two fixings.

The [two-door photograph](https://bilweb-auctions-images.s3-eu-west-1.amazonaws.com/1800x1200/object/IvMgAksNte8zYUSByuWRmrnKL9JiCZw5.JPG) shows horizontal slats. The [comparison and heatmaps](../verification/two-door-finish.jpg) show the replacement for the patchy silver grille and wavy side trim. Ten simulated slats cross five recessed supports. Keep the door joins and follow the fall of the wings. In the 310 × 87 grille crop, mean within-row grayscale deviation fell from 22.26 to 2.14 on Compatibility and from 21.11 to 2.18 on Forward+. This measures stripe consistency. It cannot certify likeness.

The [roof photograph](https://cdn.classic-trader.com/I/images/1920_1920_inset/vehicle_ad_standard_image_273c2109a73e5db0586b0b16a63a66e9.jpg) and [black canvas construction reference](https://robbinsautotop.com/bmw-z4-2003-08-top-stayfast-848-black-canvas-complete) informed the piping, rear binding, bowed seams and matte fabric. [Three additional views](../verification/roadster-stitched-canvas.jpg) use different lighting. Fade the weave when a repeat would occupy less than two pixels. The shape of the rear opening still differs from the reference.

A low angle exposed old lettering below the roadster plate. The first 62 mm drop pushed the plate into the lower grille. [Six fixed cameras](../verification/roadster-front-fit.jpg) compare the original with the final 39 mm drop and plain moulded mount. Only the Y coordinates of 116 front fitting vertices changed. The import retains 56,855 triangles and its original bounds. Both GLBs passed glTF validation without warnings. Blender 5.3.1 still flags the same four issues, including collapsed UV faces, two winding errors and four degenerate faces.

Linux Radeon, Godot NG 26443087b. The local gallery passed 44 drives and prepared 21 bays. Eight shells held steady in five views each on both renderers. For each of these three assembled vehicles, switch the finish at seven fixed cameras, including night, plus brake, reverse and both indicators viewed from the front and rear. All 45 Forward+ pairs matched draw counts. One Compatibility pair differed by one draw. Off-relative lamp masks above 12 per channel matched except five brake and three indicator pixels on the two-door in Compatibility, where a difference of 13–15 became 12. No FPS claim.

## Rear loader wipers and visor

The [Belgrade truck photograph](https://commons.wikimedia.org/wiki/File:MAN_TGS_26-320_JKP_Gradska_%C4%8Disto%C4%87a_Beograd_458.jpg) shows two blades parked at the base of the windscreen, a dark visor and horizontal grille. Keep the existing green body. The [Bob blade](../../tools/refuse_blade.bob) follows the curved glass on each side. Both arms, blades and pivots share the untextured gasket surface. They are static. The new trim replaces the painted wiper remnants and broken grille highlights. The first Compatibility pass was too dark. The final pass converts the trim colours for sRGB output.

[Before, after and absolute differences](../verification/rear-loader-cab.jpg) show three Compatibility and two Forward+ views from seven fixed cameras per renderer at 960 × 760. The last two angles use a second sun direction. Alpha mask IoU between versions stayed above 0.994 in each view. This measures silhouette change against the previous mesh. The photograph has no calibrated camera. Mean within-row greyscale deviation in the front grille at pixels [265,680) × [639,744) fell from 6.64 to 1.99 on Compatibility and 6.54 to 2.29 on Forward+. A solid black panel would also have low deviation, so check the slats and supports visually.

Roof height deviation from the target crown fell from 4.33 to 0.87 mm over the same 120 upper vertices. No existing triangle reversed direction. The GLB grew from 46,479 to 46,623 triangles with four surfaces and unchanged bounds. Both versions have zero glTF errors and one generated tangent warning. Blender 5.3.1 still flags five inconsistent edges and 21 coplanar pairs. Its collapsed UV count rose from 3,586 to 3,730 because all 144 new triangles use solid rubber without UVs. The [existing dimensional gap](vehicle-dimensions.md) remains.

[City trim off and on](../verification/rear-loader-city.jpg) uses the revised mesh in both columns, Compatibility above Forward+ on Linux Radeon with Godot NG 26443087b. Each renderer matched draw counts in 15 pairs including seven cameras and four signal states at both ends. The brake, reverse and indicator masks matched at a threshold of 12 per channel relative to lights off. Nine fitted bodies repeated exactly at five fixed views each in the stability test. The local gallery passed 44 drives, including the cab sight lines, six wheel wells and loader crossbar checks. The refuse route passed interrupted pickup, collection, unloading and payment.

## Blue pickup suspension

[Original and fitted suspension](../verification/blue-pickup-suspension.jpg). The gap above the axle tubes was especially visible at the start of the race. The [truck family photographs](https://monstertruck.fandom.com/wiki/Bigfoot_19) and [team specifications](https://bigfoot-4x4.myshopify.com/pages/bigfoot-19) informed the exposed suspension and tyre envelope. The animated springs, dampers, links, shafts and differential housings come from the game truck. The red coils and mounting dimensions are artistic choices. The cab remains too tall for the comparison truck, some fixed underbody detail remains embedded in the shell and the bumper still uses flat shading. Detail, likeness and integration improve. The material score still limits the overall estimate to 65.

The stock lower mounts at ±870 mm were inside the replacement tyres. A first pass at ±390 mm still overlapped a tyre envelope by 68 mm in a crossed pose. The final dampers use ±340 mm lower mounts and 56% of the stock radial size. Links use ±260 mm. Cockpit view restores the original assemblies.

The Linux NG 26443087b headless sweep sampled 8,044 moving component vertices against cylinders of 838.2 mm radius and 1,092.2 mm width. Each side took offsets of −360, 0 and +300 mm independently, with longitudinal shifts of −100, 0 and +100 mm. Across the 27 poses and steering from −33° to +33° in 2° steps, the smallest sampled clearance was 26 mm. This is a vertex sample and does not guarantee clearance everywhere between samples. The course regression includes both crossed poses at both steering limits.

Each axle now computes five transforms for 13 components. With the new anchors held constant, the original and grouped algorithms produced identical component transforms across all 27 poses. A headless replay on CPU cores 10–13 used 35 passes per block, four warmup blocks, then ABBA BAAB BAAB ABBA. Median time per two-axle update including wheel offsets fell from 43.54 to 25.75 microseconds. The Linux Compatibility comparison used 960 × 760, 42° vertical FOV and llvmpipe. Seven usable paired views showed 33–60 extra draws for the visible hardware. A rival blocked the eighth camera. Separate side and night views checked the opposite side and crossed suspension. The CPU timing excludes rendering and does not establish an overall FPS improvement.

Both the stock and fitted headless course scenarios passed two jumps, the countdown, twelve ordered checkpoints, rival suspension, the winner-only prize and save restoration. The fitted run also checked cockpit switching, steering clearance and lamp state.

## Electric sedan steering spokes

[Front, rear and steering detail](../verification/electric-steering.jpg) with the previous assembly on the left. The [2019 interior gallery](https://www.caranddriver.com/photos/g36329482/2019-tesla-model-3-performance-by-the-numbers-gallery/) shows how the lower spoke meets the centre pad. The stock hub tilted away from the bottom of the rim. Align its face with the wheel plane and extend the lower spoke 15 mm towards the centre while keeping the rim end fixed. The same stock controls drive the graphite and pearl bodies. Their overall ratings remain unchanged. The pad is still simplified and lacks switches.

The three spokes share a finish. The imported hub has a different material resource despite its similar name. Keep the hub separate and group only the spokes on the steering pivot in the two glazed exteriors. The actual cockpit restores the individual meshes. Parked models retain the separate parts.

Godot NG 26443087b on Linux Compatibility, isolated vehicles at 960 × 760 on llvmpipe. In each fixed view, switched between individual and grouped spokes on the corrected wheel. Front and rear draws fell from 93 to 91 on graphite and 155 to 153 on pearl. Front views submitted 142 fewer primitives and rear views two more. An interior inspection with the exterior still active saved two calls with unchanged primitive counts. No city frame rate claim. OpenCV compared the original assembly with the corrected grouped assembly. All four exterior alpha silhouettes matched exactly. The interior masks changed as expected at the hub.

The steering rake test checks the normal of the hub and rays from all three spoke centres into the imported hub and rim, requiring at least 3 mm engagement at each joint in the active and parked cars. The closed surface test retained 148 culled and 55 double-sided surfaces. Gallery checks cover the grouped geometry within 0.5 mm, materials, hub visibility and restoration across exterior, cockpit and exterior again.

The full local gallery run passed all 44 drivable choices from the picture menu, including steering, braking and reverse.

## Fitted warning lights

The [rescue pumper](https://salabrand.se/slackraddningsbil-typ-bas-4-levererad-till-ornskoldsviks-raddningstjanst/) and [cab tractor](https://www.fendt.com/at/landmaschinen/traktoren/fendt-700-vario-gen6) are visual references. The individual shell housings determine the placement. Five bounded lens masks replace the open depth ranges. This moves the pumper lights down to the actual visor lamps, removes stray blue illumination behind the ladder cab and accounts for the tractor's asymmetric shell. Segmented emitters use the same material and phase. Common front indicators fade at their edges. Separate host position lamps now supply the fitted red lens when the brake circuit is dark.

![Original front and rear on the left, revised pair on the right](../verification/fitted-warning-lights.jpg)

Linux NG 26443087b, Radeon Compatibility. Rows show the rescue pumper, US engine, patrol SUV, tractor and ladder truck. OpenCV differences covered 63 image pairs across seven bodies with fixed front, rear and elevated cameras. At 480×380, front roof crops had zero bright warning pixels when off, 51–238 per side in steady mode and only the selected half lit in the sampled alternating phase. The first tractor pass mirrored the offset and failed this check. The gallery driving test passed all 44 fitted options with day and night tail energy checks. The five masks, medical van and roadside carrier also passed both phases, steady, calm and off. No rating increase for this pass. Individual turn lens positions still need review, particularly on the open tractor.

## Emergency doctor SUV

The [Stockholm response car](https://commons.wikimedia.org/wiki/File:Akutbil_Region_Stockholm_Volvo_XC90_2024_%28front%29.jpg) guided the body and emergency markings. The [dimension check](vehicle-dimensions.md) uses the 2024 family with mirrors extended. The new body replaces the emergency doctor car on card 61 and in its hospital bay. The ambulance van retains its own card and patient mission.

The supplied Tripo vehicle went from 4,962,762 to 58,783 triangles including the new cabin and wheel liners. The conversion uses baked colour, normal and packed material maps, Bob 1.3.1 for bevelled cabin parts and [meshoptimizer](https://github.com/zeux/meshoptimizer) for vertex and triangle order. The grille has individual slats in place of the badge. The bonnet and doors read AKUTLÄKARE and both plates read MED 90A. The window cut stops inboard of the mirrors. The rear running lights follow the pillars, with a separate centre brake light and segmented blue roof lights.

The top two rows show the stock vehicle and the bottom two show the fitted version. Fixed camera comparisons and OpenCV difference maps cover nine views. The reference photo was used for visual review only.

![Emergency doctor car by day and night](../verification/medical-response-suv.jpg)

Godot NG 26443087b passed 45 fitted drives, 22 parked preparations, both drivers' grip and sightline checks, and hospital boarding, exit and three medical stops. The stock seating and headlamp scenarios also passed. Khronos validation found no errors or warnings on this GLB.

Linux Radeon Compatibility, 960 × 760, VSync off. At the same city location, switch between the stock and fitted exteriors with the camera path, driver and lighting fixed for each pair. Discard the first pair and allow ten settling frames per switch. Each entry gives the median of four 36-frame blocks in milliseconds. The second pass reverses the views and sampling order.

| Camera | Stock → fitted | Reversed pass, stock → fitted | Scene draws, stock → fitted |
|---|---:|---:|---:|
| Front three-quarter | 15.75 → 15.27 | 14.80 → 12.36 | 2361 → 2134 |
| Rear chase | 15.67 → 14.88 | 12.85 → 13.18 | 1203 → 989 |
| Night chase | 17.87 → 18.09 | 15.18 → 15.48 | 817 → 603 |

The front view improved in both passes. Daytime chase results varied and night chase cost an extra 0.22–0.30 ms. The numbers cover this Linux scene only.

A separate test used the same fitted mesh before and after triangle and vertex reordering. All 58,783 oriented triangles matched including their vertex attributes. Both meshes shared materials, camera paths and draw counts. Median frame times fell in both passes. Front three-quarter went from 16.33 to 14.75 ms and 18.30 to 15.00 ms, rear chase from 14.45 to 13.26 ms and 14.69 to 13.22 ms, and night chase from 17.24 to 16.00 ms and 17.89 to 16.30 ms. The second front pass varied considerably, with original blocks ranging from 16.70 to 20.06 ms.

[Individual night circuits](../verification/medical-response-lamps.jpg) show running and braking, running and reversing, left and right indicators, then alternating blue lights. Fixed-camera pixel differences showed two distinct reversing lights, one amber region per turn and two alternating roof sections.

## Supercar rear lights and exhaust

The [rear photo](https://www.carbike360.ae/cars/lamborghini/aventador-svj/images) shows two high outlets inside the dark grille, a low plate and three forked lights per side. The fitted body on card 45 had three low outlets and rectangular lights. The revised mesh cuts out the old exhaust, recesses the grille centre and adds rolled rims, recessed bores, a perforated grille and a bevelled plate carrier built with Bob. The fictional plate reads SUN 045. The rear shader mirrors the light guides across the vehicle and moves reverse lights inward to clear the forks.

![Previous and revised rear, with lamps off, circuits active and a three-quarter view](../verification/supercar-outlets.jpg)

The GLB contains 50,122 triangles after meshoptimizer reordering. Khronos validation reported zero errors and the existing tangent warning. Twelve fixed-camera OpenCV comparisons gave 99.64–100% silhouette overlap with the original fitted model. The front views were unchanged. The score reflects a visual comparison with the photograph. The bright side glazing and a rectangular sill patch still need work.

On Linux Radeon Compatibility at 960 × 760, the same city procedure as the [doctor SUV](#emergency-doctor-suv) compared the previous mesh and shader with the revision. Median frame time in the night chase fell from 12.76 to 12.15 ms and from 13.10 to 12.22 ms in reverse order. Daytime results were mixed. Front three-quarter went from 9.23 to 9.34 ms and 13.91 to 11.42 ms. Rear chase went from 9.79 to 9.23 ms and 12.96 to 13.43 ms. The added material cost two draws in chase view.

## Fitted mesh order and truck frame

The [classic hardtop](https://www.mecum.com/lots/1156809/1956-chevrolet-bel-air-hardtop/), [saloon rear pillar](https://www.joinsteer.com/details/mercedes-classe-s-580-amg-line-988651) and [truck chassis](https://bigfoot-4x4.myshopify.com/pages/bigfoot-19) were visual references for checking silhouettes, trim and suspension. Their provisional visual scores remain unchanged. The coupe still needs work around its rear bumper, the saloon has uneven sill reflections and the truck cab is tall.

Reordered opaque faces and vertex fetches offline with [meshoptimizer](https://github.com/zeux/meshoptimizer) 1.2.0. The classic coupe shared one set of vertex attributes across three surfaces. Compact the glass and trim independently before reordering the body to avoid altering either surface. The exported coupe and saloon matched the original oriented triangles including per-corner attributes and embedded textures. The saloon now uses 16-bit body indices.

The monster truck previously rebuilt its lower frame at every fit. The same width curve and inverse-transpose normal correction now apply to 18,923 vertices during conversion. The runtime keeps the old conversion for external files without the fitted node. Comparing 41,747 triangles after Godot import gave a maximum difference below 0.18 mm per corresponding corner. Bounds were unchanged. The headless median for loading and fitting the shell fell from 76.24 to 67.68 ms and from 83.26 to 71.41 ms in reversed order, eight samples each after one warm-up pair. These are selection costs.

[Fixed views](../verification/fitted-mesh-order.jpg) show the classic coupe, executive saloon and blue pickup. OpenCV compared six 960 × 760 views per model in each pass. The two cars matched pixel for pixel. At most six pixels per truck view changed by more than eight levels in any colour channel. A preliminary truck comparison omitted the runtime frame adjustment on one side and was discarded.

[Measured blocks](../verification/fitted-mesh-order.csv) use Linux Radeon Compatibility on Godot NG 26443087b with VSync off. Swap meshes in the same scene at the same camera pose with the same materials, allow eight settling frames, then replay 36 frames of camera movement. After the warm-up pair use ABBA BAAB, then reverse the order in a fresh process. Draw and primitive counts matched within each view and pass. Values are median block means in ms, previous → revised. The small differences on the truck may be timing noise. These measurements do not establish whole-game or Windows performance.

| Vehicle | Front | Front reversed | Night chase | Night chase reversed |
|---|---:|---:|---:|---:|
| Classic coupe | 11.469 → 10.713 | 12.247 → 11.205 | 11.558 → 11.087 | 12.067 → 11.648 |
| Executive saloon | 10.419 → 10.105 | 11.532 → 11.283 | 10.925 → 10.715 | 10.916 → 10.702 |
| Blue pickup | 9.811 → 9.787 | 9.968 → 9.732 | 10.423 → 10.222 | 10.191 → 10.057 |

The paired captures use mesh swaps within a single scene. A separate launch loaded the revised files through the normal vehicle selection path and confirmed the expected mesh names and bounds. Separate launches had small background differences. All 45 local drive choices passed. Both the old and revised truck passed the course, suspension, steering clearance and prize persistence checks. The three GLBs retained the runtime tangent warning and had zero Khronos validation errors.

## Classic coupe tail

I compared the [rear fins](https://www.planetcarsz.com/carros/chevrolet-bel-air-dusk-plum-india-ivory-1956), [bumper guards and plate recess](https://smclassiccars.com/chevrolet/88961-beautiful-1956-chevy-bel-air-2dr-ht-in-adobe-beige-and-sierra-gold.html) and [white hardtop](https://skywayclassics.com/vehicles/sn2799-1956-chevrolet-bel-air) with the fitted body. The previous rectangular stop lights crossed the red lenses. Each new housing has a domed stop light, a separate amber indicator for gameplay and a white reversing light. The amber signal is a modern adaptation. The fictional HBR 056 plate fills the empty recess.

The swept bumper, Bob-bevelled guards, plate mount, boot lock and unbranded V trim use spare space on the existing texture atlases. The new shell retains all 44,902 faces forward of local Z 2.44 m and both glazing and seal surfaces. No original shell triangles flipped. The GLB grew from 50,341 to 54,191 triangles but shrank from 15.93 to 12.59 MB. Validation gave zero errors and one generated tangent warning. The boot seam still has dents and the reflective finish needs more work.

[Fixed views, original left and revision right](../verification/classic-tail.jpg) · [Running, braking, reversing and signalling](../verification/classic-tail-lights.jpg)

OpenCV compared 12 paired 960 × 760 captures per iteration. Between the second and final passes the number of pixels inside the two lamp crops gaining over 40 red levels on braking increased from 1,273 to 4,558. The gallery test checks all six lens crowns by ray intersection and checks their shader radii.

On AMD Linux with Godot NG 26443087b, each view had four 36-frame blocks per body after warm-up. Reversing the order in a second process gave the following median milliseconds per frame. Draw counts matched within each pair. The front view cost about 0.35 ms more in both runs. Chase results varied with order. These tests establish no FPS gain or Windows result.

| View | Original | Revised | Original, reversed order | Revised, reversed order |
| --- | ---: | ---: | ---: | ---: |
| Front quarter | 12.724 | 13.092 | 13.178 | 13.503 |
| Day chase | 11.214 | 11.686 | 10.667 | 10.095 |
| Night chase | 12.859 | 13.943 | 13.724 | 12.569 |

## Patrol landing lights

I used the [Swedish patrol helicopter](https://www.helis.com/database/news/bell429_sweden/) and [front view of a Bell 429](https://aviapages.com/aircraft/c-fsue/) to check the space under the nose. The paired landing lights are a game adaptation. Their centres came from the stock helicopter and lay inside the replacement shell. Only two bright slivers remained at night. The game also hid their housings and reflectors.

The fitted model now carries the complete assemblies 620 mm apart beside the observation pod. Each reflector sits 71 mm along the beam axis from its housing centre and each lens sits 94 mm along it. Create the spotlights after fitting the body so they follow the new centres. No GLB, rotor, light intensity, range or medical aircraft geometry changed. The restored hardware costs four additional draws in the isolated comparison.

[Six views with original, revised and absolute pixel difference](../verification/patrol-landing-lamps.jpg) use matched cameras and lighting. In the 960 × 760 night view from underneath, OpenCV found 118 and 108 connected pixels above 220 on every colour channel before fitting and 1,268 per lens afterwards. These are lens visibility measurements. The hospital scenario checks 24 contacts around each housing, clearance in front, reflector offsets, beam origins, day and night operation and ground reach along the flight path. Stock and fitted scenarios passed on Linux with Godot NG 26443087b. The material score remains 65 because the nose paint and tail markings still need work.

## Parked coupe rendering trials

The rebuilt rear lamps changed the classic coupe mesh and the shared shader. On Linux Radeon Compatibility with Godot NG 26443087b and VSync off, stripping unrelated paint and beacon branches from a temporary shader gave mixed results. Four 96-frame blocks per condition after warm-up at 960 × 760 gave a front-quarter median of 12.183 → 12.872 ms and 13.443 → 13.432 ms in reverse order. Day chase gave 11.092 → 10.503 and 11.681 → 11.757 ms. Keep the shared shader.

The normal distance detail generator took 40 ms on the driving coupe and saved only 448 primitives in the day chase, so leave it on the background worker. With the new shells already parked, test a detail bias of 0.6 against 1.0 at about 16 m. A sweep from 8 to 32 m preserved the close rear view within nine colour levels. At 16 m the changed highlights around the [classic fins](#classic-coupe-tail) and [supercar rear](https://www.lamborghini.com/original/DAM/lamborghini/accessori_originali/brochure/2021/aventador/Accessori_Originali_AVENTADOR_FRENCH.pdf#page=22) warrant caution. The minimum alpha-mask overlap across eight isolated views was 99.68% for the classic and 99.33% for the supercar.

Use all 22 bays, shadows on, adaptive resolution off, 48° FOV and a 90 m far plane. Compare only the target shell within each scene. After a warm-up pair, compare eight pairs with 12 settling and 64 measured frames per block. Swap the starting condition of each pair and reverse car order in a fresh process. The arc moves 0.0015 radians per frame around the parked car. Fixed runs also sample viewport CPU and GPU timers. The [128 measured blocks](../verification/parked-coupe-trials.csv) include frame means and the upper middle timer samples. The table gives median block times in ms for 1.0 → 0.6.

| Car | Arc A | Arc B | Fixed A | Fixed B | Fixed GPU A | Fixed GPU B |
| --- | --- | --- | --- | --- | --- | --- |
| Classic | 9.224 → 9.684 | 10.075 → 9.917 | 9.741 → 9.205 | 9.842 → 9.684 | 8.512 → 8.049 | 8.709 → 8.509 |
| Supercar | 19.854 → 21.942 | 22.137 → 21.837 | 16.452 → 16.969 | 15.918 → 16.081 | 15.161 → 16.004 | 14.819 → 15.155 |

The fixed views saved 52,216 and 47,518 primitives respectively with unchanged draw counts. The classic improved in both stationary runs. Moving results disagreed amid concurrent workstation load, and the supercar lost time in both fixed runs. Keep 1.0 on both. Revisit only with a quieter route replay or revised geometry. No Windows measurements.

## Patrol fuselage markings

Compare the [side of SE-JPX](https://commons.wikimedia.org/wiki/File:SE-JPX_Bell_429_Polis_03.jpg) and the [underside of SE-JPU](https://commons.wikimedia.org/wiki/File:SE-JPU_Bell_429_Polis_ARN_02.jpg). The registration sits on the blue boom and the unit number sits on the white engine cover. I retained the game's SE-JPO and 171-5490 from its readable side. The opposite side had reversed digits and a stripe crossing distorted tail letters.

[Before and after, including both sides and rear](../verification/patrol-fuselage.jpg). I projected each marking into the existing UV islands using the corresponding triangle positions. The first pass left fragments under the tail letters. A second pass extended the repair and blended the blue paint into the lower edge. Updating the roughness and normal maps removed highlights from the old characters. Only affected JPEG blocks were replaced and the normal map retained its original palette.

OpenCV compared fixed opposite-side crops in 960 × 760 orthographic captures. Without mirroring either crop, the intersection over union of light tail pixels above grey level 125 rose from 0.166 to 0.800. Dark unit digits below 90 improved from 0.087 to 0.849. These measure consistency between sides. Uneven paint remains near the camera pod.

[Meshoptimizer](https://github.com/zeux/meshoptimizer) reordered the body and removed 7,687 unreferenced vertices. All 45,215 oriented triangles matched exactly by position, normal and UV at every corner. The GLB shrank from 4,852,504 to 4,509,784 bytes. Khronos validation found zero errors and the existing tangent generation warning.

The fitted helicopter draws three pairs of lamp parts with one surface per material. The original transforms remain available for the beams. Only eight pixels across eight views differed by more than 12 channel levels when comparing the same revised body with and without lamp grouping. The hospital test checks every grouped vertex against the original part and verifies the live lens material, contact with the skin and beam reach.

[Recorded blocks](../verification/patrol-fuselage.csv) compare the previous mesh and individual lamps against the revised GLB and paired lamps. Linux AMD Compatibility, pinned Godot NG 26443087b, 960 × 760, adaptive scaling and VSync off. Pause the scene with the helicopter at (-397, 32, 2.35). Look at a point 1.6 m above its origin from offsets (-10, 5, 8) and (-14, -7, 8) respectively, 50° field of view. Repeat an 8 mm lateral camera movement. Drop one warm-up pair and measure eight pairs per view with 12 settling and 64 measured frames per block. Swap both view and condition order in the second process.

| View | Median block time A, ms | Median block time B, ms | Draws | Primitives |
| --- | --- | --- | --- | --- |
| Day above the city | 11.191 → 10.750 | 12.719 → 12.101 | 2,466 → 2,460 | 495,241 → 496,377 |
| Night against sky | 3.770 → 3.331 | 3.685 → 3.363 | 58 → 52 | 95,754 → 96,890 |

The combined lamps keep full detail. This adds 1,136 submitted primitives in these views. Ten of sixteen daytime pairs and fourteen of sixteen night pairs favoured the revision. Concurrent CPU work and the small scene in the night test limit generalization. This measures rendering from these cameras only. Driving FPS and Windows performance remain unverified. Stock and fitted helicopter scenarios and all 45 fitted driving choices passed.

## Ambulance roof circuits

[Region Stockholm’s photograph](https://www.regionstockholm.se/nyheter/2025/07/laget-i-ambulanssjukvarden3/) shows bright individual sources within a blue roof light. The fitted van has four integrated corner lenses. The shader now positions the two pairs separately, with the rear pair centered at local X = −155 mm. Each lens has a blue tint, smoother finish and a row of bright cores. The recessed center panel and its red marker stay dark during blue flashes. The existing side artwork also replaces a malformed service name above the windshield while retaining the unit number.

[Fixed views and OpenCV differences](../verification/ambulance-roof-circuits.jpg) show the previous shader, revision and maximum absolute channel difference. The rows cover the unlit cab, both ends and two oblique views in daylight, then both ends and two wider night views. In each of eight views, the two flashing masks were disjoint and their union matched steady mode at a 16-level difference threshold. In the day rear view, changed pixels between off and steady in the 240 × 84 center crop at (310, 310) fell from 3,694 to five. At night the counts fell from 5,168 to eight.

Run `godot-4.8 --rendering-method gl_compatibility --script res://tools/check_ambulance_beacons.gd` with a graphical display. The separate orthographic check tests the blue channel, phase direction, steady coverage and a margin inside the central gap. On Linux AMD Compatibility, the original flashed 1,082 pixels inside the rear gap. The revision passed with zero in both gaps. The two front phases lit 4,655 and 4,812 pixels and the rear phases lit 2,627 and 2,862. The local gallery drive checked 45 choices, including warning controls and calm mode.

The provisional material score rises from 70 to 71 for the distinct lens finish. Baked highlights still interrupt the cells at some angles. Detail rises to 76, likeness to 75 and integration to 82. The roof construction differs from the reference and the interior instruments still need review.

The same graphics check passed on AMD Vulkan Forward+ with zero center pixels and zero phase errors. In Linux NG 26443087b Compatibility at 960 × 760, two paused city runs reversed shader and view order. Each view discarded one warm-up block per variant and measured four blocks per variant with ten settling and forty measured frames each. Background draw counts differed between launches, so compare only within a run. Draw and primitive counts matched for every shader pair. An earlier run overlapped other tests and is excluded from the table.

| View | Original → revised median frame time (ms), reverse order | Original → revised (ms), forward order |
| --- | ---: | ---: |
| Day front | 8.56 → 8.94 | 5.92 → 5.97 |
| Day rear | 7.48 → 7.97 | 6.20 → 6.15 |
| Night front quarter | 14.42 → 14.64 | 10.21 → 10.24 |
| Night rear quarter | 18.21 → 15.37 | 18.65 → 17.37 |

The rear night medians fell but the individual blocks varied widely. The front medians rose slightly. No general FPS improvement or Windows performance claim follows.

## Conversion van rear doors

The [sixth photograph](https://classiccardb.com/uploads/postfotos/1986-chevy-g20-gladiator-conversion-van-immaculate-low-mileage-survivor-loaded-6.JPG) and [straight rear view](https://classiccardb.com/uploads/postfotos/1986-chevy-g20-gladiator-conversion-van-immaculate-low-mileage-survivor-loaded-8.JPG) show two glazed doors with painted inner edges, a dark joint and a bright bumper. They guide the finish and layout. The game van retains its own trim and equipment.

[Fixed views and OpenCV differences](../verification/conversion-van-doors.jpg) show the previous finish, revision and maximum absolute channel difference. The rows cover the isolated shell, rear and quarter in daylight, then two night views with the brakes on. The shader separates the previously continuous reflection into two panes with rounded rubber seals, ivory inner edges and a narrow joint between the wiper and handle. It follows the existing shell. The doors remain fixed. A first pass put an abrupt finish change beside the bumper step. The revision tapers the metal finish and bends the reflected light at the top and bottom lips.

In the 960 × 760 isolated rear view, mean absolute horizontal grayscale differences between neighboring pixels fell from 1.99 to 0.51 on the left bumper and 2.30 to 0.93 on the right. The 185 × 18 crops start at (206, 560) and (562, 560). The brightest right-hand reflection still varies vertically. Two city views from the front matched exactly. The change to the broadside view above 12 levels was confined to a 16 × 22 area at the bumper return.

Provisional detail and likeness rise to 76 and material to **67/100**. The glass remains opaque, the lower door panels show uneven shading in sunlight and the front glazing needs review.

Two Linux AMD Compatibility runs on NG 26443087b at 960 × 760 produced identical change masks in all eight city views. A separate Vulkan Forward+ capture confirmed the split and seals on the isolated van. The two city timing runs reversed camera and shader order in the paused scene. Each variant used one warm-up block and four measured blocks per view, with ten settling frames followed by forty timed frames.

| Camera | Draws | Original → revised median frame time (ms) | Reverse order (ms) |
| --- | ---: | ---: | ---: |
| Day rear | 224 | 7.65 → 7.63 | 7.55 → 7.88 |
| Day quarter | 277 | 8.88 → 8.92 | 8.19 → 8.39 |
| Night quarter | 238 | 13.53 → 13.72 | 12.15 → 12.42 |
| Night elevated | 218 | 9.83 → 9.70 | 9.78 → 9.83 |

Draws and primitive counts matched in every pair. Six of eight medians rose, with the largest increase about 0.32 ms before rounding. This is a finish improvement with a small observed cost. Windows is untested.

The local gallery scenario passed all 45 fitted drives and prepared 22 parking copies. It checks wheel clearance, steering, braking, reversing and the conversion van shader selection.

## Blue pickup grille

The [Bigfoot 19 photograph](https://cdn.shopify.com/s/files/1/0022/6469/4854/files/bf19-2025.jpg?v=1739997677) informed the gold surround and dark radiator openings. The game keeps its own paint scheme and vertical lights. HBR 017 is a fictional front plate based on vehicle ID 17.

Only the tapered pickup shell receives the eight-column grille, chrome bumper and rubber strip. Projecting the plate onto a plane keeps the digits straight across the scanned recess. A NumPy replay of the vertex adjustment on the shipped mesh moved 509 vertices by at most 39 mm. All 735 affected triangles retained positive area and a positive dot product between their old and new face normals.

[Day and night comparisons with OpenCV heatmaps](../verification/blue-pickup-grille.jpg) show four of the eight fixed course views. The material score rises from 65 to 67 for separate finishes. The windshield and roof lights still need work.

Godot NG 26443087b on AMD Linux passed the pickup course and all 45 local gallery drives. Forward+ close-ups confirmed the grille and plate. Compatibility at 960 × 760 used a frozen course, alternating shaders and reversing the sequence and camera order on the second run. Each number is the median frame time in ms across four 40-frame blocks per shader after warmup.

| View | Original | Revised | Original, reversed order | Revised, reversed order | Draws in both |
| --- | ---: | ---: | ---: | ---: | ---: |
| Day close | 19.256 | 17.370 | 17.225 | 16.348 | 233 |
| Day angled | 11.355 | 10.271 | 19.912 | 17.589 | 493 |
| Night angled | 20.297 | 17.631 | 17.740 | 16.976 | 430 |
| Night high | 10.094 | 10.446 | 15.673 | 10.925 | 436 |

Primitive counts also stayed constant. Run-to-run variance and the mixed night high result limit conclusions about frame rate. Windows remains untested.

## Blue coupe optics

The [1972 front view](https://21classics.com/images/72-nova/front.jpg) on [21 Classics](https://21classics.com/src/pages/cars/sold/1972-chevrolet-nova-ss) shows single round headlamps, horizontal grille slats between bright rails and rectangular amber lights below. The revised finish shades the rings, ribbed glass, reflector centres and bumper lenses separately on the existing shell. It keeps the grille unbranded. The material score rises from 65 to 67. The uneven bumper, blank plate and residual arch shading remain visible.

[Before, after and OpenCV differences](../verification/blue-coupe-optics.jpg) include both signal directions and day and night views. In eight fixed assembled views the two rear images matched exactly. The side view changed at the leading grille edge. The daytime signal difference above 30 levels in any channel grew from 172 and 173 pixels to 1,110 and 1,089 pixels in two separate bumper regions at 960 × 760. The night comparison also produced two distinct regions.

For a separate frontal comparison, align the 760 px wide reference to the isolated shell by the two headlight centres, using the same scale and translation for both versions. Extract amber in the two bumper openings with OpenCV HSV bounds (3,125,120) to (26,255,255) and a 3 × 3 close. Compare each mask with the corresponding positive red-channel change above 30 between opposite indicators. Left-to-right image IoU rose from 0.125 and 0.152 to 0.610 and 0.537. Different camera perspectives and the scanned bumper shape limit this comparison.

Godot NG 26443087b on AMD Linux passed the 45 local gallery drives, including the revised lens positions. Isolated Compatibility and Forward+ captures showed two independent signals. Compatibility timing used the frozen game, four cameras, 960 × 760, adaptive scaling off, ten settling frames per block and four measured 40-frame blocks per finish after warmup. The second run reversed the camera and shader timing order.

| Median ms per frame | Original | Revised | Original, reversed order | Revised, reversed order | Draw calls |
| --- | ---: | ---: | ---: | ---: | ---: |
| Day front | 5.462 | 5.511 | 9.352 | 8.944 | 176 |
| Day angled | 6.063 | 6.142 | 7.877 | 7.955 | 210 |
| Night angled | 7.140 | 7.047 | 9.231 | 9.469 | 176 |
| Night high | 6.775 | 6.746 | 9.969 | 9.338 | 205 |

Each pair had identical draw calls and primitive counts. The day angled view cost about 0.08 ms more in both orders. Overall timings were mixed. There is no demonstrated FPS gain or Windows result.

## Civilian SUV steering controls

The [luxury SUV](#shared-luxury-suv) and [touring SUV](#touring-suv) share controls from the [host model](../../vehicles/luxury_suv.glb). The eight keys and centre pad share one finish, the pods another and the lower forks a third. The exterior groups these 13 parts into three surfaces on the same rotating pivot. The rim retains its own mesh for grip and level of detail. Cockpit view restores the original controls. The police variant uses a different host.

The [gallery drive](../../tests/vehicle_gallery_drive.gd) compared the full triangle sequence in pivot space within 0.5 mm, checked each material and switched exterior → cockpit → exterior. All 45 local drives passed. [Fixed views and absolute differences](../verification/suv-steering-controls.jpg) show the original parts, grouped controls and OpenCV heatmaps. The three close camera angles use the exterior assembly so both versions remain visible when comparing steering.

On AMD Linux with pinned Godot NG 26443087b, use Compatibility at 960 × 760 with vsync and adaptive resolution off. Freeze the same city and alternate the original and grouped controls. After two warmup blocks, take the median of four blocks of 32 frames per configuration with eight settling frames per switch. Reverse the vehicle, camera and timing order for the second run. Only the first three views per vehicle are timed repeatedly.

| Street view | Median ms before → after | Reverse run ms before → after | Draws saved | Primitives saved |
| --- | ---: | ---: | ---: | ---: |
| Luxury front | 8.871 → 8.570 | 12.608 → 13.265 | 20 | 56 |
| Luxury rear | 11.748 → 12.338 | 12.125 → 11.093 | 20 | 56 |
| Luxury side | 17.084 → 16.115 | 16.944 → 17.858 | 20 | 316 |
| Touring front | 9.296 → 9.238 | 9.769 → 9.608 | 20 | 56 |
| Touring rear | 17.049 → 14.528 | 11.158 → 11.159 | 20 | 56 |
| Touring side | 22.422 → 18.475 | 16.896 → 14.436 | 20 | 316 |

Each comparison used the same loaded vehicle within a run. Scene totals varied between runs, including the luxury side baseline at 270 and 349 draws. The reduction held in both orders. At extreme close range one steering direction added 752 submitted primitives because the grouped mesh selected a different detail level. At most 16 pixels per 960 × 760 frame changed by more than five channel levels across the twelve views in each run. Timing varied with system load. These measurements do not establish a general driving or Windows FPS improvement. Appearance scores remain unchanged.

## Orange fastback optics

The [front reference](https://wallpapercave.com/wp/wp13175067.jpg) shows three slanted vents on each side of a divided grille, broad rectangular reflectors and amber indicators above clear corner lenses. The revised material follows those shapes without a badge. It shades the windscreen using a curved normal and the existing panorama. The wipers and seals remain visible. The glass is still opaque and the side openings and overhangs need work. The provisional material score rises from 65 to 68.

For the isolated front comparison, map the 627 × 470 photo to the 960 × 760 render using the outer lamp span (x 94–535 to 245–715) and upper edge (y 234 to 408). Apply that same uniform scale and translation to both versions. Extract amber in the two upper corners using OpenCV HSV (3,125,120) to (26,255,255) and a 3 × 3 close. Compare each mask against a positive change above 30 in any channel between opposite signals. From image left to right, IoU rose from 0.069 and 0.063 to 0.609 and 0.630. Perspective and manual landmarks limit precision. This measures the indicators alone.

[Assembled views and absolute differences](../verification/orange-fastback-optics.jpg) show the two lighting conditions and opposite signal directions. In the day close-up the two signal regions grew from 64 and 61 pixels to 686 and 623 pixels at 960 × 760 (absolute difference above 30 in any channel). The straight rear view matched exactly. The angled rear view includes the windscreen through the side opening. Isolated shell checks covered Compatibility and Forward+. All 45 local road choices passed the gallery drive on Godot NG 26443087b.

Two Linux AMD Compatibility runs reversed the camera and material order. After one warm-up pair per view, each median used four blocks of 40 frames per material with ten settling frames per block. In order (day front, day oblique, night oblique, night elevated), the changes in milliseconds were +0.277, +0.008, +0.066, +0.492 and −0.137, −0.083, +0.157, +0.077. Draw and primitive counts matched within each pair but differed across launches. Both night angles showed a small cost. These runs establish no FPS gain or Windows result.

## Executive saloon side finish

The [two-tone side profile](https://www.vegasautogallery.com/imagetag/4864/9/l/Used-2023-Mercedes-Benz-S-Class-Maybach-S-680-1749950117.jpg) from [Vegas Auto Gallery](https://www.vegasautogallery.com/used-vehicle-2023-mercedes-benz-s-class-maybach-s-680-c-4864/) shows a rising bright sill below a shaded crease and a narrow highlight under the windows. The finish now follows those lines and smooths the reflected light over the lower doors. A trial highlight flattened the door handles, so they retain their original finish.

The two front wings and rear pillars had rectangular sections assigned to the upholstery. The 288 affected triangles now sample adjacent unmarked body paint, using the same paint material as their neighbours. A binary comparison of the unordered collection of triangles, preserving corner order and normals, matched all 36,749 faces. The embedded texture bytes matched too. Sharing repeated vertices removed 601 vertex records and cut the GLB by 27,872 bytes.

[Day, night and close comparisons](../verification/executive-side.jpg) show the assembled car and two isolated detail checks. In orthographic Forward+ views, the mean absolute greyscale jump across the upper pillar boundary fell from 24.6 to 0.5 levels on the left and from 43.7 to 2.1 on the right. Sample 40 columns from x 914 at y 259 and 263 in the 960 × 760 image after flipping the right view horizontally. The edge next to the window remains visible at high magnification. The handles, windscreen frame and dark headlights still need work. The material score rises from 65 to 68.

For the sill check, resize the 2.6 m high Compatibility elevations to 36% (about 105 px/m). Across the central two metres of the sill, compare peak greyscale within four pixels of the trim centre with mean paint brightness six to ten pixels above it. The fraction exceeding 25 levels rose from 10% and 18% to 100% on both sides. The reference also clears this threshold across the sampled span. The revised median contrast is still lower (85 and 94 levels against 132 in the reference). Lighting and camera differences limit this check to trim continuity.

All 45 local road choices passed the gallery drive on Linux AMD Godot NG 26443087b. Two Compatibility launches alternated original and revised meshes and shaders in a frozen scene at 960 × 760 with VSync off. The second launch reversed the camera and material order. Each median uses four 40-frame blocks per version after one warm-up pair and ten settling frames per block. Draw and primitive counts matched within every pair.

| View | First run, previous → revised (ms) | Reverse run, previous → revised (ms) |
|---|---:|---:|
| Day side | 11.715 → 11.528 | 8.740 → 8.322 |
| Day front quarter | 8.370 → 8.362 | 8.242 → 8.604 |
| Night front quarter | 10.499 → 10.214 | 9.562 → 9.617 |
| Night rear quarter | 10.620 → 12.705 | 11.846 → 12.211 |

The day side view improved in both runs. The night rear quarter cost more in both, with a 23.392 ms block in the first run. The other views varied. These measurements establish neither an overall frame rate gain nor Windows performance.

## Pump engine front lights

The [retired LA engine](https://www.usfirepolice.net/ca_california/ca_lafd_retired_2/ca_lafd_retired_engine_200.html) and [front apparatus photo](https://www.flickr.com/photos/34249366%40N03/8715311203/) inform the rectangular lamp stacks and divided roof bar. The fitted shell sets the spacing. The blue warning colour follows the game. The center stays clear. The upper outer pair flashes with the roof, amber indicators run independently and the inner driving pair comes on with high beams. The lens cells fade with distance. This uses the existing surface and adds no meshes or draws.

[Fixed views and OpenCV differences](../verification/pumper-front-lights.jpg) show the previous finish, revision and maximum absolute channel difference with one circuit active. The last two close angles use a second sun direction. The small change above the rear body is the exposed roof bar. At 960 × 760, the two steady roof lights changed 378 pixels before and 3,660 after at a threshold above 10/255 in any RGB channel. Intersection over union with the manually estimated outer lens rectangles rose from 0.066 to 0.959. These rectangles measure coverage on the game mesh, not likeness to a photograph.

Godot NG 26443087b on AMD Linux Compatibility passed all nine five-view panel stability checks and the eight-state frontal pixel test. The local gallery drive passed all three fire engine bodies. The provisional minimum rises from 66 to 68 for the revised lens material. Window seals, old red trim around the warning lenses and hose fittings still need work. No FPS claim.

## Roadside driving lights

[Trafikverket’s Stockholm fleet photo](https://via.tt.se/data/images/00225/78c2f9ba-a5d9-4f0b-a471-65f17a17d423-w_960.jpg) shows separate low amber lenses and rectangular headlamp assemblies. The four round housings come from the supplied model. The [Strands driving light](https://strandsamerica.com/products/siberia-night-ranger-7-9) informed the dark rim and grouped reflectors. The cell arrangement is an interpretation.

The four formerly blank discs now illuminate only above the normal night beam setting. The projector and lower white strip follow the sloping housings. Darker idle amber glass makes the warning pulses more distinct. [Fixed views](../verification/roadside-driving-lights.jpg) show the previous shader, revision and OpenCV maximum channel difference. The first row enlarges the lamp rail. Both shaders use high beams, the same warning phase and the live rear board material. No rear pixels changed.

In the 960 × 760 frontal view, switching from low to high changed 3,609 rail pixels above 10/255 in any RGB channel, previously zero. IoU with four 17 px radius discs centred on the fitted openings was 0.948. This measures coverage on the mesh. The panel test samples eight lighting states on both trucks and repeated five angles on nine shells. The local gallery drive passed all three fire service choices.

Godot NG 26443087b on AMD Linux Compatibility submitted two draws and 39,329 triangles for the isolated body in all six views. Two runs reversed camera and shader order, with six blocks of 36 frames per shader after eight settling frames. Median frontal frame times went from 1.217 to 1.186 ms and 2.297 to 2.237 ms. Three-quarter results went from 1.084 to 1.115 ms and 2.369 to 2.335 ms. Timing varied too much to claim a gameplay speedup.

Detail 77, material 69 and integration 67 bring the provisional minimum to 67/100. The truck still shares fire service tasks. Cab glass and mesh defects remain open.

## Stainless coupe

Vehicle 85 keeps its original save ID and controls. The new Tripo shell uses the [factory drawing and specification table](https://blog.designed79.co.uk/wp-content/uploads/2012/11/DMC-WorkshopManual.pdf#page=19), [owner manual](https://www.europartsinc.com/dmc/DMC-12_Owners_Manual.pdf#page=40) and [exterior photos](https://www.careofcarl.de/de/delorean-dmc-12-sold). The factory parts listings distinguish [outer high and low beams](https://store.classicdmc.com/101315-headlight-high-low-3-prong-outside.html) from [inner high beams](https://store.classicdmc.com/101316-headlight-high-2-prong-inside.html).

| Measure in mm | Reference | Fitted |
| --- | ---: | ---: |
| Length | 4213 | 4212 |
| Body below 750 mm | 1856 nominal width | 1853 |
| Height above ground | 1140 | 1140 |
| Wheelbase | 2410 | 2410 |
| Front and rear track | 1590 / 1594 | 1590 / 1594 |
| Front and rear tyre width | 195 / 235 | 195 / 235 |
| Front and rear tyre diameter | 589.6 / 663 | 589.6 / 663 |

The mirror envelope measures 2026 mm. The cut shell starts at 120 mm above ground. This bound includes the liners and does not establish chassis ground clearance. Bob 1.3.1 produced the seats, headrests, dashboard and console. The separate glass surface retains the window shapes and the rear louvres remain opaque. The front grille and plates replace source markings. The converted mesh uses 38,476 exterior, 5,106 glazing and 1,728 trim triangles before the rolling wheels and driver. The Khronos validator reported zero errors and warnings.

Meshoptimizer reordered the opaque triangles and vertex data. The transparent surface retains its drawing order. The three surfaces now use 16-bit indices. File size fell from 4,264,052 to 3,992,188 bytes. A triangle comparison confirmed identical winding and attribute bytes including tangents. Simulated 16-entry FIFO misses fell from 50,059 to 31,460 for the shell and from 2,934 to 2,463 for the trim.

[Four city angles](../verification/steel-road.jpg) show the revised wheel openings and recessed liners. [Cabin views](../verification/steel-drivers.jpg) show the seating and controls for Axel and Alma. The [lighting comparison](../verification/steel-lighting.jpg) reads left to right, then top to bottom. The front views show lights off, dipped and high beams. The rear views show lights off, braking and reversing. Alternating indicators test both sides. These captures exercise the material inputs directly.

Two Linux runs on Godot NG 28e967b39 used Radeon OpenGL Compatibility at 960 × 760 with VSync and adaptive resolution off. The city stayed fixed while the vehicle moved through 48 poses after 12 settle frames. Compare median block means in milliseconds for eight blocks per version and view, using ABBA BAAB twice and reversing that order in a fresh process. Only this replacement was enabled.

| Order | View | Before ordering | After ordering | Draws per block for either |
| --- | --- | ---: | ---: | ---: |
| Forward | Rear | 22.404 | 21.994 | 148488 |
| Forward | Front | 15.751 | 15.078 | 130899 |
| Reverse | Rear | 22.731 | 24.007 | 148488 |
| Reverse | Front | 13.787 | 14.189 | 130899 |

All eight paired start and end frames matched exactly. Retain the smaller asset for storage savings. The timing direction reversed between runs, so these measurements establish no repeatable FPS gain. Windows remains unmeasured.

Both 28e967b39 and the pinned 26443087b build passed the 98-file catalog check and the focused picture-menu drive on Linux with the full catalog available. The test prepared 23 parked bodies, checked the four wheel sweeps and liners, drove both directions and checked sightlines and grip. The seat adjustment raised head clearance from about 7 mm to 41 mm for Axel. Alma cleared the roof by 88 mm. These distances are from the instrumented fitting pass. The final regression requires over 25 mm for both. Two earlier graphics runs hit the memory reserve. The final isolated capture and both replays exited normally.

## Electric golf cart

The supplied silver two-seater replaces the selectable exterior on card 76. The [Onward gallery](https://www.clubcar.com/en/personal/golf-carts/onward-2-passenger) and [technical dimensions](https://www.clubcar.com/en-us/personal/golf-carts/onward-2-passenger/specifications) provide a size and proportion comparison. The exact source vehicle is unknown. The fitted shell measures 2,321 × 1,238 × 1,800 mm with a 1,664 mm wheelbase. The original game model measured 2,780 × 1,588 × 2,152 mm with a 1,770 mm wheelbase. The electric profile, gentle mode and existing collision rig stay in place.

The conversion reduces 4,861,030 source triangles to 29,095 across three surfaces. A curved 24-triangle pane replaces overlapping glass. The rebuilt bumper and cockpit trim use Bob 1.3.1. The wheels use separate rolling pivots with 226 mm radii and 900/1,010 mm front/rear track. The Khronos validator reported zero errors and warnings.

- [City views](../verification/cart-road.jpg) show the smaller body and wheel contact.
- [Axel and Alma](../verification/cart-drivers.jpg) sit on the left with their hands on the live steering wheel. [Both eye positions](../verification/cart-cabin.jpg) use the same open cabin as the exterior. Mirrors still lack live reflections.
- [Light checks](../verification/cart-lighting.jpg) show dipped and high beams, amber signals and separate brake and reverse cells. The lower red reflectors stay passive.

Local Linux checks passed on Godot NG 28e967b39 and the pinned 26443087b. The catalog checked all 100 files. The golf cart scenario ran with both stock and fitted assets. The gallery scenario prepared 24 parked bodies, selected the fitted cart and exercised driving, turning, braking and reversing. Captures used the local Radeon Compatibility renderer on 28e967b39. An earlier capture exceeded the memory guard at shutdown. The final set uses the repeated run after adjusting the amber signals.

### Golf cart mirrors

The [Club Car accessory photos](https://www.clubcar.com/en-us/club-car-accessories/personal-golf-cart-accessories/golf-cart-side-mirrors) informed the upright cases and stalk position. The new Bob housings attach to sloped brackets on both pillars. The convex lenses have a 6 mm return at the edge and face inward. They reflect the environment only. They cannot show live traffic behind the cart.

The fitted body now has 29,278 triangles across four surfaces. Welding identical trim vertices kept the file 12,612 bytes smaller despite the 183 extra triangles. The full span remains 1,238 mm. Khronos validation reported no errors or warnings.

The first driving test caught a hidden steering wheel. Cabin detection now checks the named trim at index 2 even when another surface follows it. The gallery checks both lens positions, normals and finish alongside the existing grip, headroom and sightline checks.

[Before on the left and after on the right](../verification/cart-mirrors.jpg) shows both lenses, Axel and Alma at the wheel and a night close-up. Nine pairs used Linux Radeon Compatibility at 960 × 760 on 26443087b. The left close-up and front exterior took two and three additional draw calls respectively. With four interleaved 20-frame samples per mesh per view, median frame times went from 14.81 to 14.42 ms close up, 12.92 to 13.17 ms outside and 62.36 to 60.92 ms in the driver's seat. These mixed results do not establish an FPS improvement.

Both the cart and the orange Compact crossover passed the menu drive on Linux 26443087b and 84f437b4b. The pinned engine also checked all 106 catalog files and both cart speed modes.

## Sleeper tractor

The supplied white Tripo sleeper replaces the Long-nose truck cab on card 51. Compare the [LT gallery](https://www.international.com/products/trucks/series/lt), [sleeper specifications](https://www.international.com/-/media/project/tratongroup/international/international/brochures-and-collateral/lt-series/pm_int_ltseries-sleeperspecs-2024-9-23-1.pdf?rev=ffcc29310699419ea794bab49b50627a) and [vehicle photograph](https://www.rushtruckcenters.com/truck-inventory/626886-international-lt625). This is a family-level match. The existing 6×4 rig measures 5.405 m from the steering axle to the tandem centre, within the published 173–256 inch range. The tandem spacing is 1.350 m. The fitted shell measures 2.866 m across the mirrors and reaches 4.102 m above the road before the warning beacon. The full rig length in the dimensions register includes the trailer.

Remove the generated wheels and markings, cut the glazing and arch openings and use the original ten tractor and eight trailer wheels. The dashboard uses bevelled Bob geometry. The fifth wheel, independent trailer yaw, steering column, seat and driver controls stay on the original rig. The first exit shares the cab mesh with the parking bay. Its lights use independent materials.

The 4,872,012-triangle source yielded a 99,992-triangle review mesh and a 54,607-triangle cab in three surfaces. Meshoptimizer ordering and 4:4:4 JPEG maps kept the fitted file to 5,352,480 bytes. The map conversion alone reduced it from 13,046,152 bytes. Across twelve matched Radeon views the RGB RMS difference was 0.04–0.48 on an eight-bit scale. Disk savings do not establish frame-rate gains.

[Road view](../verification/sleeper-road.jpg) · [Drivers](../verification/sleeper-drivers.jpg) · [Cockpit](../verification/sleeper-cabin.jpg) · [Front and trailer circuits](../verification/sleeper-lighting.jpg). Two larger city capture attempts hit the Linux memory guard. A single-location run with a 95 m camera range completed with the reserve intact. The close-up grille still has uneven slats and the mirrors lack live reflections.

Khronos validation found no errors or warnings. Linux builds 28e967b39 and 26443087b passed catalog (102 files), fitted cab, headlamp, articulation and menu driving checks. The cab check tests both eye rays, both drivers' hands through steering lock, first exit and separation at −35°, 0° and +35°. The gallery check includes 25 parked bodies. The newer engine also passed the stock cab and drive, parcel parking, reverse warnings, equipment warmup and idle camera. Use real time for the horn capture. One fixed-step run produced a silent second sample, while the real-time run measured mirrored channel energies of 1,020 and 341.

### Sleeper exterior UV repair

Compared cab surfaces with the [white LT625 reference](https://www.maximinc.com/truck-287488-2020-international-lt625-6x4-sleeper). The [initial Blender audit](../test-reviews/ladder-station.md#blender-geometry-audit) combined textured and untextured faces. Godot and the GLB both confirmed 55 collapsed triangles on the 47,960-triangle textured exterior. Move one UV component at a time along the atlas axes, preferring small changes to adjacent areas and the local tangent handedness. Reject any flip of a previously nonzero UV triangle. The final binary changes only 53 UV pairs, each by at most 1/32 texel on the 2,048-square maps.

Khronos validation returned zero errors and warnings. Blender 5.3.1 now reports only the 6,647 untextured triangles for this UV check. All 45 exact position duplicates identified in the earlier audit have opposite winding and were kept. The five possible coplanar overlaps and three suspected detached groups are separate findings and remain open.

On Linux Radeon Compatibility, Godot NG 26443087b read zero collapsed exterior triangles. Across twelve matched 960 × 760 views eight matched exactly and four differed by one channel level at most, affecting 25 pixels in total. The fitted cab scenario checked shared parking geometry, lamps, both drivers and articulation. On 84f437b4b the fitted gallery started, steered, braked and reversed the truck. Keep the existing rating until visible detail improves.

### Sleeper instruments and supports

Compared the [LT625 instrument panel](https://www.soarr.com/for-sale/trucks/specs/16384513/2026-International-LT625) with the two prominent round dials in the fitted cab. The game simplifies the readouts to engine load and measured speed from 0 to 120 km/h. Both needles had a 2 mm air gap and sat 10 mm off centre. Tapered needles now turn through 248° on [Bob spindles](../../tools/sleeper_pivot.pipe) centred on the printed scales. The driven cab rotates the pointer vertices in its existing lining surface. The parked copy shares the geometry and keeps its own zero reading.

[Before and at rest above, two driving inputs below](../verification/sleeper-gauges.png). Pinned Linux Radeon Compatibility at 960 × 760. The gallery and instrument tests exercised independent responses, reverse speed and the upper limit. The pictures use controlled inputs for repeatability.

The other detached group was the left wheel liner. [Folded supports](../../tools/sleeper_support.pipe) connect both liner crowns to the shell. Bob 1.3.1 validated both parts as watertight. Recessed the inner roof corner by 2 mm and separated the grille fold by 0.6 mm. Added 216 triangles, keeping three surfaces and all existing maps. The fitted GLB is 5,368,016 bytes.

### Sleeper scales

The [LT625 dashboard](https://www.rushtruckcenters.com/truck-inventory/608975-international-lt625) inspired white numerals and warm pointers. The left instrument shows engine load in percent, the right shows km/h. Each minor interval represents five units. The [comparison](../verification/sleeper-scales.png) shows the original on the left. The initial fixed camera suggested clipping. See the [driver eye checks](#sleeper-driver-view) for the actual projection. Keep the 66/100 rating pending further review.

Replaced 22 blocks with one shared mipmapped SVG in the existing lining shader. The GLB now has 54,559 triangles and weighs 5,359,392 bytes. Khronos reported no issues. Blender found no floating parts or coplanar conflicts. Its generic check still flags 6,599 faces on the glass and lining without stored UVs, duplicate vertices, 902 potential back-to-back pairs and the wheel-free body's ground clearance. The shader generates dial coordinates from local positions.

Adapted [MatDuet’s lighting and viewpoint checks](https://github.com/iamNCJ/MatDuet) locally in Godot. Six fixed-camera lighting samples and six fixed-light camera samples used controlled readings. No material extraction or upload. On pinned Linux Radeon Compatibility at 960 × 760, median GPU time across the close-ups rose from 1.659 to 1.771 ms. Each view used ten warm-up frames and 35 timed frames.

Two runs in opposite order over 12 wider views showed 264 fewer primitives with identical draw counts. Ten views matched pixel for pixel in each run. Only the two interior views changed, costing an extra 0.041–0.054 ms each. This improves legibility up close without demonstrating a frame rate gain.

### Sleeper driver view

[Axel above, Alma below](../verification/sleeper-view.jpg). In the original forward view the instrument bottoms reached 99.7% and 97.2% of screen height. The keyboard grid hid the instruments indefinitely because only the hidden text label advanced the opening timer. Both layouts now count visible play time toward the same eight seconds. The phone and pause still suspend the countdown.

The fitted cab keeps the pupil positions. Widening the vertical field from 74° to 78° and aiming two degrees lower keeps the upper sightline within 0.1°. At 960 × 760 on Linux Radeon Compatibility, the dial bottoms reached 93.0% and 90.8% with the horizon at 36.8%. The right column shows the HUD after expiry. Captures used the last 10 ms of the timer to exercise the transition. No change to the original truck or chase view.

Blender 5.3.1 game QA found no remaining detached groups or overlapping same-facing pairs. It still reports 6,863 untextured triangles as missing UV area, duplicate vertices, possible back-to-back contacts and the cab-only ground offset. Godot checked all 47,960 textured triangles. Khronos validation returned zero errors and warnings. Checked 12 fixed views and four close-ups. The wheel and grille close-ups matched exactly. The cab scenario passed on Linux 26443087b and 84f437b4b, and the latter drove the fitted choice from the gallery. No FPS gain claimed.

Detail rises from 68 to 71 and integration from 82 to 84. Material remains 66, limiting the overall score. The glass, grille and unlabelled dial scales still need refinement.

## Midsize pickup

The second choice on card 26 has its own body, cabin and running gear. The 6.030 m crew cab remains first. The [manufacturer dimensions](https://www.fromtheroad.ford.com/content/dam/fordmediasite/us/en/library/2024/specs/2024-Ford-Ranger-Technical-Specs.pdf), [exterior photographs](https://www.revmatchmedia.com/posts/2024-ford-ranger-lariat-review-king-of-the-mid-size) and [cabin gallery](https://www.caranddriver.com/photos/g62411318/2024-ford-ranger-test-interior-gallery/) informed the fit. Targets in metres were 5.349 long, 1.918 wide across the body, 2.202 including mirrors and 1.890 high. The wheelbase is 3.269 m and the track is 1.621 m. The 255/65 R18 tyres have a nominal radius of 394.35 mm.

Bob 1.3.1 and meshoptimizer helped reduce 4,929,962 source triangles to 99,990 before fitting. The finished body uses 57,517 triangles on three surfaces in 4,653,632 bytes. The last revision closed gaps beneath the pillars and raised the gauges 67 mm above their first position. Both views now keep the same fitted cabin. Separate lamp regions include the high stop strip. Side highlights remain uneven and the alloys and mirrors need finer detail.

The Linux gallery drove both choices on 26443087b and 84f437b4b. Both builds checked all 104 catalog files. The gallery checks both profiles, hand contact, sole height within 5 mm of the floor, passenger headroom, wheel clearance and beam placement. The latest local build also passed the stock pickup drive, grip, tyre workshop and three-stop freight scenarios.

[Road](../verification/midsize-road.jpg) · [Drivers](../verification/midsize-drivers.jpg) · [Cabin](../verification/midsize-cabin.jpg) · [Lights](../verification/midsize-lighting.jpg)

## Classic crossover

The **Compact crossover** on card 73 uses the supplied orange Tripo body when fitted bodies are enabled. Its mesh node is named Classic crossover. The [Rancho gallery](https://www.auto-forever.com/voitures/matra-simca-rancho-histoire-et-fiche-technique/) and [dimensions](https://fr.wikipedia.org/wiki/Matra-Simca_Rancho) informed the raised rear roof, glass and track. The fitted shell measures 4250 × 1782 × 1735 mm over mirrors with a 2520 mm wheelbase. The body target is 1665 mm. The front and rear tracks are 1410 and 1350 mm. Four separate wheels retain the generated rims with rebuilt shoulders, shorter inner barrels and arch liners.

The [front](https://images.autoreview.nl/original/matra-rancho-697211.jpg), [rear](https://public.carjager.com/content/2020/10/14162416/Matra-Simca-Rancho-12.jpg) and [1980 interior](https://www.gieldaklasykow.pl/talbot-matra-rancho-1980-poznan/) informed the lens masks, checked seats and tilted twin instruments. The speed needle uses road speed. Revs approximate engine load and four virtual gears. Both profiles have their own leg pose. The gallery checks grip, headroom, shoe height, sight lines, steering and both needles. The original card keeps its existing camera options when the fitted body is disabled.

The conversion took 4,940,080 source triangles to 65,229 including the replacement cabin. Khronos validation reported zero errors and warnings. Compact textures saved 450,432 bytes at unchanged geometry, leaving 4,864,108 bytes. Across 28 matched Linux Radeon Compatibility captures on 84f437b4b the RMS channel difference was 0.019–1.054 on a 0–255 scale. At worst 128 pixels changed by more than 16 in any channel. Mirror edges and some trim still undulate. The wipers are simplified and dial markings get hard to read at distance.

Both Linux builds checked 106 catalog files. The pinned 26443087b gallery covered all 50 fitted choices in two runs of 28 and 22. The newer engine repeated the fitted crossover, stock crossover, taxi and classic sports car, taxi dispatch, rear seating, everyday cars and default camera tests.

[Road views](../verification/trail-road.jpg) · [Lamps](../verification/trail-lighting.jpg) · [Cockpit](../verification/trail-instruments.jpg)

## Farm pickup bed

The [white conversion](https://www.klaravik.se/auktion/produkt/1242240-a-traktor-volvo-740/) and [slow vehicle reflector](https://pateurope.com/en/specials/various/361242-rear-warning-sign-aluminium-slow-moving-vehicle) inform the checker plate, fasteners, satin liner and triangular orange centre with a red return band. Two small maps use the existing upholstery surface. The three surface slots, glass, tangents and geometry remain intact. The GLB shrank from 10,232,096 to 9,537,604 bytes. Khronos reported no errors or warnings.

Seven CPU silhouettes matched. The paint pass preserved 1,902,844 protected texels per body map. On the pinned Linux engine the two rear angles show the changed bed and sign. Four signal states from each end retain both HBR 740 plates. The driver remained visible. A randomly selected front passenger differed between launches, so these captures only support comparisons of the fixed fittings. The wheel boxes still have coarse edges and the conversion lacks a measured drawing.

[Original and revised bed](../verification/farmcab-bed.jpg) · [Lamp states](../verification/farmcab-optics.jpg)

## Vacuum truck mesh reuse

The [four-axle model](#four-axle-road-integration) retains all 112 nodes, 83 instanced surfaces and 150,312 visible-mesh triangles before LOD selection. Reusing identical meshes reduced the stored mesh count from 79 to 32. The inventory counts each resource once. Exact vertex attribute reuse and [meshoptimizer](https://github.com/zeux/meshoptimizer) index ordering took stored vertices from 164,259 to 100,496. Glass and lamp faces retain their order. The file dropped from 17,276,432 to 16,930,324 bytes. Khronos reported zero errors and warnings.

All named transforms and textures remain intact. The conservative bounds matched in 106 boom and 96 hatch poses with fixed rams. Both Linux engines passed the drain mission, including wheel contact on the bridge, lowering the hose, drying the drain, returning after rain and restoring saved state. [Radeon trials](../test-reviews/fitted-road-20270102.md#vacuum-truck-vertex-reuse) show why the less aggressive version was selected. The appearance score stays at 68.

## Convertible registration

The [A-tractor](#farm-pickup-bed) and the [small convertible](#roadster-canvas-and-two-door-trim) both showed HBR 740. The A-tractor retains it. The convertible now reads HBR 407 at both ends. Only the horizontal positions of 72 digit vertices changed. The 74 mm character spacing, plate supports, glass, wheel positions, shading and body bounds stay in place. The GLB retains 56,855 triangles. Khronos found zero errors or warnings. The mixed front and rear styling still limits likeness, so the score stays at 66.

[Front and rear comparison](../verification/roadster-registration.jpg) · [Rejected mesh trial](../test-reviews/fitted-road-20270102.md#small-convertible-mesh-trial)

The pinned Linux renderer captured 22 comparison images, including eight signal states, four street views and their thumbnail versions. The side and cabin views matched exactly. In seven moving frames all differences fit inside the rear digits, at most 14 × 5 pixels per frame. The new gallery portrait shows the front plate at the filling station. Both 26443087b and 84f437b4b verified the 106 files and drove the convertible and A-tractor with their final portraits.


## Red triplane

See the [three-wing exhibit measurements and installation](museum-triplane.md). The separate display preserves all existing aircraft.


## Museum annex

The [museum notes](museum-annex.md) cover the model scales, aircraft identifications and four military displays.

## Additional models

The [viewer notes](model-gallery.md) list review limits and references. Likeness here estimates how clearly the vehicle family is recognisable. Integration measures the current display or vessel role. Viewer-only entries still lack driving rigs. See [vessel measurements](fitted-vessels.md) for the separate Lotten shell.
