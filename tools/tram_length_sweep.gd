extends SceneTree
## Measures the A35 study's two routes. Build it with build_tram_length_study.py first.

const FullLength := preload("res://scripts/tram_full_length.gd")
const Articulation := preload("res://scripts/tram_articulation.gd")
const MODEL := "res://.cache/tram-length-study/tram_length_study.glb"
const BODY_HALF_WIDTH := FullLength.BODY_HALF_WIDTH
const HALF_LENGTHS := FullLength.HALF_LENGTHS
const MEETING_STEP := .5


func _initialize() -> void:
	run.call_deferred()


func separation(first: Transform3D, first_half: Vector2, second: Transform3D, second_half: Vector2) -> float:
	var delta := second.origin - first.origin
	var clearance := -INF
	for axis in [first.basis.x, first.basis.z, second.basis.x, second.basis.z]:
		var first_reach := absf(axis.dot(first.basis.x))*first_half.x + absf(axis.dot(first.basis.z))*first_half.y
		var second_reach := absf(axis.dot(second.basis.x))*second_half.x + absf(axis.dot(second.basis.z))*second_half.y
		clearance = maxf(clearance, absf(axis.dot(delta)) - first_reach - second_reach)
	return clearance


func platform_probe(route: Curve3D, train: Dictionary, stations: Array) -> void:
	var length := route.get_baked_length()
	var parts: Array[Dictionary] = []
	for section: Node3D in train.cars + train.joints + train.bogies:
		var boxes: Array[Dictionary] = []
		for mesh: MeshInstance3D in section.find_children("*", "MeshInstance3D", true, false):
			if mesh.mesh == null or not mesh.is_visible_in_tree():
				continue
			var relative := section.global_transform.affine_inverse() * mesh.global_transform
			boxes.append({"bounds": relative * mesh.get_aabb(), "name": mesh.name})
		parts.append({"section": section, "boxes": boxes})
	for station: Node3D in stations:
		var closest := INF
		var closest_at := 0.0
		var closest_pair := ""
		var fixtures: Array[GeometryInstance3D] = []
		for child in station.get_children():
			if child.name in ["Island platform", "Platform access ramp"] or child is MultiMeshInstance3D:
				fixtures.append(child)
		for fixture in fixtures:
			var station_bounds := fixture.transform * fixture.get_aabb()
			var world_bounds := station.global_transform * station_bounds
			var center := world_bounds.get_center()
			var offset := route.get_closest_offset(center)
			var reach := station_bounds.size.z * .5 + 18.0
			for tick in ceili(2.0 * reach / .1) + 1:
				var at := fposmod(offset - reach + tick * .1, length)
				FullLength.place_study(route, at, length, train)
				for part in parts:
					var pose: Transform3D = part.section.global_transform
					for entry: Dictionary in part.boxes:
						var box: AABB = entry.bounds
						var world_box := pose * box
						var height := maxf(world_box.position.y - world_bounds.end.y,
							world_bounds.position.y - world_box.end.y)
						var horizontal := separation(Transform3D(pose.basis, pose * box.get_center()),
							Vector2(box.size.x, box.size.z)*.5,
							Transform3D(station.global_basis, center), Vector2(station_bounds.size.x, station_bounds.size.z)*.5)
						var gap := maxf(height, horizontal)
						if gap < closest:
							closest = gap
							closest_at = at
							closest_pair = "%s / %s" % [fixture.name, entry.name]
		print("Platform clearance %.3f m at %.2f m, station %s, %s" % [closest, closest_at, station.position, closest_pair])


# Measure vertical clearance wherever the cab triangles project into the slab footprint.
func cab_tip_probe(route: Curve3D, train: Dictionary, station: Node3D) -> void:
	var slab := station.get_node("Island platform") as MeshInstance3D
	var bounds := slab.get_aabb()
	var length := route.get_baked_length()
	var station_at := route.get_closest_offset(slab.global_position)
	var reach := bounds.size.z * .5 + 17.0
	var shells: Array[Dictionary] = []
	for car in [train.cars.front(), train.cars.back()]:
		for cab: MeshInstance3D in car.find_children("Swept cab shell*", "MeshInstance3D", true, false):
			var faces := cab.mesh.get_faces()
			assert(not faces.is_empty())
			shells.append({"node": cab, "faces": faces})
	assert(shells.size() == 2)
	for padding in [0.0, .01, .02]:
		var planes := [
			Plane(Vector3.RIGHT, bounds.end.x + padding),
			Plane(Vector3.LEFT, -bounds.position.x + padding),
			Plane(Vector3.BACK, bounds.end.z + padding),
			Plane(Vector3.FORWARD, -bounds.position.z + padding),
		]
		var minimum := INF
		var minimum_at := 0.0
		for tick in ceili(2.0 * reach / .025) + 1:
			var at := fposmod(station_at - reach + tick * .025, length)
			FullLength.place_study(route, at, length, train)
			for shell in shells:
				var cab: MeshInstance3D = shell.node
				var pose := slab.global_transform.affine_inverse() * cab.global_transform
				var cab_bounds := pose * cab.get_aabb()
				if cab_bounds.position.x > bounds.end.x + padding or cab_bounds.end.x < bounds.position.x - padding:
					continue
				if cab_bounds.position.z > bounds.end.z + padding or cab_bounds.end.z < bounds.position.z - padding:
					continue
				var faces: PackedVector3Array = shell.faces
				for index in range(0, faces.size(), 3):
					var a := pose * faces[index]
					var b := pose * faces[index + 1]
					var c := pose * faces[index + 2]
					if minf(a.y, minf(b.y, c.y)) - bounds.end.y >= minimum:
						continue
					var polygon := PackedVector3Array([a, b, c])
					for plane in planes:
						polygon = Geometry3D.clip_polygon(polygon, plane)
						if polygon.is_empty():
							break
					for point in polygon:
						if point.y - bounds.end.y < minimum:
							minimum = point.y - bounds.end.y
							minimum_at = at
		if is_inf(minimum):
			print("No cab triangles over slab footprint expanded by %.0f mm." % (padding * 1000))
		else:
			print("Cab mesh over slab +%.0f mm: vertical gap %.2f mm at %.3f m" % [
				padding * 1000, minimum * 1000, minimum_at])


