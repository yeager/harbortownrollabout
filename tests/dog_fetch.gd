extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.walker.show()
	game.listener.reparent(game.walker, false)
	game.listener.position = Vector3.UP * 1.5
	game.listener.make_current()
	game.komodo.hide()
	game.sound_on = false  # Vehicle engine and siren controls must not mute walking jobs.
	var owner: Node3D = game.shepherd.get_parent_node_3d()
	game.walker.global_position = owner.global_position
	game._update_pet_jobs()
	assert(game.dog_ball.visible and not game.dog_greeting.playing)
	for kind in ["AudioStreamPlayer", "AudioStreamPlayer3D", "AudioStreamPlayer2D"]:
		for player in game.find_children("*", kind, true, false):
			player.stop()
	await create_timer(.3).timeout
	var bus := AudioServer.get_bus_index("Traffic and radio")
	var tap := AudioEffectCapture.new()
	tap.buffer_length = 3.0
	AudioServer.add_bus_effect(bus, tap)
	var samples := PackedVector2Array()
	var wallet: int = game.wallet
	for cue: AudioStreamPlayer3D in [game.ball_squeak, game.dog_greeting]:
		game.walker.global_position = game.dog_ball.global_position if cue == game.ball_squeak else owner.global_position
		game._update_pet_jobs()
		assert(cue.playing and not game.dog_ball.visible)
		assert(cue.get_parent() == (game.dog_ball if cue == game.ball_squeak else game.shepherd))
		await create_timer(.85).timeout
		var frames := tap.get_buffer(tap.get_frames_available())
		var peak := 0.0
		for frame in frames:
			peak = maxf(peak, maxf(absf(frame.x), absf(frame.y)))
		print(cue.stream.resource_path, " peak dBFS ", linear_to_db(peak))
		assert(peak > .001 and peak < 1 and not cue.playing)
		samples.append_array(frames)
	AudioServer.remove_bus_effect(bus, AudioServer.get_bus_effect_count(bus) - 1)
	game._update_pet_jobs()
	assert(game.wallet == wallet + 10 and not game.dog_greeting.playing)
	game.sound_on = true
	game.pet_stages[0] = game.FootQuest.SEARCHING
	game.walker.global_position = game.dog_ball.global_position
	game._update_pet_jobs()
	assert(game.ball_squeak.playing)
	if "--save-preview" in OS.get_cmdline_user_args():
		var result := preload("res://tests/audio_preview.gd").save(samples, "user://fetch.wav")
		assert(result == OK)
	game._finish_quit(false, 0)
