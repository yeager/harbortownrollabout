extends SceneTree
## Short effects should never carry into the pause screen or replay on resume.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.parcel_audio.stream = preload("res://audio/parcel_load.wav")
	var effects := [game.parcel_audio, game.bumper_impact, game.star_chime, game.cat_meow]
	var train = game.tram
	effects.append_array([train.door_chime, train.return_door_chime, train.brake_sound,
		train.return_brake_sound, train.rolling_sound, train.return_rolling_sound])
	for cars in [train.sections, train.return_sections]:
		var motor := cars[1].get_node("DoorMotor") as AudioStreamPlayer3D
		motor.stream = preload("res://audio/tram_slide_close.wav")
		effects.append(motor)
	game.field_fountain.set_season(2)
	var valid := true
	for immediate in [true, false]:
		for effect in effects:
			effect.play()
		if not immediate:
			await physics_frame
			await physics_frame
		for effect in effects:
			valid = valid and effect.playing
		game._toggle_pause()
		assert(not game.field_fountain.spray_audio.playing)
		for effect in effects:
			if effect.playing:
				print("Still playing during pause ", effect.stream.resource_path)
				valid = false
		game._toggle_pause()
		assert(game.field_fountain.spray_audio.playing)
		await physics_frame
		for effect in effects:
			if effect.playing:
				valid = false
			effect.stop()
	game.paused = true
	assert(not game.field_fountain.spray_audio.playing)
	game.paused = false
	assert(game.field_fountain.spray_audio.playing)
	game.mode = "menu"
	assert(not game.field_fountain.spray_audio.playing)
	var saved_season: int = game.weather.season
	game.weather.season = 4
	game._update_daylight(0.0)
	game.weather.season = 2
	game._update_daylight(0.0)
	assert(not game.field_fountain.spray_audio.playing)
	game.weather.season = saved_season
	game.mode = "playing"
	assert(game.field_fountain.spray_audio.playing)
	game.field_fountain.set_season(4)
	game._toggle_pause()
	game._toggle_pause()
	assert(not game.field_fountain.spray_audio.playing)
	print("Short effects silent on pause and resume: ", valid)
	game._finish_quit(false, int(not valid))
