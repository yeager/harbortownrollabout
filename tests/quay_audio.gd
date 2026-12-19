extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.cockpit_view = true
	game.vehicle_audio.update(game, .3)
	assert(is_equal_approx(game.field_fountain.spray_audio.volume_db, -19.0))
	game.cockpit_view = false
	game.vehicle_audio.update(game, .3)
	assert(is_equal_approx(game.field_fountain.spray_audio.volume_db, -11.0))
	game.cockpit_view = true
	game.ambulance.position = Vector3(54, 0, -24)
	game._update_quay_water(1, false)
	var water: AudioStreamPlayer = game.quay_water
	var valid := water.playing and water.bus == &"Traffic and radio"
	var cabin := water.volume_db
	game.cockpit_view = false
	game._update_quay_water(1, false)
	assert(is_equal_approx(water.volume_db, cabin + 11.0))
	game.cockpit_view = true
	game._update_quay_water(1, false)
	var wind: float = game.weather.wind_load
	game.weather.wind_load = .06
	game._update_quay_water(2, false)
	var calm_db := water.volume_db
	var calm_pitch := water.pitch_scale
	game.weather.wind_load = 1.0
	game._update_quay_water(.05, false)
	assert(water.pitch_scale > calm_pitch and water.pitch_scale < 1.0)
	game._update_quay_water(2, false)
	assert(is_equal_approx(water.volume_db - calm_db, 7.0))
	assert(is_equal_approx(water.pitch_scale, 1.08))
	game.weather.wind_load = wind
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
	game.last_night = 0
	game.weather.intensity.x = 0
	game._update_quay_water(45, false)
	var gull: AudioStreamPlayer3D = game.quay_gull
	assert(gull.playing and gull.stream in game.GULL_CALLS)
	assert(game.CANAL_BOUNDS.has_point(Vector2(gull.position.x, gull.position.z)))
	var call := gull.stream
	assert(game.gull_delay >= 19 and game.gull_delay <= 42)
	var outdoor_db := gull.volume_db
	game.walker.hide()
	game._update_quay_water(.25, false)
	assert(gull.playing and is_equal_approx(gull.volume_db, outdoor_db - 11.0))
	game.walker.show()
	game._update_quay_water(.25, false)
	assert(gull.playing and is_equal_approx(gull.volume_db, outdoor_db))
	game._update_quay_water(10, false)
	assert(gull.stream == call)
	game._update_quay_water(45, false)
	assert(gull.stream != call)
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
	for state in ["night", "rain", "indoors", "tram", "pause"]:
		game.last_night = 1 if state == "night" else 0
		game.weather.intensity.x = .8 if state == "rain" else 0
		game.tram_mode = 1 if state == "tram" else 0
		game.paused = state == "pause"
		game._update_quay_water(45, state == "indoors")
		assert(not gull.playing)
		game.last_night = 0
		game.weather.intensity.x = 0
		game.tram_mode = 0
		game.paused = false
		game._update_quay_water(45, false)
		assert(gull.playing)
	game.walker.position.x = 45
	game._update_quay_water(1, false)
	print("Water gain on foot ", nearby, " cabin ", cabin, " inland ", water.volume_db)
	valid = valid and water.playing and water.volume_db < nearby
	game.walker.position.x = 30
	game._update_quay_water(1, false)
	valid = valid and not water.playing
	assert(not gull.playing)
	game.walker.position = Vector3(47, 0, 90)
	game._update_quay_water(45, false)
	assert(gull.playing and game.SOUTH_BASIN.has_point(Vector2(gull.position.x, gull.position.z)))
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
	assert(not water.playing and not gull.playing)
	game.paused = false
	game._update_quay_water(1, false)
	assert(water.playing)
	gull.play()
	game.mode = "menu"
	assert(not water.playing and not gull.playing)
	game.mode = "playing"
	game._update_quay_water(1, false)
	assert(water.playing)
	game.paused = true
	game._process(.016)
	valid = valid and not water.playing
	print("Quay water checks ", valid)
	game._finish_quit(false, int(not valid))
