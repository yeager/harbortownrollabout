extends SceneTree
## Run once per fresh profile with -- crates or -- flour.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var crates := OS.get_cmdline_user_args().has("crates")
	game._on_vehicle_selected(game.ICE_CREAM if crates else game.RECOVERY)
	game.start_button.pressed.emit()
	game.set_process(false)
	game.free_drive = true
	game.sound_on = false
	game.time_mode = 2
	game.day_phase = .8
	var bay: Vector2 = game._depot_bay(game.ICE_CREAM)
	var stops := [Vector3(game.shops.storefront_x(1),0,37.5), Vector3(bay.x,0,bay.y)] if crates else [game.TARGETS[0],game.FLOUR_CURB]
	var advance: Callable = game._update_crate_return if crates else game._update_flour_delivery
	var cargo: Node3D = game.ice_crates if crates else game.flour_sacks
	var cue: AudioStreamPlayer3D = game.delivery_sound
	for kind in ["AudioStreamPlayer", "AudioStreamPlayer3D", "AudioStreamPlayer2D"]:
		for player in game.find_children("*", kind, true, false):
			player.stop()
	game.listener.reparent(game.ambulance, false)
	game.listener.position = Vector3.UP * 1.65
	game.listener.make_current()
	await create_timer(.4).timeout
	var bus := AudioServer.get_bus_index(cue.bus)
	var tap := AudioEffectCapture.new()
	tap.buffer_length = 3.0
	AudioServer.add_bus_effect(bus, tap)
	var samples := PackedVector2Array()
	for i in 2:
		game.ambulance.position = stops[i]
		game.speed = 2.0
		advance.call()
		assert(not cue.playing)
		await physics_frame
		await physics_frame
		game.speed = 0.0
		advance.call()
		var clip := ("crates" if crates else "flour") + ("_load" if i == 0 else "_drop")
		assert(cue.playing and cue.stream.resource_path.ends_with(clip + ".wav"))
		assert(cue.global_position.is_equal_approx(cargo.global_position))
		await create_timer(1.3).timeout
		var frames := tap.get_buffer(tap.get_frames_available())
		var peak := 0.0
		for frame in frames:
			peak = maxf(peak, maxf(absf(frame.x), absf(frame.y)))
		print(clip, " peak dBFS ", linear_to_db(peak))
		assert(peak > .001 and peak < 1 and tap.get_discarded_frames() == 0)
		samples.append_array(frames)
		advance.call()
		game._sync_ice_crates()
		game._sync_flour_sacks()
		assert(not cue.playing)
	AudioServer.remove_bus_effect(bus, AudioServer.get_bus_effect_count(bus) - 1)
	assert(preload("res://tests/audio_preview.gd").save(samples, "user://delivery.wav") == OK)
	game._finish_quit(false)