func verify_study_doors(train: Dictionary, platform: MeshInstance3D) -> bool:
	for sample_state in [[platform, 1.0, 1.0], [null, 0.0, 1.0], [platform, 0.0, .5],
			[platform, 0.0, 1.0], [platform, 0.0, 0.0]]:
		FullLength.pose_study_doors(train, sample_state[0], sample_state[1], sample_state[2])
		var opened := 0
		for part: Dictionary in train.door_parts:
			var car: Node3D = part.car
			var node: MeshInstance3D = part.node
			var closed: Vector3 = part.closed
			var pane := node.find_child("Door window*", false, false) as MeshInstance3D
			if pane == null or pane.material_override.transparency != BaseMaterial3D.TRANSPARENCY_ALPHA:
				return false
			var displacement := car.to_local(node.global_position) - closed
			if displacement.length() > .001:
				var toward_platform := signf(closed.x) * car.to_local(platform.global_position).x > 0.0
				if not toward_platform or (sample_state[2] == 1.0 and absf(absf(displacement.z) - .644) > .001):
					return false
				opened += 1
		var expected := 6 if sample_state[0] != null and sample_state[1] == 0.0 and sample_state[2] > 0.0 else 0
		if opened != expected:
			return false
		var extended := 0
		for part: Dictionary in train.steps:
			var step: MeshInstance3D = part.node
			var closed: Vector3 = part.closed
			if not step.visible:
				if not step.position.is_equal_approx(closed):
					return false
				continue
			extended += 1
			var car: Node3D = part.car
			var side := signf(closed.x)
			if not FullLength.platform_allows_door(car, platform, side, part.doorway):
				return false
			if sample_state[2] == 1.0:
				var bounds := platform.get_aabb()
				var mesh_bounds := step.get_aabb()
				var outer_edge := side * mesh_bounds.end.x
				for z in [mesh_bounds.position.z, mesh_bounds.end.z]:
					var lip := platform.to_local(step.to_global(Vector3(outer_edge, mesh_bounds.position.y, z)))
					if lip.x <= bounds.position.x or lip.x >= bounds.end.x or lip.y < bounds.end.y:
						return false
				if absf(step.position.x) - mesh_bounds.end.x >= 1.265:
					return false
		if extended != expected / 2:
			return false
	return true


func verify_passenger_paths(train: Dictionary, platform: MeshInstance3D) -> bool:
	FullLength.pose_study_doors(train, platform, 0.0, 1.0)
	var count := 0
	for part: Dictionary in train.steps:
		var path := FullLength.passenger_path(part, platform)
		if path.is_empty():
			continue
		var car: Node3D = part.car
		var step: MeshInstance3D = part.node
		var step_bounds := step.get_aabb()
		var local_step := step.to_local(path[1])
		if absf(local_step.x) >= step_bounds.end.x or absf(local_step.z) >= step_bounds.end.z:
			return false
		for point in path:
			if absf(car.to_local(point).z - part.doorway) > .20:
				return false
		for i in range(1, path.size()):
			if absf(path[i].y - path[i - 1].y) > .22:
				return false
		count += 1
	FullLength.pose_study_doors(train, platform, 0.0, 0.0)
	for part: Dictionary in train.steps:
		if not FullLength.passenger_path(part, platform).is_empty():
			return false
	return count == 3


func boarding_probe(route: Curve3D, train: Dictionary, tram: Node3D, returning: bool) -> bool:
	var length := route.get_baked_length()
	for index: int in (tram.MEETING_STATIONS if returning else range(tram.stations.size())):
		var station: Node3D = tram.stations[index]
		var slab := station.get_node("Island platform") as MeshInstance3D
		var bounds := slab.get_aabb()
		# Bias the stop away from the pedestrian crossing while keeping all doors at the slab.
		var target := slab.global_position + station.global_basis.z * .85
		var at := route.get_closest_offset(target)
		FullLength.place_study(route, at, length, train)
		var inverse := slab.global_transform.affine_inverse()
		var door_margin := INF
		var min_gap := INF
		var max_gap := -INF
		var platform_side := 0
		for i in train.cars.size():
			var car: Node3D = train.cars[i]
			var edge := 1.0 if car.to_local(target).x > 0 else -1.0
			if i == 0:
				platform_side = int(edge)
			assert(int(edge) == platform_side, "All three doors must face the same platform side")
			var door_center: float = train.steps[i * 2].doorway
			for longitudinal in [door_center - .65, door_center + .65]:
				var threshold := inverse * car.to_global(Vector3(edge * BODY_HALF_WIDTH, .39, longitudinal))
				door_margin = minf(door_margin, minf(threshold.z - bounds.position.z, bounds.end.z - threshold.z))
				var gap := maxf(bounds.position.x - threshold.x, threshold.x - bounds.end.x)
				min_gap = minf(min_gap, gap)
				max_gap = maxf(max_gap, gap)
		var crossing_edge: float = tram.PLATFORM_CROSSING_CENTER + tram.PLATFORM_CROSSING_WIDTH * .5
		var nose_margin := INF
		for i in [0, 2]:
			var car: Node3D = train.cars[i]
			var nose := station.to_local(car.to_global(Vector3(0, 0, float(i - 1) * HALF_LENGTHS[i])))
			nose_margin = minf(nose_margin, nose.z - crossing_edge)
		print("Boarding %s %s at %.3f m: side %d, door margin %.3f m, gap %.3f–%.3f m, crossing %.3f m" % [
			"return" if returning else "main", tram.STATION_NAMES[index], at, platform_side, door_margin, min_gap, max_gap, nose_margin])
		if door_margin <= 0.0 or min_gap <= 0.0 or nose_margin <= 0.0 or not verify_study_doors(train, slab) or not verify_passenger_paths(train, slab):
			return false
	print("Checked platform side, opening travel, step coverage, passenger paths, moving interlock and closing at each stop.")
	return true


