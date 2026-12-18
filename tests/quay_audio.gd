extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.ambulance.position = Vector3(54, 0, -24)
	game._update_quay_water(1, false)
	var water: AudioStreamPlayer = game.quay_water
	var valid := water.playing and water.bus == &"Traffic and radio"
	var cabin := water.volume_db
	var original: int = game.vehicle_index
	for index in [game.HARLY, game.POLICE_MOTORCYCLE, game.SNOWMOBILE, game.PUCH_DAKOTA,
			game.MOWER, game.PAVER, game.ROAD_MILL, game.WILLIS_JIP, game.HUNTSMAN, game.MINI_CABRIO]:
		game.vehicle_index = index
		game._update_quay_water(1, false)
		assert(is_equal_approx(water.volume_db, cabin + 11.0))
	game.vehicle_index = original
	game.walker.show()
	game.radio_enabled = false
	game._sync_radio()
	game.walker.position = Vector3(54, 0, -24)
	game._process(.016)
	game._update_quay_water(1, false)
	var nearby := water.volume_db
	valid = valid and nearby > cabin and water.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD
	if "--save-preview" in OS.get_cmdline_user_args():
		var capture := AudioEffectCapture.new()
		capture.buffer_length = 5.0
		var slot := AudioServer.get_bus_effect_count(0)
		AudioServer.add_bus_effect(0, capture)
		await create_timer(4.0).timeout
		var frames := capture.get_buffer(capture.get_frames_available())
		valid = valid and not frames.is_empty() and preload("res://tests/audio_preview.gd").save(frames, "user://quay.wav") == OK
		AudioServer.remove_bus_effect(0, slot)
	game.walker.position.x = 45
	game._update_quay_water(1, false)
	print("Water gain on foot ", nearby, " cabin ", cabin, " inland ", water.volume_db)
	valid = valid and water.playing and water.volume_db < nearby
	game.walker.position.x = 30
	game._update_quay_water(1, false)
	valid = valid and not water.playing
	for point in [Vector3(47,0,90), Vector3(88,0,-18)]:
		game.walker.position = point
		game._update_quay_water(1, false)
		valid = valid and water.playing
		game._update_quay_water(1, true)
		valid = valid and not water.playing
	game._update_quay_water(1, false)
	game.tram_mode = 1
	game._update_quay_water(1, false)
	valid = valid and not water.playing
	game.tram_mode = 0
	game._update_quay_water(1, false)
	valid = valid and water.playing
	game.paused = true
	game._process(.016)
	valid = valid and not water.playing
	print("Quay water checks ", valid)
	game._finish_quit(false, int(not valid))
