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
	game.sound_on = false  # Vehicle engine and siren controls must not mute walking jobs.
	game.weather.intensity.x = 1.0
	game.walker.global_position = game.umbrella.global_position
	game._update_lost_umbrella(.016)
	var sound: AudioStreamPlayer3D = game.umbrella_sound
	assert(game.umbrella_stage == game.FootQuest.RETURNING and not sound.playing)
	game.walker.global_position = game.umbrella_owner.global_position + Vector3.RIGHT
	game._update_lost_umbrella(.016)
	assert(game.umbrella_stage == game.FootQuest.FINISHED and not sound.playing)
	assert(sound.get_parent() == game.umbrella)
	for kind in ["AudioStreamPlayer", "AudioStreamPlayer3D", "AudioStreamPlayer2D"]:
		for player in game.find_children("*", kind, true, false):
			player.stop()
	await create_timer(.3).timeout
	var bus := AudioServer.get_bus_index("Traffic and radio")
	var tap := AudioEffectCapture.new()
	tap.buffer_length = 2.0
	AudioServer.add_bus_effect(bus, tap)
	var samples := PackedVector2Array()
	for opening in [true, false]:
		game.weather.intensity.x = 1.0 if opening else 0.0
		game._update_lost_umbrella(.016)
		assert(sound.playing)
		assert(sound.stream.resource_path.ends_with("umbrella_open.wav" if opening else "umbrella_close.wav"))
		for i in 40:
			game._update_lost_umbrella(.016)
			await create_timer(.016).timeout
		await create_timer(.25).timeout
		game._update_lost_umbrella(.016)
		assert(not sound.playing)
		var frames := tap.get_buffer(tap.get_frames_available())
		var peak := 0.0
		for frame in frames:
			peak = maxf(peak, maxf(absf(frame.x), absf(frame.y)))
		print(sound.stream.resource_path, " peak dBFS ", linear_to_db(peak))
		assert(peak > .001 and peak < 1 and tap.get_discarded_frames() == 0)
		samples.append_array(frames)
	AudioServer.remove_bus_effect(bus, AudioServer.get_bus_effect_count(bus) - 1)
	game.weather.intensity.x = 1.0
	game._place_umbrella()
	game._update_lost_umbrella(.016)
	assert(not sound.playing and is_equal_approx(game.canopy.scale.x, 1.0))
	game.sound_on = true
	game.weather.intensity.x = 0.0
	game._update_lost_umbrella(.016)
	assert(sound.playing and sound.stream.resource_path.ends_with("umbrella_close.wav"))
	if "--save-preview" in OS.get_cmdline_user_args():
		var result := preload("res://tests/audio_preview.gd").save(samples, "user://umbrella.wav")
		assert(result == OK)
	game._finish_quit(false, 0)
