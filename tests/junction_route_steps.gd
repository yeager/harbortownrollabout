extends SceneTree
## Junction sampling must preserve the original one-metre chords, including wrap.

func _initialize() -> void:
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
	signals.free()
	print("Junction final chord, displaced start, route and box edits, fallbacks and wrap passed.")
	quit()