func verify_road_yield(signals: Node3D, crossing: Dictionary, route: Curve3D, road: float,
		train: Dictionary) -> bool:
	var length := route.get_baked_length()
	# At this point the cab and the middle section have passed the road, but the rear remains over it.
	FullLength.place_study(route, fposmod(road + 14.0, length), length, train)
	var rear: Node3D = train.cars.back()
	var rear_bounds: Array[AABB] = [Articulation.body_bounds(rear.transform, BODY_HALF_WIDTH,
		HALF_LENGTHS.back(), HALF_LENGTHS.back())]
	FullLength.place_study(route, fposmod(road + 27.0, length), length, train)
	var clear_bounds: Array[AABB] = []
	for i in train.cars.size():
		var car: Node3D = train.cars[i]
		clear_bounds.append(Articulation.body_bounds(car.transform, BODY_HALF_WIDTH, HALF_LENGTHS[i], HALF_LENGTHS[i]))
	var center: Vector3 = crossing.center
	for direction in [-1.0, 1.0]:
		var heading: Vector3 = crossing.across * direction
		var approach: Vector3 = center - heading * (signals.SIDE_LINE + 5.0)
		var occupied_gap: float = signals.road_rail_clearance(approach, heading, 2.0, rear_bounds)
		var cleared_gap: float = signals.road_rail_clearance(approach, heading, 2.0, clear_bounds)
		if absf(occupied_gap - 3.0) > .001 or cleared_gap != INF:
			printerr("Road clearance failed for full-length tram at ", center,
				": occupied ", occupied_gap, ", clear ", cleared_gap)
			return false
	return true


func verify_crossings(game: Node3D, train: Dictionary) -> bool:
	var signals = game.street_signals
	var stages: Array[int] = []
	for crossing: Dictionary in signals.tram_crossings:
		stages.append(crossing.stage)
		crossing.stage = signals.Stage.BOULEVARD
	var ends := Vector2(15.4, 15.4)
	var checked := 0
	for returning in [false, true]:
		var route: Curve3D = game.tram.return_track if returning else game.tram.track
		var length := route.get_baked_length()
		for crossing: Dictionary in signals.tram_crossings:
			var road: float = crossing.return_offset if returning else crossing.offset
			var walk: float = crossing.return_pedestrian_warning_offset if returning else crossing.pedestrian_warning_offset
			var line: float = road - signals.BOULEVARD_LINE
			var stop := fposmod(line - ends.x, length)
			crossing.stage = signals.Stage.WALK
			var approach_gap: float = signals.tram_clearance(fposmod(stop - 1.0, length), length, returning, ends.x)
			var stop_gap: float = signals.tram_clearance(stop, length, returning, ends.x)
			crossing.stage = signals.Stage.BOULEVARD
			FullLength.place_study(route, stop, length, train)
			var front: Node3D = train.cars.front()
			var nose := route.get_closest_offset(front.to_global(Vector3.FORWARD * HALF_LENGTHS.front()))
			var nose_delta := wrapf(nose - line, -length*.5, length*.5)
			if absf(approach_gap - 1.0) > .001 or stop_gap > .001 or nose_delta > .08:
				printerr("Full-length tram nose missed the stop line at ", crossing.center, ", return ", returning,
					", approaching gap ", approach_gap, ", stop gap ", stop_gap, ", nose past line ", nose_delta)
				return false
			var road_end: float = road + game.tram.CROSSING_ROAD_WIDTH * .5
			var walk_end := road + wrapf(walk - road, -length*.5, length*.5) + 1.2
			var clear_at := maxf(road_end, walk_end) + ends.y
			if not signals.tram_crossing_warning(crossing, fposmod(clear_at - .10, length), length, ends, returning):
				return false
			var clear := fposmod(clear_at + .10, length)
			if signals.tram_crossing_warning(crossing, clear, length, ends, returning):
				return false
			FullLength.place_study(route, clear, length, train)
			var back: Node3D = train.cars.back()
			var tail := route.get_closest_offset(back.to_global(Vector3.BACK * HALF_LENGTHS.back()))
			if wrapf(tail - maxf(road_end, walk_end), -length*.5, length*.5) < 0:
				printerr("Warning released before the full-length train tail cleared at ", crossing.center)
				return false
			if not verify_road_yield(signals, crossing, route, road, train):
				return false
			checked += 1
	for i in stages.size():
		signals.tram_crossings[i].stage = stages[i]
	print("Full-length tram stop line, tail warning and road yield checked at %d crossings and directions." % checked)
	return true


func verify_moving_traffic(game: Node3D, train: Dictionary) -> bool:
	var tram = game.tram
	var signals = game.street_signals
	var original_sections: Array[Node3D] = tram.sections
	var original_return: Array[Node3D] = tram.return_sections
	var original_reaches: Array[Vector2] = tram.section_reaches
	var original_width: float = tram.body_half_width
	var original_traffic: Array = game.traffic_data.duplicate()
	var player_visible: bool = game.ambulance.visible
	game.ambulance.hide()
	game.traffic_data.clear()
	var actor: Node3D = game._spawn_emergency_traffic(1, 19.0, -2.35, -1.0)
	var car: Dictionary = game.traffic_data.back()
	var empty: Array[Node3D] = []
	var reaches: Array[Vector2] = []
	for half: float in HALF_LENGTHS:
		reaches.append(Vector2.ONE * half)
	tram.sections = train.cars
	tram.return_sections = empty
	tram.body_half_width = BODY_HALF_WIDTH
	tram.section_reaches = reaches
	var checked := 0
	var passed := true
	for crossing: Dictionary in signals.tram_crossings:
		for returning in [false, true]:
			if not drive_across(game, train, car, crossing, returning):
				passed = false
				break
			checked += 1
		if not passed:
			break
	tram.sections = original_sections
	tram.return_sections = original_return
	tram.body_half_width = original_width
	tram.section_reaches = original_reaches
	game.traffic_data.clear()
	game.traffic_data.append_array(original_traffic)
	game.emergency_traffic.pop_back()
	game.ambulance.visible = player_visible
	actor.queue_free()
	if passed:
		print("Moving road traffic stopped and resumed without touching the 30.8 m tram in %d scenarios." % checked)
	return passed


