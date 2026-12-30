extends SceneTree
const Labels := preload("res://scripts/vehicle_labels.gd")
const Game := preload("res://scripts/main.gd")
func _initialize() -> void:
	assert(Game.VEHICLE_NAMES_ALL.size() == Game.VEHICLE_SCENES_ALL.size())
	assert(Game.VEHICLE_NAMES_ALL.size() == 86)
	# Appended IDs must keep the same resource names and gallery sections.
	var additions := [
		["tuk_tuk", "Passenger transport"],
		["performance_4x4", "SUVs and vans"],
		["motocross", "Leisure vehicles"],
		["trail_buggy", "Leisure vehicles"],
		["muscle_coupe", "Classic cars"],
		["classic_pickup", "Classic cars"],
		["trail_suv", "SUVs and vans"],
		["grand_tourer", "Sports and luxury"],
		["stainless_coupe", "Sports and luxury"],
	]
	for i in additions.size():
		var id := 77 + i
		assert(Game.VEHICLE_SCENES_ALL[id] == "res://vehicles/%s.glb" % additions[i][0])
		assert(Game.VEHICLE_NAMES_ALL[id] in Labels.CATEGORIES[additions[i][1]])
	var seen := {}
	for name in Game.VEHICLE_NAMES_ALL + Game.EXTRA_GALLERY_NAMES:
		assert(not seen.has(name), "Public vehicle descriptions must be unique")
		seen[name] = true
		assert(Labels.canonical_name(name) == name)
	var categorized := {}
	for category in Labels.CATEGORIES:
		assert(Labels.CATEGORIES[category].size() <= 14, "Gallery category must fit in two rows")
		for name in Labels.CATEGORIES[category]:
			assert(seen.has(name), "Category must reference an existing generic vehicle description")
			assert(not categorized.has(name), "Vehicle must appear in only one category")
			categorized[name] = true
	assert(categorized.size() == seen.size(), "Every vehicle must have a gallery category")
	for old_name in Labels.LEGACY_TO_GENERIC:
		var generic: String = Labels.LEGACY_TO_GENERIC[old_name]
		assert(Labels.canonical_name(old_name) == generic)
		assert(Labels.canonical_name(generic) == generic)
		assert(Labels.favorites(PackedStringArray([old_name, generic, old_name])) == PackedStringArray([generic]))
	assert(Labels.favorites(null).is_empty())
	assert(Labels.favorites(PackedStringArray(["", "Unknown future vehicle"])) == PackedStringArray(["Unknown future vehicle"]))
	assert(Game.VEHICLE_NAMES_ALL[12] == "Police SUV")
	assert(Game.VEHICLE_NAMES_ALL[61] == "Emergency doctor SUV")
	for language in ["en", "sv", "de", "es", "fr", "fi", "nb"]:
		TranslationServer.set_locale(language)
		for name in seen:
			if language != "en":
				var catalog := load("res://l10n/%s.po" % language) as Translation
				assert(not catalog.get_message(name).is_empty(), "Missing localized vehicle description: " + language + " / " + name)
	print("GENERIC_VEHICLE_NAMES_PASS: unique names, alias migration, deduplication and stable fleet size")
	quit()
