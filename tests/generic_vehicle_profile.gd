extends SceneTree
## Use the scenario runner: this writes an isolated real settings file.

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	TranslationServer.set_locale("de")
	await process_frame
	assert(game.tr("Road marking truck") == "Fahrbahnmarkierer")
	TranslationServer.set_locale("en")
	var config := ConfigFile.new()
	config.set_value("gallery", "favorites", PackedStringArray([
		"BWM Y5 N70i", "Luxury SUV", "Volva HT-6 police SUV",
		"Volva AX40", "Volva HT-16 tracked excavator"]))
	config.set_value("player", "coins", 73)
	config.set_value("player", "delivery_receipts", PackedStringArray([game.phone.GRAVEL_RECEIPT]))
	config.set_value("player", "delivery_receipt_vehicles", {0: "Volva AX40"})
	config.set_value("player", "gravel_receipt_kg", {0: 1200})
	game.separate_profiles = false
	game._load_player_progress(config, "player")
	assert(game.wallet == 73)
	assert(game.favorites == PackedStringArray([
		"Luxury SUV", "Police SUV", "Articulated dumper", "Tracked excavator"]))
	assert(game.phone.delivery_receipts == PackedStringArray([game.phone.GRAVEL_RECEIPT]))
	assert(game.phone.delivery_receipt_vehicles == {0: "Articulated dumper"})
	assert(game.phone.gravel_receipt_kg == {0: 1200})
	game.gallery_category = "Favorite vehicles"
	game._refresh_ui()
	var visible := PackedStringArray()
	for tile: Button in game.vehicle_selector.get_children():
		if tile.visible:
			visible.append(tile.get_meta("vehicle_name"))
	assert(visible.size() == 4)
	for name in game.favorites:
		assert(visible.has(name), "Migrated favourite must select the same gallery card")
	game._on_vehicle_selected(3)
	game._start_game()
	game._save_checkpoint()
	assert(game.vehicle_index == 3 and game.road_checkpoint.vehicle == 3)
	assert(game.VEHICLE_SCENES_ALL[3] == "res://vehicles/luxury_suv.glb")
	var saved := ConfigFile.new()
	assert(saved.load(game.SETTINGS_PATH) == OK)
	assert(saved.get_value("gallery", "favorites") == game.favorites)
	assert(saved.get_value("player", "delivery_receipt_vehicles") == {0: "Articulated dumper"})
	assert(saved.get_value("player", "coins") == 73)
	game.separate_profiles = true
	config.set_value("axel_progress", "favorites", PackedStringArray(["Volva HT-6 police SUV"]))
	config.set_value("alma_progress", "favorites", PackedStringArray(["Volva AX40"]))
	game._load_player_progress(config, "axel_progress")
	assert(game.favorites == PackedStringArray(["Police SUV"]))
	game._load_player_progress(config, "alma_progress")
	assert(game.favorites == PackedStringArray(["Articulated dumper"]))
	print("GENERIC_VEHICLE_PROFILE_PASS: real load/save, favourites, receipts, coins, stable selection and separate profiles")
	game._finish_quit(false)
