extends SceneTree

func _initialize() -> void:
	call_deferred("check")

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.ambulance.hide()
	var original_traffic: Array = game.traffic_data.duplicate()
	var actor := Node3D.new()
	var blocker := Node3D.new()
	game.add_child(actor)
	game.add_child(blocker)
	var route: Curve3D = game._traffic_circuit(Rect2(0, 0, 48, 35), 2.35, true)
	var item := {"actor":actor,"route":route,"distance":.6,"length":4.0,"width":1.15}
	var other := {"actor":blocker,"length":2.4,"width":.95}
	var position := route.sample_baked(.6)
	var direction := position.direction_to(route.sample_baked(.72))
	actor.transform = Transform3D(Basis(Vector3.UP, atan2(-direction.x, -direction.z)), position)
	blocker.position = position + Vector3(-4.9, 0, 3.8)
	game.traffic_data.clear()
	game.traffic_data.append_array([item, other])
	var empty: Array[AABB] = []
	var half := Vector2(1.15, 4.0)
	var other_half := Vector2(.95, 2.4)
	assert(game._traffic_footprint_depth(actor.transform, half, blocker.transform, other_half) < 0.0)
	# The old forward test allows this step, although rotation drives a side into the car.
	assert(game._moving_vehicle_gap(actor.transform, half, blocker.transform, other_half) > 1.15)
	assert(not game._traffic_turn_pose_clear(item, .15, empty))
	var allowed: float = game._traffic_turn_safe_travel(item, .15, empty)
	assert(allowed >= 0.0 and allowed < .15)
	assert(game._traffic_turn_pose_clear(item, allowed, empty))
	# A stationary parked car and the player require the same protection.
	game.traffic_data.clear()
	game.traffic_data.append(item)
	var parked: Array[AABB] = [AABB(blocker.position - Vector3(.95, 1, 2.4), Vector3(1.9, 3, 4.8))]
	assert(game._traffic_turn_safe_travel(item, .15, parked) < .15)
	game.ambulance.transform = blocker.transform
	game.player_half_size = other_half
	game.ambulance.show()
	assert(game._traffic_turn_safe_travel(item, .15, empty) < .15)
	game.ambulance.hide()
	# The same bend stays free after the other car leaves.
	assert(game._traffic_turn_safe_travel(item, .15, empty) == .15)
	# Straight, parallel passing must retain the existing unmodified motion path.
	var straight := Curve3D.new()
	straight.add_point(Vector3.ZERO)
	straight.add_point(Vector3(0, 0, -50))
	item.route = straight
	item.distance = 1.0
	actor.transform = Transform3D(Basis.IDENTITY, Vector3(0, 0, -1))
	blocker.position = Vector3(2.2, 0, -2)
	game.traffic_data.clear()
	game.traffic_data.append_array([item, other])
	assert(game._traffic_turn_safe_travel(item, .15, empty) == .15)
	# Exercise the actual update path: removing the guard call must fail this check.
	var fire: Dictionary
	for candidate: Dictionary in original_traffic:
		if candidate.model.scene_file_path == "res://vehicles/brandbil.glb":
			fire = candidate
			break
	assert(not fire.is_empty())
	var car: Dictionary = original_traffic[0]
	var translated_route: Curve3D = game._traffic_circuit(Rect2(-200, -120, 48, 35), 2.35, true)
	fire.route = translated_route
	fire.distance = .6
	fire.length = 4.0
	fire.width = 1.15
	fire.speed = 4.0
	fire.cruise = 4.0
	fire.emergency = true
	game._place_traffic(fire)
	var car_position: Vector3 = fire.actor.position + Vector3(-4.9, 0, 3.8)
	var stationary_route := Curve3D.new()
	stationary_route.add_point(car_position + Vector3(0, 0, 10))
	stationary_route.add_point(car_position - Vector3(0, 0, 10))
	car.route = stationary_route
	car.distance = 10.0
	car.length = 2.4
	car.width = .95
	car.speed = 0.0
	car.cruise = 0.0
	car.emergency = true
	game._place_traffic(car)
	for parked_car: Node3D in game.parked_cars:
		parked_car.hide()
	game.traffic_data.clear()
	game.traffic_data.append_array([fire, car])
	game._update_traffic(.05)
	# Route-aware braking may stop before the small remaining clear prefix.
	assert(fire.distance >= .6, "Collision avoidance must not reverse route progress")
	assert(game._traffic_footprint_depth(fire.actor.transform, half, car.actor.transform, other_half) <= .0001,
		"The traffic update rotated the fire-engine body through the stationary car")
	check_placement(game, fire)
	check_placement(game, car)
	var held_distance: float = fire.distance
	game.traffic_data.erase(car)
	game._update_traffic(.05)
	assert(fire.distance > held_distance, "Traffic must resume once the other car leaves")
	check_placement(game, fire)
	# Exercise heading lookahead across the seam, then wrap the centre itself.
	fire.speed = 4.0
	fire.distance = translated_route.get_baked_length() - .11
	game._place_traffic(fire)
	game._update_traffic(.01)
	assert(fire.distance > translated_route.get_baked_length() - .11)
	check_placement(game, fire)
	game._update_traffic(.05)
	assert(fire.distance < .2)
	check_placement(game, fire)
	print("Turning body clearance: traffic, parked car, player and free/parallel passage verified")
	game.traffic_data.clear()
	game._finish_quit(false)

func check_placement(game: Node, vehicle: Dictionary) -> void:
	var pose: Transform3D = vehicle.actor.transform
	game._place_traffic(vehicle)
	assert(vehicle.actor.transform == pose, "Traffic pose differs from the accepted route distance")
