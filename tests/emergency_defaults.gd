extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	assert(not game.lights_on and not game.sound_on)
	var services := [0, 1, 2, game.XC60_POLICE, game.POLICE_MOTORCYCLE, game.DOCTOR_CAR, game.SANDCAT, game.LADDER_TRUCK]
	for index in services:
		assert(not game.parked_light_settings[index] and not game.parked_sound_settings[index])
		game._on_vehicle_selected(3)
		assert(game.sound_on, "Civilian motors should retain their normal default")
		game._on_vehicle_selected(index)
		assert(not game.lights_on and not game.sound_on, "Menu selection must not inherit another vehicle's sound")
		game._start_game()
		assert(not game.lights_on and not game.sound_on and not game.siren_player.playing)
		game.speed = 4.0
		game.vehicle_audio.update(game, .1)
		var engine: AudioStreamPlayer3D = game.ambulance.get_meta("motor_player")
		assert(engine.playing, "Emergency motor missing at index %s" % index)
		assert(not (game.blue_light_meshes + game.red_light_meshes).any(func(lamp): return lamp.visible))
		game.speed = 0.0
		game.mode = "menu"
	game._start_game()
	assert(not game.lights_on and not game.sound_on and not game.siren_player.playing)
	assert(not (game.blue_light_meshes + game.red_light_meshes).any(func(lamp): return lamp.visible))
	game.speed = 4.0
	game.vehicle_audio.update(game, .1)
	var motor: AudioStreamPlayer3D = game.ambulance.get_meta("motor_player")
	assert(motor.playing, "Emergency vehicle engines must still be audible with their sirens off")
	game._toggle_lights()
	game._toggle_sound()
	assert(game.lights_on and game.sound_on and game.siren_player.playing)
	game._save_checkpoint()
	assert(game.road_checkpoint.vehicle_sound == true)
	game.mode = "menu"
	game._resume_road_checkpoint()
	assert(not game.lights_on and not game.sound_on and not game.siren_player.playing,
		"Continuing a saved drive must not automatically restart emergency alerts")
	game._toggle_pause()
	game._on_vehicle_selected(1)
	assert(not game.lights_on and not game.sound_on)
	game._toggle_pause()
	game._toggle_lights()
	game._toggle_sound()
	assert(game.lights_on and game.sound_on)
	game._toggle_pause()
	game._on_vehicle_selected(2)
	assert(not game.lights_on and not game.sound_on)
	game._on_vehicle_selected(1)
	assert(game.lights_on and game.sound_on, "Explicit choices should survive switching vehicles within a drive")
	game._toggle_pause()
	game._start_game()
	assert(not game.lights_on and not game.sound_on and not game.siren_player.playing)
	assert(not (game.blue_light_meshes + game.red_light_meshes).any(func(lamp): return lamp.visible))
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--image=") and DisplayServer.get_name() != "headless":
			for frame in 10:
				if game.paused: game._toggle_pause()
				await process_frame
				await RenderingServer.frame_post_draw
			assert(root.get_texture().get_image().save_png(argument.trim_prefix("--image=")) == OK)
	print("Emergency alerts default off across menu selection, new drives and resume; manual toggles, vehicle choices and engine audio verified.")
	game.queue_free()
	for frame in 10: await process_frame
	quit()
