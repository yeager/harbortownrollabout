extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game._on_vehicle_selected(game.MONSTER_TRUCK)
	game._start_game()
	var parade = game.evening_parade
	var ear: Node3D = game.listener.get_parent_node_3d()
	game.sound_on = true
	game._refresh_dispatch()
	assert(game.phone.parade_primary.visible)
	game.phone.parade_primary.pressed.emit()
	assert(parade.hunting and not game.phone.parade_alternative.visible)
	game.ambulance.global_position = Vector3(3, 0, 3)
	game._honk()
	assert(parade.heard.is_empty())
	for station in parade.STATIONS:
		game.horn.stop()
		var marker: Vector2 = game.tram.STATION_CENTRES[station]
		game.ambulance.global_position = Vector3(marker.x, 0, marker.y + 6)
		game._honk()
		game.horn.stop()
		game._honk()
	assert(parade.heard.size() == 3 and game.phone.parade_alternative.visible)
	game.time_mode = 0
	game.weather.cloud_cover = 0.0
	game._update_daylight(0.0)
	var day_setting: int = game.time_mode
	var daylight: float = game.city_sun.light_energy
	var day_angle: Vector3 = game.city_sun.rotation
	assert(is_equal_approx(daylight, .73))
	var regular_cars: int = game.tram.road_cars.size()
	game._update_camera(0.0, true)
	game._update_camera(0.0)
	game._update_camera(20.1)
	assert(game.idle_camera_active)
	var pose: Transform3D = game.listener.transform
	game.phone.parade_primary.pressed.emit()
	game._update_camera(1.0 / 60.0)
	assert(not game.idle_camera_active and game.idle_camera_seconds == 0.0,
		"The parade view must end the previous idle orbit")
	assert(parade.playing() and parade.cars.size() == 3 and not parade.arms.is_empty())
	var first: Node3D = parade.cars[0].actor
	assert(first.find_children("Parade garland bulb*", "MeshInstance3D", true, false).size() == 30)
	assert(game.last_night > .99 and not game._world_controls_available())
	assert(is_equal_approx(game.city_sun.light_energy, .17), "The parade must override the sun in fixed daylight")
	assert(not game.city_sun.rotation.is_equal_approx(day_angle))
	var arm: Node3D = parade.arms[0].node
	var rest := arm.rotation
	for frame in 4800:
		game.tram.advance(1.0 / 60, false, 0.0, 0.0)
		parade.advance(game, 1.0 / 60)
		if frame <= 170:
			parade.frame_camera(game.camera)
			game.vehicle_audio.update(game, 1.0/60)
			assert(game.listener.is_current() and game.listener.global_transform.is_equal_approx(game.camera.global_transform))
			assert(not game.ambulance.get_meta("motor_player").playing)
			for car in parade.cars:
				assert(car.motor_player.playing)
		if frame == 170:
			await measure_motors(parade.cars)
		if frame == 10:
			assert(not arm.rotation.is_equal_approx(rest))
		if frame == 170 and "--capture" in OS.get_cmdline_user_args():
			parade.frame_camera(game.camera)
			print("Rendering evening parade review")
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg(".cache/evening-parade.jpg")
		if not parade.playing():
			break
	assert(not parade.playing() and game.tram.road_cars.size() == regular_cars)
	assert(game.listener.get_parent() == ear and game.listener.transform.is_equal_approx(pose))
	game.vehicle_audio.update(game, 1.0/60)
	assert(game.ambulance.get_meta("motor_player").playing)
	assert(arm.rotation.is_equal_approx(rest) and game.time_mode == day_setting)
	assert(is_equal_approx(game.city_sun.light_energy, daylight) and game.city_sun.rotation.is_equal_approx(day_angle),
		"Finishing the parade must restore the fixed daylight")
	game._update_camera(0.0)
	game._update_camera(20.0)
	assert(not game.idle_camera_active, "The parade must not accumulate idle time")
	game._update_camera(.1)
	assert(game.idle_camera_active)
	pose = game.listener.transform
	game.phone.parade_alternative.pressed.emit()
	assert(parade.playing() and parade.cars[0].model.scene_file_path == game.VEHICLE_SCENES_ALL[game.ICE_CREAM])
	game.phone.parade_primary.pressed.emit()
	assert(not parade.playing() and game.tram.road_cars.size() == regular_cars)
	assert(game.listener.get_parent() == ear and game.listener.transform.is_equal_approx(pose))
	game.vehicle_audio.update(game, 1.0/60)
	assert(game.ambulance.get_meta("motor_player").playing)
	print("Three unique horn locations, both leads, night lighting, tram dance, driving, finish and cleanup verified.")
	game._finish_quit(false)

func measure_motors(cars: Array) -> void:
	# Isolate the three 3D emitters without changing their distance or stereo pan.
	var bus := AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(bus, "Parade test")
	AudioServer.set_bus_send(bus, "Engines")
	var tap := AudioEffectCapture.new()
	tap.buffer_length = 3.0
	AudioServer.add_bus_effect(bus, tap)
	for car in cars:
		car.motor_player.bus = &"Parade test"
	await create_timer(1.5).timeout
	var frames := tap.get_buffer(tap.get_frames_available())
	var peak := 0.0
	for frame in frames:
		peak = maxf(peak, maxf(absf(frame.x), absf(frame.y)))
	print("Parade engines peak dBFS ", linear_to_db(peak))
	assert(peak > .01 and peak < 1 and tap.get_discarded_frames() == 0)
	for car in cars:
		car.motor_player.bus = &"Engines"
	AudioServer.remove_bus(bus)
	if "--save-preview" in OS.get_cmdline_user_args():
		assert(preload("res://tests/audio_preview.gd").save(frames, "user://parade.wav") == OK)
