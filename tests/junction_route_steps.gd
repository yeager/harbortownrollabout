extends SceneTree
## Junction sampling must preserve the original one-metre chords, including wrap.

func _initialize() -> void:
	check_vehicle_zones()
	check_parked_junction_candidates()
	var signals := preload("res://scripts/street_signals.gd").new()
	signals.junction_grid_size = 100.0
	for x in range(-1, 2):
		for z in range(-1, 2):
			signals.junction_approach_grid[Vector2i(x, z)] = [0]
	signals._add_junction_box(Vector3.ZERO, Vector2(.25, .25))
	var obstacles: Array[AABB] = [AABB(Vector3(-1, -1, -1), Vector3(2, 2, 2))]
	var blocker: Array[AABB] = []
	var route := Curve3D.new()
	route.add_point(Vector3(-54.5, 0, 0))
	route.add_point(Vector3(60, 0, 0))
	# Both entry and exit lie inside the final sample interval.
	var gap := signals.junction_queue_gap(route.get_point_position(0), Vector3.RIGHT,
			0, 3, 1, obstacles, route, 0, true, blocker)
	assert(absf(gap - 54.25) < .001 and blocker == obstacles)
	# The car's actual position can be across the junction from the lane.
	gap = signals.junction_queue_gap(Vector3(3, 0, 0), Vector3.LEFT,
			0, 3, 1, obstacles, route, 0, true, blocker)
	assert(absf(gap - 2.75 / 56.5) < .001 and blocker == obstacles)
	# The entire baked lookahead is on the far side of the junction. Only
	# the chord from the displaced car crosses it, even on an elevated lane.
	route.set_point_position(0, Vector3(20, 40, 0))
	route.set_point_position(1, Vector3(100, 40, 0))
	gap = signals.junction_queue_gap(Vector3(-5, 40, 0), Vector3.RIGHT,
			0, 3, 1, obstacles, route, 0, true, blocker)
	assert(absf(gap - 4.75 / 26.0) < .001 and blocker == obstacles)
	route.set_point_position(0, Vector3(-54.5, 0, 0))
	route.set_point_position(1, Vector3(60, 0, 20))
	gap = signals.junction_queue_gap(route.get_point_position(0), Vector3.RIGHT,
			0, 3, 1, obstacles, route, 0, true, blocker)
	assert(is_inf(gap) and blocker.is_empty())
	# Move the same box onto the edited route, then exercise both fallback limits.
	signals.junction_boxes.clear()
	signals.junction_approach_boxes.clear()
	signals._add_junction_box(Vector3(-10, 0, 0), Vector2(1, 1))
	obstacles[0].position.x = -11
	route.set_point_position(0, Vector3(-50, 0, 0))
	for endpoint in [100.0, 5000.0]:
		route.set_point_position(1, Vector3(endpoint, 0, 0))
		gap = signals.junction_queue_gap(route.get_point_position(0), Vector3.RIGHT,
				0, 3, 1, obstacles, route, 0, true, blocker)
		assert(absf(gap - 39.0) < .001 and blocker == obstacles)
	route.clear_points()
	for i in 8200:
		route.add_point(Vector3(-50.0 + .01 * i, 0, 0))
	assert(route.get_baked_points().size() > 8192)
	gap = signals.junction_queue_gap(route.get_point_position(0), Vector3.RIGHT,
			0, 3, 1, obstacles, route, 0, true, blocker)
	assert(absf(gap - 39.0) < .001 and blocker == obstacles)
	obstacles[0].position.x = -1

	# Only the jump from the last point back to the first cuts through the box.
	signals.junction_boxes.clear()
	signals.junction_approach_boxes.clear()
	signals._add_junction_box(Vector3.ZERO, Vector2(3, 3))
	route.clear_points()
	for point in [Vector3(-12, 0, -12), Vector3(-12, 0, 12), Vector3(12, 0, 12)]:
		route.add_point(point)
	for offset in [.1, .9, 1.5, 2.5, 4.0]:
		gap = signals.junction_queue_gap(Vector3(12, 0, 11), Vector3.FORWARD,
				0, 3, 1, obstacles, route, route.get_baked_length() - offset, true, blocker)
		assert(is_finite(gap) and blocker == obstacles)
	# A negative offset must still wrap to the far end of this open route.
	gap = signals.junction_queue_gap(Vector3(12, 0, 10), Vector3.FORWARD,
			0, 3, 1, obstacles, route, -2.0, true, blocker)
	assert(is_finite(gap) and blocker == obstacles)
	# Exercise a skip across the seam, a wrapped midpoint and an exit on
	# the next lap. The seam moves but the road through the box is straight.
	for seam in [-10.0, 0.0, 10.0]:
		route.clear_points()
		for point in [Vector3(seam, 0, 0), Vector3(60, 0, 0), Vector3(60, 0, 30),
				Vector3(-60, 0, 30), Vector3(-60, 0, 0), Vector3(seam, 0, 0)]:
			route.add_point(point)
		for start_x in [-43.25, -22.75]:
			var distance: float = route.get_baked_length() - (seam - start_x)
			gap = signals.junction_queue_gap(Vector3(start_x, 0, 0), Vector3.RIGHT,
					0, 3, 1, obstacles, route, distance, true, blocker)
			assert(absf(gap - (-3.0 - start_x)) < .001 and blocker == obstacles)
	# The displaced first chord crosses the box even though the next 55 m
	# of the closed route stay entirely on the far side.
	gap = signals.junction_queue_gap(Vector3(-8, 0, 0), Vector3.RIGHT,
			0, 3, 1, obstacles, route, route.get_baked_length() - .5, true, blocker)
	assert(gap > 0 and gap < 1 and blocker == obstacles)
	# A turn inside the box must follow its final chord to the blocked outlet.
	route.clear_points()
	for point in [Vector3(-12, 0, 0), Vector3.ZERO, Vector3(0, 0, 80)]:
		route.add_point(point)
	var outlet := AABB(Vector3(-.5, -1, 6), Vector3(1, 2, 1))
	var farther := AABB(Vector3(-.5, -1, 21), Vector3(1, 2, 1))
	obstacles.assign([farther, outlet])
	signals._add_junction_box(Vector3(0, 0, 15), Vector2(3, 3))
	for order in [[0, 1], [1, 0]]:
		for cell in signals.junction_approach_grid:
			signals.junction_approach_grid[cell] = order
		gap = signals.junction_queue_gap(route.get_point_position(0), Vector3.RIGHT,
				2, 4, 1, obstacles, route, 0, false, blocker)
		assert(absf(gap - 7) < .001 and blocker == [outlet])
		# Already entering the first junction. The next one must still be checked.
		gap = signals.junction_queue_gap(Vector3(-4, 0, 0), Vector3.RIGHT,
				2, 4, 1, obstacles, route, 8, false, blocker)
		assert(absf(gap - 14) < .001 and blocker == [farther])
	# Entry alone is insufficient if the lookahead ends inside the crossing.
	route.clear_points()
	route.add_point(Vector3(-54, 0, 0))
	route.add_point(Vector3(12, 0, 0))
	obstacles.assign([AABB(Vector3(4, -1, -.5), Vector3(1, 2, 1))])
	gap = signals.junction_queue_gap(route.get_point_position(0), Vector3.RIGHT,
			2, 4, 1, obstacles, route, 0, false, blocker)
	assert(is_inf(gap) and blocker.is_empty())
	# Opposing drivers can both have an empty outlet and collide mid-turn.
	signals.junction_boxes.clear()
	signals.junction_approach_boxes.clear()
	for cell in signals.junction_approach_grid:
		signals.junction_approach_grid[cell] = [0]
	signals._add_junction_box(Vector3.ZERO, Vector2(signals.BOULEVARD_STOP_DISTANCE, signals.JUNCTION_STOP_DISTANCE))
	for side: int in [-1, 1]:
		var start := Vector3(-20, 0, 2.35) * side
		var forward := Vector3.RIGHT * side
		route.clear_points()
		route.add_point(start)
		route.add_point(Vector3(2.35, 0, 2.35) * side)
		route.add_point(Vector3(2.35, 0, -50) * side)
		obstacles.assign([AABB(Vector3(8, 0, -2.35) * side - Vector3(2, 1, 1), Vector3(4, 2, 2))])
		gap = signals.junction_queue_gap(start, forward, 2, 4, 1, obstacles, route, 0, false, blocker)
		assert(absf(gap - 3) < .001 and blocker == obstacles)
		# Opposite traffic still at its stop line must not cause another deadlock.
		obstacles[0].position.x = 17 * side - 2
		gap = signals.junction_queue_gap(start, forward, 2, 4, 1, obstacles, route, 0, false, blocker)
		assert(is_inf(gap) and blocker.is_empty())
		# A front bumper just across the line already commits to the turn.
		obstacles[0].position.x -= .05 * side
		gap = signals.junction_queue_gap(start, forward, 2, 4, 1, obstacles, route, 0, false, blocker)
		assert(absf(gap - 3) < .001 and blocker == obstacles)
	signals.free()
	print("Junction final chord, displaced start, route and box edits, fallbacks, wrap, turning exits and lookahead passed.")
	quit()