func drive_across(game: Node3D, train: Dictionary, car: Dictionary, crossing: Dictionary, returning: bool) -> bool:
	var tram = game.tram
	var signals = game.street_signals
	var route: Curve3D = tram.return_track if returning else tram.track
	var rail_at: float = crossing.return_offset if returning else crossing.offset
	var length := route.get_baked_length()
	var center: Vector3 = crossing.center
	var across: Vector3 = -crossing.across if returning else crossing.across
	var reach: float = car.length
	var line: float = signals.SIDE_LINE
	var road := Curve3D.new()
	road.add_point(center - across * (line + reach + 9.0))
	road.add_point(center + across * 50.0)
	var actor: Node3D = car.actor
	car.route = road
	car.distance = 0.0
	car.speed = 9.0
	game._place_traffic(car)
	FullLength.place_study(route, rail_at + 13.0, length, train)
	for tick in 160:
		game._update_traffic(.05)
		if (actor.position - center).dot(across) + reach > -line + .05:
			printerr("Road vehicle crossed while the full-length tram tail was present at ", center)
			return false
	if float(car.speed) > .05 or absf(float(car.distance) - 9.0) > .2:
		printerr("Road vehicle did not settle at the stop line at ", center)
		return false
	for tick in 200:
		FullLength.place_study(route, rail_at + 13.0 + (tick + 1) * .35, length, train)
		game._update_traffic(.05)
		var body: AABB = game._traffic_bounds(car)
		for wagon: AABB in tram.rail_bounds():
			if wagon.intersects(body):
				printerr("Road vehicle touched the moving full-length tram at ", center)
				return false
		if (actor.position - center).dot(across) > line + reach:
			return true
	printerr("Road vehicle did not resume after the full-length tram cleared at ", center)
	return false


func verify_automatic_crossings(game: Node3D, train: Dictionary) -> bool:
	var tram = game.tram
	var signals = game.street_signals
	var stages: Array[int] = []
	for crossing: Dictionary in signals.tram_crossings:
		stages.append(crossing.stage)
		crossing.stage = signals.Stage.BOULEVARD
	const DT := .05
	const NOSE_REACH := 15.4
	var checked := 0
	for returning in [false, true]:
		var route: Curve3D = tram.return_track if returning else tram.track
		var length := route.get_baked_length()
		for crossing: Dictionary in signals.tram_crossings:
			var road: float = crossing.return_offset if returning else crossing.offset
			var stop: float = road - signals.BOULEVARD_LINE - NOSE_REACH
			var at := fposmod(stop - 22.0, length)
			var speed := 7.0
			crossing.stage = signals.Stage.SIDE_STREET
			for tick in 240:
				var signal_gap: float = signals.tram_clearance(at, length, returning, NOSE_REACH)
				var motion: Vector2 = tram.automatic_motion(speed, signal_gap, DT)
				speed = motion.x
				at = fposmod(at + motion.y, length)
				FullLength.place_study(route, at, length, train)
				if wrapf(at - stop, -length*.5, length*.5) > .001:
					printerr("Full-length tram passed the red stop at ", crossing.center)
					return false
			if absf(wrapf(at - stop, -length*.5, length*.5)) > .01 or speed > .01:
				printerr("Full-length tram did not come to rest at ", crossing.center)
				return false
			crossing.stage = signals.Stage.BOULEVARD
			for tick in 260:
				var signal_gap: float = signals.tram_clearance(at, length, returning, NOSE_REACH)
				var motion: Vector2 = tram.automatic_motion(speed, signal_gap, DT)
				speed = motion.x
				at = fposmod(at + motion.y, length)
				FullLength.place_study(route, at, length, train)
				if wrapf(at - road, -length*.5, length*.5) > 25.0:
					break
			if wrapf(at - road, -length*.5, length*.5) <= 25.0:
				printerr("Full-length tram did not clear the crossing on green at ", crossing.center)
				return false
			checked += 1
	for i in stages.size():
		signals.tram_crossings[i].stage = stages[i]
	print("Full-length tram braked to a stop on red and cleared on green in %d scenarios." % checked)
	return true


func verify_return_obstructions(game: Node3D, train: Dictionary, stop: float) -> bool:
	var tram = game.tram
	var signals = game.street_signals
	var route: Curve3D = tram.return_track
	var length := route.get_baked_length()
	var trip_remaining := fposmod(stop - tram.return_distance, length)
	var crossing: Dictionary = {}
	var red_at := 0.0
	for candidate: Dictionary in signals.tram_crossings:
		var line: float = candidate.return_offset - signals.BOULEVARD_LINE - tram.FULL_LENGTH_HALF_SPAN
		var ahead := fposmod(line - tram.return_distance, length)
		if ahead > 15.0 and ahead < minf(105.0, trip_remaining - 25.0):
			crossing = candidate
			red_at = fposmod(line, length)
			break
	if crossing.is_empty():
		printerr("No usable red-signal crossing on return trip")
		return false
	var no_traffic: Array[AABB] = []
	crossing.stage = signals.Stage.SIDE_STREET
	for tick in 520:
		tram._advance_return_train(.05, no_traffic, false)
		if absf(wrapf(tram.return_distance - red_at, -length*.5, length*.5)) < .01 and is_zero_approx(tram.return_velocity):
			break
	var red_gap := absf(wrapf(tram.return_distance - red_at, -length*.5, length*.5))
	crossing.stage = signals.Stage.BOULEVARD
	if red_gap > .01 or not is_zero_approx(tram.return_velocity) or tram.return_waiting:
		printerr("Return service missed the red stop at ", crossing.center, ", gap ", red_gap)
		return false
	var road := route.sample_baked(crossing.return_offset)
	var heading: Vector3 = crossing.across
	var vehicle_pose := Transform3D(Basis.looking_at(heading), road)
	var extent: Vector2 = game._player_extent()
	var vehicle := vehicle_pose * AABB(Vector3(-extent.x, -.2, -extent.y), Vector3(2 * extent.x, 3.0, 2 * extent.y))
	var traffic: Array[AABB] = [vehicle]
	for tick in 460:
		tram._advance_return_train(.05, traffic, false)
		var front: Node3D = train.cars.front()
		if Articulation.body_bounds(front.transform, BODY_HALF_WIDTH, HALF_LENGTHS.front(), 0.0).intersects(vehicle):
			printerr("Full-length return train touched the vehicle at ", crossing.center)
			return false
		if train.steps.any(func(part: Dictionary): return part.node.visible):
			printerr("Return train opened a step outside the platform")
			return false
	var advanced := fposmod(tram.return_distance - red_at, length)
	if advanced < 1.0 or advanced > 13.0 or not is_zero_approx(tram.return_velocity) or tram.return_waiting:
		printerr("Return train did not wait for road vehicle at ", crossing.center, ", advance ", advanced)
		return false
	print("Return train waited at red, then for a road vehicle at ", crossing.center, ".")
	return true


