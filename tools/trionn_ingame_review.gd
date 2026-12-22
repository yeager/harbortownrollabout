extends SceneTree

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	assert(DisplayServer.get_name() != "headless")
	var output := ProjectSettings.globalize_path("user://trionn-review")
	DirAccess.make_dir_recursive_absolute(output)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280, 800)
	var game: Node3D = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game._start_game()
	game.set_process(false)
	if game.paused:
		game._toggle_pause()
	game._change_seat()
	var farm = game.harvest_landmark
	var camera: Camera3D = game.camera
	camera.current = true
	camera.fov = 52.0
	await view(game, farm, camera, output, "ladder", Vector3(-4.84, 2.4, -3.15), Vector3(-1.03, 2.01, -2.14))
	game.walker.global_position = farm.combine.to_global(farm.CAB_LADDER_FOOT)
	farm._process(.5)
	assert(is_equal_approx(farm.cab_hinge.rotation.y, farm.CAB_OPEN_ANGLE))
	await view(game, farm, camera, output, "door", Vector3(-3.1, 3.38, -3.15), Vector3(-.94, 2.8, -2.15))
	game.walker.global_position = farm.combine.to_global(Vector3(0, 0, 6))
	farm._process(.5)
	await view_tank(game, farm, camera, output, "tank")
	await view(game, farm, camera, output, "rest-rear", Vector3(3.8, 2.8, 8.5), Vector3(0, 1.8, 2.5))
	await view(game, farm, camera, output, "rest-side", Vector3(-8.5, 3.2, 1.5), Vector3(0, 2.0, 1.0))
	await view(game, farm, camera, output, "front", Vector3(-7.3, 4.0, -8.7), Vector3(0, 1.9, -.5))
	await view(game, farm, camera, output, "rear", Vector3(6.6, 4.6, 7.4), Vector3(0, 1.9, .3))
	await view(game, farm, camera, output, "right", Vector3(8.7, 2.4, -.5), Vector3(0, 2.0, -.5))
	await view(game, farm, camera, output, "left", Vector3(-8.7, 2.4, -.5), Vector3(0, 2.0, -.5))
	game.walker.global_position = farm.combine.to_global(farm.CAB_LADDER_FOOT)
	game._change_seat()
	assert(farm.driving)
	farm.cab_view = true
	game._update_camera(0.0, true)
	var eye: Vector3 = farm.driver_eye()
	camera.fov = 76
	await view(game, farm, camera, output, "driver", eye, eye + Vector3(0, -.27, -1))
	await view(game, farm, camera, output, "driver-side", eye, eye + Vector3(-.9, -.38, -.4))
	farm.cab_view = false
	camera.fov = 52
	await view(game, farm, camera, output, "boarded", Vector3(-1.3, 3.65, -5.8), Vector3(0, 3.05, -2.12))
	game._toggle_pause()
	game._select_player_profile(true, false)
	game._toggle_pause()
	await view(game, farm, camera, output, "alma", Vector3(-1.3, 3.65, -5.8), Vector3(0, 3.05, -2.12))
	game._toggle_pause()
	game._select_player_profile(false, false)
	game._toggle_pause()
	await view(game, farm, camera, output, "profile", Vector3(-3.8, 3.95, -2.65), Vector3(0, 3.05, -1.96))
	for frame in 1120:
		farm.advance(Vector2.UP, 1.0 / 60.0)
		if farm.loaded >= 3:
			break
	assert(farm.loaded >= 3)
	await view_tank(game, farm, camera, output, "quarter")
	await view(game, farm, camera, output, "harvest-rear", Vector3(3.8, 2.8, 8.5), Vector3(0, 1.8, 2.5))
	await view(game, farm, camera, output, "harvest-side", Vector3(-8.5, 3.2, 1.5), Vector3(0, 2.0, 1.0))
	print("TRIONN_INGAME_REVIEW rest and harvesting rear/side captures passed; load=", farm.loaded)
	if "--review-unloading" in OS.get_cmdline_user_args():
		await review_unloading(game, farm, camera, output)
	game._finish_quit(false)

func review_unloading(game: Node3D, farm: Node3D, camera: Camera3D, output: String) -> void:
	for frame in 1120:
		farm.advance(Vector2.UP, 1.0 / 60.0)
		if farm.loaded == farm.LOAD_TARGET:
			break
	assert(farm.loaded == farm.LOAD_TARGET)
	await view_tank(game, farm, camera, output, "filled")
	# Use the delivery pose from the harvest resume test to isolate the auger sweep.
	farm.combine.position = Vector3(farm.UNLOAD_PARK.x, farm.combine.position.y, farm.UNLOAD_PARK.z)
	farm.combine.rotation.y = -PI * .5
	farm.drive_speed = 0.0
	assert(farm._ready_to_unload())
	for frame in 36:
		farm.advance(Vector2.ZERO, 1.0 / 60.0)
	assert(farm.auger_progress > .4 and farm.auger_progress < .6)
	await view(game, farm, camera, output, "partial", Vector3(8.1, 4.2, 5.5), Vector3(.95, 2.1, 0))
	await view(game, farm, camera, output, "pivot", Vector3(4.4, 3.8, -2.8), Vector3(1.7, 3.02, -1.23))
	for frame in 45:
		farm.advance(Vector2.ZERO, 1.0 / 60.0)
	assert(farm.grain_stream.visible and farm.auger_progress == 1.0)
	await view(game, farm, camera, output, "full", Vector3(8.4, 4.9, 6.2), Vector3(1.2, 2.1, 0))
	for frame in 20:
		farm.advance(Vector2.ZERO, 1.0 / 60.0)
	assert(farm.barley_load.scale.y > 0 and farm.barley_load.scale.y < 1)
	await view_tank(game, farm, camera, output, "draining")
	for frame in 160:
		farm.advance(Vector2.ZERO, 1.0 / 60.0)
	assert(farm.delivered and farm.unload_phase == 0 and farm.loaded == 0)
	await view_tank(game, farm, camera, output, "emptied")
	print("TRIONN_INGAME_REVIEW partial and full auger captures and delivery passed")

func view_tank(game: Node3D, farm: Node3D, camera: Camera3D, output: String, label: String) -> void:
	await view(game, farm, camera, output, label, Vector3(3.62, 6.51, 2.7), Vector3(0, 3.62, .25))

func view(game: Node3D, farm: Node3D, camera: Camera3D, output: String, label: String, eye: Vector3, target: Vector3) -> void:
	# Scripted camera poses freeze the normal HUD updates.
	game.ui.hide()
	camera.global_position = farm.combine.to_global(eye)
	camera.look_at(farm.combine.to_global(target))
	for frame in 4:
		# A desktop focus change may bring up the pause menu during capture.
		if game.paused:
			game._toggle_pause()
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image.get_size() == Vector2i(1280,800), "Review viewport did not reach its declared size")
	assert(image.save_png(output.path_join(label + ".png")) == OK)
