extends SceneTree
## Drive the full SandCat route from its rear bay through the police vehicle gate.

const STEP := 1.0 / 60.0

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	# Let newly created viewport textures complete one draw before the rapid
	# scripted vehicle and lighting transitions.
	if DisplayServer.get_name() != "headless":
		await process_frame
		await RenderingServer.frame_post_draw
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	game.mode = "menu"
	game._on_vehicle_selected(game.SANDCAT)
	game.free_drive = true
	await game._start_game()
	game.set_process(false)
	var yard: Node3D = game.find_child("PoliceVehicleYard", true, false)
	var gate: Node3D = yard.get_node("PoliceVehicleGate")
	var gate_closed := gate.position
	var start := yard.to_local(game.ambulance.position)
	if game.vehicle_index != game.SANDCAT or start.distance_to(Vector3(-1.6, -.06, -15.7)) > .1:
		fail(game, "SandCat must start in its police yard bay")
		return
	# Turn from the rear bay, then shift right of the pedestrian/walking-aid
	# approach before entering the wide vehicle opening.
	var targets := [Vector3(5.5, 0, -15.6), Vector3(9.2, 0, -10.0),
		Vector3(10.5, 0, -3.0), Vector3(10.5, 0, 10.5)]
	var waypoint := 0
	var gate_open_before_bumper := false
	Input.action_press("ui_up", .25)
	for frame in 1800:
		var offset: Vector3 = yard.to_global(targets[waypoint]) - game.ambulance.position
		offset.y = 0
		if offset.length() < 1.0:
			waypoint += 1
			if waypoint == targets.size():
				break
			offset = yard.to_global(targets[waypoint]) - game.ambulance.position
			offset.y = 0
		var forward: Vector3 = -game.ambulance.global_basis.z
		game.mouse_steering = clampf(-forward.signed_angle_to(offset, Vector3.UP) * 2.5, -1.0, 1.0)
		game._update_police_gates(STEP)
		game._drive(STEP)
		var local: Vector3 = yard.to_local(game.ambulance.position)
		if local.z + game.front_reach >= 7.75 and local.z < 8.0:
			gate_open_before_bumper = gate.position.x < gate_closed.x - 5.3
	Input.action_release("ui_up")
	game.mouse_steering = 0.0
	var finish := yard.to_local(game.ambulance.position)
	if waypoint != targets.size() or finish.z <= 8.5 or not gate_open_before_bumper:
		fail(game, "SandCat did not cross the fully opened gate: position %s, waypoint %d" % [finish, waypoint])
		return
	if not await capture(game, yard):
		fail(game, "SandCat exit image could not be saved")
		return
	print("SandCat bay-to-street drive and police vehicle gate passed")
	game._finish_quit(false)

func capture(game, yard: Node3D) -> bool:
	if DisplayServer.get_name() == "headless": return true
	var path := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--image="):
			path = argument.trim_prefix("--image=")
	if path.is_empty(): return true
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	game.ui.hide()
	game.time_mode = 0
	game._update_daylight(0)
	game.camera.global_position = yard.to_global(Vector3(17.5, 6.0, 18.0))
	game.camera.look_at(yard.to_global(Vector3(9.8, 1.1, 7.8)))
	game.camera.fov = 70
	for frame in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image().save_png(path) == OK

func fail(game, message: String) -> void:
	printerr(message)
	game._finish_quit(false)
	quit(1)
