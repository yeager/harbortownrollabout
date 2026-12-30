extends RefCounted
## Public vehicle descriptions are independent of stable asset/save identities.

const ROAD_NAMES := ["Ambulance", "Police car", "Fire engine", "Luxury SUV", "Taxi", "Recovery truck", "Sports sedan", "Classic estate", "Classic fastback", "Electric sedan", "City bus", "Snowmobile", "Police SUV", "Track coupe", "Ice cream van", "Small convertible", "Moped", "Monster truck", "A-tractor", "Classic cruiser", "Wheel loader", "Farm tractor", "Food truck", "Ride-on mower", "Garbage truck", "Shopping trike", "Pickup truck", "Rally coupe", "Compact MPV", "Classic saloon", "Family estate", "Tipper truck", "Bulldozer", "Gullwing coupe", "Asphalt paver", "Concrete mixer", "Ladder truck", "Road milling machine", "Road marking truck", "Vacuum truck", "Snow blower", "Timber truck", "Concrete pump truck", "Street sweeper", "Vintage car", "Supercar", "Classic sports car", "Off-road vehicle", "Grand tourer", "Motorhome", "All-terrain vehicle", "Long-nose truck", "Motorhome with caravan", "Camper van", "Electric pickup", "Heavy recovery truck", "Racing sports car", "Luxury saloon", "Bucket truck", "Hooklift truck", "Police motorcycle", "Emergency doctor SUV", "Armoured police vehicle", "Three-axle hooklift truck", "Articulated dumper", "Cruiser motorcycle", "City hatchback", "Mini hatchback", "Hybrid hatchback", "Family hatchback", "Compact estate", "Large estate", "Family sedan", "Compact crossover", "Compact SUV", "Passenger van", "Golf cart", "Tuk-tuk", "Performance 4x4", "Motocross bike", "Trail buggy", "Muscle coupe", "Classic pickup", "Trail SUV", "V12 grand tourer", "Stainless coupe"]
const EXTRA_NAMES := ["Tracked excavator", "Tram", "Motorboat"]
const CATEGORIES := {
	"Emergency vehicles": [
		"Armoured police vehicle",
		"Ambulance",
		"Police car",
		"Police SUV",
		"Police motorcycle",
		"Fire engine",
		"Ladder truck",
		"Emergency doctor SUV"
	],
	"Work vehicles": [
		"Garbage truck",
		"Ice cream van",
		"Food truck",
		"Pickup truck",
		"Road marking truck",
		"Vacuum truck",
		"Street sweeper",
		"Bucket truck"
	],
	"Specialist machines": [],
	"Construction": [
		"Farm tractor",
		"Wheel loader",
		"Tracked excavator",
		"Ride-on mower",
		"Articulated dumper",
		"Bulldozer",
		"Asphalt paver",
		"Concrete mixer",
		"Road milling machine",
		"Snow blower"
	],
	"Work trucks": [
		"Heavy recovery truck",
		"Recovery truck",
		"Tipper truck",
		"Timber truck",
		"Concrete pump truck",
		"Long-nose truck",
		"Hooklift truck",
		"Three-axle hooklift truck"
	],
	"Classic cars": [
		"Classic estate",
		"Classic fastback",
		"Muscle coupe",
		"Classic pickup",
		"Classic cruiser",
		"Classic saloon",
		"Vintage car",
		"Classic sports car"
	],
	"Everyday cars": [
		"Electric sedan",
		"A-tractor",
		"Compact MPV",
		"Family estate",
		"City hatchback",
		"Mini hatchback",
		"Hybrid hatchback",
		"Family hatchback",
		"Compact estate",
		"Large estate",
		"Family sedan"
	],
	"Sports and luxury": [
		"Racing sports car",
		"Luxury saloon",
		"Sports sedan",
		"Track coupe",
		"Small convertible",
		"Rally coupe",
		"Stainless coupe",
		"Gullwing coupe",
		"Supercar",
		"V12 grand tourer",
		"Grand tourer"
	],
	"SUVs and vans": [
		"Luxury SUV",
		"Off-road vehicle",
		"Performance 4x4",
		"Trail SUV",
		"Electric pickup",
		"Compact crossover",
		"Compact SUV",
		"Passenger van"
	],
	"Passenger transport": [
		"City bus",
		"Tram",
		"Taxi",
		"Tuk-tuk"
	],
	"Leisure vehicles": [
		"Cruiser motorcycle",
		"Golf cart",
		"Monster truck",
		"Motocross bike",
		"Trail buggy",
		"Moped",
		"Snowmobile",
		"Shopping trike",
		"Motorboat",
		"Camper van",
		"Motorhome",
		"All-terrain vehicle",
		"Motorhome with caravan"
	]
}

