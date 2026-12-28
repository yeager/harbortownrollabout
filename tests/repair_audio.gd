extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.RECOVERY)
	await game._start_game()
	_check_trolley(game)
	game.set_process(false)
	game.ambulance.position = game.STATION_DROP
	game.listener.reparent(game.ambulance, false)
	game.listener.global_position = game.STATION_PARKING + Vector3(0, 1.5, 4)
	game.listener.make_current()
	for kind in ["AudioStreamPlayer", "AudioStreamPlayer3D"]:
		for player in game.find_children("*", kind, true, false):
			player.stop()
	var sound: AudioStreamPlayer3D = game.repair_sound
	game._repair_at_workshop(false)
	game._toggle_pause()
	await create_timer(.48).timeout
	assert(not sound.playing and not game.repair_tween.is_running())
	game._toggle_pause()
	var bus := AudioServer.get_bus_index("Traffic and radio")
	var tap := AudioEffectCapture.new()
	tap.buffer_length = 8.0
	AudioServer.add_bus_effect(bus, tap)
	var clicks := 0
	var last := 0.0
	while game.repair_tween.is_valid():
		await process_frame
		if sound.playing and sound.pitch_scale != last:
			assert(sound.stream == preload("res://audio/spanner.wav"))
			last = sound.pitch_scale
			clicks += 1
	assert(clicks == 3 and not game.workshop_tool.visible)
	game._repair_at_workshop(true)
	assert(not sound.playing)
	await create_timer(1.5).timeout
	assert(not sound.playing)
	await create_timer(.7).timeout
	assert(sound.playing and sound.stream == preload("res://audio/impact_wrench.wav"))
	assert(sound.global_position.is_equal_approx(game.workshop_wheel.global_position))
	await game.repair_tween.finished
	assert(not sound.playing)
	var frames := tap.get_buffer(tap.get_frames_available())
	AudioServer.remove_bus_effect(bus, AudioServer.get_bus_effect_count(bus) - 1)
	var peak := 0.0
	for frame in frames:
		peak = maxf(peak, maxf(absf(frame.x), absf(frame.y)))
	print("Spanner strokes ", clicks, " and wheel repair peak dBFS ", linear_to_db(peak))
	assert(peak > .001 and peak < 1 and tap.get_discarded_frames() == 0)
	if "--save-preview" in OS.get_cmdline_user_args():
		var result := preload("res://tests/audio_preview.gd").save(frames, "user://repair.wav")
		assert(result == OK)
	game._finish_quit(false, 0)

func _check_trolley(game: Node3D) -> void:
	var chest := game.get_node("Mechanic's tool chest") as MeshInstance3D
	var bounds := chest.get_aabb()
	assert(not (chest.global_transform * bounds).intersects(game.WORKSHOP_CAR_BOUNDS))
	assert(bounds.end.z > .31)
	var wheels := {}
	for index in chest.mesh.get_surface_count():
		var finish := chest.mesh.surface_get_material(index) as BaseMaterial3D
		assert(finish.cull_mode == BaseMaterial3D.CULL_BACK)
		var vertices: PackedVector3Array = chest.mesh.surface_get_arrays(index)[Mesh.ARRAY_VERTEX]
		for point: Vector3 in vertices:
			if absf(point.y - bounds.position.y) > .0001:
				continue
			var contact := chest.to_global(point)
			assert(absf(contact.y - game._surface_height(contact.x, contact.z)) < .001)
			wheels[Vector2i(int(signf(point.x)), int(signf(point.z)))] = true
	assert(wheels.size() == 4)
