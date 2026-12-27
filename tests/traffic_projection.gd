extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var baseline = preload("res://tools/traffic_turn_uncached_reference.gd").new(game)
	seed(924)
	var first: Array[Transform3D] = []
	var second: Array[Transform3D] = []
	var half := Vector2(1.15, 4)
	var other_half := Vector2(.95, 2.4)
	var overlaps := 0
	for i in 8192:
		var a := Transform3D(Basis(Vector3.UP, randf_range(-PI, PI)), Vector3.ZERO)
		var b := Transform3D(Basis(Vector3.UP, randf_range(-PI, PI)), Vector3(randf_range(-7,7),0,randf_range(-7,7)))
		if i % 4 == 0:
			a.basis = a.basis.rotated(Vector3.RIGHT, .12).scaled(Vector3(.9, 1, 1.2))
			b.basis = b.basis.rotated(Vector3.FORWARD, -.08)
			b.origin.y = 1.2
		if i < 3:
			a = Transform3D.IDENTITY
			b = Transform3D(Basis.IDENTITY, Vector3(half.x + other_half.x + (i-1)*.0001, 0, 0))
		# Exercise the lane rejection bound with either vehicle scaled or tilted.
		for reverse in [false, true]:
			var driver := b if reverse else a
			var obstacle := a if reverse else b
			# Preserve the original scalar precision until the projected extent is stored.
			var heading := obstacle.basis.z.abs()
			var extent := Vector2(heading.x * 2.4 + heading.z * .95, heading.z * 2.4 + heading.x * .95)
			var box := AABB(obstacle.origin - Vector3(extent.x, 1, extent.y), Vector3(extent.x * 2, 3, extent.y * 2))
			assert(game._traffic_pose_bounds(obstacle, .95, 2.4) == box)
			var right := driver.basis.x
			var across := absf(right.dot(obstacle.basis.x)) * other_half.x + absf(right.dot(obstacle.basis.z)) * other_half.y
			var bound: float = right.length() * game._traffic_span(obstacle.basis, other_half) + .001
			if across > bound:
				printerr("Lane rejection underestimated the projected width at ", i)
				game._finish_quit(false, 1)
				return
		var expected: float = baseline.reference_depth(a, half, b, other_half)
		if expected != game._traffic_footprint_depth(a, half, b, other_half):
			printerr("Depth mismatch at ", i)
			game._finish_quit(false, 1)
			return
		overlaps += int(expected > .0001)
		first.append(a)
		second.append(b)
	print("Exact matches ", first.size(), " overlapping ", overlaps)
	# Compare the packed pedestrian scan with individual footprint projections.
	var points := PackedVector3Array([Vector3(1.5, 0, -2), Vector3(-1.5, 0, -3),
		Vector3(1.4999, 0, -4), Vector3(0, 0, 0), Vector3(0, 0, 2)])
	for pose in first:
		for limit in [INF, -1.0, 1.0]:
			var nearest: float = limit
			for point in points:
				nearest = minf(nearest, game._forward_traffic_gap(pose, 2.0, 1.05, point, Vector2(.45, .45)))
			if nearest != game._pedestrian_traffic_clearance(pose, 2.0, 1.05, points, limit):
				printerr("Pedestrian clearance mismatch at ", pose)
				game._finish_quit(false, 1)
				return
	print("Pedestrian clearance matches ", first.size() * 3, " scans")
	for optimized in [false,true,true,false,true,false,false,true]:
		var start := Time.get_ticks_usec()
		var total := 0.0
		for i in first.size():
			if optimized:
				total += game._traffic_footprint_depth(first[i], half, second[i], other_half)
			else:
				total += baseline.reference_depth(first[i], half, second[i], other_half)
		print("Reused projections ", optimized, " us ", Time.get_ticks_usec()-start, " sum ",total)
	game._finish_quit(false)
