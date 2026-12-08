extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func fail(reason: String) -> void:
	printerr(reason)
	quit(1)

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.sound_on = false
	game.walker.hide()
	game.ambulance.hide()
	var tram = game.tram
	var signals = game.street_signals
	var length: float = tram.return_track.get_baked_length()
	if tram.return_sections.size() != 3 or is_equal_approx(length,tram.track.get_baked_length()):
		fail("Missing the separate outer track or return tram")
		return
	if tram.section_axles.size() != 8 or tram.return_axles.size() != 8:
		fail("Expected eight A35 wheelsets on each track")
		return
	for route: Curve3D in [tram.track,tram.return_track]:
		for sample in ceili(route.get_baked_length()*2.0):
			var offset := sample*.5
			var front: Transform3D = tram._tram_car_pose(route,offset)
			var rear: Transform3D = tram._tram_car_pose(route,offset-tram.CAR_SPACING)
			if front.basis.z.angle_to(rear.basis.z) > deg_to_rad(45.0):
				fail("Adjacent cars turn more than 45 degrees on the track")
				return
			for side in [-1,1]:
				var axle_center := front * Vector3(0,0,side*tram.HALF_WHEELBASE)
				if axle_center.distance_to(route.get_closest_point(axle_center)) > .01:
					fail("A tram wheelset strays more than 10 mm from the track centre")
					return
	for station: Node3D in tram.stations:
		var platform := station.get_node("Island platform") as MeshInstance3D
		var platform_bounds := platform.transform * platform.get_aabb()
		var prospective_door := Vector3(2.81, .29, 19.30)
		if not platform_bounds.grow(.01).has_point(prospective_door) \
				or is_nan(tram.platform_height(station.to_global(prospective_door))):
			fail("A future rear door needs a walkable platform next to it")
			return
		for along in [platform_bounds.position.z+.5, platform.position.z, platform_bounds.end.z-.5]:
			var center := Vector3(platform.position.x,platform.position.y,along)
			var near_track := Vector3(0,0,center.z)
			var far_track := Vector3(tram.PLATFORM_TRACK_SPACING,0,center.z)
			var near_local := station.to_local(tram.track.get_closest_point(station.to_global(near_track)))
			var far_local := station.to_local(tram.return_track.get_closest_point(station.to_global(far_track)))
			if absf(center.x-(near_local.x+far_local.x)*.5) > .05 or far_local.x-near_local.x < 5.5:
				fail("The island platform must stay centered along both track edges")
				return
	for crossing in signals.tram_crossings:
		var at: float = fposmod(crossing.return_offset - signals.BOULEVARD_LINE - 18.4, length)
		var front: float = tram.FullTramGeometry.route_envelope(tram.return_track, at, length).y
		var expected: float = fposmod(crossing.return_offset - at, length) - signals.BOULEVARD_LINE - front
		crossing.stage = signals.Stage.SIDE_STREET
		if expected <= 0.0 or not is_equal_approx(signals.tram_clearance(at, length, true, front), expected):
			fail("Return tram did not see a red signal before an intersection")
			return
		crossing.stage = signals.Stage.BOULEVARD
	var primary_bounds: Array[AABB] = []
	var return_bounds: Array[AABB] = []
	for car: Node3D in tram.sections:
		primary_bounds.append((car as MeshInstance3D).get_aabb())
	for car: Node3D in tram.return_sections:
		return_bounds.append((car as MeshInstance3D).get_aabb())
	var closed_leaves: Dictionary[Node3D, Vector3] = {}
	for car in tram.return_sections:
		for leaf: Node3D in car.find_children("Passenger sliding door leaf*", "Node3D", false, false):
			closed_leaves[leaf] = leaf.position
	var departures: Array[int] = []
	var minimum_gap := INF
	var meetings: Array[int] = []
	var last_meeting := -1
	var open_stations: Array[int] = []
	for tick in 4000:
		var station: int = tram.MEETING_STATIONS[tram.return_stop]
		var step: Node3D = tram.full_return.cars[0].get_node("Sliding boarding step")
		if step.visible:
			var platform: Node3D = tram.stations[station]
			var edge: Vector3 = platform.to_local(step.tread.global_position)
			if not tram.return_waiting or not is_zero_approx(tram.return_velocity) or edge.x > 4.3:
				fail("The return tram must only open toward the island when stopped")
				return
			if station not in open_stations:
				open_stations.append(station)
		if not tram.return_waiting and step.visible:
			fail("The return tram departed with a protruding step")
			return
		if tram.return_waiting and tram.dwell > 0 and tram.next_stop == (station+1) % tram.stops.size():
			var primary: Node3D = tram.sections[1]
			var returning: Node3D = tram.return_sections[1]
			if primary.basis.z.dot(returning.basis.z) > -.999 or absf(absf((returning.position - primary.position).dot(primary.basis.x)) - tram.PLATFORM_TRACK_SPACING) > .02:
				fail("Trams did not line up on separate tracks in opposite directions")
				return
			var platform: Node3D = tram.stations[station]
			var midpoint := primary.position.lerp(returning.position,.5)
			if tram.platform_at(midpoint) != station or absf(platform.to_local(midpoint).x - 2.8) > .02:
				fail("The island platform is not centered between the two trams")
				return
			if station != last_meeting:
				last_meeting = station
				var chevrons := platform.find_children("Return door chevron*", "MeshInstance3D", false, false)
				if chevrons.size() != tram.return_sections.size() * 2:
					fail("Expected two chevrons at each return door")
					return
				for doorway: Vector3 in tram.full_return.doors.doorway_centers_at(platform.get_node("Island platform")):
					var door_z := platform.to_local(doorway).z
					var aligned := 0
					for chevron: MeshInstance3D in chevrons:
						if absf(absf(chevron.position.z - door_z) - .13) < .02:
							aligned += 1
					if aligned != 2:
						fail("Return chevrons did not align with the stopped train doors")
						return
				var island := platform.get_node("Island platform") as MeshInstance3D
				var island_bounds := island.transform * island.get_aabb()
				for car_index in tram.sections.size():
					var near_car: Node3D = tram.sections[car_index]
					var far_car: Node3D = tram.return_sections[car_index]
					var station_inverse := platform.global_transform.affine_inverse()
					var near_bounds: AABB = (station_inverse * near_car.global_transform) * (near_car as MeshInstance3D).get_aabb()
					var far_bounds: AABB = (station_inverse * far_car.global_transform) * (far_car as MeshInstance3D).get_aabb()
					if near_bounds.end.x >= island_bounds.position.x or far_bounds.position.x <= island_bounds.end.x:
						fail("A tram body overlaps the island platform at station %d" % station)
						return
				game.walker.show()
				for approach_x in [-3.0, tram.PLATFORM_TRACK_SPACING + 3.0]:
					var crossing_start := platform.to_global(Vector3(approach_x, 0, -8.06))
					crossing_start.y = game._foot_height(crossing_start.x, crossing_start.z)
					game.walker.global_position = crossing_start
					var ramp_start := platform.to_global(Vector3(2.81, 0, -8.06))
					var platform_aisle := platform.to_global(Vector3(2.81, 0, -3.4))
					if not walk_to(game, ramp_start) or not walk_to(game, platform_aisle) \
							or tram.platform_at(game.walker.global_position) != station:
						fail("The crossing from side %.2f could not reach the island at station %d" % [approach_x, station])
						return
				game.walker.hide()
				meetings.append(station)
				if meetings.size() == 3:
					break
		var angles := PackedFloat32Array()
		var rail_offsets := PackedFloat32Array()
		var axles: Array[Node3D] = tram.section_axles + tram.return_axles
		for i in axles.size():
			var axle := axles[i]
			var route: Curve3D = tram.track if i < tram.section_axles.size() else tram.return_track
			rail_offsets.append(route.get_closest_offset(tram.to_local(axle.global_position)))
			angles.append(axle.rotation.x)
		var was_waiting: bool = tram.return_waiting
		var waiting_position: float = tram.return_distance
		tram.advance(.25,false,0,0)
		if was_waiting and not tram.return_waiting:
			if tram.return_distance != waiting_position or not is_zero_approx(tram.return_velocity) or step.visible:
				fail("The return tram moved on the frame that closed its doors.")
				return
			for leaf: Node3D in closed_leaves:
				if not leaf.position.is_equal_approx(closed_leaves[leaf]):
					fail("The return tram released the stop with an open door.")
					return
			if station not in departures:
				departures.append(station)
		for near_index in tram.sections.size():
			var near_car: Node3D = tram.sections[near_index]
			for far_index in tram.return_sections.size():
				var far_car: Node3D = tram.return_sections[far_index]
				if near_car.position.distance_squared_to(far_car.position) > 225.0:
					continue
				var gap := body_separation(near_car, primary_bounds[near_index], far_car, return_bounds[far_index])
				minimum_gap = minf(minimum_gap, gap)
				if gap <= 0.0:
					fail("The two trams' body envelopes overlapped at tick %d" % tick)
					return
		for i in axles.size():
			var axle := axles[i]
			var route: Curve3D = tram.track if i < tram.section_axles.size() else tram.return_track
			var span := route.get_baked_length()
			var offset := route.get_closest_offset(tram.to_local(axle.global_position))
			var axle_step := wrapf(offset - rail_offsets[i], -span * .5, span * .5)
			var radius := float(axle.get_meta("radius"))
			var turn := angle_difference(angles[i], axle.rotation.x)
			if absf(turn - angle_difference(0.0, -axle_step / radius)) > .002:
				fail("A tram wheelset did not follow its own vehicle's travel")
				return
	if meetings != [0,2,0] or open_stations != [0,2] or departures != [0,2]:
		fail("The automatic trams did not repeat both meetings: %s" % [meetings])
		return
	if not is_finite(minimum_gap):
		fail("The clearance check never sampled nearby trams")
		return
	print("Minimum separating projection between tram bodies: %.2f m" % minimum_gap)
	# Reproduce a return tram that arrives after the primary doors have opened.
	tram.dwell = tram.STOP_DURATION - tram.DOOR_TRAVEL_TIME
	tram.return_wait_seconds = 0.0
	var no_users: Array[AABB] = []
	var arrival: float = tram.return_distance
	for invalid in ["moving", "away from platform"]:
		tram.return_distance = arrival + (.6 if invalid == "away from platform" else 0.0)
		tram.return_velocity = .25 if invalid == "moving" else 0.0
		tram._advance_return_train(.1, no_users, false)
		if tram.full_return.cars[0].get_node("Sliding boarding step").visible or tram._return_opening != 0.0:
			fail("Return platform step activated while " + invalid)
			return
	tram.return_distance = arrival
	tram.return_velocity = 0.0
	tram.return_wait_seconds = 0.0
	tram._advance_return_train(.1, no_users, false)
	var delayed_step: Node3D = tram.full_return.cars[0].get_node("Sliding boarding step")
	if delayed_step.visible or tram._return_opening <= 0.0 or tram._return_opening >= .34:
		fail("A late return tram must start opening its doors gradually")
		return
	tram._advance_return_train(tram.DOOR_TRAVEL_TIME, no_users, false)
	if not delayed_step.visible or not is_equal_approx(tram._return_opening, 1.0):
		fail("The late return tram did not finish opening at the island")
		return
	if tram.return_door_chime == tram.door_chime or tram.return_door_chime.get_parent() != tram.return_sections[1]:
		fail("The return warning must be spatial and attached to its own middle car")
		return
	tram.return_door_chime.stop()
	tram.return_door_warned = false
	tram.dwell = 2.0 + tram.DOOR_TRAVEL_TIME * .5
	tram._advance_return_train(.1, no_users, false)
	if not tram.return_door_chime.playing:
		fail("The return tram did not warn when the platform doors started to close")
		return
	tram.return_door_chime.stop()
	tram.dwell = 2.0 + tram.DOOR_TRAVEL_TIME * .25
	tram._advance_return_train(.1, no_users, false)
	if tram.return_door_chime.playing:
		fail("The return tram played more than one warning for the same departure")
		return
	# A stationary player-controlled tram must not hold the other tram indefinitely.
	tram.dwell = 0.0
	var before: float = tram.return_distance
	for tick in 60:
		tram.advance(.25,true,0,0)
	if is_equal_approx(tram.return_distance,before):
		fail("The return tram waited indefinitely for the player")
		return
	var obstacle := Node3D.new()
	game.add_child(obstacle)
	before = tram.return_distance
	obstacle.position = tram.return_track.sample_baked(before + tram.return_track_envelope().y - .45)
	game.traffic_data.append({"actor": obstacle, "width": 1.0, "length": 1.0})
	tram.advance(.25, true, 0, 0)
	if not is_equal_approx(tram.return_distance, before):
		fail("The return tram moved into a visible road vehicle")
		return
	obstacle.hide()
	tram.advance(.25, true, 0, 0)
	game.traffic_data.pop_back()
	obstacle.queue_free()
	if is_equal_approx(tram.return_distance, before):
		fail("The return tram did not resume after the road vehicle cleared")
		return
	print("The return tram stopped for a visible road vehicle and resumed after it cleared.")
	print("Four centered platforms, both scheduled meetings, six return signals and independent departure verified.")
	game._finish_quit(false)


