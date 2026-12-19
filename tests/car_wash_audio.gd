extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var audio = game.vehicle_audio
	var bay: Vector3 = game.wash_center
	game.ambulance.position = bay
	game.listener.reparent(game.ambulance, false)
	game.listener.global_position = bay + Vector3(0, 1.5, 3)
	game.listener.make_current()
	game.vehicle_dirt[game.vehicle_index] = .8
	game.speed = 2.0
	game._update_vehicle_dirt(bay, bay, .1)
	assert(audio.wash_sources.is_empty())
	game.speed = 0
	for kind in ["AudioStreamPlayer", "AudioStreamPlayer3D"]:
		for player in game.find_children("*", kind, true, false):
			player.stop()
	await create_timer(.3).timeout
	var bus := AudioServer.get_bus_index("Traffic and radio")
	var tap := AudioEffectCapture.new()
	tap.buffer_length = 4.0
	AudioServer.add_bus_effect(bus, tap)
	game._update_vehicle_dirt(bay, bay, .1)
	assert(audio.wash_sources.size() == 2)
	for i in 2:
		var source: AudioStreamPlayer3D = audio.wash_sources[i]
		assert(source.playing and source.global_position.is_equal_approx(game.wash_jets[1+3*i].global_position))
	await create_timer(1.6).timeout
	game._update_vehicle_dirt(bay, bay, .1)
	assert(audio.wash_sources[0].get_playback_position() > 1)
	game._update_vehicle_dirt(bay, bay, 4)
	assert(game.vehicle_dirt[game.vehicle_index] == 0 and audio.washing_vehicle == -1)
	await create_timer(.55).timeout
	var frames := tap.get_buffer(tap.get_frames_available())
	AudioServer.remove_bus_effect(bus, AudioServer.get_bus_effect_count(bus) - 1)
	var peak := 0.0
	for frame in frames:
		peak = maxf(peak, maxf(absf(frame.x), absf(frame.y)))
	print("Wash peak dBFS ", linear_to_db(peak))
	assert(peak > .001 and peak < 1)
	for frame in frames.slice(-4096):
		assert(frame.length() < .0001)
	if "--save-preview" in OS.get_cmdline_user_args():
		var result := preload("res://tests/audio_preview.gd").save(frames, "user://wash.wav")
		assert(result == OK)
	game.vehicle_dirt[game.vehicle_index] = .5
	game._update_vehicle_dirt(bay, bay, .1)
	game.paused = true
	audio.update(game, 0.0)
	assert(not audio.wash_sources[0].playing and not audio.wash_sources[1].playing)
	game.paused = false
	game._update_vehicle_dirt(bay, bay, .1)
	assert(audio.wash_sources[0].playing)
	game._update_vehicle_dirt(bay + Vector3.RIGHT * 3, bay, .1)
	assert(audio.washing_vehicle == -1 and not audio.wash_sources[1].playing)
	game._finish_quit(false, 0)