func verify_return_service(game: Node3D, train: Dictionary) -> bool:
	var tram = game.tram
	var signals = game.street_signals
	var stages: Array[int] = []
	for crossing: Dictionary in signals.tram_crossings:
		stages.append(crossing.stage)
		crossing.stage = signals.Stage.BOULEVARD
	var old_sections: Array[Node3D] = tram.return_sections
	var old_stops: Array[float] = tram.return_stops
	var old_state := [tram.return_stop, tram.return_distance, tram.return_velocity,
		tram.return_waiting, tram.return_wait_seconds, tram.return_door_warned, tram.dwell, tram.next_stop]
	var empty: Array[Node3D] = []
	var stops: Array[float] = []
	var route: Curve3D = tram.return_track
	var length := route.get_baked_length()
	for index: int in tram.MEETING_STATIONS:
		var station: Node3D = tram.stations[index]
		var slab := station.get_node("Island platform") as MeshInstance3D
		stops.append(route.get_closest_offset(slab.global_position + station.global_basis.z * .85))
	tram.return_sections = train.cars
	tram.long_return_bogies = train.bogies
	tram.long_return_joints = train.joints
	tram.long_return_door_pose = func(station: Node3D, speed: float, opening: float):
		FullLength.pose_study_doors(train, station.get_node("Island platform"), speed, opening)
	tram.return_stops = stops
	tram.return_stop = 0
	tram.return_distance = stops[0]
	tram.return_velocity = 0.0
	tram.return_waiting = true
	tram.return_wait_seconds = 0.0
	var no_traffic: Array[AABB] = []
	FullLength.place_study(route, stops[0], length, train)
	var passed := true
	for trip in stops.size():
		var meeting: int = tram.MEETING_STATIONS[trip]
		tram.next_stop = (meeting + 1) % tram.stops.size()
		tram.dwell = tram.STOP_DURATION * .5
		for tick in 40:
			tram._advance_return_train(.05, no_traffic, false)
		var open_steps: int = train.steps.filter(func(part: Dictionary): return part.node.visible).size()
		if open_steps != 3 or not tram.return_waiting or not is_zero_approx(tram.return_velocity):
			printerr("Full-length return train did not open only its three platform steps at ", meeting)
			passed = false
			break
		tram.dwell = 1.9
		tram._advance_return_train(.05, no_traffic, false)
		if tram.return_waiting or train.steps.any(func(part: Dictionary): return part.node.visible):
			printerr("Full-length return train failed to close its steps before departure")
			passed = false
			break
		tram.dwell = 0.0
		var expected := stops[(trip + 1) % stops.size()]
		if not verify_return_obstructions(game, train, expected):
			passed = false
			break
		for tick in 3100:
			tram._advance_return_train(.05, no_traffic, false)
			if tram.return_waiting:
				break
		if not tram.return_waiting or absf(tram.return_distance - expected) > .001 or not is_zero_approx(tram.return_velocity):
			printerr("Full-length return train failed to arrive at ", expected, ", reached ", tram.return_distance, ", speed ", tram.return_velocity, ", waiting ", tram.return_waiting)
			passed = false
			break
	tram.return_sections = old_sections
	tram.return_stops = old_stops
	tram.long_return_bogies = empty
	tram.long_return_joints = empty
	tram.long_return_door_pose = Callable()
	tram.return_stop = old_state[0]
	tram.return_distance = old_state[1]
	tram.return_velocity = old_state[2]
	tram.return_waiting = old_state[3]
	tram.return_wait_seconds = old_state[4]
	tram.return_door_warned = old_state[5]
	tram.dwell = old_state[6]
	tram.next_stop = old_state[7]
	for i in stages.size():
		signals.tram_crossings[i].stage = stages[i]
	if passed:
		print("Full-length return train completed both scheduled trips with the live return service and platform doors.")
	return passed


