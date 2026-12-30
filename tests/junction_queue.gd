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
	# Controlled depot fixtures retain their neighbourhood circuits; live avenue contacts have a separate regression.
	for item: Dictionary in game.traffic_data:
		var route: Curve3D = item.route
		if route.has_meta("tram_carriageway"):
			item.route = game._rect_traffic_circuit(route.get_meta("traffic_block"),
				route.get_meta("traffic_lane"), route.get_meta("traffic_outside"))
			game._place_traffic(item)
	if "--emergency-crossing-only" in OS.get_cmdline_user_args():
		if check_emergency_crossing(game):
			game._finish_quit(false)
		return
	if "--bicycle-edge-only" in OS.get_cmdline_user_args():
		if check_bicycle_lane_edge(game):
			game._finish_quit(false)
		return
	if "--unsignalized-only" in OS.get_cmdline_user_args():
		if check_unsignalized_junction(game):
			game._finish_quit(false)
		return
	var original_traffic: Array = game.traffic_data.duplicate()
	if "--depot-cycle-only" in OS.get_cmdline_user_args():
		if check_depot_queue_cycle(game, original_traffic) and check_blocked_depot_outlet(game):
			game._finish_quit(false)
		return
	if not check_waypoints_are_not_junctions(game) or not check_bridge_ramp_braking(game) or not check_depot_cyclist_release(game):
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
	for changes_to_red in [false, true]:
		# Exercise the optional strict-stop setting when the outlet clears on red.
		game.allow_red_lights = not changes_to_red
		game.street_signals.phase = 0
		blocker.position.x = 18.5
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
		if changes_to_red:
			game.street_signals.phase = 3
			for tick in 60:
				game._drive(.05)
			if game.ambulance.position.x + game.front_reach > -line or absf(game.speed) > .05:
				fail("Player entered on red when the outlet cleared")
				return
			game.street_signals.phase = 0
		else:
			game._drive(.05)
			if game.waiting_for_clear_crossing or game.speed <= .05:
				fail("The cleared junction still held the player during the same green phase")
				return
			print("The player started moving within the first update after the outlet cleared on green.")
		for tick in 160:
			game._drive(.05)
		if game.ambulance.position.x <= line:
			fail("Player did not proceed when the exit opened: %s, speed %s" % [game.ambulance.position, game.speed])
			return
	game.allow_red_lights = true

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
	var front := follower.position.x + float(follower_data.length)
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
	var occupied_rails: Array[AABB] = game.tram.rail_bounds()
	for tick in 160:
		game._update_traffic(.05)
		var patrol_bounds: AABB = game._traffic_bounds(patrol_state)
		for rail_body in occupied_rails:
			if patrol_bounds.intersects(rail_body):
				fail("Responding police overlapped the tram at approach tick %d" % tick)
				return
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
	if not check_moving_tram(game, crossing, patrol_state):
		return
	print("Player, ambient traffic, responding ambulance and turning route kept the junction clear until their exits opened.")
	if not check_recovery_at_turn(game, original_traffic):
		return
	if not check_depot_queue_cycle(game, original_traffic) or not check_blocked_depot_outlet(game):
		return
	if not check_unsignalized_junction(game):
		return
	game._finish_quit(false)

