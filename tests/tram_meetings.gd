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
	# This scenario advances the trams, not the city's independent traffic loop.
	# Freeze-free timetable checks must not leave a stationary city car at a crossing.
	# Explicit blocking/release is exercised below with a controlled road obstacle.
	for item: Dictionary in game.traffic_data:
		item.actor.hide()
	game.traffic_data.clear()
	game.emergency_traffic.clear()
	var tram = game.tram
	var signals = game.street_signals
	var length: float = tram.return_track.get_baked_length()
	if tram.return_sections.size() != 3 or is_equal_approx(length,tram.track.get_baked_length()):
		fail("Missing the separate outer track or return tram")
		return
	if tram.section_axles.size() != 8 or tram.return_axles.size() != 8:
		fail("Each three-car tram needs eight rotating wheelsets")
		return
	for bogies: Array in [tram.long_main_bogies, tram.long_return_bogies]:
		if bogies.size() != 4:
			fail("Expected four bogies on both full-length trains")
			return
		for bogie: Node3D in bogies:
			if bogie.find_children("TramWheelset*", "Node3D", true, false).size() != 2:
				fail("Expected two wheelsets per bogie")
				return
	for station: Node3D in tram.stations:
		var platform := station.get_node("Island platform") as MeshInstance3D
		var stop_index: int = tram.stations.find(station)
		tram.stop_at_station(stop_index)
		var door_centres: Array[float] = []
		var nearest_end := INF
		for i in tram.sections.size():
			var car: Node3D = tram.sections[i]
			var doorway: float = tram.main_door_z(i)
			door_centres.append(station.to_local(car.to_global(Vector3(0, 0, doorway))).z)
			if i != 1:
				var nose := Vector3(0, 0, -5.05 if i == 0 else 5.05)
				nearest_end = minf(nearest_end, station.to_local(car.to_global(nose)).z)
			for edge in [-.65, .65]:
				var threshold := station.to_local(car.to_global(Vector3(0, .29, doorway + edge)))
				var landing := station.to_global(Vector3(platform.position.x, .29, threshold.z))
				if tram.platform_at(landing) != stop_index or not is_equal_approx(tram.platform_height(landing), landing.y):
					fail("The platform must support the full width of every A35 doorway")
					return
		door_centres.sort()
		for i in 2:
			if absf(door_centres[i + 1] - door_centres[i] - 9.60) > .02:
				fail("Door centres must be 9.60 m apart")
				return
		var crossing_edge: float = tram.PLATFORM_CROSSING_CENTER + tram.PLATFORM_CROSSING_WIDTH * .5
		if nearest_end - crossing_edge < .75:
			fail("A full-length A35 needs clear space between its end and the crossing")
			return
		var usable_half_length := platform.get_aabb().size.z * .5 - 1.0
		for along in [-usable_half_length, 0.0, usable_half_length]:
			var center := platform.position + Vector3(0,0,along)
			var near_track := Vector3(0,0,center.z)
			var far_track := Vector3(tram.PLATFORM_TRACK_SPACING,0,center.z)
			var near_local := station.to_local(tram.track.get_closest_point(station.to_global(near_track)))
			var far_local := station.to_local(tram.return_track.get_closest_point(station.to_global(far_track)))
			if absf(center.x-(near_local.x+far_local.x)*.5) > .05 or far_local.x-near_local.x < 5.5:
				fail("The island platform must stay centered along both track edges")
				return
	tram.stop_at_station(0)
	for crossing in signals.tram_crossings:
		var stop: float = crossing.return_offset - signals.BOULEVARD_LINE - tram.signal_extents(true).x
		crossing.stage = signals.Stage.SIDE_STREET
		if not is_equal_approx(signals.tram_clearance(fposmod(stop-3.0,length),length,true),3.0):
			fail("Return tram did not see a red signal before an intersection")
			return
		crossing.stage = signals.Stage.BOULEVARD
	var primary_bounds: Array[AABB] = []
	var return_bounds: Array[AABB] = []
	for car: Node3D in tram.sections:
		primary_bounds.append(game._model_bounds(car, car))
	for car: Node3D in tram.return_sections:
		return_bounds.append(game._model_bounds(car, car))
	var minimum_gap := INF
	var meetings: Array[int] = []
	var last_meeting := -1
	var open_stations: Array[int] = []
	var full_step_positions: Dictionary[int,float] = {}
	for tick in 4000:
		var station: int = tram.MEETING_STATIONS[tram.return_stop]
		var platform: Node3D = tram.stations[station]
		var step := platform_step(tram.return_sections[1], platform)
		if step.visible:
			if not tram.return_waiting or not is_zero_approx(tram.return_velocity):
				fail("The return tram must only open toward the island when stopped")
				return
			if tram.return_door_opening >= .999:
				var slab := platform.get_node("Island platform") as MeshInstance3D
				var bounds := slab.get_aabb()
				var lip := slab.to_local(step.to_global(Vector3(signf(step.position.x) * step.get_aabb().end.x, 0, 0)))
				if lip.x <= bounds.position.x or lip.x >= bounds.end.x:
					fail("The fully extended step did not reach the platform")
					return
				full_step_positions[station] = absf(step.position.x)
				if station not in open_stations:
					open_stations.append(station)
		if not doors_match_steps(tram.sections, tram.stations[posmod(tram.next_stop - 1, tram.stops.size())], tram.velocity) \
				or not doors_match_steps(tram.return_sections, platform, tram.return_velocity):
			fail("Tram doors must stay closed on the road side and whenever the tram moves at tick %d" % tick)
			return
		if tram.return_waiting and tram.dwell > 0 and tram.next_stop == (station+1) % tram.stops.size():
			var primary: Node3D = tram.sections[1]
			var returning: Node3D = tram.return_sections[1]
			if primary.basis.z.dot(returning.basis.z) > -.999 or absf(primary.position.distance_to(returning.position) - tram.PLATFORM_TRACK_SPACING) > .02:
				fail("Trams did not line up on separate tracks in opposite directions")
				return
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
				for car: Node3D in tram.return_sections:
					var threshold := platform_step(car, platform)
					var door_z := platform.to_local(threshold.global_position).z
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
					var near_bounds: AABB = (station_inverse * near_car.global_transform) * game._model_bounds(near_car, near_car)
					var far_bounds: AABB = (station_inverse * far_car.global_transform) * game._model_bounds(far_car, far_car)
					if near_bounds.end.x > island_bounds.position.x + .02 or far_bounds.position.x < island_bounds.end.x - .02:
						fail("A tram body overlaps the island platform at station %d" % station)
						return
				game.walker.show()
				for approach_x in [-3.0, tram.PLATFORM_TRACK_SPACING + 3.0]:
					var crossing_start := platform.to_global(Vector3(approach_x, 0, tram.PLATFORM_CROSSING_CENTER))
					crossing_start.y = game._foot_height(crossing_start.x, crossing_start.z)
					game.walker.global_position = crossing_start
					var ramp_start := platform.to_global(Vector3(2.81, 0, tram.PLATFORM_CROSSING_CENTER))
					var platform_aisle := platform.to_global(Vector3(2.81, 0, -3.4))
					if not walk_to(game, ramp_start) or not walk_to(game, platform_aisle) \
							or tram.platform_at(game.walker.global_position) != station:
						fail("The crossing from side %.2f could not reach the island at station %d" % [approach_x, station])
						return
				game.walker.hide()
				meetings.append(station)
				if meetings.size() == 3:
					break
		var primary_before: float = tram.distance
		var return_before: float = tram.return_distance
		var angles := PackedFloat32Array()
		for axle: Node3D in tram.section_axles + tram.return_axles:
			angles.append(axle.rotation.x)
		tram.advance(.25,false,0,0)
		if tram.return_cab_controls.readout.text != str(roundi(tram.return_velocity * 3.6)):
			fail("The return cab speed display did not match its own train")
			return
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
		var primary_step := fposmod(tram.distance-primary_before,tram.track.get_baked_length())
		var return_step := fposmod(tram.return_distance-return_before,length)
		var axles: Array = tram.section_axles + tram.return_axles
		for i in axles.size():
			var primary: bool = i < tram.section_axles.size()
			var axle_step := primary_step if primary else return_step
			var turn := angle_difference(angles[i],axles[i].rotation.x)
			if absf(turn-angle_difference(0.0,-axle_step/.315)) > .002:
				fail("A tram wheelset did not follow its own vehicle's travel")
				return
			var rail: Curve3D = tram.track if primary else tram.return_track
			var axle_point: Vector3 = axles[i].global_position - Vector3.UP * .3425
			if axle_point.distance_to(rail.get_closest_point(axle_point)) > .025:
				fail("Tram bogie axle left the rail centerline")
				return

	if meetings != [0,2,0] or open_stations != [0,2]:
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
	tram._advance_return_train(.45, no_users, false)
	var delayed_step := platform_step(tram.return_sections[1], tram.stations[last_meeting])
	if not delayed_step.visible or absf(delayed_step.position.x) >= full_step_positions[last_meeting]-.01:
		fail("A late return tram must start opening its doors gradually")
		return
	tram._advance_return_train(tram.DOOR_TRAVEL_TIME, no_users, false)
	if not is_equal_approx(absf(delayed_step.position.x), full_step_positions[last_meeting]):
		fail("The late return tram did not finish opening at the island")
		return
	if tram.return_door_chime == tram.door_chime or tram.return_door_chime.get_parent() != tram.return_sections[1]:
		fail("The return warning must be spatial and attached to its own middle car")
		return
	tram.return_door_chime.stop()
	tram.return_door_warned = false
	var close_at: float = tram.RETURN_DEPARTURE_DWELL + tram.RETURN_DOOR_CLOSED_LEAD
	tram.dwell = close_at + tram.DOOR_WARNING_TIME + .1
	tram._advance_return_train(.1, no_users, false)
	assert(not tram.return_door_chime.playing)
	tram.dwell = close_at + tram.DOOR_WARNING_TIME - .05
	tram._advance_return_train(.1, no_users, false)
	assert(tram.return_door_opening == 1.0)
	assert(signf(tram.return_door_chime.position.x) == signf(delayed_step.position.x))
	if not tram.return_door_chime.playing:
		fail("The return tram did not warn before closing its platform doors")
		return
	tram.return_door_chime.stop()
	tram.dwell = close_at + tram.DOOR_TRAVEL_TIME * .5
	tram._advance_return_train(.1, no_users, false)
	if tram.return_door_chime.playing:
		fail("The return tram played more than one warning for the same departure")
		return
	# Check the actual scheduled pose while the return tram is still stopped.
	var closed_at: float = tram.return_distance
	tram.dwell = 2.1
	tram._advance_return_train(.1, no_users, false)
	if not tram.return_waiting or not is_zero_approx(tram.return_door_opening) \
			or not is_equal_approx(tram.return_distance, closed_at):
		fail("The return doors must be fully closed before the scheduled departure")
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
	obstacle.position = tram.return_track.sample_baked(fposmod(before + tram.signal_extents(true).x - .5, length))
	game.traffic_data.append({"actor": obstacle, "width": 1.0, "length": 1.0})
	tram.advance(.25, true, 0, 0)
	if not is_equal_approx(tram.return_distance, before) or not is_zero_approx(tram.return_velocity) \
			or tram.return_waiting or not doors_are_closed(tram.return_sections):
		fail("The return tram must stop for road traffic without opening its doors between platforms")
		return
	obstacle.hide()
	tram.advance(.25, true, 0, 0)
	game.traffic_data.pop_back()
	obstacle.queue_free()
	if is_equal_approx(tram.return_distance, before) or not doors_are_closed(tram.return_sections):
		fail("The return tram did not resume with closed doors after the road vehicle cleared")
		return
	print("The return tram kept both sides closed while stopped for road traffic and when it resumed.")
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