func verify_dual_service(game: Node3D, first: Dictionary, second: Dictionary) -> bool:
	FullLength.install_full_length_service(game, first, second)
	var tram = game.tram
	var closest := INF
	var observed_movement := false
	var observed_road_movement := false
	var road_origins := {}
	for vehicle in game.traffic_data:
		road_origins[vehicle.actor] = vehicle.actor.position
	var observed_meetings: Array[int] = []
	for tick in 6100:
		tram.advance(.05, false, 0.0, 0.0)
		if tick % 4 == 0:
			game._update_traffic(.2)
			if not observed_road_movement:
				for actor: Node3D in road_origins:
					if actor.position.distance_to(road_origins[actor]) > 1.0:
						observed_road_movement = true
						break
		if (tram.velocity > .01 and first.steps.any(func(part: Dictionary): return part.node.visible)) \
				or (tram.return_velocity > .01 and second.steps.any(func(part: Dictionary): return part.node.visible)):
			printerr("A moving full-length train kept an extended step")
			return false
		observed_movement = observed_movement or (tram.velocity > 1.0 and tram.return_velocity > 1.0)
		if tram.dwell > 2.0 and tram.return_waiting:
			var station: int = posmod(tram.next_stop - 1, tram.stops.size())
			if station == tram.MEETING_STATIONS[tram.return_stop]:
				var both_open: bool = first.steps.any(func(part: Dictionary): return part.node.visible) \
					and second.steps.any(func(part: Dictionary): return part.node.visible)
				if both_open and station not in observed_meetings:
					observed_meetings.append(station)
		if tick % 2 == 0:
			for i in 3:
				for j in 3:
					var main: Node3D = first.cars[i]
					var returning: Node3D = second.cars[j]
					closest = minf(closest, separation(main.transform, Vector2(BODY_HALF_WIDTH, HALF_LENGTHS[i]),
						returning.transform, Vector2(BODY_HALF_WIDTH, HALF_LENGTHS[j])))
		if closest <= 0.0:
			printerr("Full-length service overlap at tick ", tick)
			return false
		if observed_movement and observed_road_movement and observed_meetings.size() >= 2:
			print("Dual full-length service reached both platform meetings, sampled separation %.3f m." % closest)
			return true
	printerr("Dual service did not reach both meetings: ", observed_meetings,
		", main ", tram.distance, ", return ", tram.return_distance)
	return false


func verify_player_boarding(game: Node3D, train: Dictionary) -> bool:
	var tram = game.tram
	game.ambulance.hide()
	game.walker.show()
	var checked := 0
	for stop in tram.stations.size():
		tram.stop_at_station(stop)
		for index in train.cars.size():
			var car: Node3D = train.cars[index]
			var doorway: float = tram.main_door_z(index)
			var start := car.to_global(Vector3(2.04, .29, doorway))
			var target := car.to_global(Vector3(1.48, .29, doorway))
			tram.dwell = tram.STOP_DURATION
			FullLength.pose_study_doors(train, tram.stations[stop].get_node("Island platform"), 0.0, 0.0)
			game.walker.global_position = start
			if tram.crosses_boarding_edge(start, target):
				printerr("Walking reached a closed full-length tram door")
				return false
			tram.dwell = tram.STOP_DURATION * .5
			FullLength.pose_study_doors(train, tram.stations[stop].get_node("Island platform"), 0.0, 1.0)
			game.walking_velocity = Vector3.ZERO
			game.walker.look_at(Vector3(target.x, start.y, target.z))
			Input.action_press("ui_up")
			for frame in 64:
				game._walk(1.0 / 60.0)
				if game.tram_mode == 1:
					break
			Input.action_release("ui_up")
			if game.tram_mode != 1 or game.walker.visible:
				printerr("Player could not board full-length tram at stop ", stop, ", door ", index,
					", walker at ", car.to_local(game.walker.global_position))
				return false
			game._change_seat()
			if game.tram_mode != 0 or not game.walker.visible or tram.platform_at(game.walker.global_position) != stop:
				printerr("Player did not alight onto the correct platform at stop ", stop)
				return false
			checked += 1
	print("Player walked aboard and alighted at %d full-length tram doors using normal game controls." % checked)
	return true


func verify_player_driving(game: Node3D, train: Dictionary) -> bool:
	var tram = game.tram
	tram.stop_at_station(0)
	game._select_gallery_activity(3)
	game.walker.hide()
	game.ambulance.hide()
	tram.dwell = 0.0
	FullLength.pose_study_doors(train, tram.stations[0].get_node("Island platform"), 0.0, 0.0)
	var began: float = tram.distance
	game.mouse_gas = true
	for tick in 32:
		game._process(.05)
	game.mouse_gas = false
	var accelerated: float = tram.velocity
	var length: float = tram.track.get_baked_length()
	if game.tram_mode != 2 or accelerated < 1.0 or fposmod(tram.distance - began, length) < 1.0:
		printerr("Player could not accelerate the full-length tram, speed ", accelerated)
		return false
	game.mouse_brake = true
	for tick in 32:
		game._process(.05)
	game.mouse_brake = false
	if not is_zero_approx(tram.velocity) or tram.open_station() >= 0:
		printerr("Player could not brake between stations")
		return false
	var leave := InputEventKey.new()
	leave.pressed = true
	leave.keycode = KEY_F
	game._unhandled_key_input(leave)
	if game.tram_mode != 2 or not game.tram_driver_exit_requested or game.walker.visible:
		printerr("Full-length tram did not defer the driver's exit until the next platform")
		return false
	var destination: int = tram.next_stop
	game.mouse_gas = true
	for tick in 3200:
		game._process(.05)
		if game.tram_mode == 0:
			break
	game.mouse_gas = false
	if game.tram_mode != 0 or not game.walker.visible or tram.platform_at(game.walker.global_position) != destination:
		printerr("Full-length tram driver did not exit at the requested platform")
		return false
	print("Player accelerated, braked and requested exit; full-length tram released the driver at ",
		tram.STATION_NAMES[destination], ".")
	return true


func verify_passenger_exchange(game: Node3D) -> bool:
	var tram = game.tram
	for stop in tram.stations.size():
		var aboard: Node3D = tram.onboard_rider
		var waiting: Node3D = tram.platform_riders[stop]
		tram.stop_at_station(stop)
		for tick in 119:
			tram.advance(.05, false, 0.0, 0.0)
			if tram.exchange_finished:
				break
		if not tram.exchange_finished or tram.onboard_rider != waiting or tram.platform_riders[stop] != aboard:
			printerr("Automatic passenger exchange did not finish at ", tram.STATION_NAMES[stop])
			return false
		if waiting.get_parent() != tram.sections[0] or aboard.get_parent() != tram.stations[stop] \
				or tram.platform_at(aboard.global_position) != stop or not is_zero_approx(tram.velocity):
			printerr("Passenger exchange ended outside the carriage or platform")
			return false
	print("Automatic passenger exchange completed with both riders at all four full-length tram stops.")
	return true