func check_unsignalized_junction(game: Node3D) -> bool:
	const STEP := .05
	const CENTER := Vector3(48, 0, 0)
	const ROAD_LANE := 2.35
	var graph: AStar2D = game.navigator.graph
	var junction := graph.get_closest_point(Vector2(CENTER.x, CENTER.z))
	if graph.get_point_connections(junction).size() != 4:
		fail("The unsignalized fixture must use a four-way street junction")
		return false
	game.ambulance.hide()
	game.traffic_data.clear()
	var directions: Array[Vector3] = [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK]
	var cars: Array[Dictionary] = []
	var cleared := PackedFloat32Array([-1.0, -1.0, -1.0])
	for index in directions.size():
		var heading := directions[index]
		var lane := CENTER + heading.cross(Vector3.UP) * ROAD_LANE
		var start := lane - heading * (14.0 + index * 2.0)
		game._spawn_traffic("res://vehicles/traffic_suv_blue.glb", start.x, start.z, heading.x, 5.0)
		var car: Dictionary = game.traffic_data.back()
		var route := Curve3D.new()
		route.add_point(start)
		route.add_point(lane + heading * 30.0)
		car.route = route
		car.distance = 0.0
		game._place_traffic(car)
		cars.append(car)
	for tick in 240:
		game._update_traffic(STEP)
		for i in cars.size():
			var body: AABB = game._traffic_bounds(cars[i])
			for j in range(i + 1, cars.size()):
				if body.intersects(game._traffic_bounds(cars[j])):
					fail("Traffic bodies overlapped at the unsignalized junction")
					return false
			var position: Vector3 = cars[i].actor.position
			if cleared[i] < 0 and (position - CENTER).dot(directions[i]) > 7.5:
				cleared[i] = (tick + 1) * STEP
		if cleared[0] >= 0 and cleared[1] >= 0 and cleared[2] >= 0:
			print("Three approaches cleared the unsignalized junction in seconds: ", cleared)
			return true
	fail("Traffic stayed behind at the unsignalized junction: %s" % str(cleared))
	return false

func check_waypoints_are_not_junctions(game: Node) -> bool:
	var graph: AStar2D = game.navigator.graph
	var lights: Node3D = game.street_signals
	var signal_centers: Array = [Vector3.ZERO, lights.SHOP_CROSSING] + lights.EAST_CROSSINGS
	for crossing in lights.tram_crossings:
		signal_centers.append(crossing.center)
	var checked := 0
	for id in graph.get_point_ids():
		if graph.get_point_connections(id).size() != 2:
			continue
		var point := graph.get_point_position(id)
		var center := Vector3(point.x, 0, point.y)
		if signal_centers.has(center):
			continue
		for zone: AABB in lights.junction_boxes:
			if zone.get_center().is_equal_approx(center):
				fail("An ordinary road waypoint has a junction stop at %s" % center)
				return false
		checked += 1
	if checked == 0:
		fail("No ordinary navigation waypoints were available for the test")
		return false
	print("Ordinary road waypoints without a junction stop: ", checked)
	return true


func check_bridge_ramp_braking(game: Node) -> bool:
	var original_traffic: Array = game.traffic_data.duplicate()
	var original_pose: Transform3D = game.ambulance.transform
	var original_snow: float = game.weather.snow
	var original_phase: int = game.street_signals.phase
	var minimum_gap := INF
	game.street_signals.phase = 0
	game.traffic_data.clear()
	var follower: Node3D = game._spawn_traffic("res://vehicles/traffic_suv_blue.glb", 50.0, 2.35, 1.0, 8.0)
	var state: Dictionary = game.traffic_data[0]
	for snow: float in [0.0, .95]:
		game.weather.snow = snow
		for center_z: float in [0.0, -48.0]:
			for direction: float in [-1.0, 1.0]:
				var z := center_z + direction * 2.35
				var crest: float = game.HIGH_BRIDGE_X[1 if direction > 0 else 2]
				var start_x: float = game.HIGH_BRIDGE_X[0 if direction > 0 else 3]
				var end_x := crest + direction * 10.0
				var obstacle_x: float = crest + direction * (game.player_half_size.y + .35)
				game.ambulance.position = Vector3(obstacle_x, game._surface_height(obstacle_x, z), z)
				game.ambulance.rotation.y = -direction * PI * .5
				game.ambulance.show()
				var path := Curve3D.new()
				path.add_point(Vector3(start_x, 0, z))
				path.add_point(Vector3(end_x, 0, z))
				state.route = path
				state.distance = 0.0
				state.speed = 8.0
				game._place_traffic(state)
				for tick in 240:
					game._update_traffic(.05)
					var front := follower.position.x + direction * float(state.length)
					var gap: float = (obstacle_x - front) * direction - game.player_half_size.y
					minimum_gap = minf(minimum_gap, gap)
					if (front - crest) * direction > .01:
						fail("A traffic car passed the crest with the lane blocked at z=%s, snow=%s" % [z, snow])
						return false
				if absf(float(state.speed)) > .10 or absf(follower.position.x - start_x) < 3.0:
					fail("The traffic car did not approach and stop on the ramp at z=%s, snow=%s" % [z, snow])
					return false
				var stopped_x := follower.position.x
				game.ambulance.hide()
				for tick in 160:
					game._update_traffic(.05)
					if (follower.position.x - crest) * direction > 0.0:
						break
				if (follower.position.x - stopped_x) * direction < .5 or (follower.position.x - crest) * direction <= 0.0:
					fail("The traffic car stayed stopped after the ramp cleared")
					return false
	game.traffic_data.assign(original_traffic)
	follower.queue_free()
	game.ambulance.transform = original_pose
	game.ambulance.show()
	game.weather.snow = original_snow
	game.street_signals.phase = original_phase
	print("Traffic stopped before both crests in both directions, on dry pavement and snow. Minimum bumper gap: %.2f m." % minimum_gap)
	return true