# Legacy display strings are read only to migrate existing favourites and receipts.
const LEGACY_TO_GENERIC := {
	"BWM Y5 N70i": "Luxury SUV",
	"BWM M3 E33": "Sports sedan",
	"Volva 241": "Classic estate",
	"Saav 97": "Classic fastback",
	"Teslo Model Z": "Electric sedan",
	"Volva HT-6 police SUV": "Police SUV",
	"Porsje GT5RS": "Track coupe",
	"Mino Kuper S": "Small convertible",
	"Pusch Dakotta": "Moped",
	"Volva L91 wheel loader": "Wheel loader",
	"Norrsjö Shoppa": "Shopping trike",
	"DAM pickup": "Pickup truck",
	"Audo Sport Kvattro": "Rally coupe",
	"Fait Multum": "Compact MPV",
	"Vovlo 434": "Classic saloon",
	"Voksmark Passaro": "Family estate",
	"Merseda SLS": "Gullwing coupe",
	"Foord Modell T": "Vintage car",
	"Lamborgini Aventaro": "Supercar",
	"Porsje 911 Turbå ’86": "Classic sports car",
	"Willis Jip": "Off-road vehicle",
	"Bentli Continentale GT": "Grand tourer",
	"Adrio Matrex 670 SL": "Motorhome",
	"Viarello Huntsman 350 Pro 4×4": "All-terrain vehicle",
	"Peterbild 379": "Long-nose truck",
	"Adrio Matrex with Airstrim Globetour": "Motorhome with caravan",
	"Chevray G-20 Midnight Canyon": "Camper van",
	"Teslo Sybertrak": "Electric pickup",
	"Volva Bargo 840 heavy recovery": "Heavy recovery truck",
	"Porsje 917": "Racing sports car",
	"Merseda Maybar S 680": "Luxury saloon",
	"Volva Flakväx 460": "Hooklift truck",
	"Emergency doctor": "Emergency doctor SUV",
	"Foord Sandcat": "Armoured police vehicle",
	"Volva Flakväx 6×2": "Three-axle hooklift truck",
	"Volva AX40": "Articulated dumper",
	"Harly Dundersson": "Cruiser motorcycle",
	"Fait Pinna": "City hatchback",
	"Renaud Tindra": "Mini hatchback",
	"Toya Ylva": "Hybrid hatchback",
	"Voksmark Glimt": "Family hatchback",
	"Pejo 38 Tour": "Compact estate",
	"Skova Otta": "Large estate",
	"Volva Säl": "Family sedan",
	"Nissla Juni": "Compact crossover",
	"Dassa Dunge": "Compact SUV",
	"Citron Brygga": "Passenger van",
	"Volva HT-16 tracked excavator": "Tracked excavator",
	"Claars Trionn 530": "Combine harvester",
	"Monster Truck": "Monster truck",
	"Lundberg 4260 sweeper": "Compact sweeper",
	"Lundberg 4260 plough": "Compact snowplough",
	"Lundberg 6260 loader": "Bucket loader",
	"Lundberg 6260 washer": "Road washer",
	"Lundberg 8260 mower": "Reach mower",
	"Douglas DC-3": "Vintage passenger plane",
	"Viggen": "Canard jet fighter",
	"Draken": "Delta-wing jet fighter",
	"P-51 Mustang": "Long-range propeller fighter",
	"Mosquito": "Twin-engine propeller plane",
	"P-47 Thunderbolt": "Radial-engine fighter",
	"Hawker Hurricane": "Classic propeller fighter",
	"Spitfire": "Elliptical-wing fighter",
	"Hawker Tempest": "Low-wing propeller fighter",
	"SK 60": "Jet trainer"
}

static func canonical_name(value: Variant) -> String:
	if not value is String:
		return ""
	return String(LEGACY_TO_GENERIC.get(value, value))

static func favorites(value: Variant) -> PackedStringArray:
	var result := PackedStringArray()
	if not value is PackedStringArray:
		return result
	for old_name in value:
		var name := canonical_name(old_name)
		if not name.is_empty() and not result.has(name):
			result.append(name)
	return result
