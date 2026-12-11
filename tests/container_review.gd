extends SceneTree
func _initialize() -> void:
	capture.call_deferred()
func capture() -> void:
	var directory := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--images="): directory = argument.trim_prefix("--images=")
	assert(not directory.is_empty(), "Pass --images=/absolute/output/directory")
	DirAccess.make_dir_recursive_absolute(directory)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready(): await process_frame
	game.set_process(false)
	game.set_physics_process(false)
	game._on_vehicle_selected(game.CONTAINER_TRUCK)
	game.start_button.pressed.emit()
	game.time_mode = 0
	game._update_daylight(0)
	game.ui.hide()
	game.camera.fov = 65
	game.camera.position = game.ambulance.to_global(Vector3(7, 4, -10))
	game.camera.look_at(game.ambulance.to_global(Vector3(0, 1.4, 0)))
	await shot(directory, "container-front.png")
	game.camera.position = game.ambulance.to_global(Vector3(-7, 4, 10))
	game.camera.look_at(game.ambulance.to_global(Vector3(0, 1.4, 0)))
	await shot(directory, "container-rear.png")
	game.cockpit_view = true
	game._refresh_ui()
	game.ui.hide()
	game._update_camera(0, true)
	await shot(directory, "container-cockpit.png")
	game.cockpit_view = false
	game._refresh_ui()
	game.phone.town_activity.pressed.emit()
	game.ambulance.position = game.container_jobs.target()
	game.phone.town_activity.pressed.emit()
	game.container_jobs.advance(game, 3.2)
	game.ui.hide()
	game.camera.fov = 70
	game.camera.position = game.ambulance.to_global(Vector3(-10, 5, 5))
	game.camera.look_at(game.ambulance.to_global(Vector3(0, 1.7, 5)))
	await shot(directory, "container-loading.png")
	print("Container review captured in ", directory)
	game._finish_quit(false)
func shot(directory: String, filename: String) -> void:
	for frame in 8: await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(directory.path_join(filename)) == OK)