func body_separation(near_car: Node3D, near_bounds: AABB, far_car: Node3D, far_bounds: AABB) -> float:
	var offset := far_car.to_global(far_bounds.get_center()) - near_car.to_global(near_bounds.get_center())
	var gap := -INF
	for axis in [near_car.global_basis.x, near_car.global_basis.z, far_car.global_basis.x, far_car.global_basis.z]:
		var near_reach := absf(axis.dot(near_car.global_basis.x)) * near_bounds.size.x \
			+ absf(axis.dot(near_car.global_basis.z)) * near_bounds.size.z
		var far_reach := absf(axis.dot(far_car.global_basis.x)) * far_bounds.size.x \
			+ absf(axis.dot(far_car.global_basis.z)) * far_bounds.size.z
		gap = maxf(gap, absf(axis.dot(offset)) - (near_reach + far_reach) * .5)
	return gap

func walk_to(game, target: Vector3) -> bool:
	var start: Vector3 = game.walker.global_position
	game.walker.look_at(Vector3(target.x, start.y, target.z))
	game.walking_velocity = Vector3.ZERO
	var reached := false
	Input.action_press("ui_up")
	for frame in 240:
		game._walk(1.0 / 60.0)
		var offset: Vector3 = target - game.walker.global_position
		if Vector2(offset.x, offset.z).length() < .08:
			reached = true
			break
	Input.action_release("ui_up")
	return reached
