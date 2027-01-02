# Model quality scorecard

The [Tripo vehicle scorecard](model-reviews/local-bodies.md) covers the fitted fleet used by normal launches and exports.

## Harly Dundersson

Förebilden är [2024 Fat Boy 114](https://h-dmediakit.com/epapi-get/pdf/bikepages/specs/2024/flfbs/specifications_flfbs_us.pdf) med 1 665 mm hjulbas. [Red Rock](https://www.mikesfamous.com/Motorcycles-Harley-Davidson-Fat-Boy-114-2024-New-London-CT-79070dd1-f90e-4234-bd09-b0ca00587270) och [bildserien från Dothan](https://motorcycledealer.com/products/18697.html) gav proportioner, färg och kromdetaljer. Eget tankmärke. Förenklad mekanik, speglar och instrument. Motorljudet bygger på befintlig motorcykelinspelning med sänkt tonhöjd. Bygg med Blender 5.3 och tools/build_harly.py.


## Current selectable inventory and rating status · 27 December 2026

The active gallery in [`scripts/main.gd`](../scripts/main.gd) presents **105 selectable entries** in this order: 66 original road IDs, 3 extras, 16 site-bound machines and 20 newer road IDs. The source of public labels is [`scripts/vehicle_labels.gd`](../scripts/vehicle_labels.gd) for all 86 road vehicles and the 3 extras, and [`scripts/workplace_activities.gd`](../scripts/workplace_activities.gd) for the 16 site-bound machines. The bus tile adds its route number, **City bus 74**. Internal stable IDs and asset paths are not public names. This inventory is a registry check, not a 3D quality inspection.

The six selectable-vehicle scores farther down this file are historical reviews with different rubrics, dates and narrower evidence. Some say 100/100; none is adopted here as a current, independently rechecked 99/100 model rating. Buildings, furniture, people, traffic props and other nonselectable objects still need a separate complete inventory. Existing object notes below are historical records, not an exhaustive audit.

### Provisional reference-backed vehicle ratings

These are conservative **visual review estimates**, not measured geometric similarity or certified scores. Each axis is judged on a 0–100 scale: silhouette/proportions (S), modeled detail (D), color (C), material response (M), likeness to the cited vehicle class reference (L), and in-game integration (I). The provisional overall score is the **lowest** axis. This strict rule keeps a well-tested mission from masking weak material or anatomy. The user’s 100/100 target requires every axis to reach 100 with current evidence. A five-point change is a broad review band, not meaningful precision.

| Selectable model | S | D | C | M | L | I | Provisional overall | Gap to 100 | Main evidence and missing checks |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| Ambulance | 70 | 75 | 75 | 65 | 65 | 75 | **65/100** | 35 | [Road ID 0](model-reviews/emergency-fleet.md#rear-door-vinyl) |
| Police car | 75 | 75 | 75 | 65 | 65 | 75 | **65/100** | 35 | [Road ID 1](model-reviews/emergency-fleet.md#patrol-car-finish) |
| Fire engine | 80 | 80 | 80 | 65 | 75 | 75 | **65/100** | 35 | [Road ID 2](model-reviews/emergency-fleet.md) |
| Police SUV | 75 | 70 | 75 | 65 | 70 | 75 | **65/100** | 35 | [Glazing](model-reviews/emergency-fleet.md#police-suv-glass) |
| Police motorcycle | 70 | 70 | 70 | 65 | 65 | 75 | **65/100** | 35 | [Touring cases](model-reviews/emergency-fleet.md#touring-cases) |
| Luxury SUV | 80 | 75 | 75 | 65 | 75 | 75 | **65/100** | 35 | [Paint and rear lighting](model-reviews/early-fleet.md#black-suv-rear-lights-and-paint) |
| Taxi | 75 | 75 | 75 | 65 | 70 | 80 | **65/100** | 35 | [Door lettering](model-reviews/early-fleet.md#taxi-door-lettering), [instruments](model-reviews/early-fleet.md#taxi-instrument-sightlines) |
| Recovery truck | 75 | 75 | 75 | 65 | 65 | 75 | **65/100** | 35 | [Rail and lockers](model-reviews/early-fleet.md#recovery-truck-enamel) [Deck wear](model-reviews/early-fleet.md#recovery-truck-deck-wear) |
| Sports sedan | 70 | 70 | 75 | 65 | 65 | 70 | **65/100** | 35 | [Reflectors and projector glass](model-reviews/early-fleet.md#sports-sedan-reflectors) |
| Classic estate | 65 | 65 | 70 | 60 | 60 | 70 | **60/100** | 40 | [Cargo trim](model-reviews/early-fleet.md#classic-estate-cargo-trim) |
| Classic fastback | 70 | 70 | 65 | 60 | 65 | 65 | **60/100** | 40 | [Wheel well finish](model-reviews/early-fleet.md#fastback-wheel-well-finish) [Rear lamps](model-reviews/city-and-course-vehicles.md#rear-light-pairs) |
| Electric sedan | 70 | 60 | 65 | 60 | 65 | 70 | **60/100** | 40 | [Paint](model-reviews/early-fleet.md#solid-enamel) |
| City bus 74 | 75 | 77 | 75 | 63 | 70 | 74 | **63/100** | 37 | [Upholstery](model-reviews/early-fleet.md#city-bus-upholstery), [seating](model-reviews/early-fleet.md#city-bus-passenger-seating), [enamel](model-reviews/early-fleet.md#city-bus-enamel-and-indicators) and [tyres](model-reviews/early-fleet.md#city-bus-kerb-guards) |
| Snowmobile | 60 | 60 | 60 | 60 | 60 | 60 | **60/100** | 40 | [Skis](model-reviews/mixed-fleet.md#snowmobile-skis) |
| Track coupe | 80 | 80 | 75 | 60 | 70 | 75 | **60/100** | 40 | [Road ID 13](model-reviews/mixed-fleet.md) |
| Ice cream van | 65 | 70 | 75 | 60 | 65 | 75 | **60/100** | 40 | [Freezer enamel](model-reviews/mixed-fleet.md#ice-cream-van-enamel) |
| Small convertible | 70 | 65 | 70 | 60 | 65 | 70 | **60/100** | 40 | [Soft top](model-reviews/mixed-fleet.md#small-convertible-soft-top) |
| Moped | 75 | 80 | 75 | 60 | 65 | 65 | **60/100** | 40 | [Road ID 16](model-reviews/mixed-fleet.md) |
| Monster truck | 75 | 75 | 80 | 65 | 70 | 70 | **65/100** | 35 | [Axles and paint](model-reviews/mixed-fleet.md#monster-truck-axles-and-paint) and [Tyre wear](model-reviews/mixed-fleet.md#monster-truck-tyres) |
| A-tractor | 70 | 65 | 65 | 65 | 65 | 70 | **65/100** | 35 | [Satin white](model-reviews/mixed-fleet.md#satin-white-in-direct-sun) |
| Classic cruiser | 65 | 65 | 65 | 60 | 60 | 65 | **60/100** | 40 | [Dashboard](model-reviews/mixed-fleet.md#classic-cruiser-dashboard) |
| Wheel loader | 75 | 75 | 75 | 60 | 70 | 75 | **60/100** | 40 | [Enamel and steel](model-reviews/district-fleet.md#wheel-loader-finishes) |
| Farm tractor | 75 | 75 | 75 | 60 | 65 | 75 | **60/100** | 40 | [Road ID 21](model-reviews/district-fleet.md) |
| Food truck | 70 | 70 | 70 | 60 | 65 | 70 | **60/100** | 40 | [Shutter and doors](model-reviews/district-fleet.md#closed-food-truck) |
| Ride-on mower | 75 | 70 | 75 | 60 | 65 | 75 | **60/100** | 40 | [Guard clearance](model-reviews/district-fleet.md#mower-guard-clearance) |
| Garbage truck | 65 | 65 | 70 | 60 | 60 | 65 | **60/100** | 40 | [Compactor enamel](model-reviews/district-fleet.md#compactor-enamel) |
| Shopping trike | 75 | 65 | 70 | 60 | 75 | 65 | **60/100** | 40 | [Upholstery and paint](model-reviews/district-fleet.md#shopping-trike-upholstery) |
| Pickup truck | 65 | 65 | 65 | 60 | 60 | 70 | **60/100** | 40 | [Road ID 26](model-reviews/district-fleet.md#pickup-intake) |
| Rally coupe | 65 | 65 | 70 | 60 | 65 | 65 | **60/100** | 40 | [Spoiler and controls](model-reviews/district-fleet.md#rally-coupe-spoiler) |
| Compact MPV | 75 | 70 | 75 | 60 | 70 | 70 | **60/100** | 40 | [Headlamp glass](model-reviews/civic-fleet.md#compact-mpv-headlamp-glass) |
| Classic saloon | 70 | 65 | 75 | 60 | 65 | 70 | **60/100** | 40 | [Headlamp glass](model-reviews/civic-fleet.md#classic-saloon-headlamp-glass) |
| Family estate | 75 | 65 | 65 | 60 | 65 | 70 | **60/100** | 40 | [Rear lights](model-reviews/civic-fleet.md#family-estate-rear-lights) |
| Tipper truck | 65 | 70 | 70 | 60 | 60 | 65 | **60/100** | 40 | [Cab corners](model-reviews/civic-fleet.md#tipper-cab-corners) |
| Bulldozer | 65 | 77 | 70 | 63 | 65 | 65 | **63/100** | 37 | [Drawbar and exposed steel](model-reviews/civic-fleet.md#drawbar-and-exposed-steel) |
| Gullwing coupe | 65 | 65 | 65 | 60 | 60 | 70 | **60/100** | 40 | [Road ID 33](model-reviews/civic-fleet.md) |
| Asphalt paver | 75 | 80 | 75 | 60 | 70 | 75 | **60/100** | 40 | [Hopper wear](model-reviews/civic-fleet.md#asphalt-paver-hopper) |
| Concrete mixer | 70 | 65 | 70 | 60 | 60 | 75 | **60/100** | 40 | [Projectors](model-reviews/civic-fleet.md#cab-grilles-and-mixer-projectors) |
| Ladder truck | 70 | 75 | 75 | 60 | 60 | 70 | **60/100** | 40 | [Ladder attachments](model-reviews/north-fleet.md#ladder-truck-attachment-review) |
| Road marking truck | 65 | 70 | 65 | 60 | 60 | 60 | **60/100** | 40 | [Gauge wheel](model-reviews/north-fleet.md#spray-carriage-gauge-wheel), [Spray guns](model-reviews/north-fleet.md#spray-guns), [grille](model-reviews/north-fleet.md#marking-truck-grille), [generator vents](model-reviews/north-fleet.md#slim-generator-hoods) and [bead dispensers](model-reviews/north-fleet.md#rear-bead-dispensers) |
| Vacuum truck | 70 | 60 | 65 | 60 | 60 | 60 | **60/100** | 40 | [Satin tank paint](model-reviews/north-fleet.md#satin-tank-paint) |
| Timber truck | 70 | 60 | 70 | 60 | 60 | 70 | **60/100** | 40 | [Timber drying checks](model-reviews/north-fleet.md#timber-drying-checks) |
| Concrete pump truck | 65 | 65 | 65 | 60 | 60 | 75 | **60/100** | 40 | [Transport fold](model-reviews/north-fleet.md#pump-transport-fold) and [pump cabinet](model-reviews/north-fleet.md#pump-cabinet) |
| Street sweeper | 70 | 70 | 70 | 60 | 65 | 65 | **60/100** | 40 | [Road ID 43](model-reviews/north-fleet.md#sweeper-enamel) |
| Vintage car | 75 | 75 | 75 | 60 | 65 | 60 | **60/100** | 40 | [Touring benches](model-reviews/north-fleet.md#touring-benches) |
| Supercar | 70 | 70 | 70 | 60 | 65 | 60 | **60/100** | 40 | [Track supercar](model-reviews/north-fleet.md#track-supercar) |
| Classic sports car | 65 | 70 | 75 | 65 | 65 | 70 | **65/100** | 35 | [Classic sports car enamel](model-reviews/east-fleet.md#classic-sports-car-enamel), [headliner](model-reviews/east-fleet.md#classic-sports-car-headliner) and [instruments](model-reviews/east-fleet.md#classic-sports-car-instruments) |
| Off-road vehicle | 70 | 70 | 65 | 60 | 65 | 60 | **60/100** | 40 | [Road ID 47](model-reviews/east-fleet.md#off-road-wheels) |
| Grand tourer | 65 | 65 | 70 | 60 | 60 | 60 | **60/100** | 40 | [Roof and shoulders](model-reviews/east-fleet.md#grand-tourer-roof-and-shoulders) |
| Motorhome | 65 | 65 | 65 | 60 | 60 | 65 | **60/100** | 40 | [Road ID 49](model-reviews/east-fleet.md#motorhome-roof-transition) |
| All-terrain vehicle | 65 | 70 | 60 | 60 | 60 | 70 | **60/100** | 40 | [Quad saddle](model-reviews/east-fleet.md#quad-saddle) |
| Long-nose truck | 75 | 70 | 70 | 60 | 65 | 65 | **60/100** | 40 | [Trailer finish](model-reviews/east-fleet.md#long-nose-truck-trailer) |
| Motorhome with caravan | 65 | 65 | 70 | 60 | 60 | 65 | **60/100** | 40 | [Road ID 52](model-reviews/east-fleet.md#motorhome-roof-transition) |
| Camper van | 65 | 60 | 70 | 60 | 60 | 70 | **60/100** | 40 | [Glazing and alloy](model-reviews/east-fleet.md#camper-van-glazing-and-alloy) |
| Electric pickup | 75 | 65 | 65 | 60 | 70 | 70 | **60/100** | 40 | [Cladding](model-reviews/south-fleet.md#electric-pickup-cladding) |
| Heavy recovery truck | 70 | 70 | 75 | 60 | 65 | 70 | **60/100** | 40 | [Recovery winches](model-reviews/south-fleet.md#recovery-winches) |
| Racing sports car | 80 | 75 | 70 | 60 | 75 | 70 | **60/100** | 40 | [Road ID 56](model-reviews/south-fleet.md) |
| Luxury saloon | 65 | 65 | 75 | 60 | 60 | 70 | **60/100** | 40 | [Radiator blades](model-reviews/south-fleet.md#luxury-saloon-grille) |
| Bucket truck | 65 | 70 | 65 | 60 | 60 | 65 | **60/100** | 40 | [Cab paint and pulls](model-reviews/south-fleet.md#bucket-truck-door-pulls-and-painted-panels) |
| Hooklift truck | 65 | 60 | 70 | 60 | 60 | 65 | **60/100** | 40 | [Cab enamel and delivery](model-reviews/civic-fleet.md#high-cab-hooklift-enamel) |
| Three-axle hooklift truck | 70 | 65 | 70 | 60 | 60 | 65 | **60/100** | 40 | [Axle hubs](model-reviews/south-fleet.md#carrier-axle-hubs) and [cab glazing](model-reviews/south-fleet.md#three-axle-cab-glazing) |
| Articulated dumper | 80 | 75 | 70 | 60 | 75 | 80 | **60/100** | 40 | [Road ID 64](model-reviews/south-fleet.md) |
| Cruiser motorcycle | 70 | 70 | 70 | 60 | 60 | 60 | **60/100** | 40 | [Grip and cuff](model-reviews/south-fleet.md#cruiser-grip-and-cuff) and [saddle](model-reviews/south-fleet.md#cruiser-saddle-and-alloy) |
| Tracked excavator | 75 | 75 | 75 | 60 | 70 | 75 | **60/100** | 40 | [Slot 67](model-reviews/special-fleet.md) |
| Tram | 70 | 75 | 75 | 60 | 65 | 70 | **60/100** | 40 | [Slot 68](model-reviews/special-fleet.md) |
| Motorboat | 65 | 65 | 65 | 60 | 60 | 60 | **60/100** | 40 | [Three-bow canopy](model-reviews/special-fleet.md#motorboat-sunshade) |
| Combine harvester | 70 | 70 | 70 | 60 | 65 | 65 | **60/100** | 40 | [Panel enamel](model-reviews/special-fleet.md#combine-panel-enamel) |
| Mobile crane | 65 | 75 | 65 | 60 | 60 | 65 | **60/100** | 40 | [Wheel wells and deck](model-reviews/special-fleet.md#carrier-wheel-wells-and-service-deck) and [hoist](model-reviews/special-fleet.md#front-stabilizers-and-hoist) |
| Warehouse forklift | 65 | 65 | 70 | 60 | 60 | 60 | **60/100** | 40 | [Counterweight and grille](model-reviews/special-fleet.md#forklift-counterweight) |
| Ice resurfacer | 75 | 75 | 75 | 60 | 70 | 65 | **60/100** | 40 | [Slot 73](model-reviews/special-fleet.md) |
| Emergency doctor SUV | 75 | 70 | 75 | 60 | 70 | 75 | **60/100** | 40 | [Body paint](model-reviews/emergency-fleet.md#doctor-suv-paint) |
| Armoured police vehicle | 75 | 75 | 70 | 60 | 70 | 75 | **60/100** | 40 | [Glass and paint](model-reviews/emergency-fleet.md#armoured-police-vehicle-surfaces) |
| Road milling machine | 70 | 75 | 75 | 60 | 65 | 85 | **60/100** | 40 | [Formed intake and enamel review](model-reviews/mill-and-hangar.md) and [rollers](model-reviews/road-mill-track-rollers-20261227.md#roller-clearance-and-bearing-caps) |
| Snow blower | 80 | 65 | 75 | 60 | 70 | 85 | **60/100** | 40 | [ZAUGG Rolba 500 official gallery](https://www.zaugg.swiss/products/rolba/500); [matched chute day/night and swivel views](model-reviews/snow-blower-discharge-20261227.md), [intake review](model-reviews/snow-blower-intake-20261226.md). Rounded main forms and working job are verified, but the simplified cabin, auger/service detail and broad enamel finish remain below the photographic reference. Native Windows and measured frame cost are open. |
| Road grader | 80 | 70 | 75 | 60 | 70 | 85 | **60/100** | 40 | [Volvo G930B official brochure cab images](https://www.volvoce.com/-/media/volvoce/global-site/products-and-services/past-products/documents/10-motor-graders/07-volvo/v-g930b-960b/productbrochure_g930btog960b_en_22_20025743-c.pdf#page=10); [matched rear/oblique/distant day/night game views](model-reviews/road-grader-rear-cab-20261227.md), [hood](model-reviews/road-grader-engine-hood-20261226.md), [mirrors](model-reviews/road-grader-dual-mirrors-20261226.md). Six-wheel/moldboard silhouette and mission integration are verified; cabin, tire/engine detail and largely uniform finishes still fall short. Native Windows and measured frame cost are open. |
| Telescopic handler | 70 | 70 | 70 | 60 | 65 | 75 | **60/100** | 40 | [Forks and pallet fit](model-reviews/telehandler-20261224.md#forged-forks-and-pallet-fit) and [seat](model-reviews/telehandler-20261224.md#suspended-operator-seat) |
| Forestry harvester | 70 | 65 | 60 | 60 | 65 | 75 | **60/100** | 40 | [Enamel and exhausts](model-reviews/machine-enamel.md) |
| Tractor with round baler | 65 | 65 | 70 | 60 | 60 | 75 | **60/100** | 40 | [Enamel and exhausts](model-reviews/machine-enamel.md) |
| Tree spade truck | 65 | 60 | 65 | 60 | 60 | 75 | **60/100** | 40 | [Municipal cab](model-reviews/municipal-cabs.md) |
| Watering tanker truck | 70 | 65 | 60 | 60 | 65 | 75 | **60/100** | 40 | [Municipal cab](model-reviews/municipal-cabs.md) |
| Mobile wood chipper | 65 | 60 | 65 | 60 | 60 | 75 | **60/100** | 40 | [Cab clearance](model-reviews/wood-chipper-20261226.md#cab-clearance) |
| Snow groomer | 75 | 65 | 70 | 60 | 70 | 75 | **60/100** | 40 | [Enamel and exhausts](model-reviews/machine-enamel.md) |
| Road-rail maintenance truck | 65 | 60 | 60 | 60 | 60 | 75 | **60/100** | 40 | [Rail cabs](model-reviews/rail-cabs.md) |
| Track tamping machine | 65 | 60 | 60 | 60 | 60 | 75 | **60/100** | 40 | [Rail cabs](model-reviews/rail-cabs.md) |
| Amphibious rescue vehicle | 70 | 60 | 70 | 60 | 65 | 75 | **60/100** | 40 | [Cockpit and paddle wheels](model-reviews/amphibious-rescue-20261226.md#cockpit-and-paddle-wheels) |
| Rescue hovercraft | 70 | 65 | 75 | 60 | 65 | 75 | **60/100** | 40 | [Cockpit and skirt](model-reviews/rescue-hovercraft-20261226.md#cockpit-and-skirt) |
| City hatchback | 80 | 70 | 70 | 65 | 70 | 80 | **65/100** | 35 | [Road ID 66](model-reviews/road-fleet.md#city-hatchback-dimensions) |
| Mini hatchback | 65 | 60 | 75 | 60 | 60 | 75 | **60/100** | 40 | [Road ID 67](model-reviews/road-fleet.md#rear-window-fittings) |
| Hybrid hatchback | 60 | 60 | 70 | 60 | 60 | 75 | **60/100** | 40 | [Road ID 68](model-reviews/road-fleet.md#rear-window-fittings) |
| Family hatchback | 65 | 60 | 70 | 60 | 60 | 75 | **60/100** | 40 | [Road ID 69](model-reviews/road-fleet.md#family-hatchback-rear-lamps) |
| Compact estate | 70 | 60 | 75 | 60 | 65 | 75 | **60/100** | 40 | [Road ID 70](model-reviews/road-fleet.md#everyday-trim-materials) |
| Large estate | 70 | 60 | 60 | 60 | 65 | 75 | **60/100** | 40 | [Road ID 71](model-reviews/road-fleet.md#remaining-street-trim-checks) |
| Family sedan | 65 | 60 | 70 | 60 | 60 | 75 | **60/100** | 40 | [Road ID 72](model-reviews/road-fleet.md#everyday-trim-materials) |
| Compact crossover | 65 | 60 | 75 | 60 | 60 | 75 | **60/100** | 40 | [Road ID 73](model-reviews/road-fleet.md#remaining-street-trim-checks) |
| Compact SUV | 70 | 65 | 70 | 65 | 65 | 75 | **65/100** | 35 | [Roof profile](model-reviews/road-fleet.md#compact-suv-roof) |
| Passenger van | 80 | 65 | 65 | 60 | 75 | 80 | **60/100** | 40 | [Road ID 75](model-reviews/road-fleet.md#passenger-van-dimensions) |
| Golf cart | 75 | 70 | 75 | 65 | 70 | 75 | **65/100** | 35 | [Road ID 76](model-reviews/golf-cart.md#upholstery-and-materials) |
| Tuk-tuk | 75 | 70 | 80 | 60 | 65 | 75 | **60/100** | 40 | [Road ID 77](model-reviews/city-and-course-vehicles.md) |
| Performance 4x4 | 70 | 65 | 70 | 60 | 65 | 75 | **60/100** | 40 | [Road ID 78](model-reviews/city-and-course-vehicles.md) |
| Motocross bike | 75 | 75 | 75 | 60 | 65 | 65 | **60/100** | 40 | [Road ID 79](model-reviews/motocross.md) |
| Trail buggy | 70 | 70 | 75 | 60 | 65 | 75 | **60/100** | 40 | [Road ID 80](model-reviews/city-and-course-vehicles.md) |
| Muscle coupe | 65 | 70 | 75 | 60 | 60 | 75 | **60/100** | 40 | [Road ID 81](model-reviews/city-and-course-vehicles.md) |
| Classic pickup | 65 | 65 | 75 | 65 | 65 | 75 | **65/100** | 35 | [Wheel wells and trim](model-reviews/city-and-course-vehicles.md#classic-pickup-wheel-wells-and-trim) |
| Trail SUV | 65 | 70 | 70 | 60 | 60 | 75 | **60/100** | 40 | [Road ID 83](model-reviews/city-and-course-vehicles.md) |
| V12 grand tourer | 60 | 70 | 65 | 60 | 65 | 75 | **60/100** | 40 | [Road ID 84](model-reviews/city-and-course-vehicles.md) [Rear lamps](model-reviews/city-and-course-vehicles.md#rear-light-pairs) |
| Stainless coupe | 65 | 70 | 75 | 65 | 65 | 75 | **65/100** | 35 | [Brushed panels](model-reviews/city-and-course-vehicles.md#stainless-coupe-brushed-panels) |

### Buildings, people and street furniture by weakest axis

[Runtime mesh inventory](ModelRegister.md) covers individual mesh files. The following ratings apply to assembled subjects in their reviewed locations. S covers shape, D detail, C color, M material, L design fidelity to reference and I in-game fit. Overall quality is the minimum. The target is 100 on every axis. These are review snapshots. Recent revisions cover the [museum and road mill](model-reviews/mill-and-hangar.md) as well as the fire station, school, bakery and clinic.

| Subject and source review | S | D | C | M | L | I | Quality |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [Police patrol helicopter](model-reviews/autonomous-helicopters.md#police-patrol) | 70 | 65 | 65 | 65 | 65 | 75 | **65/100** |
| [Hospital helicopter](model-reviews/autonomous-helicopters.md#cabin-glazing-and-door-seals) | 70 | 70 | 75 | 65 | 65 | 80 | **65/100** |
| [Yellow school bus](model-reviews/school-bus.md#ventilated-wheels) | 70 | 70 | 75 | 65 | 65 | 65 | **65/100** |
| [Sweepable autumn leaves](model-reviews/sweeper-birch.md#serrated-margins-and-pile-spacing) | 70 | 70 | 70 | 65 | 65 | 70 | **65/100** |
| [Amphibious training lifebuoy](model-reviews/amphibious-lifebuoy.md) | 75 | 65 | 75 | 65 | 70 | 65 | **65/100** |
| [Lotten rescue rings](model-reviews/lotten-lifebuoys.md) | 75 | 70 | 75 | 65 | 65 | 80 | **65/100** |
| [Tracked rescue carrier](model-reviews/tracked-carrier.md#pressed-road-wheels) | 65 | 70 | 70 | 65 | 65 | 65 | **65/100** |
| [Mobile vacuum waste truck](model-reviews/mobile-waste.md#printed-side-panels) | 75 | 70 | 75 | 65 | 65 | 65 | **65/100** |
| [Route 74 sign at The Square](model-reviews/bus-flag-20261220.md#stop-visibility) | 75 | 70 | 70 | 65 | 65 | 70 | **65/100** |
| [Route 74 sign at Harbor Town School](model-reviews/bus-flag-20261220.md#stop-visibility) | 75 | 70 | 70 | 65 | 65 | 70 | **65/100** |
| [Route 74 sign at Marina](model-reviews/bus-flag-20261220.md#stop-visibility) | 75 | 70 | 70 | 65 | 65 | 70 | **65/100** |
| [Route 74 sign at Health Centre](model-reviews/bus-flag-20261220.md#stop-visibility) | 75 | 70 | 70 | 65 | 65 | 70 | **65/100** |
| [Route 74 sign at Västra Torget](model-reviews/bus-flag-20261220.md#stop-visibility) | 75 | 70 | 70 | 65 | 65 | 70 | **65/100** |
| [Route 74 sign at Sickla Udde](model-reviews/bus-flag-20261220.md#stop-visibility) | 75 | 70 | 70 | 65 | 65 | 70 | **65/100** |
| [Stroller](model-reviews/walking-aid-wheels.md#stroller) | 70 | 70 | 70 | 66 | 65 | 80 | **65/100** |
| [Rollator](model-reviews/walking-aid-wheels.md#rollator) | 74 | 75 | 70 | 67 | 65 | 80 | **65/100** |
| [Hot dog stand display](model-reviews/grill-display.md) | 65 | 65 | 70 | 60 | 60 | 70 | **60/100** |
| [Kiosk awning and address](model-reviews/kiosk-awning.md) | 70 | 70 | 70 | 65 | 65 | 75 | **65/100** |
| [Café cinnamon rolls and tray](model-reviews/cafe-rolls.md) | 70 | 70 | 70 | 65 | 65 | 75 | **65/100** |
| [Street oak](model-reviews/street-oak.md#leaves-attached-to-shoots) | 65 | 65 | 65 | 65 | 65 | 70 | **65/100** |
| [Central zebra approaches](model-reviews/central-kerbs.md) | 65 | 65 | 70 | 65 | 63 | 70 | **63/100** |
| [Komodo dragon](model-reviews/komodo.md#jaw-harness-and-gait) | 65 | 65 | 60 | 60 | 60 | 60 | **60/100** |
| [Townhouse 1](model-reviews/townhouses.md#brickwork-and-drainage) | 65 | 65 | 65 | 65 | 63 | 65 | **63/100** |
| [Townhouse 2](model-reviews/townhouses.md#brickwork-and-drainage) | 65 | 65 | 65 | 65 | 63 | 65 | **63/100** |
| [Townhouse 3](model-reviews/townhouses.md#brickwork-and-drainage) | 65 | 65 | 65 | 65 | 63 | 65 | **63/100** |
| [Townhouse 4](model-reviews/townhouses.md#brickwork-and-drainage) | 65 | 65 | 65 | 65 | 63 | 65 | **63/100** |
| [Townhouse 5](model-reviews/townhouses.md#brickwork-and-drainage) | 65 | 65 | 65 | 65 | 63 | 65 | **63/100** |
| [Glasgården arcade](model-reviews/glasgarden.md#side-windows) | 60 | 65 | 65 | 60 | 60 | 65 | **60/100** |
| [Quay restaurant exterior](model-reviews/quay-restaurant.md#kitchen-approach-and-lower-siding) | 65 | 68 | 65 | 64 | 63 | 67 | **63/100** |
| [Tower lobby](model-reviews/tower-lobby.md#curved-reception-counter) | 68 | 68 | 65 | 64 | 63 | 65 | **63/100** |
| [Tower curtain wall](model-reviews/tower-curtain-wall.md#office-roller-shades) | 65 | 65 | 65 | 60 | 60 | 65 | **60/100** |
| [Shopping centre](model-reviews/shopping-centre.md) | 65 | 60 | 65 | 60 | 60 | 65 | **60/100** |
| [Shopping centre café seating](model-reviews/shopping-centre.md#cafe-seating) | 75 | 65 | 70 | 65 | 65 | 70 | **65/100** |
| [Warehouse exterior](model-reviews/warehouse-exterior.md#clerestory-windows) | 70 | 70 | 65 | 60 | 60 | 70 | **60/100** |
| [Reading garden](model-reviews/garden-furniture.md#glazed-book-cabinet) | 65 | 65 | 65 | 60 | 60 | 65 | **60/100** |
| [Herb garden](model-reviews/garden-furniture.md#folded-basil-leaves) | 65 | 65 | 65 | 60 | 60 | 65 | **60/100** |
| [Rain garden](model-reviews/garden-furniture.md#tapered-sedge-spikes) | 65 | 60 | 65 | 60 | 60 | 65 | **60/100** |
| [North pavilion](model-reviews/north-pavilion.md#post-and-roof-joints) | 65 | 60 | 65 | 60 | 60 | 70 | **60/100** |
| [Young oak](model-reviews/north-pavilion.md#young-oak) | 60 | 60 | 65 | 60 | 60 | 70 | **60/100** |
| [Garden spruces](model-reviews/villa-timber.md#spruce-needles-and-snow) | 70 | 60 | 65 | 60 | 60 | 70 | **60/100** |
| [Green courtyard house](model-reviews/courtyard-houses.md#courtyard-roof-drainage) | 65 | 70 | 65 | 63 | 65 | 65 | **63/100** |
| [Ochre courtyard house](model-reviews/courtyard-houses.md#courtyard-roof-drainage) | 65 | 70 | 65 | 63 | 65 | 65 | **63/100** |
| [North clay](model-reviews/infill-shops.md#entrance-glass) | 65 | 65 | 70 | 60 | 60 | 65 | **60/100** |
| [North cream](model-reviews/infill-shops.md#upper-floor-frames) | 65 | 65 | 60 | 60 | 60 | 70 | **60/100** |
| [West workshop](model-reviews/infill-shops.md#upper-floor-frames) | 60 | 65 | 60 | 60 | 60 | 70 | **60/100** |
| [Workshop display bicycles](model-reviews/infill-shops.md#display-drivetrains) | 65 | 65 | 60 | 60 | 60 | 70 | **60/100** |
| [Aircraft towing tractor](model-reviews/aircraft-tug.md) | 80 | 75 | 80 | 65 | 70 | 70 | **65/100** |
| [Clinic](model-reviews/clinic-whole-building-20261227.md#solar-shading) | 65 | 65 | 65 | 60 | 60 | 70 | **60/100** |
| [Harbor Fuel station](model-reviews/fuel-station.md#roadside-prices-and-canopy-clearance) | 65 | 65 | 70 | 60 | 60 | 70 | **60/100** |
| [Harbor Town hospital](model-reviews/hospital-ward.md#west-entrance-wing) | 65 | 65 | 65 | 60 | 60 | 70 | **60/100** |
| [Western clinics (six sites)](model-reviews/clinic-whole-building-20261227.md#solar-shading) | 65 | 65 | 65 | 60 | 60 | 65 | **60/100** |
| [Bakery](model-reviews/bakery-whole-building-20261227.md#service-doors-and-kitchen-windows) | 70 | 65 | 70 | 60 | 60 | 60 | **60/100** |
| [Western bakery at x = −490](model-reviews/bakery-whole-building-20261227.md#service-doors-and-kitchen-windows) | 70 | 65 | 70 | 60 | 60 | 60 | **60/100** |
| [Western bakery at x = −448](model-reviews/bakery-whole-building-20261227.md#service-doors-and-kitchen-windows) | 70 | 65 | 70 | 60 | 60 | 60 | **60/100** |
| [Street corner signs](model-reviews/street-corner-posts.md) | 70 | 65 | 70 | 65 | 65 | 65 | **65/100** |
| [Western bakery at x = −400](model-reviews/bakery-whole-building-20261227.md#lindgatan-corner-and-enamel-street-signs) | 70 | 65 | 70 | 60 | 60 | 60 | **60/100** |
| [Western bakery at x = −358](model-reviews/bakery-whole-building-20261227.md#green-fascia-and-street-approaches) | 70 | 65 | 70 | 60 | 60 | 60 | **60/100** |
| [Western bakery at x = −220](model-reviews/bakery-whole-building-20261227.md#service-doors-and-kitchen-windows) | 70 | 65 | 70 | 60 | 60 | 60 | **60/100** |
| [Western bakery at x = −178](model-reviews/bakery-whole-building-20261227.md#service-doors-and-kitchen-windows) | 70 | 65 | 70 | 60 | 60 | 60 | **60/100** |
| [Western bakery at x = −88](model-reviews/bakery-whole-building-20261227.md#green-fascia-and-street-approaches) | 70 | 65 | 70 | 60 | 60 | 60 | **60/100** |
| [Fire Station](model-reviews/fire-station-whole-building-20261227.md#side-windows) | 65 | 60 | 70 | 60 | 60 | 70 | **60/100** |
| [Station grocery bays](model-reviews/fuel-station.md#folded-cartons) | 70 | 70 | 65 | 60 | 65 | 65 | **60/100** |
| [Station window posters](model-reviews/fuel-station.md#printed-window-posters) | 70 | 70 | 75 | 65 | 70 | 75 | **65/100** |
| [Shop street display tins](model-reviews/shop-tins.md#rolled-rims-and-pressed-lids) | 75 | 70 | 70 | 65 | 65 | 75 | **65/100** |
| [Hospital roof equipment (two units)](model-reviews/hospital-ward.md#roof-duct-connections) | 65 | 60 | 65 | 60 | 60 | 75 | **60/100** |
| [Car Wash](model-reviews/car-wash-whole-building-20261227.md#textile-rollers) | 70 | 65 | 75 | 60 | 70 | 80 | **60/100** |
| [Hospital helipad](model-reviews/hospital-ward.md#deck-finish-and-distant-lights) | 70 | 65 | 75 | 60 | 65 | 75 | **60/100** |
| [Library](model-reviews/library-whole-building-20261227.md#reading-room-blinds) | 65 | 60 | 70 | 60 | 60 | 60 | **60/100** |
| [Library book displays](model-reviews/library-whole-building-20261227.md#cloth-bindings-and-paper) | 70 | 65 | 70 | 60 | 60 | 65 | **60/100** |
| [Western libraries (six sites)](model-reviews/library-whole-building-20261227.md#western-branch-fronts) | 65 | 60 | 70 | 60 | 60 | 60 | **60/100** |
| [Book return](model-reviews/library-return-20261219.md#fold-and-flap-wear) | 75 | 70 | 70 | 65 | 65 | 70 | **65/100** |
| [Projecting library sign](model-reviews/library-book-sign-20261220.md#printed-pages) | 75 | 70 | 75 | 65 | 65 | 70 | **65/100** |
| [Library side steps](model-reviews/library-whole-building-20261227.md#rear-windows-and-street-fittings) | 75 | 65 | 70 | 60 | 70 | 60 | **60/100** |
| [Police Station](model-reviews/police-station-whole-building-20261227.md#roof-plant-and-drainage) | 65 | 60 | 65 | 60 | 60 | 70 | **60/100** |
| [Aviation museum frontage](model-reviews/aviation-windows.md#corrected-sheet-spacing) | 65 | 68 | 70 | 62 | 65 | 70 | **62/100** |
| [Douglas DC-3](model-reviews/aviation-airframes.md#stock-propellers-and-landing-gear) | 60 | 65 | 65 | 60 | 60 | 70 | **60/100** |
| [Viggen](model-reviews/aviation-airframes.md#delta-jet-exhausts-and-landing-gear) | 65 | 65 | 65 | 60 | 60 | 70 | **60/100** |
| [Draken](model-reviews/aviation-airframes.md#delta-jet-exhausts-and-landing-gear) | 65 | 65 | 65 | 60 | 60 | 70 | **60/100** |
| [P-51 Mustang](model-reviews/aviation-airframes.md#stock-mustang-canopy) | 70 | 70 | 60 | 60 | 65 | 70 | **60/100** |
| [Mosquito](model-reviews/aviation-airframes.md#stock-propellers-and-landing-gear) | 60 | 65 | 65 | 60 | 60 | 70 | **60/100** |
| [P-47 Thunderbolt](model-reviews/aviation-airframes.md#radial-fighter-in-the-rear-gallery) | 65 | 65 | 65 | 60 | 60 | 70 | **60/100** |
| [Hawker Hurricane](model-reviews/aviation-airframes.md#hurricane-camouflage-and-exhausts) | 65 | 75 | 75 | 65 | 70 | 75 | **65/100** |
| [Spitfire](model-reviews/aviation-airframes.md#stock-propellers-and-landing-gear) | 65 | 65 | 65 | 60 | 65 | 70 | **60/100** |
| [Hawker Tempest](model-reviews/aviation-airframes.md#suspended-tempest) | 65 | 65 | 65 | 60 | 65 | 70 | **60/100** |
| [SK 60](model-reviews/aviation-airframes.md#suspended-sk-60) | 65 | 65 | 65 | 60 | 65 | 70 | **60/100** |
| [Space Museum](model-reviews/space-museum-whole-building-20261227.md#entrance-fascia-joints-and-visibility) | 60 | 68 | 65 | 63 | 62 | 75 | **60/100** |
| [Museum downpipe shoes](model-reviews/space-museum-whole-building-20261227.md#downpipe-shoes) | 70 | 65 | 65 | 60 | 65 | 70 | **60/100** |
| [School](model-reviews/school-whole-building-20261227.md#plaster-and-limestone) | 70 | 65 | 70 | 60 | 60 | 60 | **60/100** |
| [Curbside recycling bins](model-reviews/curbside-recycling.md#tapered-shell-and-wheel-clearance) | 75 | 70 | 70 | 65 | 70 | 75 | **65/100** |
| [Villa 12](model-reviews/villa-timber.md#room-light-and-blinds) | 70 | 60 | 75 | 60 | 65 | 70 | **60/100** |
| [Villa 14](model-reviews/villa-timber.md#sunlight-on-tile-rolls) | 70 | 70 | 70 | 65 | 60 | 65 | **60/100** |
| [Villa 16](model-reviews/villa-timber.md#villa-16-garden-glazing) | 70 | 65 | 70 | 60 | 60 | 65 | **60/100** |
| [Villa 18](model-reviews/villa-timber.md#sunlight-on-tile-rolls) | 65 | 65 | 70 | 65 | 60 | 65 | **60/100** |
| [Venue](model-reviews/venue-whole-building-20261227.md#residential-window-lighting) | 70 | 70 | 70 | 65 | 65 | 70 | **65/100** |
| [Fuel dispensers (four)](model-reviews/fuel-station.md#dispenser-cabinets) | 65 | 70 | 70 | 60 | 60 | 70 | **60/100** |
| [Pump payment terminals (eight)](model-reviews/fuel-station.md#sixteen-key-terminals) | 65 | 75 | 75 | 65 | 65 | 65 | **65/100** |
| [Quay railings](model-reviews/quay-rail.md) | 70 | 75 | 65 | 65 | 60 | 70 | **60/100** |
| [East quay mooring buoys](model-reviews/buoy-loops.md) | 75 | 70 | 70 | 65 | 65 | 75 | **65/100** |
| [South quay bollards and ship lines](model-reviews/quay-bollard-eyes.md) | 75 | 70 | 70 | 65 | 65 | 75 | **65/100** |
| [South quay passenger boat](test-reviews/south-quay-tubes.md#wheelhouse-roofs) | 70 | 65 | 70 | 65 | 65 | 70 | **65/100** |
| [South quay workboat](model-reviews/workboat-wheelhouse.md) | 75 | 70 | 70 | 65 | 70 | 70 | **65/100** |
| [Marina deck cleats and lines](model-reviews/deck-cleats.md) | 75 | 70 | 70 | 65 | 65 | 75 | **65/100** |
| [East pontoon cleats and lines](model-reviews/deck-cleats.md#pontoon-ends) | 75 | 70 | 70 | 65 | 65 | 75 | **65/100** |
| [Motorboat mooring eyes](model-reviews/special-fleet.md#motorboat-mooring-eyes) | 75 | 70 | 70 | 65 | 65 | 75 | **65/100** |
| [Recovery trolley](model-reviews/fuel-station.md#recovery-trolley) | 70 | 65 | 70 | 60 | 60 | 70 | **60/100** |
| [Fuel nozzles (24)](model-reviews/fuel-station.md#grip-shoulders-and-hose-ribs) | 70 | 70 | 75 | 65 | 65 | 75 | **65/100** |
| [Commuter Rider](model-reviews/commuter-rider-20261227.md) | 80 | 75 | 70 | 65 | 75 | 70 | **65/100** |
| [Quay neighbour 1, blue](model-reviews/quay-residents-20261228.md#individual-face-profiles) | 65 | 60 | 70 | 60 | 60 | 70 | **60/100** |
| [Quay neighbour 2, rust](model-reviews/quay-residents-20261228.md#individual-face-profiles) | 65 | 60 | 65 | 60 | 60 | 70 | **60/100** |
| [Quay neighbour 3, green](model-reviews/quay-residents-20261228.md#individual-face-profiles) | 65 | 60 | 70 | 60 | 60 | 70 | **60/100** |
| [Axel, fitted walker](model-reviews/bundled-cast.md) | 75 | 75 | 75 | 65 | 75 | 70 | **65/100** |
| [Alma, fitted walker](model-reviews/bundled-cast.md) | 75 | 75 | 75 | 65 | 75 | 70 | **65/100** |
| [Blue, bundled Tripo resident](model-reviews/quay-tripo-standing.md#greeting-motion) | 75 | 70 | 75 | 65 | 65 | 75 | **65/100** |
| [Rust, bundled Tripo resident](model-reviews/quay-tripo-standing.md#greeting-motion) | 75 | 60 | 75 | 65 | 65 | 75 | **60/100** |
| [Green, bundled Tripo resident](model-reviews/quay-tripo-standing.md#greeting-motion) | 70 | 60 | 75 | 65 | 65 | 75 | **60/100** |
| [Teal, bundled Tripo resident](model-reviews/quay-tripo-standing.md#greeting-motion) | 75 | 65 | 75 | 65 | 65 | 75 | **65/100** |
| [Lotten deckhand, bundled Tripo cast](model-reviews/quay-tripo-standing.md#promenade-glance) | 75 | 75 | 75 | 65 | 65 | 65 | **65/100** |
| [Outdoor hockey rink](model-reviews/ice-rink-20261223.md#slab-and-ice-materials) | 75 | 65 | 70 | 65 | 60 | 75 | **60/100** |
| [Arcade and school bench](model-reviews/arcade-bench.md#sawn-oak-ends) | 75 | 65 | 70 | 65 | 65 | 70 | **65/100** |
| [Red shoe and sock](model-reviews/pedestrian-footwear.md#red-shoe-and-sock) | 65 | 70 | 75 | 65 | 65 | 70 | **65/100** |
| [Lost shoe footprint hint](model-reviews/pedestrian-footwear.md#lost-shoe-footprint-hint) | 70 | 70 | 70 | 65 | 70 | 75 | **65/100** |
| [Marina rubber ducks](model-reviews/marina-ducks.md#installed-toys) | 75 | 70 | 75 | 65 | 70 | 75 | **65/100** |
| [Street trainers](model-reviews/pedestrian-footwear.md#street-trainers) | 65 | 70 | 65 | 65 | 65 | 70 | **65/100** |
| [Tram passenger trainers](model-reviews/tram-passengers.md#passenger-trainers) | 65 | 70 | 70 | 65 | 65 | 75 | **65/100** |
| [Seated tram passengers](model-reviews/tram-passengers.md#seated-jackets) | 65 | 65 | 65 | 65 | 65 | 70 | **65/100** |
| [Tram platform warning strips](model-reviews/tram-passengers.md#yellow-tactile-panels) | 70 | 65 | 70 | 65 | 65 | 70 | **65/100** |
| [Tram shelter bench](model-reviews/tram-bench-seat-20261219.md#anchored-frame) | 70 | 70 | 70 | 65 | 65 | 75 | **65/100** |

### Gallery entries in actual menu order

All 105 gallery slots have a provisional six-axis review. Links in the final column point only to older, noncomparable scores; they do not fill the current rating.

| Gallery slot | Public menu label | Stable selection identity | Current six-axis rating | Older score record |
| ---: | --- | --- | --- | --- |
| 1 | Ambulance | Road ID 0 | [Provisional 65/100](#provisional-reference-backed-vehicle-ratings) | — |
| 2 | Police car | Road ID 1 | [Provisional 65/100](#provisional-reference-backed-vehicle-ratings) | — |
| 3 | Fire engine | Road ID 2 | [Provisional 65/100](#provisional-reference-backed-vehicle-ratings) | [Historical fire-engine score](#släckbil-711) |
| 4 | Luxury SUV | Road ID 3 | [Provisional 65/100](#provisional-reference-backed-vehicle-ratings) | — |
| 5 | Taxi | Road ID 4 | [Provisional 65/100](#provisional-reference-backed-vehicle-ratings) | — |
| 6 | Recovery truck | Road ID 5 | [Provisional 65/100](#provisional-reference-backed-vehicle-ratings) | — |
| 7 | Sports sedan | Road ID 6 | [Provisional 65/100](#provisional-reference-backed-vehicle-ratings) | — |
| 8 | Classic estate | Road ID 7 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 9 | Classic fastback | Road ID 8 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 10 | Electric sedan | Road ID 9 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 11 | City bus 74 | Road ID 10 | [Provisional 63/100](#provisional-reference-backed-vehicle-ratings) | [Historical bus score](#stadsbuss-74) |
| 12 | Snowmobile | Road ID 11 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 13 | Police SUV | Road ID 12 | [Provisional 65/100](#provisional-reference-backed-vehicle-ratings) | — |
| 14 | Track coupe | Road ID 13 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 15 | Ice cream van | Road ID 14 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 16 | Small convertible | Road ID 15 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 17 | Moped | Road ID 16 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 18 | Monster truck | Road ID 17 | [Provisional 65/100](#provisional-reference-backed-vehicle-ratings) | — |
| 19 | A-tractor | Road ID 18 | [Provisional 65/100](#provisional-reference-backed-vehicle-ratings) | — |
| 20 | Classic cruiser | Road ID 19 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 21 | Wheel loader | Road ID 20 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 22 | Farm tractor | Road ID 21 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 23 | Food truck | Road ID 22 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 24 | Ride-on mower | Road ID 23 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 25 | Garbage truck | Road ID 24 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 26 | Shopping trike | Road ID 25 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 27 | Pickup truck | Road ID 26 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 28 | Rally coupe | Road ID 27 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 29 | Compact MPV | Road ID 28 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 30 | Classic saloon | Road ID 29 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 31 | Family estate | Road ID 30 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 32 | Tipper truck | Road ID 31 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 33 | Bulldozer | Road ID 32 | [Provisional 63/100](#provisional-reference-backed-vehicle-ratings) | — |
| 34 | Gullwing coupe | Road ID 33 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 35 | Asphalt paver | Road ID 34 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 36 | Concrete mixer | Road ID 35 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 37 | Ladder truck | Road ID 36 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 38 | Road milling machine | Road ID 37 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 39 | Road marking truck | Road ID 38 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 40 | Vacuum truck | Road ID 39 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 41 | Snow blower | Road ID 40 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 42 | Timber truck | Road ID 41 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 43 | Concrete pump truck | Road ID 42 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 44 | Street sweeper | Road ID 43 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 45 | Vintage car | Road ID 44 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 46 | Supercar | Road ID 45 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 47 | Classic sports car | Road ID 46 | [Provisional 65/100](#provisional-reference-backed-vehicle-ratings) | — |
| 48 | Off-road vehicle | Road ID 47 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 49 | Grand tourer | Road ID 48 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 50 | Motorhome | Road ID 49 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 51 | All-terrain vehicle | Road ID 50 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 52 | Long-nose truck | Road ID 51 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 53 | Motorhome with caravan | Road ID 52 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 54 | Camper van | Road ID 53 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 55 | Electric pickup | Road ID 54 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 56 | Heavy recovery truck | Road ID 55 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 57 | Racing sports car | Road ID 56 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 58 | Luxury saloon | Road ID 57 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 59 | Bucket truck | Road ID 58 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | [Historical bucket-truck score](#kranbil-med-arbetskorg) |
| 60 | Hooklift truck | Road ID 59 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 61 | Police motorcycle | Road ID 60 | [Provisional 65/100](#provisional-reference-backed-vehicle-ratings) | — |
| 62 | Emergency doctor SUV | Road ID 61 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | [Historical doctor-SUV score](#akutläkarbil-volva-ht-9) |
| 63 | Armoured police vehicle | Road ID 62 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 64 | Three-axle hooklift truck | Road ID 63 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | [Historical hooklift score](#containerlastbil-med-krokväxlare) |
| 65 | Articulated dumper | Road ID 64 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 66 | Cruiser motorcycle | Road ID 65 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 67 | Tracked excavator | Extra 1 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 68 | Tram | Extra 2 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | [Historical tram score](#tvärbanans-spårvagn) |
| 69 | Motorboat | Extra 3 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 70 | Combine harvester | Site `combine` | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 71 | Mobile crane | Site `mobile_crane` | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 72 | Warehouse forklift | Site `warehouse_forklift` | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 73 | Ice resurfacer | Site `ice_resurfacer` | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 74 | Road grader | Site `road_grader` | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 75 | Telescopic handler | Site `telescopic_handler` | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 76 | Forestry harvester | Site `forestry_harvester` | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 77 | Tractor with round baler | Site `round_baler` | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 78 | Tree spade truck | Site `tree_spade` | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 79 | Watering tanker truck | Site `watering_tanker` | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 80 | Mobile wood chipper | Site `wood_chipper` | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 81 | Snow groomer | Site `snow_groomer` | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 82 | Road-rail maintenance truck | Site `road_rail` | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 83 | Track tamping machine | Site `track_tamper` | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 84 | Amphibious rescue vehicle | Site `amphibious_rescue` | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 85 | Rescue hovercraft | Site `rescue_hovercraft` | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 86 | City hatchback | Road ID 66 | [Provisional 65/100](#provisional-reference-backed-vehicle-ratings) | — |
| 87 | Mini hatchback | Road ID 67 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 88 | Hybrid hatchback | Road ID 68 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 89 | Family hatchback | Road ID 69 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 90 | Compact estate | Road ID 70 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 91 | Large estate | Road ID 71 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 92 | Family sedan | Road ID 72 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 93 | Compact crossover | Road ID 73 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 94 | Compact SUV | Road ID 74 | [Provisional 65/100](#provisional-reference-backed-vehicle-ratings) | — |
| 95 | Passenger van | Road ID 75 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 96 | Golf cart | Road ID 76 | [Provisional 65/100](#provisional-reference-backed-vehicle-ratings) | — |
| 97 | Tuk-tuk | Road ID 77 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 98 | Performance 4x4 | Road ID 78 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 99 | Motocross bike | Road ID 79 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 100 | Trail buggy | Road ID 80 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 101 | Muscle coupe | Road ID 81 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 102 | Classic pickup | Road ID 82 | [Provisional 65/100](#provisional-reference-backed-vehicle-ratings) | — |
| 103 | Trail SUV | Road ID 83 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 104 | V12 grand tourer | Road ID 84 | [Provisional 60/100](#provisional-reference-backed-vehicle-ratings) | — |
| 105 | Stainless coupe | Road ID 85 | [Provisional 65/100](#provisional-reference-backed-vehicle-ratings) | — |

## Playable-city building inventory seed · 27 December 2026

A pinned-engine current-main scene traversal at `fa456ec1` counted **28 placed roots across nine imported whole-building or facility scene families**. The first three rows below are repeated placements of only three source models, not 22 separate models. This is a bounded building seed, not a complete inventory of the city or a quality rating. Building details imported as separate GLBs, such as the station canopy, hospital entry and library fittings, belong to their parent structures or to later prop reviews.

| Imported building or facility scene | Placed roots | Placement and review status |
| --- | ---: | --- |
| [`bageri.glb`](../environment/bageri.glb) | 8 | [Core and seven western bakeries](model-reviews/bakery-whole-building-20261227.md#lindgatan-corner-and-enamel-street-signs) each have a provisional score of **60/100**. |
| [`bibliotek.glb`](../environment/bibliotek.glb) | 7 | [Core and six western sites](model-reviews/library-whole-building-20261227.md#western-branch-fronts) provisionally score **60/100**. The western sites vary in masonry and blind layout. All have projecting stone sills, signs and returns. All seven portals share stonework and grilles. |
| [`vardcentral.glb`](../environment/vardcentral.glb) | 7 | [Core and six western clinics](model-reviews/clinic-whole-building-20261227.md#solar-shading) each score **60/100** provisionally. The sites share a common shell and three front window designs. |
| [`polisstation.glb`](../environment/polisstation.glb) | 1 | [Core police station](model-reviews/police-station-whole-building-20261227.md#roof-plant-and-drainage) scores **60/100** after the roof and drainage revision. The repeated elevations still limit detail. |
| [`brandstation.glb`](../environment/brandstation.glb) | 1 | [Core fire station](model-reviews/fire-station-whole-building-20261227.md#side-windows) scores **60/100** including the three runtime bays, inside and outside glazing and apron. Roof drainage remains open. |
| [`school.glb`](../environment/school.glb) | 1 | [Core school provisional whole-site rating S70, D65, C70, M60, L60, I60 overall **60/100**](model-reviews/school-whole-building-20261227.md#plaster-and-limestone). The courtyard, sign and clock are included. The rear yard and stone joints need further review. Apartment occlusion limits street-level side/rear review. The 100/100 goal remains open. |
| [`venue.glb`](../environment/venue.glb) | 1 | Salon and residential wing in [`city_infill.gd`](../environment/city_infill.gd). [Provisional whole-building rating of S70, D70, C70, M65, L65, I70 and **65/100** overall](model-reviews/venue-whole-building-20261227.md#residential-window-lighting). The upper landing now leads to a residential door. The canal frontage still differs from the reference. |
| [`rymdhamnen.glb`](../environment/rymdhamnen.glb) | 1 | [Rymdhamnen whole site, S60 D68 C65 M63 L62 I75, overall **60/100**](model-reviews/space-museum-whole-building-20261227.md#entrance-fascia-joints-and-visibility). The rear mural identifies the exhibit. A signed perimeter walk connects the street end to the plaza. The upper gallery now has guarded stairs and a separate floor route underneath. |
| [`hangar_shoe.glb`](../environment/hangar_shoe.glb) | 4 | [Museum outlets, S70 D65 C65 M60 L65 I70, overall **60/100**](model-reviews/space-museum-whole-building-20261227.md#downpipe-shoes). |
| [`wash_hall.glb`](../environment/wash_hall.glb) | 1 | [Separate car-wash provisional whole-site rating: S70, D65, C75, M60, L70, I80, overall **60/100**](model-reviews/car-wash-whole-building-20261227.md#textile-rollers). Panel relief and glass response improved. The rollers now show woven bands and metal shafts. Current-city views and pinned wash routes confirm the location away from the fuel station. The 100/100 goal remains open. |

Code-built architecture also needs its own inventory and ratings. Confirmed source groups include four separately parameterized villas in [`suburban_villas.gd`](../environment/suburban_villas.gd); nine infill lots in [`city_infill.gd`](../environment/city_infill.gd), containing three apartment/shop homes, two courtyard houses, Venue and nonbuilding gardens; five townhouses and a brick workshop in [`main.gd`](../scripts/main.gd); and the individual hospital, shopping center, warehouse, fuel station and concrete-plant structures. A lot is not necessarily a building. The rink is a separate sports facility; imported fittings are components, and none of these groups is included in the 28-root count above.

| Code-built villa | S | D | C | M | L | I | Provisional overall | Review status |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| [Villa 12](model-reviews/villa-timber.md#room-light-and-blinds) | 70 | 60 | 75 | 60 | 65 | 70 | **60/100** | White trim and vertical boards frame a plain rear garden. |
| [Villa 14](model-reviews/villa-timber.md#sunlight-on-tile-rolls) | 70 | 70 | 70 | 65 | 60 | 65 | **60/100** | [Garden window casings](model-reviews/villa-timber.md#villa-14-garden-windows) now meet the sills. The footprint remains simpler than the reference. |
| [Villa 16](model-reviews/villa-timber.md#villa-16-garden-glazing) | 70 | 65 | 70 | 60 | 60 | 65 | **60/100** | Garden windows and clerestory follow the roof height. The glass uses a simplified sky tint. |
| [Villa 18](model-reviews/villa-timber.md#sunlight-on-tile-rolls) | 65 | 65 | 70 | 65 | 60 | 65 | **60/100** | The painted band follows the cladding joint. [Side sashes now match](model-reviews/villa-timber.md#villa-18-side-sashes). [Daylight contrast improved](model-reviews/villa-timber.md#daylight-paint-and-wall-orientation). Glazed doors now face the garden. |

The first small six-axis review batch is **Venue**, the **core clinic** and **Villa 12**. They exercise a single imported whole building, a repeated imported model with core-only detailing, and a distinct procedural house with a shared door asset. [Venue](model-reviews/venue-whole-building-20261227.md), [core clinic](model-reviews/clinic-whole-building-20261227.md) and [Villa 12](model-reviews/villa12-whole-building-20261227.md) now have provisional whole-building reviews based on current-city near/far front, rear and side day/night views and relevant functional checks. Seasonal visual variants remain partly unchecked. Later reviews cover the [six western clinics](model-reviews/clinic-whole-building-20261227.md#entrance-signs) and [Villas 14, 16 and 18](model-reviews/villa-timber.md). The owner-supplied Venue reference photograph remains private, and the exhaustive architecture and prop audit is open.

## Tvärbanans spårvagn

| Modell | Nu | Delbetyg |
| --- | ---: | --- |
| Tvärbanans spårvagn | 89/100 | Silhuett 90/100, proportioner 72/100, material 92/100, detaljer 92/100, funktion 100/100 |

Spelvagnen har tre sektioner, blåvit lack, välvd vindruta, destinationsskyltar, strömavtagare och ledade övergångar. A35 används som visuell jämförelse för låggolvssiluetten och den stora framrutan. Spelvagnens kollisionslängd på rakspår är cirka 15,6 m utifrån två mellanrum på 4,83 m och två vagnsändar på 2,98 m. Referensen mäter 30,8 m över vagnskorgen. Måtten har olika mätpunkter men visar en tydlig förkortning. En ändrad vagnslängd behöver också provas mot kurvor, hållplatser och dörrlägen. [Spelmodellens exteriör](tram-exterior.png). [Svenska Spårvägssällskapets mått och foto för A35](https://www.sparvagssallskapet.se/vagnhallen/typ.php?typ_id=1035).

Salongen har klädda säten, gula ledstänger, hänghandtag, takbelysning och hållplatsskylt. Sätesryggar och stolpfästen har enklare former än i referensen. Förarhytten har en separat modell men sittställning och sikt bedöms i en egen närbildsgranskning. [Spelmodellens interiör](tram-interior.png). [Planritning över salongen i A35](https://www.diva-portal.org/smash/get/diva2%3A1444047/FULLTEXT01.pdf#page=52).

Strömavtagarens fundament har fyra isolatorer med tre kragar vardera samt separata fästplattor och skruvhuvuden. Fundamentet granskades i takhöjd i Godot. Vagnslängden är fortfarande den största avvikelsen från referensen. [Schunks ritning av en stödisolator](https://rskr.irimee.in/forum/wp-content/uploads/2023/07/Operational%20Manual%20Pantograph%20_Train%2018.pdf#page=33).

### Vagnslängd och bana

Ett prov i Godot skalar sektionsavståndet från 4,83 till cirka 9,52 m för att undersöka en vagn på 30,8 m. Med nuvarande stoppunkt hamnar den bakersta dörren vid +19,30 m i hållplatsens koordinater. De ursprungliga plattformarna slutade vid +13,00 m. Alla fyra har nu förlängts från 17 till 24,25 m och slutar vid +20,25 m. Godot-provet kontrollerar att det framtida dörrläget ligger på gångytan och att plattformen ligger mellan spåren även nära ändarna. Båda taktila kantmarkeringarna följer den förlängda plattformen. [Region Stockholms gestaltningsprogram för Tvärbanan](https://www.regionstockholm.se/48fba3/contentassets/0c210f6f32f248219aaa0bbeb362a785/gestaltningsprogram-tvarbanans-utbyggnad-helenelund-2.0.pdf#page=49).

Returspårets sidoförskjutning tonas nu ut gradvis i kurvorna kring plattformarna. Mätning var 0,5 m längs spåret gav följande största vinkel mellan två sektioner. Vinkeln beskriver spelets geometri och är ingen gräns för en verklig spårvagn.

| Sektionsavstånd | Före spårändring | Efter spårändring |
| --- | ---: | ---: |
| 4,83 m, dagens vagn | 79,4° | 39,6° |
| Cirka 9,52 m, prov för längre vagn | 101,1° | 62,0° |

Mätningen gjordes före plattformsförlängningen. Den längre försöksgeometrin gav stora ledvinklar, så en fullängdsvagn behöver fortfarande provas i kurvor och vid hållplatsmöten. [A35:s vagnmått](https://www.sparvagssallskapet.se/vagnhallen/typ.php?typ_id=1035). [Referens för gradvisa spårövergångar](https://yarratrams.com.au/media/bacbh2n2/infrastructure-tram-track-design.pdf#page=11).

Vagnskorgen riktas nu längs linjen mellan de två hjulaxlarna. Vid prov var 0,25 m längs båda spåren sjönk största avståndet mellan axelcentrum och spårmitt från 89 till under 1 mm på huvudspåret och från 101 till cirka 1 mm på returspåret. Mätningen avser spelmodellen med 1,82 m axelavstånd. [CAF:s illustration av axel och drivning för Urbos AXL](https://www.cafmiira.com/wp-content/uploads/2023/12/LRV-TRAMS_solutions.pdf#page=22).

En 30,8 m lång tredelad provmodell placerades på de förlängda plattformarnas spår med axelstyrd placering. Största uppmätta ledvinkel var 36,3° på huvudspåret och 63,9° på returspåret. Vid Västra torget kom returvagnens provade vagnskorg in över plattformen. Huvudspåret gav inga plattformsträffar i de provade punkterna. Provet använder en längdskalad spelmodell och punktprov var 0,25 m, så full frigång kräver en separat kontroll för en färdig vagn. A35 har fyra boggier och provmodellen behåller spelvagnens tre boggier. [Mätverktyg i Godot](../tools/tram_length_audit.gd). [A35:s axelföljd](https://www.sparvagssallskapet.se/vagnhallen/typ.php?typ_id=1035).

Västra torgets hållplats flyttades 10 m västerut så att plattformen ligger längre från kurvan. Efter flytten gav punktprovet inga plattformsträffar på något spår och den största uppmätta ledvinkeln på returspåret sjönk från 63,9° till 56,6°. Provvagnen med full längd behöver fortfarande en färdig vagnskorg och ett körprov. [Region Stockholms princip om hållplatser på rakspår](https://www.regionstockholm.se/4a4a13/contentassets/17e162413c004fc692623688c9ada7d4/gestaltningsprogram-tvarbanan-till-helenelund-version-2.0.pdf#page=31).

Returspårets sidoförskjutning följer nu avståndet längs spåret från respektive plattformsände. Den börjar avta tidigare på sidan med rampen, där gångytan slutar närmare stoppunkten. Det sänkte provvagnens största ledvinkel på returspåret från 56,6° till 52,4°. Den uppstod i nordvästra kurvan väster om Verkstadstorget. Punktprovet gav inga plattformsträffar. [Mätverktyg i Godot](../tools/tram_length_audit.gd).

En kontroll med roterade rektanglar runt de långa ändvagnarna gav minsta uppmätta avstånd till plattform på 0,285 m längs huvudspåret och 0,206 m längs returspåret. När vagnarna provades i möte överlappade deras fotavtryck i den nordvästra kurvan väster om Verkstadstorget. Den minsta separationsprojektionen var −0,833 m. Mötet är ett geometriskt scenario med oberoende vagnslägen. Det behöver provas med den färdiga vagnens kaross och trafikstyrning innan fullängdsvagnen tas i bruk. [Mätverktyg i Godot](../tools/tram_length_audit.gd).

Returspårets fyra grundkurvor har breddats från 12 till 19 m radie. Spårförskjutningen vid plattformarna läggs ovanpå grundkurvorna. Den största uppmätta ledvinkeln för provvagnen sjönk från 52,4° till 48,1°. Den minsta separationsprojektionen vid möte förbättrades från −0,833 till −0,179 m. Den återstående provkonflikten ligger öster om Verkstadstorget. Plattformarna var fria i provet. [Mätverktyg i Godot](../tools/tram_length_audit.gd). [Referens om vagnens utrymme i kurvor](https://yarratrams.com.au/media/z22nde44/infrastructure-tram-track-design.pdf#page=14).

Returspåret ligger nu 30 cm längre in mellan plattformarna, med en längre övergång till plattformsspåret. I provet med två långa ändvagnar gick mötesmåttet från −0,179 m till +0,293 m. Minsta separationsprojektion mot en plattform på returspåret sjönk samtidigt från 0,204 till 0,106 m. Den största ledvinkeln på returspåret sjönk till 40,8°. Måtten gäller en provmodell med rektangulära fotavtryck och behöver följas upp med den färdiga vagnskorgen. [Mätverktyg i Godot](../tools/tram_length_audit.gd).

Godot 4.8 RC 2 provade ledvinklarna var 0,25 m med fullängdsvagnens boggicentrum och gemensamma ledpunkter. Största vinkeln var 36,7° på huvudspåret och 43,0° på returspåret. Mätningen använder mittvagnens spårkorda och placerar ytterboggierna på fast avstånd från respektive ledpunkt. Den omfattar vinkeln mellan vagnskorgarna. Frigången mellan kaross, bälg och gångplatta under rörelse återstår att kontrollera. [Mätverktyg i Godot](../tools/tram_length_audit.gd).

Det uppdaterade fyrboggiprovet löser mittvagnens boggicentrum med 5,70 m fast kordlängd och ändvagnarnas boggicentrum med 4,25 m fast avstånd till leden. I Godot 4.8 RC 2, med provpunkter var 0,25 m, var största avståndsfelet 0,287 mm på huvudspåret och 0,146 mm på returspåret. Ledvinklarna blev 36,6° respektive 42,9°. Plattformsmåtten och mötesmåttet ovan gäller fortfarande den tidigare provvagnens fotavtryck. [Mätverktyg i Godot](../tools/tram_length_audit.gd).

Plattformsprovet i Godot 4.8 RC 2 omfattar även fyrboggivagnens tre karosser. Omslutande rektanglar på 2,65 m bredd provades var 0,25 m. Vid Verkstadstorget blev minsta separationsprojektion −0,643 m på huvudspåret (327,50 m längs spåret) och −0,212 m på returspåret (318,00 m). Måtten gäller rektanglar som även täcker hörnen utanför de avsmalnande karossändarna. De pekar ut var karossens ytor måste kontrolleras mot plattformen. Mötet mellan två fyrboggivagnar återstår. [Mätverktyg i Godot](../tools/tram_length_audit.gd).

Med den exporterade fullängdsmodellens konvexa karosskonturer blev största överlapp i plan 0,640 m² på huvudspåret och 0,216 m² på returspåret. Vid varje sådant provläge låg karossens lägsta punkt minst 50 mm över plattformsdäcket. Provet omfattar däcket och de tre karossmesharna. Boggier, gångplattor, plattformsutrustning och fjädringsrörelse behöver egna kontroller. Kör mätverktyget med en GLB-sökväg efter `--` för att upprepa provet. [Mätverktyg i Godot](../tools/tram_length_audit.gd).

Mötesprovet i Godot 4.8 RC 2 omfattar nu alla tre karosserna på båda fyrboggivagnarna. Oberoende positioner provades var 0,25 m längs båda spåren. Minsta separationsprojektion mellan karossernas omslutande rektanglar var −0,743 m, vid spåravstånden 582,25 m och 135,25 m. De exporterade karossernas konvexa konturer överlappade med som mest 0,745 m² i plan. Provet omfattar geometriskt möjliga möten utan tidtabellsstyrning. Slutlig frigång kräver kontroll av karossytorna eller en spår- eller trafikändring som undanröjer överlappet. [Mätverktyg i Godot](../tools/tram_length_audit.gd).

Returspåret ligger nu 0,85 m längre in mellan plattformarna, med en 13 m övergång vid plattformsändarna. Godot-provet av fyrboggivagnarna gav 0,187 m minsta separationsprojektion vid möte, jämfört med −0,743 m före ändringen. De exporterade karosskonturerna överlappade inte. Största ledvinkeln på returspåret blev 42,6°. Provmodellen med spelvagnens tidigare placeringsmetod hade minst 0,037 m planfrigång till returplattformarna. Fullängdsvagnens karosser låg minst 0,050 m ovanför däcket vid överlapp i plan. [Mätverktyg i Godot](../tools/tram_length_audit.gd). [Referens om vagnens utrymme i kurvor](https://yarratrams.com.au/media/z22nde44/infrastructure-tram-track-design.pdf#page=14).

Spårreservatets gräs byggs nu som en sammanhängande yta mellan körbanorna. Bildjämförelsen i Godot 4.8 RC 2 vid östra kurvan visade att de mörka skarvarna längs gräskanten försvann. Spårvägsprovet verifierade fyra hållplatser, på- och avstigning samt stopp för personer i spåret. [Bildreferens för gröna spår i Region Stockholms gestaltningsprogram](https://www.regionstockholm.se/4a4a13/contentassets/17e162413c004fc692623688c9ada7d4/gestaltningsprogram-tvarbanan-till-helenelund-version-2.0.pdf#page=67).

### Kaross i full längd

Fullängdsvagnen körs på huvudslingan vid normal spelstart. Dörrmarkeringarna följer dörrlägena. Alla tre plattformsvända dörröppningar kan användas för påstigning och avstigning sker vid mittdörren. Signalerna använder full längd även för den spelarstyrda vagnen. Körprovet omfattade 705,8 m, fyra hållplatser, avstigning och återombordstigning i salongen. Äldre sparade resor omvandlar färdläget till samma framdrift mellan respektive hållplatser. [Körprov](../tools/tram_full_main_audit.gd).

Båda hytterna har ett urtaget hyttutrymme och separata, välvda vindrutor med tonat glas. Blender kontrollerade 40 siktlinjer genom glaset. Den främre hytten i returtrafiken har förare, säte, fotplatta och körpult från spelets hyttkod. Godot verifierade förarens sittkontakt och stöd under båda skorna. Salongerna har också gula vestibulstolpar och varma ljuslister efter användarens interiörfoto. Fönsteröppningarna på hyttsidorna och sittplatsernas mönstrade klädsel återstår. [Körprov](../tools/tram_full_return_audit.gd).

Fullängdsmodellen har en första uppsättning med 42 passagerarsäten i tre salonger. Blå klädsel, grå skal och gula handgrepp följer interiörfotot. Blender kontrollerade att sätena har stöd på golvet och lämnar mittgången fri. Godot kontrollerade passagerarnas placering mot sittdynor och golv i returtrafiken. Antalet och placeringen av säten är fortfarande preliminära. [Interiörfoto från A35 453 vid Solna centrum](https://www.lokman.se/Tagbilder/Svenska_tag/SL_Spartrafik/A35_453_Solna_C_131028_1.JPG). [Körprov](../tools/tram_full_return_audit.gd).

Varje salong har tre nedåtriktade lampor. En varm diffus komponent på väggar, golv och säten efterliknar ljuset från taklisterna och förstärks i mörker. Godot kontrollerade alla 18 lampor och materialens ljusstyrka i dag- och nattläge. [Interiörfilm från A35 461](https://www.youtube.com/watch?v=vKFLK758VIM).

Ledbälgarnas infästningsringar går in i den avfasade karossen runt portalen. Den synliga glipan vid tak och sidor är stängd i spelvyn. Blender kontrollerade två slutna bälgar med 416 trianglar vardera. Golvstödet verifierades i den exporterade modellen mellan −45° och +45°. [Interiörreferens A35](https://commons.wikimedia.org/wiki/File%3AA35_-_20240225_-_21.jpg).

Sitsar och ryggstöd har ett mörkblått tyg med små, förskjutna geometriska motiv i ljusare blått och dämpat lila. Mönstret tas fram i Godot och är inspirerat av användarens salongsfoto. Verifierat på de 42 passagerarsätena per vagn. [Oberoende interiörfoto av A35 457](https://phototrans.pl/15%2C372835%2C661.html).

På båda rutterna lyser tre vita lampor i färdriktningen och två röda i bakänden. I mörker kastar de två nedre frontstrålkastarna ljus längs spåret. Lampglasens placering följer fullängdsmodellens front. [Foto av A35 461](https://www.bahnbilder.de/bild/schweden~stadtverkehr~stockholm-djurgardslinjen-planbetrieb/989650/stockholm-caf-urbos-axl-a35-wn.html). [Körprov](../tools/tram_full_return_audit.gd).

A35-modellen kör i den automatiska returtrafiken vid normal spelstart. Den använder full längd i signalernas stoppberäkning och spårvarning. Godot 4.8 RC 2 körde 666,2 m, kontrollerade dörrsidan vid båda stoppen, hinderprovet vid nosen och rotationen hos alla åtta axlar. Plattformarnas gula dörrmarkeringar placeras efter A35-modellens dörrcentrum. Godot kontrollerade två markeringar per dörr vid båda möteshållplatserna. Markeringarna använder spelets befintliga form. [Stationsreferens från Alvik](https://www.assaabloy.com/group/en/news-media/stories/access-stories/seamless-digital-ticketing-for-stockholm-s-transport-network). [Spelstart](../README.md#play-from-source). [Körprov](../tools/tram_full_return_audit.gd).

Spårgeometrin uppskattar fullängdsvagnens främre och bakre räckvidd längs banan från båda ändvagnarnas ytterkanter. Signalberäkningen kan använda den främre räckvidden för att mäta bromsutrymmet från nosen. Godot-provet kontrollerade röd stopplinje i båda körriktningarna och minst 11,675 m marginal till vägkorsning samt 8,975 m till övergångsställe vid de sex hållplatslägena. [Plattformsprov](../tools/tram_platform_audit.gd).

Fullängdsvagnens GLB importeras nu som en Godot-resurs i projektet. Förhandsvisningen och plattformsprovet använder samma kod för att placera de tre vagnskorgarna och de fyra boggierna. Godot 4.8 RC 2 körde spårprovet på båda slingorna, plattformsprovet vid alla sex planerade stopp och ett grafiskt körprov med åtta rullande axlar. Blender-byggskriptet kan exportera samma spelresurs med flaggan `-- --export`. [Spelresurs](../vehicles/tram_full_length.glb). [Modellkod](../scripts/full_tram_model.gd).

Fullängdsvagnens provläge väljer plattformssida för varje vagnskorg. Samma stoppspärr används som för den spelbara vagnen. Testet kontrollerade alla tolv dörrblad vid stopp, rörelse och förskjutning från hållplatsläget. Mittfotsteget följer provdörrarnas öppningsförlopp. Dörrstyrningen används på den automatiska returvagnen. [Plattformsprov](../tools/tram_platform_audit.gd).

Ett rörligt fotsteg har provats vid mittdörren. Plattan skjuts ut när öppningsförloppet påbörjats och sänker ytterkanten mot plattformen. Testet kontrollerade nio lägen under ut- och infällning vid samtliga sex planerade stopp. I fullt läge överlappade fotsteget plattformen med minst 20 mm. Gångkollision och koppling till den ordinarie dörrstyrningen återstår. Konstruktionen är en anpassning för spelets plattformar. [Region Stockholms diagram för rörligt fotsteg](https://www.regionstockholm.se/4973c5/siteassets/kollektivtrafik/dokument/riktlinjer-tillganglighet-for-barn-aldre-och-personer-med-funktionsnedsattning-ritill.pdf#page=84). [Plattformsprov](../tools/tram_platform_audit.gd).

Mittvagnens vestibulgolv har sänkts till 350 mm över rälsen. Två separata dörrurtag lämnar golvet mellan dörrarna intakt. Blender fann golvstöd i samtliga 30 015 provpunkter över vestibulen och trösklarna. De tolv dörrbladen passerade även frigångsprovet i 21 lägen vardera. Vid de sex stoppen mätte Godot 61 mm nivåskillnad till tröskelplåten och 200–220 mm horisontell glipa. Fullängdsvagnens änddörrar har fortfarande de provisoriskt upphöjda trösklarna. [Referens för A35:s instegshöjd](https://forum.sparvagssallskapet.se/viewtopic.php?p=265443). [Plattformsprov](../tools/tram_platform_audit.gd).

Dörrprovet i Godot 4.8 RC 2 centrerade fullängdsvagnen längs plattformen vid fyra stopp på huvudslingan och två på returspåret. Alla 18 plattformsvända dörrlägen rymdes längs plattformarna. Änddörrarnas mittpunkter hade minst 2,525 m marginal till plattformens ände. Horisontellt gap från dörrbladens plan var 229 mm på huvudslingan och 209 mm på returspåret. Den uppskattade tröskeln, härledd från dörrbladets underkant, ligger 170 mm över plattformen vid mittdörren och 470 mm vid änddörrarna. En fungerande övergång över glipan och en lösning för ändvagnarnas höjdskillnad återstår. [Plattformsprov](../tools/tram_platform_audit.gd).

Fullängdsvagnens boggi- och karossplacering ligger nu i spelets geometriskript. Den ordinarie vagnen och fullängdsprovet använder samma beräkning för spårets kordor. Prov på båda slingorna gav högst 0,2 mm axelavvikelse, högst 42,6° ledvinkel och minst 0,187 m separerande projektion mellan mötande fullängdsvagnar. Karossen gick som lägst 50 mm över plattformen där konturerna överlappade i plan. Plattformarnas anslutning till dörrarna och den spelbara fullängdsvagnen återstår. [Geometriskript](../scripts/full_tram_geometry.gd). [Spårprov](../tools/tram_length_audit.gd).

Tre takhuvar per vagnskorg ger plats åt ventilationsgaller och utrustning. Placering och proportioner uppskattades från flygfotot. Blender granskade 176 meshdelar, inklusive upphöjda lameller och nedsänkta galler. I Godot 4.8 RC 2 följde tre huvar per vagnskorg med i den provade kurvan på returspåret. Vilken utrustning som sitter under respektive huv och de exakta måtten återstår att bekräfta. [Flygfoto från Stockholms läns museum](https://stockholmslansmuseum.se/samlingar/samtidsbild/i-coronatider/).

Mittvagnen har en uppfälld strömavtagare med monteringsplatta, fyra keramiska isolatorer, ledarmar, styrhorn och dubbla kolslitskenor. Blender kontrollerade de 32 delarna och mätte kolslitskenornas överkant till 4,185 m över rälsen, motsvarande undersidan av spelets kontaktledning. Godot 4.8 RC 2 kontrollerade kontaktläget i en provställning på returspåret. Förebildens infästning, fällmekanik och övriga takaggregat behöver fortsatt måttkontroll. [Foto av A35 461 vid Norrmalmstorg](https://www.bahnbilder.de/bild/schweden~stadtverkehr~stockholm-djurgardslinjen-planbetrieb/989650/stockholm-caf-urbos-axl-a35-wn.html). [Flygfoto över takutrustning vid Sergels torg](https://stockholmslansmuseum.se/samlingar/samtidsbild/i-coronatider/).

Destinationsskyltarna har egna välvda glasytor i det mörka fältet ovanför vindrutan. Båda ytorna kontrollerades i Blender och importerades under respektive ändvagn i Godot 4.8 RC 2. Förhandsvisningen använder spelets hållplatsnamn och väljer nästa stopp på vald bana. Texten är bärnstensfärgad och anpassas till skyltens bredd med spelets befintliga skyltfunktion. Fullängdsvagnens inkoppling i det spelbara trafiksystemet återstår. [Referensfoto från invigningen av Solnagrenen](https://forum.sparvagssallskapet.se/viewtopic.php?t=36644).

En separat Blender-studie har tre vagnskorgar, välvda tak och lutande förarfronter. Den mäter 30,80 × 2,65 m och karosserna når 3,22 m över rälsen. A35:s angivna totalhöjd är 3,633 m. Salongerna har separata rutor. Hyttens glasfält är modellerat. Transparent hyttglas, takaggregaten och inredningen återstår. De tre vagnskorgarna består av 5 906 trianglar. Varje vagnskorg passerade geometri- och UV-kontrollen separat. Karosserna börjar 0,34 m ovanför rälsen och hålls åtskilda vid ledöppningarna, vilket ger avsiktliga varningar vid kontroll av hela uppställningen. En lokal GLB-export importerades i Godot 4.8 RC 2 där längden, bredden och de tre delarna kontrollerades. Vid återimport av den ledande karossen i Blender identifierades dubblettpositioner vid exportens delade sömmar och 2,18 % provad UV-överlappning. Exporten är ett måttprov. Dagens körbara vagn har kvar sitt modellbetyg. [Redigerbar Blender-modell](../source_blender/TramFullLength.blend). [Byggskript](../tools/build_tram_full_length.py). [Referensmått för A35](https://www.sparvagssallskapet.se/vagnhallen/typ.php?typ_id=1035).

Fullängdsstudien har fyra tvåaxliga boggier, med en under vardera ändvagnen och två under mittvagnen. Ytterboggierna placeras 5,8 m från närmaste förarfront. De inre boggiernas centrum är preliminärt ±2,85 m från vagnens mitt. Hjul, axlar och bromsskivor ligger under åtta oberoende rotationsnoder. Godot bekräftade hierarkin, nominell spårvidd på 1,435 m och hjulcentrum 315 mm över räls. En boggie har 11 180 trianglar. Geometrikontrollen fann inga fel efter justeringen av de primära fjädringsplattorna. Varningarna gäller plana ändytor på cylindrar och hjulflänsar som går 19 mm under rälsens ovansida. Boggierna granskades i material- och trådvy. Fjädringsrörelsen och boggivinklarna på spelbanan behöver fortfarande provas innan körbar export. [CAF:s beskrivning av boggiernas fördelning](https://www.environdec.com/library/epd297). [Planritning med yttre boggiecentrum](https://www.diva-portal.org/smash/get/diva2%3A1444047/FULLTEXT01.pdf#page=52).

Alla fyra boggier har nu rundade urtag i kjolen. Urtagen lämnar plats för hjulflänsar, axelboxar och bromsdelar. I Blender vreds varje boggie från −25° till +25° i steg om en grad utan att boggiernas ytor skar genom karossen. Provet gäller boggier på fast höjd. Karosserna passerade geometri- och UV-kontrollen och boggiernas åtta rotationsnoder verifierades på nytt i Godot. Varningen om att karossen börjar 0,34 m ovanför rälsen är avsiktlig. [Sidobilder och underredesjämförelse för Urbos AXL](https://forum.sparvagssallskapet.se/viewtopic.php?p=424696).

Studien har nu tre symmetriska passagerarentréer per sida. Urtagen är 1,30 m breda och entréernas centrum ligger 9,60 m från varandra. Den tidigare placeringen tolkade 8,30 m som centrumavstånd. Ritningens ändentréer ligger 5,80 m från respektive nos. Varje öppning har två separata dörrblad med försänkta mörka fönsterfält. De tolv bladen provades i 21 lägen vardera. Dörrarna går först 92 mm ut och glider sedan 660 mm åt sidan. Inga blad skar genom karossen i provet. Godot importerade alla tolv rotations- och förflyttningsnoder. Dörrarnas spelstyrning återstår. [Ritning och mått för A35:s dörrar](https://www.diva-portal.org/smash/get/diva2%3A1444047/FULLTEXT01.pdf#page=52).

Varje vagnskorg har nu en längsgående salong med egen golvyta och ljus innervägg. Ramper leder mellan det lägre golvet och de upphöjda partierna över boggierna. Mittentrén är i lågplanet, medan ändentréernas trösklar ligger provisoriskt högre för att ge plats under golvet. Blender-proven kontrollerade de sex entréernas anslutning till salongerna samt dörrbladens och boggiernas frigång. Anpassning av ändentréerna till plattformen, säten och övrig inredning återstår. [CAF:s beskrivning av A35:s låggolv](https://www.environdec.com/library/epd297).

De tre salongerna är nu förbundna med två ledpassager. Passagerna har öppna portaler, veckade bälgar med 416 trianglar vardera och gångplattor med 108 trianglar vardera. Blender-provet kontrollerade fri passage och sammanhängande golv i rakt läge. Geometrikontrollen passerade med förväntade varningar om att bälgar och gångplattor ligger ovanför rälsen. Godot importerade båda bälgarna och båda gångplattorna som separata delar. Hur bälgar och plattor ska följa leden i kurvor återstår att verifiera. [HÜBNER:s referens för bälgar och ledade gångplattor](https://www.hubner-group.com/fileadmin/user_upload/hubner-group.com/downloads/broschueren/HUBNER_Rail_Brochure_EN_Web_2019-09.pdf#page=10).

Blender-provet vred varje ändvagn relativt mittvagnen vid ledens mittpunkt, i steg om 0,25° upp till ±45°. Karosserna var fria i rakt läge och första provade kontakt kom vid 13,75° i båda lederna och båda riktningarna. Vid 43° skar karosserna in i varandra. En frigångsyta längs vinkelns bisektris kräver upp till 0,341 m extra lokalt indrag per kaross vid 43°. Detta är ett konservativt mått för profileringen. Bälgar och gångplattor behöver provas separat när karossändarna har fått frigång. [Blender-prov](../tools/tram_joint_audit.py).

Karossändarna har nu diagonala urtag med 20 mm marginal per sida vid 45°. Blender-provet gav inga karosskollisioner i någon av lederna i steg om 0,25° från −45° till +45°. Bälgarnas ändar följer urtagen och de längre gångplattorna ger sammanhängande golv i rakt läge. Karosserna och gångpassagernas delar passerade geometrikontrollen. Godot 4.8 RC 2 läste in fyra boggier, åtta hjulaxlar, tolv dörrblad och båda gångpassagerna. Bälgarnas deformation och gångplattornas rörelse i kurvor återstår. [Blender-prov](../tools/tram_joint_audit.py). [Referensbilder av Urbos AXL:s interiör](https://commons.wikimedia.org/wiki/Category:Interiors_of_CAF_Urbos_AXL).

En provbild av hela vagnen på returspåret avslöjade att ändvagnarnas dörrpaneler följde fel koordinatsystem. Panelerna byggs nu kring dörrbladets lokala origo innan bladet fästs i karossen. Blender provade alla tolv blad i 21 rörelselägen utan karosskontakt. Godot 4.8 RC 2 verifierade panelernas lokala placering och de tolv dörrlägena i GLB-exporten. Mätverktygets provbildsläge tar GLB, spårnamn (`main` eller `return`), avstånd längs spåret och PNG-sökväg efter `--`. Bälgar och gångplattor visas i ett fast provläge. [Mätverktyg i Godot](../tools/tram_length_audit.gd). [A35:s sidoprofil och dörrar](https://www.sparvagssallskapet.se/vagnhallen/typ.php?typ_id=1035).

Godots provbildsläge böjer nu båda bälgarna mellan vagnskorgarnas orienteringar. Ett geometriprov i steg om en grad från −45° till +45° behöll alla 416 trianglar per bälg. Minsta uppmätta triangelyta var 0,000358 m². Bälgarna granskades på returspåret i Godot 4.8 RC 2. Gångplattan visas fortfarande som en stel platta i ledens mittvinkel. Prov av kontakt mellan bälg och kaross, golvets frigång och integrering i den körbara vagnen återstår. [Mätverktyg i Godot](../tools/tram_length_audit.gd). [HÜBNER:s referens för spårvagnsleder](https://www.hubner-group.com/en/products/articulations/articulation-systems-for-trams/).

Gångplattorna i Godots provmodell vrids med leden och förlängs för att överlappa salongsgolven. Det är en visuell approximation av en glidande gångplatta. Ett strålprov från −45° till +45° i steg om en grad fann golv vid samtliga 71 890 provpunkter, inom 0,55 m från ledens mittlinje. Provet gäller golvstöd vid fasta ledvinklar. Interiörbilden från Godot visar fortfarande små öppningar vid gångplattans ytterkanter. Frigång mot bälgar och integration i den körbara vagnen återstår. [Golvprov i Godot](../tools/tram_gangway_floor_audit.gd). [HÜBNER:s ritning av en gångplatta mellan två vagnskorgar](https://patents.google.com/patent/ES2382587T3/en).

Fullängdsvagnens Godot-prov placerar boggin mitt på kordan mellan dess två hjulaxlar. Vid prov var 0,25 m sjönk största avvikelsen från 44,1 till 0,1 mm på huvudspåret och från 58,7 till 0,2 mm på returspåret. Boggins centrum flyttades som mest 58,8 mm relativt det nominella läget och boggin vreds som mest 14,8°. Blender provade 165 kombinationer per boggi med ±16° vridning och ±65 mm förskjutning i sidled utan karosskontakt. Provet omfattar boggier på fast höjd. Fjädringsrörelse och körbar integration återstår. [Mätverktyg i Godot](../tools/tram_length_audit.gd).

Mätverktygets provbildsläge kan nu följa en sträcka genom att ange reslängden i meter efter PNG-sökvägen. Godot 4.8 RC 2 renderade 61 lägen över 18 m i östra kurvan. Karosser, boggier, bälgar och gångplattor räknades om från sina vilolägen i varje bild. Banprovet gav samma axelavvikelser och mötesfrigång som före ändringen och golvprovet passerade. Provsekvensen körs separat från trafik- och spelarstyrningen. [Mätverktyg i Godot](../tools/tram_length_audit.gd).

Fullängdsvagnens provsekvens återanvänder spelets hjulrotation och mäter varje axels egen signerade spårsträcka. Godot 4.8 RC 2 verifierade alla åtta rotationsnoder vid 2,4 m framåt respektive bakåt, inklusive passage över returspårets nollpunkt. [Mätverktyg i Godot](../tools/tram_length_audit.gd).

Den blå lacken går nu upp över takskuldrorna. Salongssidorna har 28 urtag med försänkta tonade glasrutor och separata karossstolpar. Änddörrarna följer planritningens mått från nosen. Godot 4.8 RC 2 läste in rutorna och alla tolv dörrblad. Blender-provet av dörrarnas rörelse och Godots golvprov passerade efter ändringen. Fönsterbredden är modellerad efter planritningen och fotot. Frontglas, strålkastare, vita sidolinjer och takdetaljer var ännu planerade vid den här granskningen. De nya änddörrlägena behöver provas vid plattformarna i den körbara modellen. [Referensfoto av vagn 451](https://www.sparvagssallskapet.se/vagnhallen/typbild/sl_a35.jpg). [Planritning med dörrmått](https://www.diva-portal.org/smash/get/diva2%3A1444047/FULLTEXT01.pdf#page=52).

Båda förarfronterna har nu en välvd frontyta med mörkt skylthuvud och separat material för vindrutefältet. Runda huvud- och markeringslyktor samt två torkare per front är separata delar. Blender-granskningen omfattade front- och snedvyer, dörrfrigång och ledprov. Godot 4.8 RC 2 läste in lampor och torkare och bekräftade 30,80 m karosslängd. Vindrutefältet har fortfarande ett ogenomskinligt provmaterial. Förarhyttens sidorutor, destinationsvisning och fungerande ljus återstod vid frontprovet. [Referensfoto av vagn 451](https://www.sparvagssallskapet.se/vagnhallen/typbild/sl_a35.jpg). [A35 framifrån vid Tranebergstunneln](https://commons.wikimedia.org/wiki/File:Tv%C3%A4rbanan,_Tranebergstunneln,_2016a.jpg).

Det vita linjeparet under sidorutorna är nu en del av karossens lackmaterial. Den övre linjen är 70 mm hög och den undre 35 mm. Måtten är uppskattade från fotot av vagn 451. Linjerna följer karossens böjning och bryts vid dörröppningarna. Blender-granskningen omfattade fram- och snedvyer, dörrfrigång och ledprov. Godot 4.8 RC 2 läste in färgskiktet på alla tre vagnskorgar. [Referensfoto av vagn 451](https://www.sparvagssallskapet.se/vagnhallen/typbild/sl_a35.jpg).

Båda hytterna har nu en sned framruta på vardera sidan och en smalare ruta bakom stolpen, totalt åtta separata glasytor i försänkningar. Konturerna är modellerade efter fotot av vagn 451. Blender verifierade geometri och kontrollerade med strålar utifrån att varje ruta är synlig i sin försänkning. Godot 4.8 RC 2 läste in rutorna under rätt ändvagn och gångpassagernas golvprov passerade. Rutorna har samma ogenomskinliga provmaterial som frontglaset. [Referensfoto av vagn 451](https://www.sparvagssallskapet.se/vagnhallen/typbild/sl_a35.jpg).

## Containerlastbil med krokväxlare

| Modell | Nu | Delbetyg |
| --- | ---: | --- |
| Containerlastbil med krokväxlare | 60/100, preliminärt | Form 13/25, konstruktion 16/25, material 12/20, detaljer 11/20, spelanpassning 8/10 |

Ny granskning 2026-12-11 ersätter den tidigare bedömningen 100/100. Den återställda modellen har fungerande krok, rullar, lås, lampor, instrument och sittställningar. Körning efter pilar och återupptagning av lastning/lossning passerar. Det räcker inte för högsta visuella betyg: hytten är fortfarande generisk, vindrutans stolpar grova och kupén förenklad. Slangar, infästningar och material behöver närmare jämförelse med samma verkliga fordonsvariant. Fyra nya spelbilder visar front, bakdel, kupé och lastning. Prestandakostnaden är inte slutverifierad. [Modellgranskning och referenser](model-reviews/containerlastbil.md#återställning-2026-12-11).

## Trafikljus med tre ljusfält

| Modell | Nu | Delbetyg |
| --- | ---: | --- |
| Trafikljus med tre ljusfält | 99/100 | Silhuett 98/100, proportioner 99/100, material 97/100, exteriöra detaljer 100/100, funktion 100/100 |

Betyget är avrundat från det oviktade medlet, med samma skala som den tidigare bedömningen på 87/100. De tre separata signalhusen har rundade hörn och en svagt avsmalnande baksida. Serviceluckornas fasade kanter möter husen vid flänsen. Formgjuten plast, fästringar och signalglas går att skilja åt även snett från sidan. Stolpbeslagen har rundade kanter och synliga fästen. Vägsignalernas öppningar är nu 200 mm, som i produktreferensen. Stolparna är runda, med eget metallmaterial. Signalhus och luckor har separata matta plastmaterial. En formad mörk gummilist fyller skarven runt varje servicelucka. Tätningen granskades från sidan i Godot, och signalprovet verifierar att den möter både hus och lucka. [Produktbilder och datablad för gummitätning och formgjuten plast](https://www.mccain-inc.com/products/signals/traffic-signals/traffic-signal-housings). [Datablad med front-, sido- och bakbilder](https://www.ledochled.se/produkter/trafiksignal/PRO_200_hus/Datablad_TP200x3D.pdf#page=1).

Serviceluckornas gångjärn har tre separata ledöron per gångjärn och synliga ståltappar. På motsatt sida sitter ett öglelås med vingmutter och separata fästen på huset och luckan. Båda sidorna granskades i närbild i Godot 4.8 RC 2, och signalprovet passerade. Gångjärnsöronen har rundade ändar och fasade kanter med samma plastmaterial som respektive hus eller lucka. Närbilder i Godot visar hur öronen möter plasten och omsluter tappen. Signalprovet och kollisionsprovet passerade. Öglelåsets fäste och mothåll har fasade profiler och samma plastmaterial som signalhuset respektive luckan. Jag granskade dem i närbild i Godot 4.8 RC 2 efter att signalprovet passerat. [Datablad för gångjärn och öglelås](https://www.mccain-inc.com/hubfs/Collateral/Cut%20Sheets/Signals/Traffic%20Signals/Traffic%20Signal%20Housing.pdf#page=2). [Produktbild med öppen servicelucka](https://www.mccain-inc.com/hubfs/Collateral/Cut%20Sheets/Signals/Traffic%20Signals/Traffic%20Signal%20Housing.pdf#page=1).

Signalhus och luckor har nu en fin struktur som varierar färg och glans i den formgjutna plasten. Kornigheten tonas ned när den blir mindre än en bildpunkt. Närbild och köravstånd granskades i Godot 4.8 RC 2, och hela signalprovet passerade. [Produktfoto av signalhus i mörk polykarbonat](https://www.fortrantraffic.com/products/polycarbonate-traffic-signal).

Vägsignalens mittsektion har en bakre anslutningslucka bredvid bärskenan, med fasad kant, mörk packning och två fästskruvar. Luckans placering granskades från baksidan i Godot 4.8 RC 2 och signalprovet passerade. Detaljbetyget höjs till 100/100. Helhetsbetyget avrundas till 98/100 eftersom silhuett, proportioner och material bedöms separat. [Produktblad med anslutningslucka och packning](https://www.ledochled.se/produkter/trafiksignal/PRO_200_hus/Datablad_TP200x3D.pdf#page=1).

Vägsignalens tre sektioner mäter 250 × 750 mm tillsammans, med linser på 200 mm. Fordonssignalens gröna ljusöppning börjar 2,30 m över körbanan. Signalprovet mäter höjden vid vanliga korsningar och spårvägskorsningar. Det kontrollerar även husens mått och passning mot bärskenan. [Installationsritning](https://www.ledochled.se/produkter/trafiksignal/PRO_200_hus/Datablad_TP200x3D.pdf#page=1). [Transportstyrelsens föreskrifter om trafiksignaler](https://www.transportstyrelsen.se/sv/om-oss/dina-rattigheter-lagar-och-regler/forfattningssamling/ts-foreskrifter-i-nummerordning/2014/?RuleNumber=2014%3A30&RulePrefix=TSFS).

Fram- och baksidan granskades i Godot 4.8 RC 2. Signalprovet verifierade de nya husens passning på fyra stolpar och körde igenom de sex signalstegen för övergångsställena. Utryckningstestet passerade. Det fullständiga signalprovet passerade efter att bärgningens avlämningsskylt flyttades från kanten av Sjömackens förgård till gräsremsan.

En sammanhängande bärskena förbinder de tre signalhusen med stolpen. Två delade klämmor sitter runt stolpen med genomgående bultar, brickor och sexkantsfästen. Beslagen granskades snett bakifrån i Godot. Signalprovet kontrollerar att alla tre hus möter skenan och att båda klämmorna har två halvor och fyra sexkantsfästen. [Produktbilder av signalhus och montage](https://www.ledochled.se/produkter/trafiksignal/PRO_200_hus/).

Varje ljusfält har en rund 200 mm-lins, en mörk fästring och ett visir med modellerad godstjocklek. Visiret är längre upptill och kortare nedtill. Signalprovet mäter linserna i båda riktningarna och kontrollerar att tänd och släckt optik har samma dimension. [Referensmått och bilder av visiren](https://www.ledochled.se/produkter/trafiksignal/PRO_200_hus/Datablad_TP200x3D.pdf#page=1).

Signalstolparna är 114 mm i diameter och står i markanpassade betongfundament med metallkrage. Fundamentet är en separat del i scenen och står kvar när en stolpe körs ner. Stolpens profil och fundamentet granskades i närbild. Signalprovet mäter profilen och kontrollerar att stolpen möter marken och har ett fundament. [Referens för profil och fundament](https://www.uppsala.se/contentassets/83cee89e27fa406281979f7a8f50c347/8.-upphandling-utbyggnad-tullgarnsbron-vastra-sidan.pdf#page=93).

## Gångsignal vid övergångsställe

| Modell | Nu | Delbetyg |
| --- | ---: | --- |
| Gångsignal med två ljusfält | 99/100 | Silhuett 99/100, proportioner 98/100, material 98/100, exteriöra detaljer 99/100, funktion 100/100 |

Två separata signalhus i mörk polykarbonat har rundade hörn, runda ljusöppningar på 200 mm och separata fästringar. Den gröna ljusöppningens underkant sitter 2,30 m över gångbanan. Stolpen når upp bakom båda modulerna. Framsidan, baksidan och båda signalbilderna granskades i närbild. Den röda signalen granskades även från andra sidan gatan. Signalprovet i Godot 4.8 RC 2 kontrollerade måtten vid vanliga övergångsställen och vid spårvägen samt att gång- och vägtrafiken får rätt signal. [Produktbilder för gångsignal med 200 mm öppningar](https://www.ledochled.se/produkter/trafiksignal/PRO_200_hus/Datablad_TP200x2GFS.pdf#page=1). [Transportstyrelsens föreskrifter, kapitel 5](https://www.transportstyrelsen.se/sv/om-oss/dina-rattigheter-lagar-och-regler/forfattningssamling/ts-foreskrifter-i-nummerordning/2014/?RuleNumber=2014%3A30&RulePrefix=TSFS).

Två fasade stålbeslag med sexkantsfästen håller signalhusen på avstånd från stolpen. Jag granskade infästningarna bakifrån i Godot. Signalprovet kontrollerar att båda beslagen möter stolpen och respektive signalhus. [Montageritning för gångsignal med övre och nedre fästen](https://www.ledochled.se/produkter/trafiksignal/PRO_200_hus/Datablad_TP200x2GFS.pdf#page=1).

Runda gummitätningar ligger mellan linsernas fästringar och husen. Linsytorna har ett fint punktmönster som tonas ned med avstånd så att symbolerna förblir tydliga. Båda signalbilderna granskades i närbild. Rött granskades även från andra sidan gatan. Signalprovet i Godot 4.8 RC 2 passerade. [Produktbilder för gångsignalens LED-optik](https://www.aemo.com.au/-/media/files/electricity/nem/retail_and_metering/load_tables/2025/sapn-traffic-signals-changes/aldridge-traffic-systems---traffic-signals-and-hardware.pdf#page=8).

Gångsignalens stolpe är rund, 90 mm i diameter i spelmodellen, med borstad aluminiumyta och fasat topplock. På sidan med övergångsbelysning löper röret i ett stycke upp till armaturen och möter en rund montagekrage. Båda typerna granskades i närbild. Signalprovet kontrollerade stolpens profil, lock och beslag. Kollisionsprovet passerade. [Stockholms stads tekniska handbok om signalstolpar](https://tillstand.stockholm/globalassets/foretag-och-organisationer/tillstand-och-regler/tillstand-regler-och-tillsyn/mark--och-gatuarbeten/teknisk-handbok-for-byggande-drift-och-underhall-pa-offentlig-mark/teknisk-handbok-del-6/del-6-trafiksignaler.pdf#page=13). [Typritning för rund aluminiumstolpe](https://tillstand.stockholm/globalassets/foretag-och-organisationer/tillstand-och-regler/tillstand-regler-och-tillsyn/mark--och-gatuarbeten/teknisk-handbok-for-byggande-drift-och-underhall-pa-offentlig-mark/teknisk-handbok-del-6/typritning-ts6142-aluminiumstolpe-stubbe.pdf#page=1).

## Armatur vid övergångsställe

| Modell | Nu | Delbetyg |
| --- | ---: | --- |
| Övergångsbelysning med LED-optik | 99/100 | Silhuett 98/100, proportioner 99/100, material 99/100, exteriöra detaljer 99/100, funktion 100/100 |

Den rundade aluminiumkåpan har en infälld grafitgrå platta med åtta separata linser. Kåpan och undersidan granskades i Godot. Signalprovet i Godot 4.8 RC 2 kontrollerade linsmontaget, ljusets riktning mot zebran och växlingen mellan dag och natt. En rund stolptoppadapter med två sexkantsskruvar ansluter kåpan till montagekragen bakom linsfältet. Signalprovet kontrollerar att adaptern möter både kåpan och kragen och lämnar linsfältet fritt. Ljusbilden använder spelets riktade ljuskälla. [Schréders montageritning](https://uk.schreder.com/sites/default/files/2024-08/AMPERA_EVO_ProductSheet_EN.pdf#page=11). [Tupex armatur för övergångsställen](https://tupex.se/wp-content/uploads/file_collection/led_belysn%C4%B1ng_22_v2.pdf#page=148). [Fagerhults övergångsoptik](https://www.fagerhult.com/sv/kunskapscenter/LED/optik-utomhus/optik-for-overgangsstallen/).

Kåpan har ett separat gjutet lock, en försänkt packning längs skarven och två metallås. Skarven och låsen granskades i sidovy i Godot. Låsen är modellerade i stängt läge. [Schréders produktblad för den tvådelade kåpan](https://www.schreder.com/sites/default/files/2023-11/AMPERA_ProductSheet_EN_0.pdf#page=2).

Kåpa och lock har matt, finkornig pulverlack. Skarven har en separat matt gummiyta och sidolåsen har borstad metall. Ytorna granskades i dagsljus i Godot. [Materialspecifikation för Schréder AMPERA EVO](https://www.schreder.com/en/products/ampera-evo).

Kåpan mäter 200 × 650 mm i Godot, i linje med bredden och kroppslängden i måttritningen. Linsfältet har smalnats av och linserna ligger längre isär i längdled. Spelmodellen använder en egen stolptoppadapter. [Tupex måttritning för LVLEDOS AS](https://tupex.se/wp-content/uploads/file_collection/led_belysn%C4%B1ng_22_v2.pdf#page=148).

## Stadsbuss 74

| Modell | Nu | Delbetyg |
| --- | ---: | --- |
| Stadsbuss 74 | 100/100 | Form 25/25, konstruktion 25/25, material 20/20, detaljer 20/20, spelanpassning 10/10 |

Karossens proportioner, det obrutna fönsterbandet och de tre dörrpartierna ligger nära referenstypen. Den främre stötfångaren svänger nu in mot karossens hörn. Den röda frontpanelen har en jämnare välvning mellan vindrutan och stötfångaren. Takkåpan har en lägre välvd mitt och sluttande ändar. Bakpanelen och den bakre stötfångaren viker mjukt in mot sidorna kring baklyktorna. Form får 25/25. Dörrar, trösklar, ramp, sätesfästen och stolpar bildar en genomarbetad konstruktion. Övre fönsterlisten löper i ett stycke genom takets fyra hörn och täcker anslutningarna ovanför rutorna och dörrarna. Konstruktion får 25/25.

Röd lack, fönsterreflexer, textilklädsel och halkskyddsgolv är tydligt skilda. Kupén har nu grå väggpaneler innanför karossplåten, med ytstruktur och mörka fönsterlister. Instrumentpanelens övre del har en matt, finkornig yta. Instrumenthuset och fotutrymmets beklädnad har mörkare polymer med egen ytstruktur. Innertaket har matt laminat och mittgången har halkskydd med synliga korn. Material får 20/20. Yttre belysning, luckor, skyltar och kupéns handräcken är detaljerade. Rattstången har två spakar med egna infästningar, räfflade grepp och diskreta markeringar. Detaljer får 20/20.

Spelanpassning får 10/10 efter kontroll av bussrutten, passagerarna, förarvyn, dörrarna och återupptagning av sparad rutt. Kupén har även en markerad plats för rullstol eller barnvagn med ett vadderat ryggstöd, räcke och golvsymbol. Fordonsprovet kontrollerar att säten, stolsunderreden, stolpar och hjulhus lämnar en uppställningsyta på 66 × 130 cm fri på körbar och parkerad buss.

Den historiska exteriörbedömningen på 81/100 använde fyra andra delbetyg. Helhetsbetyget ovan bygger på den aktuella spelmodellen och samma fem delbetyg som används för övriga fordon i dokumentet. [Exteriör och förarplats](https://www.bahnbus.at/technischedaten/Technische%20Daten%20_%20NICHT%20HOCHLADEN/Scania_Citywide_LF_range_tcm114-413299.pdf#page=2) · [Kupé och paneler](https://wikibus.blob.core.windows.net/sources2037/Scania%20PRESS%20info-%20Scania%20Citywide%20LF%20and%20LE.pdf#page=3) · [Planritning med yta för rullstol eller barnvagn](https://wikibus.blob.core.windows.net/sources2782/Scania%20Citywide%20LF.pdf#page=2).

Strålkastarhusen har avsmalnande ytterhörn och fasade kanter som följer frontens rundning. Alla fyra projektorer granskades rakt och snett framifrån i Godot 4.8 RC 2. [Front och optik i tillverkarens pressmaterial](https://wikibus.blob.core.windows.net/sources2037/Scania%20PRESS%20info-%20Scania%20Citywide%20LF%20and%20LE.pdf#page=2).

Den främre stötfångaren löper från dragögleluckan ut till båda karosshörnen i ett sammanhängande nät. De två reflexerna sitter i de rundade hörnpartierna. Ruttestet kontrollerar att dragögleluckan möter det synliga nätets yta på spelarbussen, depåbussen och trafikbussen. [Reservdelsbilder på stötfångarhörnen](https://autoline.info/-/sale/bumpers/bus/Scania/Citywide--22050915153646542200).

Den lackerade frontpanelen har en obruten övre profil under vindrutan och rundade ytterkanter som viker in mot karosssidorna. Närbilder rakt och snett framifrån i Godot visar hur panelen möter stötfångare, strålkastarhus och vindrutans nederkant. Ruttestet kontrollerar att serviceluckans fyra fogar följer panelens yta på spelarbussen, depåbussen och trafikbussen. [Frontstudie i OmniBusRevue](https://www.omnibusrevue.de/mediathek/scania-citywide-lf-2554097).

Takkåpans högsta punkt sänktes cirka åtta centimeter. Framänden har en lång sluttning och bakänden en kortare rundning. De två serviceluckorna och de fyra sidogallren passades in mot den nya ytan. Formen granskades snett uppifrån och från gatan i Godot. Ruttestet kontrollerar att sidogallren och serviceluckornas tätningar möter kåpan på alla tre bussvarianter. [Takutrustning på referensbussen](https://transport-logistika.cz/testy/testy-autobusu/scania-citywide-lf-cng-ciste-tise-a-pohodlne/).

Den lackerade bakpanelen formar rundade hörn kring bakljusen. En separat grafitgrå stötfångare följer konturen och bär reflexerna. Granskat rakt och snett bakifrån i Godot. Ruttestet kontrollerar passningen för båda lykthusen och båda reflexerna på spelarbussen, depåbussen och trafikbussen. [Reservdelskatalog för bakpanel och stötfångarhörn](https://www.evz-online.dk/catalogs).

Takkåpans fyra galler har öppningar i karossnätet, tre vinklade lameller per galler och mörka kanaler med bakstycken cirka nio centimeter innanför ytterkanten. Närbilder från sidan och snett uppifrån i Godot visar djupet mellan lamellerna. Ruttestet kontrollerar att kåpan är öppen bakom varje galler, att kanten runt öppningen finns kvar och att kanalens bakstycke är indraget. [Takutrustning på referensbussen](https://transport-logistika.cz/testy/testy-autobusu/scania-citywide-lf-cng-ciste-tise-a-pohodlne/) · [Detaljreferens för takmonterat ventilationsaggregat](https://www.americanstandardair.com/content/dam/tki/pdf/SLR-Series.pdf#page=2).

Knappsatsen har ett rundat hölje, mörkare infälld yta och synliga infästningar. Displayens ram har en separat matt ytbehandling. Förarvyn och panelen snett från mittgången granskades i Godot. Ruttestet kontrollerar att alla tre bussvarianter har separata material för instrumenthuset och instrumentpanelens överdel. [Tillverkarens foto av förarplatsen](https://wikibus.blob.core.windows.net/sources2037/Scania%20PRESS%20info-%20Scania%20Citywide%20LF%20and%20LE.pdf#page=3).

Spakarna sitter på den fasta rattstången så att ratten kan vridas mellan dem. Förarplatsen granskades från sätet och snett från mittgången. Ruttestet kontrollerar att spakarna står kvar och håller minst 45 mm avstånd till rattens plan vid styrning åt båda håll med Axel och Alma. Spakarna är modellerade reglage. [Tillverkarens cockpitbild och beskrivning av rattstångens två spakar](https://wikibus.blob.core.windows.net/sources2037/Scania%20PRESS%20info-%20Scania%20Citywide%20LF%20and%20LE.pdf#page=3).

Den övre fönsterlisten har en rundad profil som går runt framruta, sidorutor och bakruta. Närbilder vid framdörren och snett uppifrån i Godot visar hur listen möter takets röda kant. Ruttestet verifierar listen längs sidorna och genom alla fyra hörn på spelarbussen, depåbussen och trafikbussen. [Tillverkarens sidovyer med sammanhängande fönsterband](https://www.scania.com/content/dam/www/market/ch/products/buses-and-coaches/pdfs/citywide-lf/Scania-Citywide-LF-DE.pdf#page=4).

Kupéns matta innertak har en ljus mitt, mörkare sidopaneler och synliga panelskarvar. Mittgångens ton skiljer sig från det omgivande golvet och halkskyddet har samma kornstruktur på båda ytorna. Takarmaturernas ljus når ner till golvet. Materialen granskades i dagsljus och nattläge i Godot. Ruttestet verifierade tak- och golvmaterial på bussvarianterna och att de tre armaturerna följer dygnscykeln. [Tillverkarens foto av salongen](https://wikibus.blob.core.windows.net/sources2037/Scania%20PRESS%20info-%20Scania%20Citywide%20LF%20and%20LE.pdf#page=3).

## Akutläkarbil Volva HT-9

| Modell | Nu | Delbetyg |
| --- | ---: | --- |
| Akutläkarbil Volva HT-9 | 100/100 | Form 25/25, konstruktion 25/25, material 20/20, detaljer 20/20, spelanpassning 10/10 |

Rattkrans, nav, instrumentpanel och stolsklädsel har nu separata ytor med varierad struktur och glans. Materialbetyget höjs till 20 av 20. Formade paneler sluter nu öppningen under instrumentpanelen och övergår i mörka fotutrymmesinsatser. Förarvyn och frigången mot ratten verifierades i Godot. Formbetyget höjs till 25 av 25. [Materialgranskning och referens](model-reviews/volva-ht9-moving-steering.md#ytor-i-förarens-närfält).

Rattkrans, ekrar, nav och knappar följer styrningen runt rattens lutande axel. Fordonsprovet kontrollerar att både Axel och Alma når rattkransen utan att korsa händerna. Källmodellen och den återimporterade spelexporten passerade Blender 5.3:s modellkontroll utan fel. Spelanpassningen höjs till 10 av 10. [Granskning av den rörliga ratten](model-reviews/volva-ht9-moving-steering.md).

Den körbara akutläkarbilen har förarvy med fri sikt över huven och hastighetsvisning genom rattkransen. Kameran utgår från en gemensam punkt i förarsätet för Axel och Alma. Fordonsprovet verifierade båda profilerna och växling tillbaka till utvändig kamera. En hastighetsprojektion ovanför ratten kompletterar instrumentet vid stora styrutslag.

Mittskärmen på bilen vid sjukhuset visar nu en egen kartbild med vatten, gatunät och markerad färdväg. Bilden ligger innanför skärmens befintliga ram och de tre symbolerna kräver ingen översättning. Skärmen är en statisk del av kupén. Den granskades på plats i Godot 4.8 RC 2 och sjukhusöverlämningen passerade. [Senaste helhetsbedömningen](model-reviews/volva-ht9-mirrors-20261207.md) · [Referens för den verkliga bilens stående mittskärm](https://ldgsvccassets.blob.core.windows.net/pdfs/19w46/XC90_TWINENGINE_OwnersManual_MY20_en-US_TP30887/XC90_TWINENGINE_OwnersManual_MY20_en-US_TP30887.pdf#page=118).


Förardisplayen har ett eget viloläge med nollvisning, hastighetsskala och en medicinsk symbol. Skärmens mittpunkt höjdes 87 mm för att siffran och skalan ska synas ovanför rattnavet. Läget är statiskt eftersom bilen står parkerad. Skärmen granskades från förarplatsen i Godot och sjukhusöverlämningen passerade. Detaljer höjs från 19 till 20 av 20. [Referens för digitala förarinstrument](https://cdn.dealereprocess.org/cdn/servicemanuals/volvo/2020-xc90.pdf#page=90).

De fyra ventilationsutblåsen sitter djupare i instrumentpanelen. Mittutblåsen flyttades in 23 mm och de yttre 10 mm. Metallramens sidokanter är 4 mm tjocka och justerflikarna är mindre. Första kontrollen hittade nära överlappande ytor vid gallrens öppningar. En justering av öppningarna tog bort överlappen. Konstruktion höjs från 23 till 24 av 25. [Referens för vertikala utblås och justerflikar](https://ldgsvccassets.blob.core.windows.net/pdfs/19w46/XC90Hybrid_QuickGuide_MY20_ar-SA_TP30917/XC90Hybrid_QuickGuide_MY20_ar-SA_TP30917.pdf#page=34).

Källan innehåller 529 nätdelar. Spelexporten innehåller 73 nätdelar, 36 material och 181 862 trianglar. Blender 5.3 kontrollerade källan och återimporterad GLB utan fel. Källans 24 varningar gäller oanvända materialplatser och dolda kontaktytor. Exportens 132 varningar gäller delade exporthörn, staplade UV-ytor på otexturerade material och dolda kontaktytor. De accepteras för den här exporten. Material- och trådvyer granskades i Blender. Mittpanelen och de yttre utblåsen granskades i Godot 4.8 RC 2, och sjukhusöverlämningen passerade.

Kupéns dekorlister, utblåsramar, dörrhandtag och mittkonsol använder nu ett eget satinerat aluminiummaterial. Reglagens och fälgarnas material kan därför justeras oberoende. Rattens ekrar har en separat mattare grafitfinish. Kupén jämfördes i samma kameravinklar i Godot. Material höjs från 18 till 19 av 20. [Referens för metallinläggen i kupén](https://images.jazelc.com/uploads/galpinvolvo/2020-Volvo-XC90-Brochure.pdf#page=25).

Blender 5.3 kontrollerade källan och återimporterad GLB utan fel. Källans 24 varningar gäller oanvända materialplatser och dolda kontaktytor. De 136 exportvarningarna gäller 75 delade normal- och UV-sömmar, 41 staplade UV-ytor på otexturerade material och 20 dolda kontaktytor. Exporten har 75 nätdelar, 38 material och 181 862 trianglar. De två materialgrupperna tillkommer utan fler trianglar. Material- och trådvyer granskades och sjukhusöverlämningen passerade.

Rattens tre ekrar har formade profiler med fasade kanter. De två sidoekrarna har fyra modellerade tumknappar. Rattens lutning behölls och provvyn visar hastighetsskalan ovanför navet. Knapparna är statiska interiördetaljer. Form höjs från 23 till 24 av 25. [Referens för treekrad ratt med reglage](https://nd-mediagallery2-public-production.s3.amazonaws.com/81eef0f2405ec145db1e0e1665d99d1f/volvo_xc90_my20_edition_7.pdf#page=4).

Källan innehåller 533 nätdelar. Spelexporten har 75 nätdelar, 38 material och 183 062 trianglar. Blender 5.3 kontrollerade källan och återimporterad GLB utan fel. Källans 24 varningar gäller oanvända materialplatser och dolda kontaktytor. Exportens 136 varningar gäller delade exporthörn, staplade UV-ytor på otexturerade material och dolda kontaktytor. Ratten granskades från förarplatsen i Godot 4.8 RC 2, och sjukhusöverlämningen passerade.

Förardisplayens rundade kåpa och skärmglas ingår nu i den exporterade instrumentbrädan. Den tidigare extra kåpan som spelet lade ovanpå modellen har tagits bort. Skärmbilden ligger kvar på samma höjd ovanför rattnavet. Förarvyn och passformen från passagerarsidan granskades i Godot. Konstruktion höjs från 24 till 25 av 25. [Referens för instrumenthusets placering](https://ldgsvccassets.blob.core.windows.net/pdfs/19w46/XC90_TWINENGINE_OwnersManual_MY20_en-US_TP30887/XC90_TWINENGINE_OwnersManual_MY20_en-US_TP30887.pdf#page=84).

Källan innehåller 533 nätdelar. Spelexporten har 75 nätdelar, 38 material och 183 062 trianglar. Blender 5.3 kontrollerade källan och återimporterad GLB utan fel. Källans 24 varningar gäller oanvända materialplatser och dolda kontaktytor. Exportens 136 varningar gäller delade exporthörn, staplade UV-ytor på otexturerade material och dolda kontaktytor. Material- och trådvyer granskades i Blender. Sjukhusöverlämningen passerade i Godot 4.8 RC 2.

## Släckbil 711

| Modell | Nu | Delbetyg |
| --- | ---: | --- |
| Släckbil 711 | 100/100 | Form 25/25, konstruktion 25/25, ytor 20/20, detaljer 20/20, spelvy och funktion 10/10 |

Aktuell spelmodell granskad från sidan, snett framifrån, snett bakifrån och från förarplatsen i Godot 4.8 RC 2. Den äldre exteriörbedömningen i arbetslistan använder andra delbetyg och ligger kvar som historisk observation. Den importerade modellens längd är 7,48 m inklusive främre och bakre utskjutande delar. Den är kortare än det dokumenterade referensfordonet DEN530 på 8,10 m. Båda har dubbelhytt, två axlar och jalusier. Fasaden på spelbilens front behöver djupare lampoptik och en tydligare övergång mellan nedre grill och stötfångare. Sidornas jalusier har synliga profiler men släta och likartade material. Förarvyn har en fungerande och läsbar hastighetsmätare. Instrumenthuset och mittpanelen har enklare former än i referensen. [Referensfordonet DEN530](https://www.netauktion.se/auktion/produkt/brandbil-scania-p380-2008-den530) · [Samtida svenska släckbilar med samma chassifamilj](https://utryckningsfordon.se/wopre/wp-content/uploads/2013/02/2009_1.pdf#page=9).

Godot-proven verifierade förarvyn, utfart och återgång genom brandstationens mittport samt den främre jalusins öppning, utrustning och arbetsbelysning. Betyget gäller släckbilen och lämnar stegbilen öppen för en egen bedömning.

Fyra familjer av fasta smådetaljer har sammanförts i Blenderexporten. Geometri, material och silhuett är bevarade; en fristående närbild i Godot gick från 836 till 712 ritanrop medan luck-, ljus- och förarproven passerade. Stadens bildfrekvens har inte visats öka av ändringen. [Mätning och visuell granskning](test-reviews/fire-engine-static-grouping-20261213.md) · [Referens för påbyggnad och stege](https://stpi.it.volvo.com/STPIFiles/Volvo/FactSheet/B-BULK%2CB-CONM%2CB-CONP%2CB-CONT%2CB-FIRE%2CB-FLAT%2CB-HH%2CB-HOOKL%2CB-REFUS%2CB-SKIPL%2CB-SPECB%2CB-SUGAR%2CB-SWAP%2CB-TANK%2CB-TIMBR%2CB-TIPP%2CB-VANB%2CB-VANBC%2CB-VEHITR%2CB-WOODC_Eng_07_333484275.pdf#page=6).

Jalusierna har nu riktad borststruktur i aluminiumytan och ett separat mörkare material på bakjalusiernas lamellkanter. Reflexmönster, beslag och öppningsrörelse har kvar sin funktion. Ytor höjs från 16 till 17 av 20 efter granskning av sido- och bakvyn. [Referens för aluminiumjalusier och förarens utrustningsfack](https://www.empl.at/fileadmin/user_upload/Website/PDF_Downloads/FW/Kommunalfahrzeuge_Deutschland/LF-HLF.pdf#page=17).

Huvudstrålkastarnas fyra reflektorer har nu försänkta, stegade skålar bakom de befintliga projektorerna och ytterglasen. Närbilden i Godot visar separata optiska ytor även i dagsljus. Körprovet vid brandstationen och provet av helljusblinkningen passerade. Konstruktion höjs från 22 till 23 av 25. Stötfångarens materialövergångar återstår. [Reservdelsbilder av strålkastarnas optiska delar](https://ayfar.com/wp-content/uploads/2024/02/03-Agir-Ticari-Araclar-2023-2024-Katalog.pdf#page=12).

De nedre dimljusen har nu klart glas över två optiska insatser per sida. Reflektorerna och optikens mittenytor är modellerade separat bakom glaset och granskade i närbild. Detaljer höjs från 17 till 18 av 20. [Reservdelsbilder av de rektangulära dimljusen](https://orpgermany.com/wp-content/uploads/2025/03/SCANIA.pdf#page=209).

Det främre underkörningsskyddet har en sammanhängande balk med fasade kanter och bakåtsvepta ändar. Fästena är fortsatt separata från den lackerade balken. Formen och anslutningen mot stötfångaren granskades i närbild i Godot. Brandstations- och utryckningstrafikproven passerade. Form höjs från 22 till 23 av 25. [Referens för stötfångarens hörn och frontpanel](https://airsprings.com/download/pdf/j4/J4-Catalogue-2025-digital-web.pdf#page=95).

Instrumenthuset har separata hastighets- och varvtalsmätare, varvtalsmarkeringar i grönt och rött samt en infälld rad kontrollampor. Varvtalsvisaren följer en uppskattning av dieselmotorns varvtal utifrån fart, gaspådrag och simulerade växlingar. Förarvyn och båda visarna kontrollerades i Godot. Detaljer höjs från 18 till 19 av 20. [Referens för instrumentklustret från 2008](https://autoline-ge.com/en/-/sale/dashboards/truck/Scania/P-Series-01-05---25091118085918954700).

Mittpanelen har två ventilationsutblås med separata lameller och ställflikar. Under uppdragsskärmen sitter en vinklad panel med tre klimatvred och fem vippbrytare. De nya reglagen är modellerade interiördetaljer. Uppdragsskärmen är läsbar från förarplatsen i Godot. Brandstationsprovet och utrustningsluckans prov passerade. Konstruktion höjs från 23 till 24 av 25. [Teknisk ritning av instrumentpanel och ventilationsutblås](https://til.scania.com/idcplg?IdcService=GET_FILE&Rendition=web&RevisionSelectionMethod=LatestReleased&dDocName=DIS_0000020_01#page=1).

De bakre kombinationslyktornas tre räfflade fält har egna avskiljande tätningar. Varje lykthus har två synliga fästskruvar med spår. Lyktorna granskades i närbild i Godot och bromsljusets material verifierades i både broms- och viloläge. Detaljer höjs från 19 till 20 av 20. [Reservdelsbilder av kombinationslyktor](https://orpgermany.com/wp-content/uploads/2025/03/SCANIA.pdf#page=213).

I den körda släckbilen anpassas belysningen i hastighetsskalan, de röda visarna och uppdragsskärmen efter spelets dagsljus. Varvtalsskalans färger har fast ljusstyrka. Förarvyn jämfördes i natt- och dagsläge. Brandstationsprovet växlar från dag till natt och tillbaka och kontrollerar alla tre belysta material. Spelvy och funktion höjs från 9 till 10 av 10. [Referens för bakgrundsbelysning i instrumentklustret för årsmodell 2008 och framåt](https://cvelectronics.co.uk/product/scania-icl2-instrument-dash-cluster-repair/).

De bakre fotstegens öppna galler har en matt, lätt melerad zinkyta. Den gula trappnosen har upphöjda grepp och används även på släckbilen i trafiken. Fotstegen granskades i närbild. Brandstationsprovet, utrustningsluckans prov och utryckningstrafikprovet passerade. Ytor höjs från 17 till 18 av 20. [Ritning av galvaniserat gallerdurksteg med halkskyddad trappnos](https://assets.mcnichols.com/content/dam/mcnichols/cad-drawings/640431T6.pdf#page=1).

Dubbelhyttens golv har en matt gummibeläggning med avfasade hörn och fyra separata fotmattor med upphöjda räfflor. Den lackerade dörrtröskeln syns fortfarande. Golvet granskades från förarplatsen och proven för brandstationen och utrustningsluckan passerade. Ytor höjs från 18 till 19 av 20. [Katalogbilder av gjutna gummimattor](https://www.scania.com/content/dam/www/market/uk/about-us/brochures/parts-and-accessories/scania_vehicle_accessories_catalogue_2021%28en%29.pdf#page=50).

Hyttens fyra stolar har golvförankrade skenor, separata underreden och synliga fästbultar. Framstolarna har handtag för skenornas spärr. Dynorna är tunnare på undersidan för att ge skenorna plats vid befintlig sitthöjd. Handtagen är visuella detaljer. Infästningarna granskades i Godot och brandstationsprovet kontrollerade Axel och Alma vid förarplatsen. Konstruktion höjs från 24 till 25 av 25. [Sprängskiss över stolsbas och glidskena](https://www.truckspares365.co.uk/hub/wp-content/uploads/2022/08/Removing-fixtures-and-fittings.pdf#page=1).

Dubbelhyttens fyra dörrar har formade, mörka innerpaneler med armstöd och grepphandtag. Panelerna följer dörrarnas form under sidorutorna. De granskades från förarplatsen i Godot. Brandstationsprovet och provet av utrustningsluckan passerade. Ytor höjs från 19 till 20 av 20. [Reservdelsbilder av den invändiga dörrbeklädnaden](https://autoline.info/-/sale/doors/truck-tractor/Scania--26090309553062180100).

Före förlängningen mätte brandstationsprovet spelbilens längd till 7,476 m. En provvolym på 8,10 m med befintlig bredd och höjd samt längdtillägget bakom hytten har cirka 67 cm sidomarginal, 110 cm fri höjd och 12 cm till närmaste bakre hinder vid rak in- och utkörning genom mittporten. Mätningen avser fasta stationsobjekt. [Referensfordonets registrerade längd](https://www.netauktion.se/auktion/produkt/brandbil-scania-p380-2008-den530).

Spelmodellen är nu 8,10 m lång. Av de 624 mm som lagts till bakom hytten ligger 345 mm framför bakaxeln och 279 mm bakom den. Den nya hjulbasen mäter 4,865 m i Godot. Bakaxeln flyttades med hjulhusen och däcken har kvar sin runda profil. Garageprovet mäter den faktiska karossen och bekräftar 67 cm sidomarginal, 110 cm fri höjd och 12 cm till närmaste bakre hinder vid rak in- och utkörning. Form höjs från 23 till 24 av 25. [Referensfordonets registrerade karossmått](https://www.netauktion.se/auktion/produkt/brandbil-scania-p380-2008-den530).

Påbyggnaden breddades från 2,523 till 2,550 m mätt över utrustningsskåpens handtag. Hytten, backspeglarna och hjulens spårvidd behöll sina mått. Spelets totala bredd med speglar är 2,903 m. Karossproportionerna granskades i spelvyn och brandstationsprovet verifierar längd, bredd, hjulbas och portens marginaler. Form höjs från 24 till 25 av 25. [Referensfordonets registrerade karossbredd](https://www.netauktion.se/auktion/produkt/brandbil-scania-p380-2008-den530) · [Jämförelse med en 2,50 m bred släckbil med P380-hytt](https://www.rosenbauer.com/en/news/deliveries/at-hlf-20-waltrop-fire-department~d-8362).


## Kranbil med arbetskorg

| Modell | Nu | Delbetyg |
| --- | ---: | --- |
| Kranbil med arbetskorg, exteriör | 100/100 | Form 25/25, utformning 25/25, ytor 20/20, närbild 20/20, spelvy 10/10 |
| Kranbil med arbetskorg, interiör | 100/100 | Form 25/25, utformning 25/25, ytor 20/20, närbild 20/20, spelvy 10/10 |

Spelvyer i Godot 4.8 RC 2 visar chassit med infälld arm och arbetslägen vid gatlyktan, trädet och kafétaket. Stödbenen rör sig i två steg. Armen har synlig cylinder och teleskopsektion och korgen har galler, halkskydd och en kontrollbox. Växlingen mellan körning och arbete går att spela genom telefonen.

Hyttens kantiga pressningar, de platta luckorna och de enkla materialövergångarna ger svagare detaljåtergivning än förebilden. Armens fasta arbetsbanor har granskats. Trafiken vid de utfällda stödbenen har provats. Armen och korgen går fria från stadsbussens profil i bortre körfältet på Stationsallén. Spelets bussmodell anger bredden och höjden för en sammanhängande kontrollvolym längs körfältet. Godot 4.8 RC 2 körde 16 steg upp och 16 steg ner vid varje uppdrag. Kontrollen täcker stadsbussen i bortre körfältet. Båda förarnas rattgrepp, golvkontakt och takfrigång har verifierats. Modellen är byggd med spelets befintliga byggdelar för arbetsfordon. [Bildreferens för bil, bom och korg](https://www.kuhn.at/de/ladetechnik/krane/p-180-bk_p_4654).

[Spelbild med infälld arm](screenshots/model-survey/kranbil-korlage.jpg) · [Spelbild vid kafétaket](screenshots/model-survey/kranbil-arbetslage.jpg).

Kranarmens lyftcylinder fick en fast cylinderkropp, en synlig kolvstång, gaveltätning, ledtappar, fästöron och två hydraulslangar med metallanslutningar. I Godot 4.8 RC 2 höll cylinderkroppen samma längd under alla tre uppdrag. Provet kontrollerade att stången nådde båda sina infästningar vid 16 steg vardera på upp- och nedväg. Slangarna följer cylindern och har fast modellerad form. Närbilderna höjer utformning en poäng och närbild två poäng. [Infälld arm](screenshots/model-survey/kranbil-hydraulik-infalld.jpg) · [Höjd arm](screenshots/model-survey/kranbil-hydraulik-lyft.jpg) · [Arbetsplattformens leder i tillverkarens broschyr](https://www.sbepl.in/wp-content/uploads/2025/02/KP-P200AR.pdf#page=18) · [Reservdelsritning för slangdragning](https://kmt.lt/wp-content/uploads/2024/12/KRANU-ATSARGINES-DETALES-PK-16001-100138759.pdf#page=33).

Kranbilen centreras i en verifierad arbetsposition innan stödbenen går ut. Armen lyfts och dras in före svängen, och korgen stannar längre från gatlyktans armatur. Två stopp flyttades längre ut från trottoaren så att lastbilen går fri från stolpen vid korsningen. Godot 4.8 RC 2 körde alla tre uppdragen från ett snett stopp och provade ett blockerat läge. En extra kontroll samplade armens och korgens meshgränser i 101 lägen på varje arbetsbana mot närliggande byggnadsgränser, stolpdelar och registrerade trädstammar. Kontrollen avser fasta objekt och de tre förvalda arbetspositionerna.

Stödbenens fyra arbetsytor räknas nu med när kranbilen placerar sig, när vägtrafiken bedömer körutrymme och när gående bedömer om de kan passera. Områdena hålls fria från lyftstart tills stödbenen är infällda. I Godot 4.8 RC 2 körde en trafikbil mot det yttre stödet, stannade före arbetsytan och fortsatte efter infällningen.


Hyttens tak, stötfångare och lampinfattningar fick rundade kanter. Fronten har separata grillribbor och strålkastarreflektorer. Torkarna ligger i viloläge, baklamporna har separata färgfält och skåpsluckorna har infällda handtag. Spelbilden visar hytten före ombyggnaden av vindruteramen och hjulhusen. [Exteriör i spelet](screenshots/model-survey/kranbil-exterior.jpg) · [Atego S-hytt och dimensionsritningar](https://www.mercedes-benz-trucks.com/int/en/trucks/atego-construction.html) · [Kranbil byggd på Atego-chassi](https://vertikal.net/en/news/story/20733/p210-bk-for-energy-provider).

Kupén fick formad instrumentpanel, separata instrumentringar, fungerande hastighetsvisare, ventilationsspjäll, radio, klimatreglage, dörrsidor och pedaler. Förarvyn använder figurens ögonposition och kan växlas med C. Provet körde från den ordinarie fordonsväljaren, kontrollerade hastighetsvisaren vid 0 och 60 km/h, testade Axel och Almas rattgrepp och takfrigång och körde alla tre uppdragen. De invändiga övergångarna runt dörrar och fönster behöver fortsatt bearbetning. [Förarvy i spelet](screenshots/model-survey/kranbil-forarvy.jpg) · [Referens för stolar, reglage och panel](https://www.mercedes-benz-trucks.com/int/en/trucks/atego-distribution.html).


Instrumenthuset har nu skalor för 0–120 km/h och 0–3 000 varv/min samt en digital fartvisning mellan mätarna. Varvtalsvisaren reagerar på gaspådrag och förenklade växlingar. Godot 4.8 RC 2 kontrollerade analoga visaren och den digitala farten vid stillastående och 60 km/h, visad fart vid backning och varvtalsrespons vid gaspådrag. Skärmbilden från förarplatsen bekräftar att båda skalorna och digitalvisningen syns ovanför ratten. [Förarvy i spelet](screenshots/model-survey/kranbil-forarvy.jpg) · [Reservdelsbilder av instrumentpanelen](https://www.schmidt-trucks.com/en/parts/44486727/mercedes-benz--a-967-446-48-21-instrumentenpaneel-mercedes-atego-euro-6.pdf#page=1) · [Instruktionsbok med skalor](https://www.fahrschule-oliverhuth.de/intern/Atego.pdf#page=36).

Instrumentpanelens form följer vindrutan och rundas av mot kupén. Den har en matt ytstruktur, ett par mittventiler med separata spjäll och ett handskfack med nedsänkt lås. Panelen granskades från kupén och reglagen provades i Godot 4.8 RC 2. Formbetyget höjs från 23 till 24 av 25. Mittkonsolens form fortsätter nu in under panelen, med infattning runt klimatreglagen och en liten fördjupning längst ned. Förarvyn, speglarna, instrumenten och alla tre uppdragen provades efter ändringen. Beklädnaden under handskfacket sluter nu den öppna skarven med en formad undersida som går in bakom handskfacket och mittkonsolen. Kupén granskades i närbild och kontrollerades i förarvyn. Formbetyget höjs till 25 av 25 och interiören når 100/100 enligt spelets modellbedömning. [Reservdelskatalog för handskfack och panel](https://ugr.com.tr/UgrMercedes.pdf#page=385). [Kupéfoto i Atego-broschyren](https://xr793.com/wp-content/uploads/2022/12/2013-Mercedes-Benz-Atego-Construction-UK.pdf#page=8).


Båda sätena har nu vävd klädsel, sidostöd, rundade nackstöd på stänger, glidskenor, veckade fjädringsbälgar och bälteslås. Den nya nedre bakväggen täcker öppningen mellan golv och bakstycke. Den invändiga panelen har en separat textilyta. Godot-provet jämför dynornas höjd med den tidigare sittytan, kontrollerar nackstödens frigång och provar handgrepp och golvkontakt för Axel och Alma. Stolsreglagen och bälteslåsen är modellerade detaljer. [Närbild av sätena](screenshots/model-survey/kranbil-saten.jpg) · [Klädsel och olika typer av fjädrande säten i Atego](https://www.mercedes-benz-trucks-koblenz.de/content/dam/retail/global/Mercedes-Benz-Trucks-Genuine-Accessories-Atego-Axor-de.pdf.coredownload.pdf#page=41) · [Förarstol som reservdel](https://smoods.online/marktplatz/teil/955586?baujahr=2018&hersteller=5084).


Framhjulen fick profilerade skärmar med formad ytterkant. Fotstegen framför hjulen har två nivåer, halkribbor och en separat övergång mot dörrtröskeln. Provet använde spelmodellens två styrspindlar och däckens mesh vid 23 styrvinklar från −33 till +33 grader. Vid de provade vinklarna var avståndet större än 25 mm mot skärmens innerkant och större än 20 mm mot fotsteget. Närbilden från det steget dokumenterar de raka nederkanterna som senare formades runt hjulhusen. [Närbild i spelet](screenshots/model-survey/kranbil-hjulhus-fotsteg.jpg) · [Reservdelskatalog för hjulbågar och fotsteg](https://www.scania.com/content/dam/www/market/uk/about-us/brochures/vrs/vrs-all-makes-truck-body-panels.pdf#page=30) · [Hjulbågarnas olika profiler](https://kutlutruck.com/wp-content/uploads/2023/10/truck-body-part.pdf#page=14).


Urtagen i dörrarnas nedre karossplåtar följer hjulbågarna. Kupégolvet är smalare intill hjulen och de invändiga hjulhusen täcker utrymmet mellan golv och kaross. Golvhöjden vid pedalerna och förarens position behölls. Vid 23 styrvinklar per sida provades dörrplåtarnas, golvets och de invändiga hjulhusens trianglar mot en däckcylinder utökad med 10 mm i både radiell och axiell riktning. [Nya urtag i spelet](screenshots/model-survey/kranbil-hjulhus-urtag.jpg) · [Reservdelsritningar för skärmar och anslutande plåtar](https://kutlutruck.com/wp-content/uploads/2023/10/truck-body-part.pdf#page=14).


Vindruta och sidorutor delar hörnpunkter i vindrutestolparna. Stolparna har en rundad lackerad utsida och en separat invändig klädsel. Tätningar, fönsterlister, vindrutans nedre anslutning och takets främre kant sluter an till glasramen. Torkarbladen följer vindrutans lutning och innertaket har en vävd yta. Modellen använder egen geometri och egna mått. Reservdelsbilderna gav förebilder för stolpens profil och separata tätningsdelar. Provet kontrollerar att rutornas hörn ligger inne i stolparna och att sidorutan möter vindrutan vid samma punkter. Dörrarnas invändiga detaljer och spegelhusen granskades i nästa omgång. [Förarvy med den nya vindruteramen](screenshots/model-survey/kranbil-vindruteram-interior.jpg) · [Hytten utifrån](screenshots/model-survey/kranbil-vindruteram-exterior.jpg) · [Reservdelskatalog för A-stolpar](https://ugr.com.tr/UgrMercedes.pdf#page=357) · [Vindruta och tätningsram](https://sd95d2cbd361a0b8d.jimcontent.com/download/version/1576658032/module/15550171322/name/Mercedes%20Atego%20Axor%20Actros%20Spare%20Parts%20Catalogue.pdf#page=304).


Båda dörrarna har handtagsinfattning utvändigt och invändig klädsel med armstöd, fönsterreglage, dörrficka, öppningsspak och högtalargaller. Dörrklädselns nederkant följer det invändiga hjulhuset och ingår i provet av frigång vid fullt styrutslag. Spegelarmarna bär två separata hus per sida med gummilister och blanka glasytor, inspirerade av lastbilens huvud- och vidvinkelspeglar. De blanka ytorna använder scenens miljöreflexer. Dörrarnas reglage är statisk geometri. Speglarna fick levande återgivning i nästa omgång. [Dörrpanel i spelet](screenshots/model-survey/kranbil-dorrpanel.jpg) · [Spegelhus i spelet](screenshots/model-survey/kranbil-speglar.jpg) · [Reservdelsbilder för dörr och tvådelad spegel](https://www.covind.it/download/DoorSystem.pdf#page=150).


Hjulhusens invändiga täckplåtar går nu fram över övergången där golvet smalnar av. Provstrålar i Godot träffade täckplåtarna på tre ställen vid öppningen på båda sidor. Golvet har en separat gummiyta och två formade mattor med dräneringsribbor. Mattornas yta ligger 2 mm över golvet. Provet kontrollerade även förarnas golvkontakt, hjulfrigången vid 23 styrvinklar per sida och alla tre uppdragen. [Kupégolvet i spelet](screenshots/model-survey/kranbil-kupégolv.jpg) · [Referensfoto av fotbrunn, golvmatta och pedaler](https://www.sug.de/fileadmin/user_upload/Bilder/Service/Mercedes-Benz/LKW/Trucktechnik/Preiskatalog_2026_Internetseite.pdf#page=91).


Nedre karossen har en rundad, tredelad stötfångare med indraget luftintag, separata lameller, integrerade nedre lampor och formade hörn mot fotstegen. Sidokjolarna har egna fästen och lämnar öppet kring fram- och bakaxeln och kring stödbenen. Bakpartiet har ett profilerat underkörningsskydd, servicesteg med halkribbor, reflexer och ett modellerat uttag med skyddslock. Provet kontrollerade framdäckens frigång vid 23 styrvinklar per sida, att sidokjolarna håller avstånd till stödbenens monteringszon och att alla tre kranuppdrag och trafikstoppet fungerar. De nedre lampornas glas är modellerade. [Nedre karossen framifrån](screenshots/model-survey/kranbil-nedre-kaross-fram.jpg) · [Nedre karossen bakifrån](screenshots/model-survey/kranbil-nedre-kaross-bak.jpg) · [Reservdelsbilder för frontens delade stötfångare](https://www.j4uk.co.uk/pdf/2020-J4_Catalogue-digital.pdf#page=55) · [Kranbilens chassi och stödben](https://de.cdn-website.com/cb6b15612b8949cea0f7657680ca2147/files/uploaded/Datenblatt_LKW%20B%C3%BChne_Palfinger%20P210BK.pdf#page=4).

Kranbilens fyra insteg har upphöjda ribbor i borstad metall. Mellan ribborna syns den mörkare infällningen, och ytterkanten har en rundad nos. Modellen granskades i närbild. Godot 4.8 RC 2 körde hjulens frigångsprov vid 23 styrvinklar per sida och alla tre arbetsuppdragen. [Reservdelskatalog med foton av perforerade insteg](https://cdn.autos.com.pl/upload/producer/files/65522ebf69306_OTP-Truck-Body-Parts-Catalogue-2023.pdf#page=70).

Stötfångarens mörka anslutningar till instegen har modellerats om med avsmalnande tvärsnitt, fall mot steget och en matt ytstruktur. Godot 4.8 RC 2 provade frigången mot däcken vid 23 styrvinklar per sida. [Reservdelsbilder för stötfångare, hjulhus och insteg](https://www.amalcaburio.com.br/Uploads/ImageBankItem/75977479-ce0b-47ab-8727-d763756e49bf.pdf#page=38).

De nedre frontlamporna har nu transparent glas över två optiska insatser per sida, metallreflektorer och en mörk tätning. Tillsammans med dörrplåtarnas lack och instegens metall höjer den visuella granskningen delbetyget för ytor från 18 till 19 av 20. Huvudstrålkastarna har nu klara kåpor över två optiska insatser per sida, metallreflektorer och separata räfflade blinkersinsatser. Ljuskäglorna utgår från de modellerade kåporna och spelprovet kontrollerar att blinkersfunktionen använder de modellerade glasen. Närbilden verifierar materialövergångarna och provet i mörker visade att båda strålkastarna tänds. Ytorna höjs till 20 av 20 och exteriören når 100/100 enligt projektets modellbedömning. [Reservdelsbilder av lampglas, reflektor och hölje](https://file.autodoc.ru/catalog/katalog_depo.pdf#page=25).

De nedre dörrplåtarna har en pressning som tonar ut mot plåtens kanter. Lacken har en lätt ytstruktur och pressningen ligger ovanför hjulhusets urtag. Dörrhandtagens infästningar följer nu den nya plåtytan. Närbild och provet med 23 styrvinklar per sida användes för att kontrollera formen och frigången. [Reservdelsfoto av hyttdörren](https://kutlutruck.com/wp-content/uploads/2023/10/truck-body-part.pdf#page=55).


Båda huvudspeglarna visar den levande spelvärlden från förarens position. Spegelplanet styr den reflekterade kamerans position och utsnitt. Bilderna uppdateras högst 15 gånger i sekunden när spegeln är i bild och stängs av utanför förarvyn. Det grafiska provet i Godot 4.8 RC 2 med OpenGL flyttade ett objekt och kontrollerade att båda kamerabilderna ändrades. Vidvinkelglasen fick levande återgivning i nästa omgång. [Vänster spegel i förarvyn](screenshots/model-survey/kranbil-spegelsikt-vanster.jpg) · [Höger spegel i förarvyn](screenshots/model-survey/kranbil-spegelsikt-hoger.jpg) · [Godots dokumentation om SubViewport](https://docs.godotengine.org/en/latest/classes/class_subviewport.html) · [Godots dokumentation om Camera3D](https://docs.godotengine.org/en/latest/classes/class_camera3d.html).


Båda vidvinkelspeglarna visar ett bredare, lägre utsnitt av samma levande kamerabild som huvudspegeln på respektive sida. Vidvinkelutsnittet täcker en 65 procent större horisontellt utsnitt i kamerans projektionsplan. Det grafiska provet kontrollerade att rörliga objekt ändrade bilden i alla fyra glas och att renderingen stängdes av utanför förarvyn. [Vänster spegelpar](screenshots/model-survey/kranbil-vidvinkel-vanster.jpg) · [Höger spegelpar](screenshots/model-survey/kranbil-vidvinkel-hoger.jpg) · [Förebild för nedre vidvinkelspegel](https://stpi.it.volvo.com/STPIFiles/Volvo/FactSheet/MIRCFCPS_Eng_05_338533580.pdf#page=2).


### Foord Sandcat — early Swedish police development study, 2026-12-11

Provisional review: silhouette 12/20, exterior assemblies 12/20, interior 6/20,
materials/detail 8/20, game integration 3/20: **41/100**. This records the actual
unfinished state, not the project's quality target. Four pivots and localized
markings pass isolated Godot checks, but the model is not city-selectable yet.
[References, verification and open findings](model-reviews/a40-sandcat-20261211.md#sandcat-study-built-and-inspected-2026-12-11).


Sandcat follow-up, 2026-12-11: exterior silhouette now follows the period envelope
and tire size, with a working city selection and corrected wheel inclination.
Provisional score: silhouette 14/20, exterior 12/20, interior 8/20, materials 9/20,
integration 10/20 = **53/100**. Driver arms, instrument detail, auxiliary beams,
clearance sweeps and exact armored-interior evidence remain open. See the latest
[review](model-reviews/a40-sandcat-20261211.md#playable-candidate-and-corrected-steering-wheel-inclination-2026-12-11).


Sandcat driver/lamp follow-up, 2026-12-11: silhouette 14/20, exterior 12/20,
interior 11/20, materials 9/20, integration 12/20 = **58/100** (provisional).
Actual rim-center alignment, uncrossed grip, both avatars' floor contact, four
high-beam lenses and independent engine playback are now verified. Exact interior
references, complete instruments, full steering-clearance/gate-route review and
further exterior refinement remain open.

## Traffic cyclists and café courier

[Six daylight views and axis estimates](model-reviews/commuter-rider-20261227.md) put the shared rider at a provisional **65/100**. Both commuters now twist with the pedal stroke. The [clothing and grip review](model-reviews/commuter-rider-20261227.md#grip-contact-and-clothing) shows distinct jerseys and helmets in daylight, darkness and the rain setting. The riders still share a face and build. Reassess after reducing the shoulder fold and the [measured 1.40–2.99 mm peak finger penetration](model-reviews/commuter-rider-20261227.md#finger-joint-adjustments) into the rubber.

## Granne i manuell rullstol

[Quickie Nitrum hos Millercare](https://www.millercare.co.uk/products/quickie-nitrum-rigid-active-wheelchair) gav bildstöd för den låga ryggen, den öppna ramen, drivringarna och de små länkhjulen. Spelets turkosa stol har egna proportioner med 62 cm bakhjul, separat fotplatta och 20 ekrar per bakhjul. Mannen använder spelets ansikte, jacka och skor. Armbågarna böjs mot handen som följer drivringen under påskjutet och lyfts under återföringen. De två sidorna följer var sitt hjul när stolen vänder.

Godot-provet i tests/wheelchair.gd granskar hjulvinklar efter en sekund och följer färden på trottoaren mellan x = −42 och −18 vid z = −54,025. Med --capture sparas två närbilder för granskning av sittställningen. [Quickies tillbehörskatalog, sidan 33](https://www.sofamed.com/documents/quickie/brochure-options-et-accessoires-argon-2.pdf#page=33) gav bildstöd för gaffel och axel. Varje framhjul följer sin egen styrtapp med 26 mm eftersläpning, valt för spelets modell. Provet kontrollerar att hjulens centrum ligger 78 mm över stolens markplan och att gafflarna rätar upp sig efter vändning.

[Sidovy av Quickie Nitrum](https://www.aidealautonomie.net/mobilite/19912-fauteuil-roulant-actif-leger-quickie-nitrum-4050063059398.html) användes som kompletterande referens. Ekrar och drivringar har metallmaterial utan självlysning. Rulljudet följer båda drivhjulen, även när de roterar åt olika håll.

## Regnpölar på körbanan

[Foto hos KQED](https://www.kqed.org/news/11350519/how-does-rain-create-more-potholes) som inspiration för vattnets kontakt med däcket. Egen shader med ojämn strandlinje och regnringar. Kontrollerad i spelet på våt asfalt. Ljudet återskapas med tools/make_puddle_splash.py och NumPy.
