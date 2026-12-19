extends SceneTree

func _initialize() -> void:
	create_timer(75).timeout.connect(func(): quit(1))
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.BUS)
	await game._start_game()
	game.set_process(false)
	game.free_drive = false
	var voice = game.transit_voice
	for lang in ["sv", "en", "de", "fr", "es", "nb", "fi"]:
		TranslationServer.set_locale(lang)
		for leg in game.BUS_STOPS.size():
			game.bus_leg = leg
			game._update_bus_board()
			var stop: int = game.BUS_STOPS[leg]
			assert(game.next_bus_stop_board.text == tr("Next stop: %s") % tr(game.BUS_STOP_NAMES[stop]))
			game.ambulance.position = game._mission_destination() + Vector3.RIGHT * 45.0
			game.speed = 2.0
			game.bus_door_time = 1.0
			game._update_transit_voice()
			assert(not voice.playing)
			game.bus_door_time = 0.0
			game.bus_departure_pending = true
			game._update_transit_voice()
			assert(not voice.playing)
			game.bus_departure_pending = false
			game.bus_stop_request.show()
			game._update_transit_voice()
			assert(not voice.playing)
			game.bus_stop_request.hide()
			game._update_transit_voice()
			assert(voice.playing)
			var sequence = voice.stream
			assert(sequence.get_list_stream(0).resource_path.ends_with(lang + "_tram_next.ogg"))
			var expected := "%s_bus_stop_%d.ogg" % [lang, stop]
			if stop == 4: expected = "sv_tram_stop_0.ogg"
			if stop == 5: expected = "sv_bus_stop_5.ogg"
			assert(sequence.get_list_stream(1).resource_path.ends_with(expected))
			game._update_transit_voice()
			assert(voice.stream == sequence)
			await process_frame
	game.walker.show()
	game._update_transit_voice()
	assert(not voice.playing)
	game.walker.hide()
	game.free_drive = true
	game._update_transit_voice()
	assert(not voice.playing)
	print("Bus 74 passed six stops in seven languages, door, bell, exit and free drive checks")
	game._finish_quit(false)
