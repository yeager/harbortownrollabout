extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(3)
	game._start_game()
	game.set_process(false)
	game.traffic_data.clear()
	assert(InputMap.action_get_events("camera_raise")[0].physical_keycode == KEY_PAGEUP)
	assert(InputMap.action_get_events("camera_lower")[0].physical_keycode == KEY_PAGEDOWN)
	game.cockpit_view = false
	game.ambulance.position = Vector3(12, -.02, 2.35)
	game.ambulance.rotation.y = -PI * .5
	game._update_camera(0.0, true)
	var origin_y: float = game.camera.global_position.y
	for action in ["camera_raise", "camera_lower"]:
		Input.action_press(action)
		for frame in 20:
			game._update_camera_height_input(.5)
		Input.action_release(action)
		game._update_camera(0.0, true)
		if action == "camera_raise":
			assert(game.camera.global_position.y > origin_y + 9.0)
		else:
			assert(game.camera.global_position.y < origin_y - 4.0)
			var eye: Vector3 = game.camera.global_position
			assert(eye.y >= game._surface_height(eye.x, eye.z) + game.camera.near)
		if DisplayServer.get_name() != "headless":
			await process_frame
			await RenderingServer.frame_post_draw
			if game.paused: game._toggle_pause()
			root.get_texture().get_image().save_jpg("res://.cache/%s-vehicle.jpg" % action, .9)
	var lowered: float = game.orbit_height
	Input.action_press("camera_raise")
	game.phone.toggle()
	game._update_camera_height_input(1.0)
	assert(game.phone.handset.visible and game.orbit_height == lowered)
	game.phone.toggle()
	game.cockpit_view = true
	game._update_camera_height_input(1.0)
	assert(game.orbit_height == lowered)
	game.cockpit_view = false
	game.speed = 0.0
	game._change_seat()
	assert(game.walker.visible)
	game._update_camera_height_input(10.0)
	Input.action_release("camera_raise")
	assert(game.walk_camera_height == game.WALK_CAMERA_HEIGHT_MAX and game.orbit_height == lowered)
	Input.action_press("camera_lower")
	game._update_camera_height_input(10.0)
	Input.action_release("camera_lower")
	assert(game.walk_camera_height == game.WALK_CAMERA_HEIGHT_MIN)
	game.walker.hide()
	game.boating = true
	for police in [false, true]:
		game._select_police_boat(police)
		game.launch.position = Vector3(66, -.94, 88)
		for action in ["camera_raise", "camera_lower"]:
			if game.paused: game._toggle_pause()
			Input.action_press(action)
			game._update_camera_height_input(10.0)
			Input.action_release(action)
			game._update_camera(0.0, true)
			var height: float = game.camera.global_position.y - game.launch.position.y
			if action == "camera_raise":
				assert(height > 13.0)
			else:
				assert(height > .7 and height < 1.0, "Low boat view was %s m above the hull" % height)
			if DisplayServer.get_name() != "headless":
				await process_frame
				await RenderingServer.frame_post_draw
				if game.paused: game._toggle_pause()
				root.get_texture().get_image().save_jpg("res://.cache/%s-boat-%s.jpg" % [action, police], .9)
		if game.paused: game._toggle_pause()
		game.camera_button.pressed.emit()
		assert(game.boat_cab_view)
		var helm_eye: Vector3 = game.camera.global_position
		Input.action_press("camera_raise")
		game._update_camera_height_input(10.0)
		Input.action_release("camera_raise")
		game._update_camera(0.0, true)
		assert(game.camera.global_position.is_equal_approx(helm_eye) and game.orbit_height == game.CHASE_CAMERA_HEIGHT_MIN)
		game.camera_button.pressed.emit()
		assert(not game.boat_cab_view and game.camera.global_position.y < game.launch.position.y + 1.0)
	game.boating = false
	game.tram_mode = 2
	Input.action_press("camera_raise")
	game._update_camera_height_input(10.0)
	Input.action_release("camera_raise")
	game._update_camera(0.0, true)
	var cab: Node3D = game.tram.sections[0]
	assert(cab.to_local(game.camera.global_position).y > 14.0)
	game.tram_mode = 1
	Input.action_press("camera_lower")
	game._update_camera_height_input(10.0)
	Input.action_release("camera_lower")
	assert(game.orbit_height == game.CHASE_CAMERA_HEIGHT_MAX)
	print("PgUp/PgDown bindings and limits verified on foot, on the road, on water and in the tram.")
	game._finish_quit(false)
