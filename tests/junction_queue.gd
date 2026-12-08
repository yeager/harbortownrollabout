extends SceneTree

func _initialize() -> void:
	call_deferred("check")

func fail(reason: String) -> void:
	printerr(reason)
	quit(1)

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.TAXI)
	game._start_game()
	game.set_process(false)
	var original_traffic: Array = game.traffic_data.duplicate()
	if not check_depot_cyclist_release(game):
		return
	# A square world-space box around a diagonal vehicle intrudes into the next lane.
	var diagonal := Basis(Vector3.UP, PI * .25)
	var pose := Transform3D(diagonal, Vector3.ZERO)
	var next_lane := diagonal * Vector3(2.3, 0.0, -3.0)
	var same_lane := diagonal * Vector3(0.0, 0.0, -5.0)
	if not is_inf(game._forward_traffic_gap(pose, 2.0, .9, next_lane, Vector2(.9, 2.0), diagonal)):
		fail("A turn in the next lane falsely blocked a diagonal vehicle")
		return
	if not is_equal_approx(game._forward_traffic_gap(pose, 2.0, .9, same_lane, Vector2(.9, 2.0), diagonal), 1.0):
		fail("A diagonal vehicle did not see its leader in the same lane")
		return
	var line: float = game.street_signals.BOULEVARD_STOP_DISTANCE
	game.street_signals.phase = 0
	game.traffic_data.clear()
	var blocker: Node3D = game._spawn_traffic("res://vehicles/traffic_suv_blue.glb", 18.5, 2.35, 1.0, 0.0)
	var queue: Dictionary = game.traffic_data[0]
	var start := Vector3(-27, -.02, 2.35)
	game.ambulance.position = start
	game.ambulance.rotation.y = -PI / 2
	game.speed = 6.0
	game.mouse_gas = true
	for tick in 100:
		game._drive(.05)
	var front: float = game.ambulance.position.x + game.front_reach
	if front > -line or front < -line - .45 or absf(game.speed) > .05 or not game.waiting_for_clear_crossing:
		fail("Player did not wait outside a junction blocked on green: %f" % front)
		return
	blocker.position.x = 39.0
	game.street_signals.phase = 3
	for tick in 60:
		game._drive(.05)
	if game.ambulance.position.x + game.front_reach > -line or absf(game.speed) > .05:
		fail("Player entered on red when the outlet cleared")
		return
	game.street_signals.phase = 0
	for tick in 160:
		game._drive(.05)
	if game.ambulance.position.x <= line:
		fail("Player did not proceed when the exit opened: %s, speed %s" % [game.ambulance.position, game.speed])
		return

	game.ambulance.hide()
	blocker.position.x = 18.5
	var follower: Node3D = game._spawn_traffic("res://vehicles/traffic_suv_blue.glb", start.x, start.z, 1.0, 6.0)
	var follower_data: Dictionary = game.traffic_data[1]
	var path := Curve3D.new()
	path.add_point(start)
	path.add_point(Vector3(43, -.02, 2.35))
	follower_data.route = path
	follower_data.distance = 0.0
	queue.route = path
	queue.distance = start.distance_to(blocker.position)
	game._place_traffic(follower_data)
	game._place_traffic(queue)
	for tick in 160:
		game._update_traffic(.05)
	front = follower.position.x + float(follower_data.length)
	if front > -line or front < -line - .65 or float(follower_data.speed) > .05:
		fail("Ambient traffic did not wait outside the blocked junction: %f, speed %f" % [front, follower_data.speed])
		return
	queue.distance = 66.0
	game._place_traffic(queue)
	for tick in 160:
		game._update_traffic(.05)
	if follower.position.x <= line:
		fail("Ambient traffic stayed stopped when the exit opened")
		return

	game.traffic_data.clear()
	game.traffic_data.append(queue)
	queue.distance = start.distance_to(Vector3(18.5, 0.0, start.z))
	game._place_traffic(queue)
	game.vehicle_index = 0
	game._load_vehicle_model()
	game.ambulance.show()
	game.ambulance.position = start
	game.ambulance.rotation.y = -PI / 2
	game.speed = 6.0
	game.lights_on = true
	game.street_signals.phase = 3
	for tick in 100:
		game._drive(.05)
	if game.ambulance.position.x + game.front_reach > -line or absf(game.speed) > .05 or not game.waiting_for_clear_crossing:
		fail("Responding player ambulance entered a blocked junction on red")
		return
	queue.distance = 66.0
	game._place_traffic(queue)
	for tick in 160:
		game._drive(.05)
	if game.ambulance.position.x <= line:
		fail("Responding ambulance did not cross once the red-light junction cleared")
		return

	# This eastbound route turns onto the southbound leg, where the queue sits.
	var corner := Curve3D.new()
	corner.add_point(Vector3(-23, 0, 2.35))
	corner.add_point(Vector3(-2.35, 0, 2.35))
	corner.add_point(Vector3(-2.35, 0, 30))
	var exit_obstacles: Array[AABB] = [AABB(Vector3(-3.15, -1, 10), Vector3(1.6, 3, 4))]
	var right := Vector3.RIGHT
	var lights = game.street_signals
	if is_inf(lights.junction_queue_gap(corner.get_point_position(0), right, 2.0, 4.0, .9, exit_obstacles, corner)):
		fail("A turning route did not check the street it joins")
		return
	if not is_inf(lights.junction_queue_gap(corner.get_point_position(0), right, 2.0, 4.0, .9, exit_obstacles)):
		fail("A side street queue also blocked the unobstructed straight lane")
		return
	game.ambulance.hide()
	game.traffic_data.clear()
	var crossing: Dictionary = lights.tram_crossings[0]
	var center: Vector3 = crossing.center
	var across: Vector3 = crossing.across
	var rail_start := center - across * 19.0
	var patrol: Node3D = game._spawn_traffic("res://vehicles/polisbil.glb", rail_start.x, rail_start.z, 1.0, 6.0)
	var patrol_state: Dictionary = game.traffic_data[0]
	patrol_state.emergency = true
	var track_approach := Curve3D.new()
	track_approach.add_point(rail_start)
	track_approach.add_point(center + across * 24.0)
	patrol_state.route = track_approach
	patrol_state.distance = 0.0
	game._place_traffic(patrol_state)
	for sections: Array in [game.tram.sections, game.tram.return_sections]:
		for section: Node3D in sections:
			section.position = Vector3(0,0,-2000)
	var tram_cab: Node3D = game.tram.sections[0]
	tram_cab.transform = Transform3D(Basis.looking_at(crossing.tangent), center)
	for tick in 160:
		game._update_traffic(.05)
	var patrol_front := (patrol.position - center).dot(across) + float(patrol_state.length)
	if patrol_front > -float(lights.SIDE_LINE) or patrol_front < -float(lights.SIDE_LINE) - .65:
		fail("Responding police did not stop before the occupied tram crossing: %f" % patrol_front)
		return
	tram_cab.position = Vector3(0,0,-2000)
	for tick in 200:
		game._update_traffic(.05)
		if (patrol.position - center).dot(across) > 0.0:
			break
	if (patrol.position - center).dot(across) <= 0.0:
		fail("Responding police did not proceed after clearance: %s vs %s, speed %s" % [patrol.position, center, patrol_state.speed])
		return
	print("Responding police waited for the tram and continued once the rails cleared.")
	print("Player, ambient traffic, responding ambulance and turning route kept the junction clear until their exits opened.")
	if not check_recovery_at_turn(game, original_traffic):
		return
	if not check_depot_queue_cycle(game, original_traffic):
		return
	game._finish_quit(false)

