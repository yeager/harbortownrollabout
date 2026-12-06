extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	var sweeper = game.street_sweeper
	var wheel_rest: Array[Transform3D] = []
	var checked_car := false
	for wheel in sweeper.wheels:
		wheel_rest.append(wheel.transform)

	# Put a pedestrian on the machine's approach before running the circuit.
	var walker: Node3D = game.walker
	var original_pose := walker.transform
	var was_visible := walker.visible
	var approach: Vector3 = sweeper.route.sample_baked(2.0)
	walker.position = approach
	walker.show()
	sweeper.advance(.1)
	if sweeper.distance > .001:
		fail("The sweeper did not yield to a pedestrian")
		return
	walker.transform = original_pose
	walker.visible = was_visible

	sweeper.advance(.1)
	if sweeper.brushes[0].rotation.y <= 0.0 or sweeper.brushes[1].rotation.y >= 0.0:
		fail("Front brushes must counter-rotate when the machine moves")
		return
	for i in sweeper.wheels.size():
		if sweeper.wheels[i].transform == wheel_rest[i]:
			fail("A sweeper wheel did not roll")
			return

	var straddled_curb := false
	var brushes_straddled_curb := false
	while sweeper.distance + .1 * sweeper.SPEED < sweeper.route.get_baked_length():
		var previous: float = sweeper.distance
		sweeper.advance(.1)
		if sweeper.distance <= previous:
			fail("The sweeper could not complete its block under clear conditions")
			return
		var lowest := INF
		var highest := -INF
		for wheel: Node3D in sweeper.wheels:
			var hub := wheel.global_position
			var ground: float = game._surface_height(hub.x, hub.z)
			if absf(hub.y - float(wheel.get_meta("radius")) - ground) > .001:
				fail("A sweeper wheel lost contact with the crossing surface")
				return
			lowest = minf(lowest, ground)
			highest = maxf(highest, ground)
		straddled_curb = straddled_curb or highest - lowest > .06
		var brush_heights: Array[float] = []
		for brush: Node3D in sweeper.brushes:
			var hub := brush.global_position
			var ground: float = game._surface_height(hub.x, hub.z)
			if absf(hub.y - ground - sweeper.BRUSH_GROUND_OFFSET) > .001:
				fail("A brush did not follow its own surface height")
				return
			brush_heights.append(ground)
		brushes_straddled_curb = brushes_straddled_curb or absf(brush_heights[0] - brush_heights[1]) > .06
		var shell: AABB = sweeper.vehicle.global_transform * AABB(Vector3(-.8, .03, -1.88), Vector3(1.6, 2.25, 3.55))
		for solid in game.roadside_solids:
			if shell.intersects(solid):
				fail("Sweeper body intersects a fixed obstacle at %s: %s" % [sweeper.vehicle.position, solid])
				return
		if previous > sweeper.route.get_baked_length() * .65 and not checked_car:
			checked_car = true
			var car: Node3D = game.ambulance
			var car_pose := car.transform
			var car_was_visible := car.visible
			var position: Vector3 = sweeper.route.sample_baked(sweeper.distance + 3.35)
			car.position = position
			car.rotation.y = PI * .5
			car.show()
			var stopped_at: float = sweeper.distance
			sweeper.advance(.1)
			if not is_equal_approx(sweeper.distance, stopped_at):
				fail("The sweeper did not yield to the body of a car ahead")
				return
			car.transform = car_pose
			car.visible = car_was_visible
			sweeper.advance(.1)
			if sweeper.distance <= stopped_at:
				fail("The sweeper did not resume after the car left")
				return
	if not straddled_curb or not brushes_straddled_curb:
		fail("The route did not test wheels and brushes on both levels of the curb")
		return
	var cleaned := [0, 0]
	for leaf in sweeper.debris:
		if not leaf.visible:
			var lane := 0 if leaf.position.z > (sweeper.ROAD_Z + sweeper.WALK_Z) * .5 else 1
			cleaned[lane] += 1
	if not checked_car or cleaned != [22, 22]:
		fail("Expected a complete pass on both surfaces, swept %s" % [cleaned])
		return
	if not check_following_traffic(game, sweeper):
		return
	print("Sweeper yielded, rolled all four wheels and cleared 22 leaves per surface. Following traffic stopped and resumed.")
	if not check_player_job(game, sweeper):
		return
	game._finish_quit(false)

func check_following_traffic(game: Node3D, sweeper: Node3D) -> bool:
	var length: float = sweeper.route.get_baked_length()
	sweeper.distance = length * .75
	sweeper._place()
	var center: Vector3 = sweeper.vehicle.position
	game.ambulance.hide()
	var car: Dictionary = game.traffic_data[1]
	var route := Curve3D.new()
	route.add_point(center + Vector3.RIGHT * 12.0)
	route.add_point(center + Vector3.LEFT * 15.0)
	car.route = route
	car.distance = 0.0
	car.speed = 5.0
	game._place_traffic(car)
	for frame in range(600):
		game._update_traffic(1.0 / 60.0)
		if car.actor.position.x <= center.x + 1.85 + car.length:
			fail("Traffic drove into the rear of the sweeper")
			return false
	var stop_distance: float = car.distance
	if stop_distance < 3.0 or car.speed > .12:
		fail("The following car did not approach and stop behind the sweeper")
		return false
	sweeper.distance = length * .25
	sweeper._place()
	for frame in range(240):
		game._update_traffic(1.0 / 60.0)
	if car.distance <= stop_distance + 2.0:
		fail("The car did not resume after the sweeper left the lane")
		return false
	return true

func fail(message: String) -> void:
	push_error(message)
	quit(1)


func check_player_job(game: Node3D, sweeper: Node3D) -> bool:
	game._on_vehicle_selected(game.SWEEPER)
	game._start_game()
	var coins: int = game.wallet
	var points: int = game.delivery_points
	var receipt := "Leaves cleared."
	var receipts: int = game.phone.delivery_receipts.count(receipt)
	var previous := 0
	Input.action_press("ui_up", .4)
	for frame in 670:
		game._drive(1.0 / 60.0)
		var count: int = sweeper.cleared_job_piles()
		if count != previous:
			if count < sweeper.JOB_LEAF_COUNT:
				var leaf: Node3D = sweeper.next_job_leaf()
				game._refresh_status()
				if not game.mission_marker.visible or game.mission_marker.global_position.distance_to(leaf.global_position) > .05 \
						or game.status_label.text != tr("%d of %d leaf piles swept") % [count, sweeper.JOB_LEAF_COUNT]:
					Input.action_release("ui_up")
					fail("The marker and count did not follow the remaining leaves")
					return false
			previous = count
		if count == sweeper.JOB_LEAF_COUNT:
			break
	# Keep driving past the final pile to check that completion pays only once.
	for frame in 60:
		game._drive(1.0 / 60.0)
	Input.action_release("ui_up")
	if previous != sweeper.JOB_LEAF_COUNT or game.mission_marker.visible or game.wallet != coins + 15 \
			or game.delivery_points != points + 15 or game.phone.delivery_receipts.count(receipt) != receipts + 1 \
			or game.road_checkpoint.get("sweeper_job_cleared", 0) != sweeper.JOB_LEAF_MASK:
		fail("The player sweeper did not clear the path and receive one reward")
		return false
	print("Player sweeper: all twelve piles cleared, marker, checkpoint and single reward verified.")
	return true
