extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(3)
	game._start_game()
	game.set_process(false)
	game.traffic_data.clear()
	var site = game.construction_site
	if not site.find_children("Temporary site fence*", "MultiMeshInstance3D", true, false).is_empty():
		printerr("Construction perimeter fence remains visible")
		game._finish_quit(false, 1)
		return
	var points := PackedVector2Array([
		Vector2(-31.2,0), Vector2(-31.2,6), Vector2(-31.2,16),
		Vector2(31.2,0), Vector2(31.2,6), Vector2(31.2,16),
		Vector2(-26,22.8), Vector2(-9,22.8), Vector2(9,22.8), Vector2(26,22.8),
		Vector2(-26,-8.15), Vector2(-6,-8.15), Vector2(20,-8.15),
	])
	for point in points:
		var world: Vector3 = site.to_global(Vector3(point.x, 0, point.y))
		world.y = game._foot_height(world.x, world.z)
		if not game._on_foot_clear(world):
			printerr("Former construction fence still blocks walking: ", point)
			game._finish_quit(false, 1)
			return
	game.allow_red_lights = true
	game.allow_crashes = false
	game.ambulance.rotation.y = PI
	game.ambulance.position = site.to_global(Vector3(-26,0,-13))
	game.ambulance.position.y = game._surface_height(game.ambulance.position.x, game.ambulance.position.z)
	game.speed = 3.0
	game.mouse_gas = true
	game.mouse_steering = 0.0
	for frame in 150:
		game._drive(1.0 / 60.0)
	game.mouse_gas = false
	if site.to_local(game.ambulance.position).z <= -7.0:
		printerr("Vehicle could not cross the former front fence: ", site.to_local(game.ambulance.position))
		game._finish_quit(false, 1)
		return
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--image=") and DisplayServer.get_name() != "headless":
			game.ui.hide()
			game.time_mode = 0
			game._update_daylight(0.0)
			game.camera.global_position = site.to_global(Vector3(-38,30,-32))
			game.camera.look_at(site.to_global(Vector3(0,0,7)))
			for frame in 10: await process_frame
			await RenderingServer.frame_post_draw
			if root.get_texture().get_image().save_png(argument.trim_prefix("--image=")) != OK:
				game._finish_quit(false, 1)
				return
	print("Open construction site: no perimeter fence, 13 former boundary walking samples clear, vehicle crossed the former front fence")
	game._finish_quit(false, 0)
