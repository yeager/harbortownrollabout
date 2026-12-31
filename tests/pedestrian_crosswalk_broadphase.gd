extends SceneTree
## Compare the crossing broad phase with the original exact checks.

func _initialize() -> void:
	run.call_deferred()

func reference(lights, from: Vector3, to: Vector3, closed: PackedVector3Array) -> bool:
	for zebra in lights.street_crosswalks:
		if lights._enters_crosswalk(from, to, zebra.center, zebra.axis, zebra.curb_distance) and not lights._street_walk_green(zebra):
			return false
	for i in range(0, closed.size(), 2):
		if lights._enters_crosswalk(from, to, closed[i], closed[i + 1], 8.7):
			return false
	return true

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var lights = game.street_signals
	assert(not lights.street_crosswalks.is_empty())
	assert(lights.street_walk_limits.size() == lights.street_crosswalks.size())
	for i in lights.street_crosswalks.size():
		var zone: AABB = lights.street_crosswalks[i].occupancy_zone
		assert(lights.street_walk_limits[i] == Vector4(zone.position.x, zone.position.z, zone.end.x, zone.end.z))
	var rng := RandomNumberGenerator.new()
	rng.seed = 82731
	var starts := PackedVector3Array()
	var ends := PackedVector3Array()
	# Include long segments, curb boundaries, lateral edges and different heights.
	for zebra in lights.street_crosswalks:
		var center: Vector3 = zebra.center
		var axis: Vector3 = zebra.axis
		var side := axis.cross(Vector3.UP)
		for edge in [-1, 1]:
			for lateral in [-1.451, -1.45, 0.0, 1.45, 1.451]:
				for shift in [-.02, 0.0, .02]:
					var start: Vector3 = center + axis * (edge * (float(zebra.curb_distance) + shift)) + side * lateral
					start.y = rng.randf_range(-4, 4)
					starts.append(start)
					ends.append(start - axis * edge * .3)
	for i in 12000:
		var start := Vector3(rng.randf_range(-400, 180), rng.randf_range(-4, 4), rng.randf_range(-100, 100))
		starts.append(start)
		ends.append(start + Vector3(rng.randf_range(-18, 18), 0, rng.randf_range(-18, 18)))
	var blocked := 0
	var old_us := 0
	var new_us := 0
	for phase in [0, 3, 6]:
		lights.phase = phase
		var closed: PackedVector3Array = lights.closed_tram_crosswalks()
		var expected := PackedByteArray()
		var stamp := Time.get_ticks_usec()
		for i in starts.size():
			var clear := reference(lights, starts[i], ends[i], closed)
			expected.append(int(clear))
			blocked += int(not clear)
		old_us += Time.get_ticks_usec() - stamp
		stamp = Time.get_ticks_usec()
		for i in starts.size():
			assert(lights.pedestrian_step_clear(starts[i], ends[i], closed) == bool(expected[i]), "Crosswalk result changed")
		new_us += Time.get_ticks_usec() - stamp
	assert(blocked > 0)
	print("Crosswalk equivalence cases=", starts.size() * 3, " blocked=", blocked,
		" reference_us=", old_us, " broadphase_us=", new_us)
	game._finish_quit(false)
