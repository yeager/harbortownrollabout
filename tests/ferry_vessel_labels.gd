extends SceneTree
## Verify proper vessel identities without renaming saved quests or audio keys.
const WALK_HINT := "Walk around %s. Use the open gate to board or step ashore."
const LEGACY_RETURN := "Bring the umbrella to the passenger in the yellow jacket at Lotten’s landing."

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	assert(game.ferry.find_children("Antifouling stripe*", "MeshInstance3D", true, false).is_empty())
	for pattern in ["Chined displacement hull", "Shelter roof", "Lotten lower saloon side", "Wheelhouse coaming", "Boarding door"]:
		var panel := game.ferry.find_child(pattern, true, false) as MeshInstance3D
		assert(panel != null, pattern)
		var paint := panel.get_active_material(0) as StandardMaterial3D
		assert(paint and paint.albedo_color.is_equal_approx(Color.WHITE), pattern)
		assert(not paint.detail_enabled and not paint.albedo_texture, pattern)
	assert(game._ferry_vessel_name() == "Lotten", "Legacy assets retain the Lotten identity")
	game.ferry.set_meta("vessel_name", "Unknown")
	assert(game._ferry_vessel_name() == "Lotten", "Unknown identities use the legacy fallback")
	assert(game.UMBRELLA_RETURN == LEGACY_RETURN)
	assert(game.phone.FOOT_RECEIPTS[6] == LEGACY_RETURN)
	assert(game.phone.restore_receipt_key(LEGACY_RETURN) == LEGACY_RETURN)
	# The label contract covers either sister identity on the existing test hull.
	# Physical Lisen geometry requires separate asset acceptance.
	for vessel in ["Lotten", "Lisen"]:
		game.ferry.set_meta("vessel_name", vessel)
		assert(game._ferry_vessel_name() == vessel)
		for locale in ["en", "sv", "de", "es", "fi", "fr", "nb"]:
			TranslationServer.set_locale(locale)
			await process_frame
			for key in ["Board %s · F", "%s in %d s", "On board %s", WALK_HINT]:
				assert(locale == "en" or TranslationServer.translate(key) != key, "Missing vessel translation: " + locale + " / " + key)
			game.ferry_walk.reset(game)
			game.ferry_passenger = false
			game.walker.show()
			game.ambulance.hide()
			game.mode = "playing"
			game.paused = false
			game.wave_time = 1.0
			game.ferry_delay = 0.0
			game._update_moorings(0.0)
			game._update_moorings(.6)
			var south: float = game.FERRY_LANDINGS[0]
			game.walker.position = Vector3(64.9, game._foot_height(64.9, south), south)
			game._update_entry_button()
			assert(not game.seat_button.disabled)
			assert(game.seat_button.atr(game.seat_button.text).begins_with(game.tr("Board %s · F") % vessel))
			game._update_ferry_displays()
			var expected: String = game.tr("%s in %d s") % [vessel, game._ferry_wait_seconds(1)]
			assert(game.ferry_displays[2].text == expected and game.ferry_displays[3].text == expected)
			var north: float = game.FERRY_LANDINGS[1]
			game.walker.position = Vector3(64.9, game._foot_height(64.9, north), north)
			game._update_entry_button()
			assert(game.seat_button.atr(game.seat_button.text) == expected)
			game.walker.position = Vector3(64.9, game._foot_height(64.9, south), south)
			game._change_seat()
			assert(game.ferry_passenger)
			game._refresh_ui()
			assert(game.mission_label.atr(game.mission_label.text) == game.tr("On board %s") % vessel)
			assert(game.driving_hints.text.contains(game.tr(WALK_HINT) % vessel))
			var other := "Lisen" if vessel == "Lotten" else "Lotten"
			game.ferry.set_meta("vessel_name", other)
			game._update_ferry_displays()
			assert(game.ferry_displays[2].text == game.tr("%s in %d s") % [other, game._ferry_wait_seconds(1)], "Identity changes must invalidate same-second captions")
			game.ferry.set_meta("vessel_name", vessel)
			print("FERRY_VESSEL_LABEL_PASS ", vessel, " ", locale)
	game._finish_quit(false)