func check_recovery_at_turn(game, original_traffic: Array) -> bool:
	var turning: Dictionary = {}
	var queued: Dictionary = {}
	for item: Dictionary in original_traffic:
		if item.model.scene_file_path.ends_with("/ambulance.glb"):
			turning = item
		elif item.model.scene_file_path.ends_with("/a_traktor.glb"):
			queued = item
	if turning.is_empty() or queued.is_empty():
		fail("The stopped junction needs the ambulance and A-tractor")
		return false
	game.traffic_data.assign([turning, queued])
	turning.distance = turning.route.get_closest_offset(Vector3(1.268073, 0, .901373))
	queued.distance = queued.route.get_closest_offset(Vector3(-2.317966, 0, -1.913207))
	for item in game.traffic_data:
		item.speed = 0.0
		game._place_traffic(item)
	game.vehicle_index = game.RECOVERY
	game._load_vehicle_model()
	game.ambulance.show()
	game.free_drive = false
	game.recovery_leg = 3
	game._sync_recovery()
	game.ambulance.position = Vector3(9.433868, -.02, -2.350017)
	game.ambulance.rotation.y = PI / 2.0
	game.gentle_driving = true
	game.allow_crashes = false
	game.speed = .5
	game.mouse_gas = true
	var assisted_stop: Vector3 = game.ambulance.position
	game._drive(.05)
	if game.message != game.BACK_UP_FOR_TRAFFIC or absf(game.speed) > .01 \
			or not game.ambulance.position.is_equal_approx(assisted_stop):
		fail("Assisted driving must show the backing hint while stopping short of the ambulance")
		return false
	game.message = ""
	game.allow_crashes = true
	game.speed = .5
	game.mouse_gas = true
	game._drive(.05)
	if game.message != game.BACK_UP_FOR_TRAFFIC:
		fail("The player should get a backing hint at the stopped ambulance")
		return false
	var ambulance_start: Vector3 = turning.actor.position
	var tractor_start: Vector3 = queued.actor.position
	for tick in 20:
		game._update_traffic(.05)
	if turning.actor.position.distance_to(ambulance_start) > .05:
		fail("The ambulance should wait while its path is blocked")
		return false
	game.mouse_gas = false
	game.mouse_brake = true
	for tick in 45:
		game._drive(.05)
	game.mouse_brake = false
	for tick in 100:
		game._update_traffic(.05)
	if turning.actor.position.distance_to(ambulance_start) < 6.0 or queued.actor.position.distance_to(tractor_start) < 3.0:
		fail("The ambulance and the A-tractor must continue when the tow truck backs up")
		return false
	print("The loaded tow truck received a backing hint and let the ambulance and A-tractor through.")
	return true


