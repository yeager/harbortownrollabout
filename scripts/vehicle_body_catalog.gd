extends RefCounted

const ROOT := "res://vehicle_bodies"
const SPECIAL := ["lotten_fit", "combine", "helicopter", "medical", "museum_mustang", "museum_spitfire", "museum_transport", "museum_twin", "museum_triplane",
	"museum_chin_fighter", "museum_camo_jet", "museum_silver_jet", "museum_twin_tail", "museum_tall_tail"]
const DISPLAYS := {
	"racer": "Racing sports car",
	"scarlet": "Classic sports car",
	"circuit": "Sports sedan",
	"boxvan": "Box truck",
	"hauler": "Cargo truck",
	"worktruck": "Tipper truck",
	"logs": "Timber truck",
	"antique": "Classic truck",
	"telescopic": "Telescopic handler",
	"lift": "Warehouse forklift",
	"compactlift": "Warehouse forklift",
	"electric": "Electric hatchback",
	"mobilecrane": "Mobile crane",
	"dozer": "Bulldozer",
	"dumper": "Articulated dumper",
	"loader": "Wheel loader",
	"digger": "Tracked excavator",
	"crawler": "Tracked excavator",
	"shovel": "Tracked excavator",
	"tanker": "Military tanker",
	"school": "School bus",
	"patrolboat": "Police boat",
	"bike": "Sport motorcycle",
	"longnose": "Long-nose truck",
	"launch": "Patrol launch",
	"tracks": "Tracked carrier",
	"armour": "Infantry fighting vehicle",
	"ferry": "Lotten",
	"camper": "Camper van",
	"caravan": "Caravan",
	"classicblue": "Classic sports car",
	"veteran": "Classic saloon",
	"cabover": "Tractor unit",
	"blackcab": "Tractor unit",
}
const BODIES := {
	61: ["response"],
	0: ["medkl"], 2: ["fire", "redg9", "redx9"], 3: ["x5", "touring"],
	6: ["e30", "yellow"], 8: ["orange", "turboj"], 9: ["graphite", "pearl"], 12: ["patrol", "x5"], 13: ["wing", "bluewing", "citrine"],
	15: ["roadster"], 17: ["monsterst"], 18: ["farmcab"], 21: ["gtpy", "rtea"], 27: ["rallyec"],
	7: ["car1w", "silverm"], 19: ["classs"], 81: ["muscleb", "muscleh", "blower", "closedhood", "stripes"], 82: ["truck2"],
	24: ["refusev"], 26: ["crew", "midsize"], 51: ["sleeper"], 53: ["vanp", "vang"],
	30: ["wagon"], 36: ["fireiq"], 39: ["tridem"], 45: ["sun"], 69: ["hatch"], 72: ["slate", "executive"], 73: ["trail"], 76: ["cart"], 84: ["red"], 85: ["steel"],
}


static func preview(id: int, key: String) -> String:
	return key + ("-patrol.png" if id == 12 and key == "x5" else ".png")


static func files() -> PackedStringArray:
	var entries := {}
	for key in DISPLAYS:
		entries[ROOT.path_join("display_" + key + ".glb")] = true
	for key in SPECIAL:
		entries[ROOT.path_join(key + ".glb")] = true
	for id in BODIES:
		for key in BODIES[id]:
			entries[ROOT.path_join(key + ".glb")] = true
			entries[ROOT.path_join(preview(id, key))] = true
	return PackedStringArray(entries.keys())


static func directory() -> String:
	if OS.has_feature("editor"):
		if OS.has_environment("HARBORTOWN_VEHICLE_BODIES"):
			return OS.get_environment("HARBORTOWN_VEHICLE_BODIES")
		# Standalone scenarios and asset tools opt in to replacements explicitly.
		var args := OS.get_cmdline_args()
		if "--script" in args or "-s" in args:
			return ""
	return ROOT