func check_vehicle_zones() -> void:
	var signals := preload("res://scripts/street_signals.gd").new()
	for x in [-32, -16, 0, 16, 32]:
		signals._add_junction_box(Vector3(x, 0, -16), Vector2(3, 5))
	var origin := AABB(Vector3(-1, -1, -17), Vector3(2, 2, 2))
	assert(signals.vehicle_in_junction(origin))
	signals._index_vehicle_zones()
	for x in range(-48, 49):
		for z in range(-34, 3):
			for size in [Vector3(2, 3, 6), Vector3(16, 3, 16), Vector3(2, 3, 64)]:
				var bounds := AABB(Vector3(x, 0, z) - size * .5, size)
				var expected := false
				for zone in signals.junction_boxes:
					if zone.intersects(bounds):
						expected = true
						break
				assert(signals.vehicle_in_junction(bounds) == expected)
	assert(not signals.vehicle_in_junction(AABB(origin.position + Vector3.UP * 8, origin.size)))
	signals.junction_boxes.clear()
	signals._index_vehicle_zones()
	assert(not signals.vehicle_in_junction(origin))
	signals.free()

func check_parked_junction_candidates() -> void:
	var parked := preload("res://scripts/parked_traffic.gd").new()
	var zone := AABB(Vector3(-3, -1, -3), Vector3(6, 3, 6))
	var remote := AABB(Vector3(100, 0, 0), Vector3.ONE)
	var zones: Array[AABB] = [zone, remote, zone]
	var fringe := AABB(Vector3(9.0005, 0, 0), Vector3.ONE)
	var distant := AABB(Vector3(12, 0, 0), Vector3.ONE)
	var boxes: Array[AABB] = [remote, distant, fringe, zone]
	parked.refresh(boxes)
	var candidates := parked.junction_candidates(zones, 5.0)
	# Keep the outlet fringe and input order even across overlapping junctions.
	assert(candidates == [remote, fringe, zone] and candidates.is_read_only())
	parked.refresh(boxes.duplicate())
	assert(is_same(candidates, parked.junction_candidates(zones, 4.5)))
	assert(parked.junction_candidates(zones, 9.0) == boxes)
	zones[1] = zone
	assert(parked.junction_candidates(zones, 5.0) == [fringe, zone])
	boxes[2] = remote
	parked.refresh(boxes)
	assert(parked.junction_candidates(zones, 5.0) == [zone])
	zones.clear()
	assert(parked.junction_candidates(zones, 5.0).is_empty())
