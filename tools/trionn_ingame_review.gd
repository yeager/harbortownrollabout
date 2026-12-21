extends SceneTree

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	assert(DisplayServer.get_name() != "headless")
	var output := ProjectSettings.globalize_path("user://trionn-review")
	DirAccess.make_dir_recursive_absolute(output)
	root.size = Vector2i(1280, 800)
	var game: Node3D = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game._start_game()
	game.set_process(false)
	game._change_seat()
	var farm = game.harvest_landmark
	var camera: Camera3D = game.camera
	camera.current = true
	camera.fov = 52.0
	await view(game, farm, camera, output, "rest-rear", Vector3(3.8, 2.8, 8.5), Vector3(0, 1.8, 2.5))
	await view(game, farm, camera, output, "rest-side", Vector3(-8.5, 3.2, 1.5), Vector3(0, 2.0, 1.0))
	game.walker.global_position = farm.combine.to_global(farm.CAB_LADDER_FOOT)
	game._change_seat()
	assert(farm.driving)
	for frame in 1120:
		farm.advance(Vector2.UP, 1.0 / 60.0)
		if farm.loaded >= 3:
			break
	assert(farm.loaded >= 3)
	await view(game, farm, camera, output, "harvest-rear", Vector3(3.8, 2.8, 8.5), Vector3(0, 1.8, 2.5))
	await view(game, farm, camera, output, "harvest-side", Vector3(-8.5, 3.2, 1.5), Vector3(0, 2.0, 1.0))
	print("TRIONN_INGAME_REVIEW rest and harvesting rear/side captures passed; load=", farm.loaded)
	game._finish_quit(false)

func view(game: Node3D, farm: Node3D, camera: Camera3D, output: String, label: String, eye: Vector3, target: Vector3) -> void:
	camera.global_position = farm.combine.to_global(eye)
	camera.look_at(farm.combine.to_global(target))
	for frame in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(output.path_join(label + ".png")) == OK)
