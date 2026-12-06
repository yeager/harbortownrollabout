extends SceneTree

const SWEDISH := {
	"Harbor Town Hospital": "Sjöstadens sjukhus",
	"Ambulance intake": "Ambulansintag",
	"Patient handover": "Patientöverlämning",
	"Police station": "Polisstationen",
	"Bakery & Coffee": "Bageri & Kaffe",
	"Clinic": "Vårdcentralen",
	"Library": "Biblioteket",
	"Aviation museum": "Flygmuseum",
	"HARBOR TOWN SCHOOL": "SJÖSTADSSKOLAN",
	"HARBOR TOWN GARAGE": "SJÖSTADENS BILVERKSTAD",
	"Vehicle depot": "Fordonsdepå",
	"Tyre service": "Däckservice",
	"HARBOR FUEL": "SJÖMACKEN",
}

func _initialize() -> void:
	call_deferred("check_signs")

func check_signs() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	if not check_speed_signs(game):
		quit(1)
		return
	var facade := game.find_child("Hospital illuminated sign", true, false) as MeshInstance3D
	if not facade or facade.position.y < 9.0 or facade.find_children("Red hospital cross*", "MeshInstance3D", false, false).size() != 3:
		printerr("The hospital sign or cross is missing at the roof line")
		quit(1)
		return
	var stockpile_labels: Array[Label3D] = []
	for key in ["Sand", "Gravel"]:
		var label := game.concrete_plant.get_node("Stockpile label "+key) as Label3D
		if not label or not label.is_in_group("fitted_world_signs"):
			printerr("Missing fitted stockpile sign: ", key)
			quit(1)
			return
		stockpile_labels.append(label)
	for locale in ["sv", "de", "es", "fr", "fi", "nb", "en"]:
		TranslationServer.set_locale(locale)
		await process_frame
		if not check_localized_signs(locale, stockpile_labels):
			quit(1)
			return
	print("Building, patient handover and stockpile signs followed all seven locales.")
	game._finish_quit(false)


func check_localized_signs(locale: String, stockpile_labels: Array[Label3D]) -> bool:
	for label in stockpile_labels:
		var displayed := label.atr(label.text)
		var expected: String = "Grus" if locale == "sv" and label.text == "Gravel" else TranslationServer.translate(label.text)
		var width := ThemeDB.fallback_font.get_string_size(displayed, HORIZONTAL_ALIGNMENT_LEFT, -1, label.font_size).x * label.pixel_size
		if displayed != expected or width > float(label.get_meta("available_width")) + .005:
			printerr("Incorrect or overflowing stockpile sign in ", locale, ": ", displayed)
			return false
	var found := {}
	for label: Label3D in get_nodes_in_group("fitted_world_signs"):
		var key := label.text
		if not SWEDISH.has(key):
			continue
		found[key] = true
		var expected: String = SWEDISH[key] if locale == "sv" else TranslationServer.translate(key)
		var rendered := label.atr(key)
		var width := ThemeDB.fallback_font.get_string_size(rendered, HORIZONTAL_ALIGNMENT_LEFT, -1, label.font_size).x * label.pixel_size
		if rendered != expected or width > float(label.get_meta("available_width")) + .005:
			printerr("Incorrect or overflowing sign in ", locale, ": ", key, " / ", rendered)
			return false
	if found.size() != SWEDISH.size():
		printerr("Missing localized building signs: ", found.keys())
		return false
	return true


func check_speed_signs(game: Node) -> bool:
	var plates := game.find_children("Speed sign aluminium back*", "MeshInstance3D", true, false)
	if plates.size() != 7:
		printerr("Expected six street speed signs and the practice sign.")
		return false
	for plate: MeshInstance3D in plates:
		var labels := plate.get_parent().find_children("*", "Label3D", false, false)
		if labels.size() != 1:
			printerr("Speed sign must have exactly one numeral label.")
			return false
		var label: Label3D = labels[0]
		var numerals := label.font as FontVariation
		if not numerals or not is_equal_approx(numerals.variation_embolden, .9) \
				or not is_equal_approx(float(label.get_meta("design_pixel_size", 0.0)), .0112) \
				or label.pixel_size <= .01:
			printerr("Speed sign numerals lost the larger bold style: ", label.text)
			return false
		var width := numerals.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.font_size).x * label.pixel_size
		if not label.text.is_valid_int() or width > .745:
			printerr("Speed sign numerals must fit the sign face: ", label.text)
			return false
	return true