func check_moving_tram(game, crossing: Dictionary, patrol: Dictionary) -> bool:
	var train = game.tram
	var length: float = train.track.get_baked_length()
	approach_tram_crossing(game, crossing)
	patrol.distance = 6.0
	patrol.speed = 6.0
	game._place_traffic(patrol)
	var initial_train_distance: float = train.distance
	var center: Vector3 = crossing.center
	var across: Vector3 = crossing.across
	for tick in 400:
		train.advance(.05, false, 0.0, 0.0)
		var rails: Array[AABB] = train.rail_bounds()
		var before: AABB = game._traffic_bounds(patrol)
		game._update_traffic(.05)
		var after: AABB = game._traffic_bounds(patrol)
		for rail_body in rails:
			if before.intersects(rail_body) or after.intersects(rail_body):
				fail("Tram and responding police overlapped at simulation step %d" % tick)
				return false
		if (patrol.actor.position - center).dot(across) > 8.0:
			if fposmod(train.distance - initial_train_distance, length) <= 14.0:
				fail("The police passed before the moving tram traversed the crossing")
				return false
			print("Moving tram and responding police both cleared the crossing without overlap.")
			return check_tram_yields(game, crossing, patrol, false) and check_tram_yields(game, crossing, patrol, true)
	fail("The police did not clear the crossing after the moving tram")
	return false

func approach_tram_crossing(game, crossing: Dictionary, centre_gap := 7.0) -> void:
	var train = game.tram
	var length: float = train.track.get_baked_length()
	train.distance = fposmod(float(crossing.offset) - centre_gap, length)
	train.next_stop = 0
	for index in train.stops.size():
		if fposmod(train.stops[index] - train.distance, length) < train.distance_to_next_stop():
			train.next_stop = index
	train.dwell = 0.0
	train.velocity = 7.0
	train.place_sections()
	crossing.stage = game.street_signals.Stage.BOULEVARD
	crossing.timer = 0.0

