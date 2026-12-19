extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	if DisplayServer.get_name() != "headless":
		await process_frame
		RenderingServer.force_draw()
	game.set_process(false)
	game._change_seat()
	assert(game.walker.visible)
	game.tram.stop_at_station(0)
	game.tram.advance(1, false, 0, 0)
	var rear: Node3D = game.tram.sections[2]
	game.walker.position = rear.to_global(Vector3(2.8, .29, game.tram.main_door_z(2)))
	game.footstep.stop()
	game._change_seat()
	assert(game.tram_mode == 1 and not game.walker.visible)
	assert(game.footstep.playing and game.footstep.stream in game.INDOOR_STEPS)
	var ride = game.tram_passenger
	assert(ride.car_index == 2, "Board into the carriage at the real doorway")
	assert(game.listener.get_parent() == rear)
	var original_weather: Vector2 = game.weather.intensity
	game.weather.intensity = Vector2.RIGHT
	game.vehicle_audio.update(game, .3)
	game._update_weather_audio(2.0, true, false)
	var announcement_db: float = game.transit_voice.volume_db
	assert(game.vehicle_audio.street_loss_db < 6.0)
	var door_level: float = game.weather.rain_audio.volume_db
	var full_cover: float = game.weather.RAIN_OUTDOOR_DB - game.weather.RAIN_SHELTER_DB
	assert(door_level > full_cover + 6.0)
	var doorway_ear: Vector3 = game.listener.position
	game.listener.position.z += 4.0
	game.vehicle_audio.update(game, .3)
	game._update_weather_audio(2.0, true, false)
	assert(is_equal_approx(game.weather.rain_audio.volume_db, full_cover))
	assert(is_equal_approx(game.vehicle_audio.street_loss_db, 12.0))
	assert(game.transit_voice.volume_db == announcement_db)
	game.listener.position = doorway_ear
	var saved_dwell: float = game.tram.dwell
	game.tram.dwell = 0.0
	game.vehicle_audio.update(game, .3)
	game._update_weather_audio(2.0, true, false)
	assert(is_equal_approx(game.weather.rain_audio.volume_db, full_cover))
	assert(is_equal_approx(game.vehicle_audio.street_loss_db, 12.0))
	assert(game.transit_voice.volume_db == announcement_db)
	game.tram.dwell = saved_dwell
	game.weather.intensity = original_weather
	assert(game.camera.global_position.is_equal_approx(rear.to_global(ride.eye)))
	assert(game.camera_button.visible)
	game.camera_button.pressed.emit()
	assert(ride.is_choosing() and ride.tabs.current_tab == 2)
	assert(ride.seat_buttons.size() == 72)
	var count := 0
	var occupied := 0
	for index in 3:
		var chairs: Array[Node] = ride.seats(index)
		for place in chairs.size():
			var chair: MeshInstance3D = chairs[place]
			if ride.occupied(chair):
				occupied += 1
				assert(not ride.sit(index, place), "Do not sit on an existing passenger")
				continue
			assert(ride.sit(index, place))
			assert(not ride.is_choosing())
			assert(game.camera.global_position.is_equal_approx(chair.to_global(Vector3(0, 1.67, .045))))
			assert((-game.camera.global_basis.z).dot(chair.global_basis.z) > .999)
			assert(game.listener.global_transform.is_equal_approx(game.camera.global_transform))
			var at: Vector3 = game.camera.global_position
			Input.action_press("ui_up")
			game.footstep.stop()
			ride.advance(.65)
			assert(not game.footstep.playing)
			Input.action_release("ui_up")
			assert(game.camera.global_position == at, "Walking input must not slide a seated player")
			count += 1
	assert(count + occupied == 72 and occupied == 9)
	var saved: Dictionary = ride.snapshot()
	ride.clear()
	ride.restore(saved)
	assert(ride.snapshot() == saved)
	game._save_checkpoint()
	assert(game.road_checkpoint.tram.passenger == saved)
	game.mode = "menu"
	game._resume_road_checkpoint()
	assert(not game.footstep.playing)
	game.set_process(false)
	assert(game.tram_mode == 1 and ride.snapshot() == saved, "Resume the real saved trip at the chosen seat")
	for step in 20:
		game.tram.distance = game.tram.track.get_baked_length() * step / 20.0
		game.tram.place_sections()
		game._update_camera(.1)
		assert(game.camera.global_position.is_equal_approx(ride.seated.to_global(Vector3(0, 1.67, .045))))
	game._look_around(Vector2(50, -20))
	game._update_camera(25)
	assert(game.camera.global_position.is_equal_approx(ride.seated.to_global(Vector3(0, 1.67, .045))))
	assert(not game.idle_camera_active, "Keep the passenger camera inside even when stopped")
	game._toggle_camera_view()
	assert(ride.is_choosing())
	var selected: Button
	for button: Button in ride.seat_buttons:
		if not button.disabled:
			selected = button
			break
	selected.pressed.emit()
	assert(not ride.is_choosing() and ride.car_index == 0)
	ride.stand()
	ride.eye.z = 0.0
	game.footstep.stop()
	ride.advance(.6)
	assert(not game.footstep.playing)
	var before: Vector3 = ride.eye
	Input.action_press("ui_up")
	var steps := 0
	var last_clip: AudioStream
	for frame in 100:
		var old_eye: Vector3 = ride.eye
		ride.advance(.05)
		if game.footstep.playing:
			assert(ride.eye != old_eye)
			assert(game.footstep.stream in game.INDOOR_STEPS and game.footstep.stream != last_clip)
			last_clip = game.footstep.stream
			steps += 1
			game.footstep.stop()
	assert(steps > 0 and steps == floori(before.distance_to(ride.eye) / ride.STEP_LENGTH))
	Input.action_release("ui_up")
	assert(ride.eye.z < before.z and absf(ride.eye.x) <= .18)
	assert(ride.eye.z >= -preload("res://scripts/tram_full_length.gd").HALF_LENGTHS[ride.car_index] + 1.6 - .00001)
	for target: MeshInstance3D in ride.seats(ride.car_index):
		if absf(absf(target.position.x) - .466) < .001 and not ride.occupied(target):
			game.camera.global_position = ride.car().to_global(Vector3(0, 1.55, target.position.z - .55))
			game.camera.look_at(target.to_global(Vector3(0, 1.1, .04)))
			var pixel: Vector2 = game.camera.unproject_position(target.to_global(Vector3(0, 1.1, .04)))
			assert(ride.pick_seat(pixel) and ride.seated == target, "Click an actual visible seat")
			break
	assert(ride.seated != null)
	game._toggle_camera_view()
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_ESCAPE
	game._unhandled_key_input(key)
	assert(not ride.is_choosing() and not game.paused)
	game.footstep.stop()
	game.tram.stop_at_station(0)
	assert(game.tram.open_station() < 0)
	game._change_seat()
	assert(game.tram_mode == 1 and not game.footstep.playing)
	game.tram.advance(1, false, 0, 0)
	game._change_seat()
	assert(game.tram_mode == 0 and game.walker.visible and not ride.initialized)
	assert(game.footstep.playing and game.footstep.stream in game.DRY_STEPS)
	game.vehicle_audio.update(game, .3)
	assert(is_zero_approx(game.vehicle_audio.street_loss_db))
	print("Tram passenger: rear-door boarding, 63 selectable/9 occupied seats, real seat eyes/facing, listener, 20 route poses, standing/walking, seat picking, chooser signals, Escape, checkpoint resume and alighting passed")
	game._finish_quit(false)