func check_depot_cyclist_release(game) -> bool:
	var fire: Dictionary = {}
	for item: Dictionary in game.traffic_data:
		if item.model.scene_file_path == "res://vehicles/brandbil.glb":
			fire = item
			break
	if fire.is_empty():
		fail("The depot crossing needs the responding fire engine")
		return false
	game.ambulance.position = Vector3(-72.31, -.02, 2.35)
	game.ambulance.rotation.y = -PI * .5
	# Start behind the crossing without placing the fire engine’s nose in the bicycle lane.
	var approach_point := Vector3(-64.52, 0, 2.35)
	fire.distance = fire.route.get_closest_offset(approach_point)
	game._place_traffic(fire)
	var line: float = fire.actor.position.x
	game._update_traffic(.05)
	if fire.actor.position.x > line + .01 or fire.speed > .05:
		fail("The fire engine did not yield to the cyclist already in the crossing")
		return false
	for frame in 100:
		game._update_traffic(.05)
	if fire.actor.position.x < line + 4.0 or fire.speed <= .05:
		fail("The fire engine did not continue after the cyclist cleared the crossing")
		return false
	print("The fire engine waited for the cyclist at the depot crossing and then released the queue.")
	var cruiser: Dictionary = {}
	for item: Dictionary in game.traffic_data:
		if item.model.scene_file_path == "res://vehicles/raggarbil.glb":
			cruiser = item
			break
	if cruiser.is_empty():
		fail("The depot crossing needs the cruiser")
		return false
	fire.distance = fire.route.get_closest_offset(approach_point)
	fire.speed = 0.0
	game._place_traffic(fire)
	cruiser.distance = cruiser.route.get_closest_offset(Vector3(-54.26744, 0, -1.410901))
	cruiser.speed = 0.0
	game._place_traffic(cruiser)
	game._update_traffic(.05)
	if fire.actor.position.x > line + .01 or fire.speed > .05:
		fail("The fire engine entered while the cruiser was still turning")
		return false
	for frame in 140:
		game._update_traffic(.05)
	if fire.actor.position.x < line + 4.0 or fire.speed <= .05:
		fail("The turning cruiser held the fire engine after the crossing was clear")
		return false
	print("The fire engine also released the queue after the cruiser finished turning.")
	return true

func check_depot_queue_cycle(game, original_traffic: Array) -> bool:
	var poses := {
		"res://vehicles/raggarbil.glb": Vector3(-53.419, -.02, -.4835),
		"res://vehicles/ambulance.glb": Vector3(-57.35, -.02, -3.526),
		"res://vehicles/brandbil.glb": Vector3(-58.195, -.02, 2.35),
	}
	game.traffic_data = original_traffic.filter(func(item: Dictionary): return poses.has(item.model.scene_file_path))
	if game.traffic_data.size() != 3:
		fail("The depot queue fixture needs its three original routes")
		return false
	game.ambulance.rotation.y = -PI * .5
	game.ambulance.position = Vector3(-67.184, -.02, 2.352)
	game.speed = 0.0
	var origins: Array[Vector3] = []
	for item: Dictionary in game.traffic_data:
		item.distance = item.route.get_closest_offset(poses[item.model.scene_file_path])
		item.speed = 0.0
		item.yield_target = 0.0
		item.yield_offset = 0.0
		item.junction_reverse = 0.0
		item.junction_wait = 0.0
		game._place_traffic(item)
		origins.append(item.actor.position)
	var obstruction := AABB(Vector3(-58.45, -1.0, -9.0), Vector3(2.2, 3.0, 1.0))
	game.roadside_solids.append(obstruction)
	for frame in 60:
		game._update_traffic(.05)
	for item: Dictionary in game.traffic_data:
		if item.junction_reverse > 0.0:
			fail("Traffic must not reverse when the route behind it is blocked")
			return false
	game.roadside_solids.erase(obstruction)
	var reversed := false
	for frame in 300:
		game._update_traffic(.05)
		reversed = reversed or game.traffic_data.any(func(item: Dictionary): return item.junction_reverse > 0.0)
		for index in game.traffic_data.size():
			var first: Dictionary = game.traffic_data[index]
			for other_index in range(index + 1, game.traffic_data.size()):
				var second: Dictionary = game.traffic_data[other_index]
				var offset: Vector3 = first.actor.position - second.actor.position
				var contact: Vector3 = game._traffic_body_contact(offset, -offset.normalized() * .0001,
					first.actor.basis, Vector2(first.width, first.length),
					second.actor.basis, Vector2(second.width, second.length))
				if contact.is_finite() and is_zero_approx(contact.y):
					fail("Vehicles touched while clearing the depot queue")
					return false
	for index in game.traffic_data.size():
		if not reversed or game.traffic_data[index].actor.position.distance_to(origins[index]) < 5.0:
			fail("The depot queue did not disperse after the reversing path cleared")
			return false
	print("The three-vehicle depot queue stayed put with a rear obstruction and cleared once it was removed.")
	return true