func check_tram_yields(game, crossing: Dictionary, patrol: Dictionary, returning: bool) -> bool:
	var train = game.tram
	approach_tram_crossing(game, crossing, train.signal_extents().x + 7.0)
	var length: float = train.track.get_baked_length()
	var start: float = train.distance
	var direction := "forward"
	if returning:
		direction = "return"
		for section: Node3D in train.sections:
			section.position = Vector3(0, 0, -2000)
		# Hold the other tram while the return service approaches the crossing.
		train.dwell = train.STOP_DURATION
		length = train.return_track.get_baked_length()
		start = fposmod(float(crossing.return_offset) - train.signal_extents(true).x - 7.0, length)
		train.return_distance = start
		train.return_velocity = 7.0
		train.return_waiting = false
		train.return_stop = 0
		for index in train.return_stops.size():
			if fposmod(train.return_stops[index] - start, length) < fposmod(train.return_stops[train.return_stop] - start, length):
				train.return_stop = index
		if train.long_return_bogies.is_empty():
			train._place_train(train.return_track, start, train.return_sections, train.return_gangways)
		else:
			train.Articulation.place(train.return_track, start, length, train.return_sections,
				train.long_return_joints, train.long_return_bogies)
	patrol.distance = patrol.route.get_closest_offset(crossing.center)
	patrol.speed = 0.0
	game._place_traffic(patrol)
	var blocked_lane: AABB = game._traffic_bounds(patrol)
	for tick in 80:
		train.advance(.05, false, 0.0, 0.0)
		for body: AABB in train.rail_bounds():
			if body.intersects(blocked_lane):
				fail("The %s tram overlapped the police car already on the tracks at step %d" % [direction, tick])
				return false
	var distance: float = train.return_distance if returning else train.distance
	var speed: float = train.return_velocity if returning else train.velocity
	if fposmod(distance - start, length) < .25 or speed > .05:
		fail("The %s tram did not approach and stop at the occupied crossing" % direction)
		return false
	patrol.distance = patrol.route.get_baked_length()
	game._place_traffic(patrol)
	for tick in 160:
		train.advance(.05, false, 0.0, 0.0)
		distance = train.return_distance if returning else train.distance
		if fposmod(distance - start, length) > train.signal_extents(returning).x + 14.0:
			print("The %s tram waited for the police car already on the tracks and restarted after clearance." % direction)
			return true
	fail("The %s tram did not restart after the crossing cleared" % direction)
	return false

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
	# Leave room between the longer fire engine and the cyclist already crossing.
	fire.distance = fire.route.get_closest_offset(Vector3(-64.25, 0, 2.35))
	game._place_traffic(fire)
	var line: float = fire.actor.position.x
	game._update_traffic(.05)
	if fire.actor.position.x > line + .01 or fire.speed > .05:
		fail("The fire engine did not yield to the cyclist already in the crossing")
		return false
	var continued := false
	for frame in 100:
		game._update_traffic(.05)
		# Resuming is an event: a later legitimate stop for another road user
		# must not erase the observed release after the cyclist crossed.
		continued = continued or (fire.actor.position.x >= line+4.0 and fire.speed>.05)
	if not continued:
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
	fire.distance = fire.route.get_closest_offset(Vector3(-63.87, 0, 2.35))
	fire.speed = 0.0
	game._place_traffic(fire)
	cruiser.distance = cruiser.route.get_closest_offset(Vector3(-54.26744, 0, -1.410901))
	cruiser.speed = 0.0
	game._place_traffic(cruiser)
	line = fire.actor.position.x
	continued = false
	for frame in 140:
		game._update_traffic(.05)
		continued = continued or (fire.actor.position.x >= line+4.0 and fire.speed>.05)
		var offset: Vector3 = fire.actor.position - cruiser.actor.position
		var contact: Vector3 = game._traffic_body_contact(offset, -offset.normalized() * .0001,
			fire.actor.basis, Vector2(fire.width, fire.length),
			cruiser.actor.basis, Vector2(cruiser.width, cruiser.length))
		if contact.is_finite() and is_zero_approx(contact.y):
			fail("The fire engine collided with the turning cruiser")
			return false
	if not continued:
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
	var reverse_candidate: Dictionary = {}
	var rail_bodies: Array[AABB] = game.tram.rail_bounds()
	var parked_bounds: Array[AABB] = game._visible_parked_bounds()
	for item: Dictionary in game.traffic_data:
		if game.street_signals.vehicle_in_junction(game._traffic_bounds(item)) \
				and game._traffic_can_reverse(item, 6.0, parked_bounds, rail_bodies):
			reverse_candidate = item
			break
	if reverse_candidate.is_empty():
		fail("The depot fixture needs one vehicle with a clear reversing path")
		return false
	var other_vehicles: Array = game.traffic_data.filter(func(item: Dictionary): return item != reverse_candidate)
	var other: Dictionary = other_vehicles[0]
	var follower: Dictionary = other_vehicles[1]
	var blockers := {
		follower.actor: other.actor,
		other.actor: reverse_candidate.actor,
		reverse_candidate.actor: other.actor,
	}
	game._clear_traffic_cycle(blockers, parked_bounds, rail_bodies, 1.0)
	if follower.junction_wait != 0.0 or reverse_candidate.junction_wait != 1.0:
		fail("Only vehicles in the two-way deadlock should accumulate wait time")
		return false
	game._clear_traffic_cycle({}, parked_bounds, rail_bodies, 1.0)
	assert(reverse_candidate.junction_wait == 0.0 and other.junction_wait == 0.0)
	game._clear_traffic_cycle(blockers, parked_bounds, rail_bodies, 1.0)
	assert(reverse_candidate.junction_wait == 1.0 and other.junction_wait == 1.0)
	game._clear_traffic_cycle(blockers, parked_bounds, rail_bodies, 1.0)
	if follower.junction_reverse > 0.0 or (reverse_candidate.junction_reverse <= 0.0 and other.junction_reverse <= 0.0):
		fail("Two mutually blocked vehicles did not clear the deadlock safely")
		return false
	for item: Dictionary in game.traffic_data:
		item.junction_reverse = 0.0
		item.junction_wait = 0.0
	print("A two-vehicle deadlock clears without pulling the waiting follower into it.")
	var obstruction := AABB(Vector3(-58.45, -1.0, -9.0), Vector3(2.2, 3.0, 1.0))
	game.roadside_solids.append(obstruction)
	for frame in 60:
		game._update_traffic(.05)
	for item: Dictionary in game.traffic_data:
		if item.junction_reverse > 0.0:
			fail("Traffic must not reverse when the route behind it is blocked")
			return false
	game.roadside_solids.erase(obstruction)
	if not verify_depot_queue_dispersement(game, origins):
		return false
	print("The three-vehicle depot queue stayed put with a rear obstruction and cleared once it was removed.")
	return true

