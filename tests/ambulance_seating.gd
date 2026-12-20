extends "res://tests/doctor_seating.gd"

func run() -> void:
	await check_cabin("ambulance")

func check_cabin(kind: String) -> void:
	var fire := kind == "fire"
	var ambulance := kind == "ambulance"
	var leg_name := " fire engine legs" if fire else (" ambulance legs" if ambulance else " police SUV legs")
	var radius := .168 if fire else (.159 if ambulance else .157)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.mode = "menu"
	game._on_vehicle_selected({"fire": 2, "ambulance": 0, "patrol": game.XC60_POLICE}[kind])
	await game._start_game()
	game.set_process(false)
	if fire:
		# Exercise the real random seat selection with all three seats occupied.
		game.free_drive = true
		var old: Node = game.vehicle_model.get_node_or_null("FreeDrivePassengers")
		if old:
			old.free()
		game.traffic_occupant_random.seed = 79
		game._sync_player_passengers()
		assert(game.vehicle_model.get_node("FreeDrivePassengers").get_child_count() == 3)
	var driver: Node3D = game.road_driver
	var car: Node3D = game.ambulance
	var wheel: Node3D = game.cabin_wheel
	var rest := wheel.basis
	var stream: FileAccess
	if "--clearance" in OS.get_cmdline_user_args():
		stream = FileAccess.open("user://" + kind + ".bin", FileAccess.WRITE)
		assert(stream != null)
	var visual := "--visual" in OS.get_cmdline_user_args()
	if visual:
		for layer in game.find_children("*", "CanvasLayer", true, false):
			layer.hide()
		for group in [driver, wheel]:
			for part in group.find_children("*", "MeshInstance3D", true, false):
				part.layers = 1 << 18
		game.camera.cull_mask = 1 << 18
		game.camera.global_position = car.to_global(Vector3(-1.95,1.62,-1.85) if ambulance else Vector3(-1.78,1.3,-.90))
		game.camera.look_at(car.to_global(Vector3(-.50,1.48,-1.08) if ambulance else Vector3(-.43,1.18,-.34)))
		if fire:
			for pattern in ["Crew seat*", "Crew cab floor", "Moulded rubber cab floor liner", "Pumper steering column", "Driver instrument binnacle", "Crew dashboard top", "Instrument binnacle base"]:
				for part in game.vehicle_model.find_children(pattern, "MeshInstance3D", true, false):
					part.layers = 1 << 18
			game.camera.global_position = car.to_global(Vector3(-2.10, 2.12, -3.12))
			game.camera.look_at(car.to_global(Vector3(-.57, 1.99, -2.63)))
		game.camera.fov = 55
	for alma in [false,true,false]:
		game._select_player_profile(alma, false)
		var who := "Alma" if alma else "Axel"
		var legs := driver.get_node(who + leg_name)
		assert(legs.is_visible_in_tree())
		if ambulance or fire:
			assert(game.cabin_wheel_axis.y > .4)
			for boot in legs.find_children("*boot", "MeshInstance3D", false, false):
				var bounds: AABB = (car.global_transform.affine_inverse() * boot.global_transform) * boot.get_aabb()
				assert(absf(bounds.position.y - (1.577 if fire else .8525)) < .001)
		print(who, " face ", car.to_local(driver.get_node("Face").global_position), " wheel ", car.to_local(wheel.global_position))
		for turn in [1.0, .75, .5, .25, -1.0, -.75, -.5, -.25, 0.0]:
			game.steering = turn
			game._drive(0.0)
			var rotation := wheel.basis.get_rotation_quaternion().angle_to(rest.get_rotation_quaternion())
			assert(is_equal_approx(rotation, absf(turn) * deg_to_rad(33)))
			if stream:
				stream.store_pascal_string(who + " " + str(turn))
				capture_meshes(stream, car, driver, "driver")
				capture_meshes(stream, car, game.vehicle_model, "car")
			for arm in driver.get_meta("arms"):
				var upper: Vector3 = -arm.get_child(0).basis.y
				var lower: Vector3 = -arm.get_node("Forearm").basis.y
				var bend := rad_to_deg(upper.angle_to(lower))
				assert(bend > 20 and bend < 95)
				var palm := wheel.to_local(arm.get_node("Hand").to_global(game.PALM_GRIP))
				assert(absf(palm.length() - radius) < .001)
				assert(absf(palm.dot(game.cabin_wheel_axis)) < .001)
				assert(palm.x * arm.position.x * (1 if ambulance or fire else -1) > 0 and palm.y > 0)
			if visual and turn in [1.0, -1.0, 0.0]:
				for frame in 3:
					await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("user://" + who + str(turn) + ".png")
	if fire and visual:
		var crew: Node3D = game.vehicle_model.get_node("FreeDrivePassengers")
		for part in crew.find_children("*", "MeshInstance3D", true, false):
			part.layers = 1 << 18
		for side in [-1, 1]:
			game.camera.global_position = car.to_global(Vector3(side * 2.45, 2.42, -2.35))
			game.camera.look_at(car.to_global(Vector3(side * .48, 1.99, -2.08)))
			for frame in 3:
				await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://crew" + str(side) + ".png")
	if stream:
		stream.close()
	game._finish_quit(false)
