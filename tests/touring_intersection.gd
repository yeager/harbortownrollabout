extends SceneTree

func _initialize() -> void:
	check.call_deferred()

# Project the rendered vertices independently of the traffic controller's rectangles.
func extent(actor: Node3D, axis: Vector3) -> Vector2:
	var span := Vector2(INF, -INF)
	for part: MeshInstance3D in actor.find_children("*", "MeshInstance3D", true, false):
		if not part.is_visible_in_tree() or not part.mesh:
			continue
		var pose := part.global_transform
		for surface in part.mesh.get_surface_count():
			var points: PackedVector3Array = part.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
			for point in points:
				var distance := axis.dot(pose * point)
				span.x = minf(span.x, distance)
				span.y = maxf(span.y, distance)
	assert(is_finite(span.x) and span.y > span.x)
	return span

func check() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	game.traffic_colour_offset = 0
	game.traffic_occupant_random.seed = 74
	root.add_child(game)
	current_scene = game
	game._on_vehicle_selected(game.FOORD_T)
	await game._start_game()
	game.time_mode = 0
	game.mouse_gas = true
	var spokes: Array = game.vehicle_model.find_children("Radial spokes*", "MeshInstance3D", true, false)
	var wheel_poses: Dictionary[Node3D, Basis] = {}
	for part: MeshInstance3D in spokes:
		var wheel := part.get_parent() as Node3D
		assert(wheel.name.begins_with("Rolling wheel"))
		assert(part.transform.is_equal_approx(Transform3D.IDENTITY))
		wheel_poses[wheel] = wheel.basis
	assert(spokes.size() == 4 and wheel_poses.size() == 4)
	var pairs := 0
	for step in 360:
		game._process(1.0 / 60.0)
		var cars: Array = game._road_traffic_vehicles()
		for i in cars.size():
			var a: Dictionary = cars[i]
			for j in i:
				var b: Dictionary = cars[j]
				var depth: float = game._traffic_footprint_depth(a.actor.transform, Vector2(a.width, a.length),
					b.actor.transform, Vector2(b.width, b.length))
				assert(depth <= .001, "Traffic pair %d/%d at step %d overlaps by %f" % [i, j, step, depth])
				pairs += 1
		if step == 44:
			for wheel: Node3D in wheel_poses:
				assert(not wheel.basis.is_equal_approx(wheel_poses[wheel]))
		if step == 179:
			assert(game.vehicle_index == game.FOORD_T)
			var first: Node3D = cars[0].actor
			var second: Node3D = cars[1].actor
			assert(first.position.distance_to(second.position) < 4.0)
			assert(first.position.distance_to(game.ambulance.position) < 5.0)
			var axis := second.global_basis.x.normalized()
			var left := extent(first, axis)
			var right := extent(second, axis)
			var gap := maxf(left.x - right.y, right.x - left.y)
			assert(gap > 0.0, "No visible separation on the second vehicle's lateral axis")
			print("Projected mesh gap at frame 180 in metres ", gap)
	assert(pairs > 0)
	print("Checked traffic pairs ", pairs)
	game._finish_quit(false)