func check_blocked_depot_outlet(game) -> bool:
	# Captured where the loaded recovery truck stopped during the second delivery.
	var poses := {
		"res://vehicles/raggarbil.glb": Vector3(-52.65, -.02, 7.612),
		"res://vehicles/ambulance.glb": Vector3(-55.938, -.02, 1.237),
		"res://vehicles/brandbil.glb": Vector3(-64.603, -.02, 2.35),
	}
	game.vehicle_index = game.RECOVERY
	game._load_vehicle_model()
	game.ambulance.show()
	game.free_drive = false
	game.recovery_leg = 3
	game._sync_recovery()
	game.gentle_driving = true
	game.allow_crashes = false
	game.mouse_brake = false
	game.mouse_gas = true
	game.ambulance.rotation.y = PI * .5
	game.ambulance.position = Vector3(-46.365, -.02, -2.35)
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
	if not verify_depot_queue_dispersement(game, origins, true):
		return false
	print("The blocked outlet cleared when the cruiser outside the junction backed away.")
	return true

func verify_depot_queue_dispersement(game, origins: Array[Vector3], drive_recovery := false) -> bool:
	var reversed := false
	for frame in 420 if drive_recovery else 300:
		if drive_recovery and game.ambulance.position.x > -62.0:
			game._drive(.05)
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
	if drive_recovery:
		game.mouse_gas = false
		if game.ambulance.position.x > -62.0:
			fail("The loaded recovery truck did not pass after traffic backed off")
			return false
		return true
	for index in game.traffic_data.size():
		if not reversed or game.traffic_data[index].actor.position.distance_to(origins[index]) < 5.0:
			fail("The depot queue did not disperse after the reversing path cleared")
			return false
	return true