func fixed_obstacles(game: Node3D, tram: Node3D) -> Array[Dictionary]:
	var fixed: Array[Dictionary] = []
	for aabb: AABB in game.building_bounds + game.roadside_solids:
		if aabb.end.y > .29:
			fixed.append({"bounds": aabb, "name": "City obstacle"})
	for station: Node3D in tram.stations:
		for label in ["Island platform", "Platform access ramp"]:
			var fixture := station.get_node(label) as MeshInstance3D
			fixed.append({"bounds": fixture.global_transform * fixture.get_aabb(), "name": label})
	for fixture: MeshInstance3D in tram.find_children("Contact mast*", "MeshInstance3D", false, false):
		if fixture.name.begins_with("Contact mast anchor"):
			continue
		fixed.append({"bounds": fixture.global_transform * fixture.get_aabb(), "name": fixture.name})
	return fixed


func route_candidates(route: Curve3D, obstacles: Array[Dictionary]) -> Array[Dictionary]:
	var nearby: Array[Dictionary] = []
	for item in obstacles:
		var bounds: AABB = item.bounds
		var center := bounds.get_center()
		center.y = .04
		var offset := route.get_closest_offset(center)
		var reach := Vector2(bounds.size.x, bounds.size.z).length() * .5
		if route.sample_baked(offset).distance_to(center) <= reach + 3.5:
			nearby.append({"bounds": bounds, "name": item.name, "offset": offset, "reach": reach})
	return nearby


func poses_around(route: Curve3D, train: Dictionary) -> Array[PackedVector3Array]:
	var length := route.get_baked_length()
	var poses: Array[PackedVector3Array] = []
	for tick in ceili(length / MEETING_STEP):
		FullLength.place_study(route, tick * MEETING_STEP, length, train)
		var body := PackedVector3Array()
		for car: Node3D in train.cars:
			body.append(car.position)
			body.append(car.basis.z)
		poses.append(body)
	return poses


func meeting_probe(primary_route: Curve3D, return_route: Curve3D, first: Dictionary, second: Dictionary) -> Vector3:
	var primary := poses_around(primary_route, first)
	var returning := poses_around(return_route, second)
	var closest := INF
	var primary_at := 0.0
	var return_at := 0.0
	for tick in primary.size():
		var pair := primary[tick]
		var nearest := roundi(return_route.get_closest_offset(pair[2]) / MEETING_STEP)
		for delta in range(-38, 39):
			var other_tick := posmod(nearest + delta, returning.size())
			var other := returning[other_tick]
			for i in 3:
				for j in 3:
					var a := pair[i*2]
					var b := other[j*2]
					if a.distance_squared_to(b) > 160.0:
						continue
					var first_pose := Transform3D(Basis.looking_at(-pair[i*2+1]), a)
					var second_pose := Transform3D(Basis.looking_at(-other[j*2+1]), b)
					var gap := separation(first_pose, Vector2(BODY_HALF_WIDTH,HALF_LENGTHS[i]),
						second_pose, Vector2(BODY_HALF_WIDTH,HALF_LENGTHS[j]))
					if gap < closest:
						closest = gap
						primary_at = tick * MEETING_STEP
						return_at = other_tick * MEETING_STEP
	return Vector3(closest, primary_at, return_at)


func render_passenger_exchange(game: Node3D, tram: Node3D, train: Dictionary) -> void:
	var station: Node3D = tram.stations[0]
	var slab := station.get_node("Island platform") as MeshInstance3D
	var target := slab.global_position + station.global_basis.z * .85
	var route: Curve3D = tram.track
	FullLength.place_study(route, route.get_closest_offset(target), route.get_baked_length(), train)
	FullLength.pose_study_doors(train, slab, 0.0, 1.0)
	var path := PackedVector3Array()
	for part: Dictionary in train.steps:
		if part.car == train.cars[1]:
			path = FullLength.passenger_path(part, slab)
			if not path.is_empty():
				break
	assert(path.size() == 4)
	var rider: Node3D = tram.platform_riders[0]
	rider.global_position = path[0]
	var photos := ["boarding-rider.jpg", "alighting-rider.jpg"]
	for direction in 2:
		for segment in 3:
			var first := segment if direction == 0 else 3 - segment
			var last := first + (1 if direction == 0 else -1)
			for tick in range(1, 13):
				var point := path[first].lerp(path[last], tick / 12.0)
				var movement := point - rider.global_position
				rider.global_position = point
				rider.rotation.y = atan2(-movement.x, -movement.z) - station.rotation.y
				game._animate_steps(rider, movement.length(), .05)
			if last == 1:
				game.camera.global_position = path[1] + Vector3(3.2, 1.8, -3.2)
				game.camera.look_at(path[1] + Vector3.UP * .8)
				for frame in 3:
					await process_frame
					RenderingServer.force_draw()
				assert(root.get_texture().get_image().save_jpg(
					"res://.cache/tram-length-study/" + photos[direction], .92) == OK)


func start_playable_preview(game: Node3D, first: Dictionary, second: Dictionary) -> void:
	FullLength.mount_full_length_service(game, first, second)
	game._select_gallery_activity(3)
	game.walker.hide()
	game.ambulance.hide()
	game._update_camera(0.0, true)
	game._refresh_ui()
	print("Full-length tram preview ready at Västra torget. Use the ordinary driving controls.")


