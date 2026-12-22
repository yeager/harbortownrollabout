extends SceneTree

func _initialize() -> void:
	call_deferred("check_release")

func check_release() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.traffic_data.clear()
	var start := Vector3(-200.0, game._surface_height(-200.0, 0.0), 0.0)
	for vehicle: int in [0, game.RECOVERY]:
		game._on_vehicle_selected(vehicle)
		game.ambulance.rotation.y = -PI / 2.0
		game.ambulance.position = start
		var wall := AABB(start + Vector3(game.front_reach + .025, -1.0, -8.0), Vector3(1.0, 3.0, 16.0))
		for direction in [-1.0, 1.0]:
			var motion: Vector3 = game.ambulance.basis.x * direction * .01
			var obstacles: Array[AABB] = [wall]
			var clear: Array[AABB] = []
			var traffic: Array[Dictionary] = []
			var release: Vector3 = game._low_speed_steering_release(motion, obstacles, traffic, [])
			if not release.is_equal_approx(motion):
				printerr("Low-speed release blocked on an open wall edge: ", vehicle, " ", direction,
					" wall=", game._road_body_contact(wall, motion),
					" no_wall=", game._low_speed_steering_release(motion, clear, traffic, []))
				quit(1)
				return
			var side_wall := AABB(start + motion * .5 - Vector3(.3, 1.0, .3), Vector3(.6, 3.0, .6))
			obstacles.append(side_wall)
			if not game._low_speed_steering_release(motion, obstacles, traffic, []).is_zero_approx():
				printerr("Release crossed a second solid: ", vehicle, " ", direction)
				quit(1)
				return
	game._on_vehicle_selected(0)
	game.ambulance.rotation.y = -PI / 2.0
	game.ambulance.position = start
	var barrier := AABB(start + Vector3(game.front_reach + .3, -1.0, -8.0), Vector3(1.0, 3.0, 16.0))
	game.roadside_solids.append(barrier)
	for scenario in ["no_steer", "no_pedal", "fast", "steered"]:
		game.ambulance.rotation.y = -PI / 2.0
		game.ambulance.position = start
		game.speed = 9.0 if scenario == "fast" else 1.0
		game.low_speed_release_distance = 0.0
		game.low_speed_clearance_travel = 0.0
		game.mouse_gas = scenario != "no_pedal"
		game.mouse_steering = 0.0 if scenario == "no_steer" else .6
		for frame in (10 if scenario == "fast" else 180):
			game._drive(1.0 / 60.0)
			if scenario == "fast" and game.speed < .01:
				break
		if scenario == "steered":
			if game.low_speed_release_distance <= .001 or game.low_speed_release_distance > .70001:
				printerr("Driving into a wall did not produce bounded release: ", game.low_speed_release_distance)
				quit(1)
				return
		elif game.low_speed_release_distance > .00001:
			printerr("Release moved without a slow steered pedal: ", scenario, " ", game.low_speed_release_distance)
			quit(1)
			return
	game.roadside_solids.pop_back()
	var rear_barrier := AABB(start + Vector3(-game.rear_reach - 1.3, -1.0, -8.0), Vector3(1.0, 3.0, 16.0))
	game.roadside_solids.append(rear_barrier)
	game.ambulance.rotation.y = -PI / 2.0
	game.ambulance.position = start
	game.speed = -1.0
	game.mouse_gas = false
	game.mouse_brake = true
	game.mouse_steering = .6
	game.low_speed_release_distance = 0.0
	game.low_speed_clearance_travel = 0.0
	for frame in 180:
		game._drive(1.0 / 60.0)
	if game.low_speed_release_distance <= .001:
		printerr("Reverse steering did not release a rear bumper snag")
		quit(1)
		return
	game.mouse_brake = false
	game.roadside_solids.pop_back()
	game.ambulance.rotation.y = -PI / 2.0
	game.ambulance.position = start
	game.speed = 3.0
	game.mouse_gas = true
	game.mouse_steering = 0.0
	game.low_speed_release_distance = .7
	game.low_speed_clearance_travel = 0.0
	for frame in 30:
		game._drive(1.0 / 60.0)
	if game.low_speed_release_distance > .00001:
		printerr("Release cap did not reset after clear travel")
		quit(1)
		return
	print("Low-speed steering release passed for ambulance and recovery truck in both directions")
	game._finish_quit(false)