func check_emergency_crossing(game: Node) -> bool:
	game.ambulance.hide()
	game.walker.hide()
	game.traffic_data.clear()
	game.emergency_traffic.clear()
	game.street_signals.phase = 0
	var east_start := Vector3(-28, 0, 2.35)
	var south_start := Vector3(-2.35, 0, -31)
	game._spawn_emergency_traffic(0, east_start.x, east_start.z, 1)
	game._spawn_emergency_traffic(1, south_start.x, south_start.z, 1)
	var ambulance: Dictionary = game.traffic_data[0]
	var police: Dictionary = game.traffic_data[1]
	var routes := [[east_start, Vector3(44, 0, 2.35)], [south_start, Vector3(-2.35, 0, 44)]]
	for index in routes.size():
		var item: Dictionary = game.traffic_data[index]
		var route := Curve3D.new()
		for point: Vector3 in routes[index]:
			route.add_point(point)
		item.route = route
		item.distance = 0.0
		item.speed = 6.0
		item.cruise = 6.0
		game._place_traffic(item)
	var crossing_order: Array[String] = []
	for tick in 480:
		game._update_traffic(.05)
		if game._traffic_bounds(ambulance).intersects(game._traffic_bounds(police)):
			fail("The two responding vehicles collided at the junction")
			return false
		if ambulance.actor.position.x > -2.35 and "ambulance" not in crossing_order:
			crossing_order.append("ambulance")
		if police.actor.position.z > 2.35 and "police" not in crossing_order:
			crossing_order.append("police")
		if ambulance.actor.position.x > 15.0 and police.actor.position.z > 15.0:
			print("Emergency crossing order: ", crossing_order)
			return true
	fail("Emergency vehicles did not both clear the junction: %s, %s. Order: %s" % [
		ambulance.actor.position, police.actor.position, crossing_order])
	return false

func check_bicycle_lane_edge(game: Node3D) -> bool:
	var bicycles: Array = game.traffic_data.filter(func(item: Dictionary) -> bool:
		return item.model.scene_file_path.ends_with("/cyklist.glb"))
	if bicycles.size() != 2:
		fail("Expected bicycles in both directions")
		return false
	game._change_seat()
	game.traffic_data.assign(bicycles)
	game.street_signals.phase = 0
	var player: Node3D = game.walker
	for index in bicycles.size():
		var side := 1.0 if index == 0 else -1.0
		var bicycle: Dictionary = bicycles[index]
		var lane := side * 4.18
		var route := Curve3D.new()
		route.add_point(Vector3(-28.0 - 6.0 * side, 0, lane))
		route.add_point(Vector3(-28.0 + 6.0 * side, 0, lane))
		bicycle.route = route
		bicycle.distance = 0.0
		bicycle.speed = bicycle.cruise
		game._place_traffic(bicycle)
	for side in [1.0, -1.0]:
		player.position = Vector3(-28.0, game._foot_height(-28.0, side * 4.8), side * 4.8)
		if not game._on_foot_clear(player.position):
			fail("The lane edge is blocked before the bicycle passes")
			return false
		for bicycle: Dictionary in bicycles:
			bicycle.distance = 0.0
			bicycle.speed = bicycle.cruise
			game._place_traffic(bicycle)
		var passed := [false, false]
		for tick in 105:
			game._update_traffic(.05)
			for index in bicycles.size():
				passed[index] = passed[index] or float(bicycles[index].distance) >= 8.0
		if not passed.all(func(value: bool) -> bool: return value):
			fail("A bicycle did not pass the standing player on side %s: %s" % [side, passed])
			return false
	var bicycle: Dictionary = bicycles[0]
	player.position = Vector3(-28.0, game._foot_height(-28.0, 4.18), 4.18)
	bicycle.distance = 0.0
	bicycle.speed = bicycle.cruise
	game._place_traffic(bicycle)
	for tick in 105:
		game._update_traffic(.05)
	if float(bicycle.distance) < 1.0 or float(bicycle.distance) >= 5.0 or float(bicycle.speed) > .05:
		fail("The cyclist must still stop when the player stands inside the lane")
		return false
	print("Both cycling directions passed the standing player at either edge. A cyclist stopped for a player in the lane.")
	return true