func run() -> void:
	var args := OS.get_cmdline_user_args()
	var reference_doors := "--reference-doors" in args
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	if document.append_from_file(MODEL, state) != OK:
		printerr("Build the A35 length study before running this audit.")
		quit(1)
		return
	var game = load("res://main.tscn").instantiate()
	game.use_full_length_trams = false
	root.add_child(game)
	game._start_game()
	var play_preview := "--play" in args and not reference_doors
	if not play_preview:
		game.set_process(false)
		game.set_physics_process(false)
		for layer in game.get_children():
			if layer is CanvasLayer:
				layer.hide()
	var tram = game.tram
	for part: Node3D in tram.sections + tram.return_sections + tram.gangways + tram.return_gangways:
		part.hide()
	var study := FullLength.make_study(document, state, root)
	if reference_doors:
		var glass := StandardMaterial3D.new()
		glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		for i in study.cars.size():
			var doorway: float = study.steps[i * 2].doorway
			if absf(doorway - float(1 - i) * .75) > .001 \
					or not FullLength.fit_study_door_glass(game, study.cars[i], glass):
				printerr("Reference model door geometry failed on car ", i)
				quit(1)
				return
		var main_ok := boarding_probe(tram.track, study, tram, false)
		var return_ok := boarding_probe(tram.return_track, study, tram, true)
		if not main_ok or not return_ok:
			quit(1)
			return
		game._finish_quit(false)
		return
	var other := FullLength.make_study(document, state, root)
	if not FullLength.fit_study_cabs(game, study) or not FullLength.fit_study_cabs(game, other):
		printerr("Full-length tram cab fit check failed.")
		quit(1)
		return
	print("Both full-length trains have working cab layouts with seat and footboard contact.")
	if not FullLength.fit_study_saloons(game, study) or not FullLength.fit_study_saloons(game, other):
		printerr("Full-length tram saloon fit check failed.")
		quit(1)
		return
	print("Each full-length train has 72 seats with the blue moquette and an open aisle.")
	if play_preview:
		start_playable_preview(game, study, other)
		return
	other.root.hide()
	var cars: Array[Node3D] = study.cars
	if not verify_crossings(game, study) or not verify_moving_traffic(game, study) or not verify_automatic_crossings(game, study) or not verify_return_service(game, study):
		printerr("Full-length tram failed the crossing probe.")
		quit(1)
		return
	var obstacles := fixed_obstacles(game, tram)
	for is_return in [false, true]:
		var route: Curve3D = tram.return_track if is_return else tram.track
		var opposing: Curve3D = tram.track if is_return else tram.return_track
		var length := route.get_baked_length()
		var minimum_margin := INF
		var maximum_sweep := 0.0
		var worst_at := 0.0
		var candidates := route_candidates(route, obstacles)
		var fixed_margin := INF
		var fixed_at := 0.0
		var fixed_name := ""
		var fixed_position := Vector3.ZERO
		for step in ceili(length / .25):
			var at := length*step/ceili(length/.25)
			FullLength.place_study(route, at, length, study)
			for i in cars.size():
				for x in [-BODY_HALF_WIDTH, BODY_HALF_WIDTH]:
					for longitudinal in [-HALF_LENGTHS[i], 0.0, HALF_LENGTHS[i]]:
						var point := cars[i].transform * Vector3(x,0,longitudinal)
						maximum_sweep = maxf(maximum_sweep, point.distance_to(route.get_closest_point(point)))
						var margin := point.distance_to(opposing.get_closest_point(point)) - BODY_HALF_WIDTH
						if margin < minimum_margin:
							minimum_margin = margin
							worst_at = at
				for item in candidates:
					var at_delta := absf(wrapf(at - item.offset, -length*.5, length*.5))
					if at_delta > 18.0 + item.reach:
						continue
					var fixture: AABB = item.bounds
					var gap := separation(cars[i].transform, Vector2(BODY_HALF_WIDTH,HALF_LENGTHS[i]),
						Transform3D(Basis.IDENTITY,fixture.get_center()), Vector2(fixture.size.x,fixture.size.z)*.5)
					if gap < fixed_margin:
						fixed_margin = gap
						fixed_at = at
						fixed_name = item.name
						fixed_position = fixture.get_center()
		print("Fixed clearance %.3f m at %.2f m, %s at %s" % [fixed_margin, fixed_at, fixed_name, fixed_position])
		print("%s: maximum sweep %.3f m; minimum margin to opposing track envelope %.3f m at %.2f m" % [
			"Return route" if is_return else "Main route", maximum_sweep, minimum_margin, worst_at])
		if DisplayServer.get_name() != "headless":
			FullLength.place_study(route, worst_at, length, study)
			var pose := cars[1].global_transform
			game.camera.global_position = pose * Vector3(15,13,16)
			game.camera.look_at(pose.origin + Vector3.UP*1.35)
			for frame in 3:
				await process_frame
				RenderingServer.force_draw()
			var screenshot := root.get_texture().get_image()
			assert(screenshot.save_jpg("res://.cache/tram-length-study/sweep-%s.jpg" % is_return, .92) == OK)
	if not boarding_probe(tram.track, study, tram, false) or not boarding_probe(tram.return_track, study, tram, true):
		printerr("Full-length tram failed the boarding probe.")
		quit(1)
		return
	cab_tip_probe(tram.return_track, study, tram.stations[2])
	platform_probe(tram.return_track, study, tram.stations)
	var meeting := meeting_probe(tram.track, tram.return_track, study, other)
	print("Two-train clearance %.3f m at main %.2f m, return %.2f m" % [meeting.x, meeting.y, meeting.z])
	if DisplayServer.get_name() != "headless":
		FullLength.place_study(tram.track, meeting.y, tram.track.get_baked_length(), study)
		FullLength.place_study(tram.return_track, meeting.z, tram.return_track.get_baked_length(), other)
		other.root.show()
		var pose := cars[1].global_transform
		game.camera.global_position = pose * Vector3(12,12,16)
		game.camera.look_at(pose.origin + Vector3.UP*1.35)
		for frame in 3:
			await process_frame
			RenderingServer.force_draw()
		var screenshot := root.get_texture().get_image()
		assert(screenshot.save_jpg("res://.cache/tram-length-study/meeting.jpg", .92) == OK)
		other.root.hide()
		await render_passenger_exchange(game, tram, study)
	if not verify_dual_service(game, study, other) or not verify_player_boarding(game, study) or not verify_player_driving(game, study) or not verify_passenger_exchange(game):
		quit(1)
		return
	game._finish_quit(false)