func platform_step(car: Node3D, station: Node3D) -> MeshInstance3D:
	var side := signf(car.to_local(station.get_node("Island platform").global_position).x)
	for step: MeshInstance3D in car.find_children("Boarding step*", "MeshInstance3D", false, false):
		if signf(step.position.x) == side:
			return step
	return null


func doors_are_closed(cars: Array[Node3D]) -> bool:
	for car in cars:
		for step: Node3D in car.find_children("Boarding step*", "MeshInstance3D", false, false):
			if step.visible:
				return false
		for leaf: Node3D in car.find_children("Sliding door leaf*", "MeshInstance3D", true, false):
			var closed: Vector3 = leaf.get_meta("closed_position_in_car")
			if car.to_local(leaf.global_position).distance_to(closed) > .001:
				return false
	return true


func doors_match_steps(cars: Array[Node3D], station: Node3D, speed: float) -> bool:
	var slab := station.get_node("Island platform") as MeshInstance3D
	for car in cars:
		var step := platform_step(car, station)
		if step.visible and not is_zero_approx(speed):
			return false
		for other: MeshInstance3D in car.find_children("Boarding step*", "MeshInstance3D", false, false):
			if other != step and other.visible:
				return false
		for leaf: MeshInstance3D in car.find_children("Sliding door leaf*", "MeshInstance3D", true, false):
			var closed: Vector3 = leaf.get_meta("closed_position_in_car")
			if car.to_local(leaf.global_position).distance_to(closed) > .001:
				if not is_zero_approx(speed) or signf(closed.x) != signf(car.to_local(slab.global_position).x):
					return false
	return true
