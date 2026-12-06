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
	var day_setting: int = game.time_mode
	var regular_cars: int = game.tram.road_cars.size()
	game.phone.parade_primary.pressed.emit()
	assert(parade.playing() and parade.cars.size() == 3 and not parade.arms.is_empty())
	var first: Node3D = parade.cars[0].actor
	assert(first.find_children("Parade garland bulb*", "MeshInstance3D", true, false).size() == 30)
	assert(game.last_night > .99 and not game._world_controls_available())
	var arm: Node3D = parade.arms[0].node
	var rest := arm.rotation
	for frame in 4800:
		game.tram.advance(1.0 / 60, false, 0.0, 0.0)
		parade.advance(game, 1.0 / 60)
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
	assert(arm.rotation.is_equal_approx(rest) and game.time_mode == day_setting)
	game.phone.parade_alternative.pressed.emit()
	assert(parade.playing() and parade.cars[0].model.scene_file_path == game.VEHICLE_SCENES_ALL[game.ICE_CREAM])
	game.phone.parade_primary.pressed.emit()
	assert(not parade.playing() and game.tram.road_cars.size() == regular_cars)
	print("Three unique horn locations, both leads, night lighting, tram dance, driving, finish and cleanup verified.")
	quit()
