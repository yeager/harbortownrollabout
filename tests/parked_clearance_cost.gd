extends SceneTree

const ParkedTraffic := preload("res://scripts/parked_traffic.gd")

func reference(pose: Transform3D, reach: float, half_width: float,
		parked_bounds: Array[AABB], clearance: float) -> float:
	var right := pose.basis.x
	var back := pose.basis.z
	var across_x := absf(right.x)
	var across_z := absf(right.z)
	var along_x := absf(back.x)
	var along_z := absf(back.z)
	for bounds in parked_bounds:
		var offset := bounds.get_center() - pose.origin
		var ahead := -back.dot(offset)
		if ahead <= 0.0:
			continue
		var extent_x := bounds.size.x * .5
		var extent_z := bounds.size.z * .5
		var along := along_x * extent_x + along_z * extent_z
		var gap := ahead - reach - along
		# A farther obstacle cannot lower the gap already found.
		if gap >= clearance:
			continue
		var across := across_x * extent_x + across_z * extent_z
		if absf(right.dot(offset)) < half_width + across:
			clearance = gap
	return clearance

func _initialize() -> void:
	seed(741)
	var boxes: Array[AABB] = []
	var poses: Array[Transform3D] = []
	for i in 65:
		boxes.append(AABB(Vector3(randf_range(-50,50),0,randf_range(-50,50)), Vector3(randf_range(.1,5),3,randf_range(.1,12))))
	for i in 512:
		poses.append(Transform3D(Basis(Vector3.UP, randf_range(-PI,PI)), Vector3(randf_range(-50,50),0,randf_range(-50,50))))
	var centers := PackedVector3Array()
	var radius := ParkedTraffic.prepare(boxes, centers)
	for pose in poses:
		for gap in [INF, -1.0, 0.0, 2.0, 30.0]:
			if reference(pose, 2.5, 1, boxes, gap) != ParkedTraffic.clearance_ahead(pose, 2.5, 1, boxes, gap, centers, radius):
				quit(1)
				return
	for amount in [4,10,20]:
		var readings := [[], []]
		for block in [0,1,1,0,1,0,0,1]:
			var start := Time.get_ticks_usec()
			for i in 400:
				if block:
					radius = ParkedTraffic.prepare(boxes, centers)
					for j in amount:
						ParkedTraffic.clearance_ahead(poses[i+j], 2.5, 1, boxes, INF, centers, radius)
				else:
					for j in amount:
						reference(poses[i+j], 2.5, 1, boxes, INF)
			readings[block].append((Time.get_ticks_usec()-start)/400.0)
		print(amount," vehicles, reference and filtered us ",readings)
	verify_turn_cells(boxes.duplicate())
	verify_lanes(boxes)
	quit()

func verify_lanes(boxes: Array[AABB]) -> void:
	var traffic := ParkedTraffic.new()
	var checks := 0
	for tick in 800:
		# Change the same array in place, including a move without a size change.
		if tick == 100:
			boxes[0] = AABB(Vector3(-1, 0, -6), Vector3(2, 2, 4))
		if tick == 200:
			boxes.append(AABB(Vector3(0, 0, -2), Vector3.ONE))
		if tick == 300:
			boxes.pop_back()
		if tick == 400:
			boxes.reverse()
		if tick == 700:
			boxes.clear()
		traffic.refresh(boxes)
		for id in 8:
			var angle := id * .6 + sin(tick * .1) * .002
			if tick > 500:
				angle += tick * .032
			var pose := Transform3D(Basis(Vector3.UP, angle), Vector3(sin(tick * .04) * 2, 0, 8 - tick * .03))
			var width := .6 if tick % 31 < 24 else 1.8
			for gap in [INF, -1.0, 4.0]:
				var expected := reference(pose, 2.5, width, boxes, gap)
				var actual := traffic.lane_clearance(id, pose, 2.5, width, gap)
				assert(actual == expected, "Parked clearance mismatch at tick %d for actor %d" % [tick, id])
				checks += 1
	print("Parked lane clearance matched ", checks, " queries")

func verify_turn_cells(boxes: Array[AABB]) -> void:
	var traffic := ParkedTraffic.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 74
	var checks := 0
	var empty: Array[AABB] = []
	var previous := traffic.refresh(empty)
	assert(previous.is_read_only())
	for tick in 8:
		# Include a zero-size obstacle touching a cell edge and a spanning box.
		boxes[0] = AABB(Vector3(-16 + tick * 8, 0, 16), Vector3.ZERO)
		boxes[1] = AABB(Vector3(-49, 0, -17), Vector3(99, 2, 34))
		var snapshot := traffic.refresh(boxes)
		assert(snapshot.is_read_only() and is_same(snapshot, traffic.refresh(boxes)))
		assert(is_same(previous, traffic.turn_candidates(previous, Vector3.ZERO, Vector3.ONE)))
		for i in 1024:
			var center := Vector3(rng.randf_range(-80, 80), 0, rng.randf_range(-80, 80))
			if i < 128:
				center = Vector3((i % 9 - 4) * 16, 0, (i % 7 - 3) * 16)
			var extent: Vector3 = Vector3.ONE * [0.0, .001, 3.5, 7.999, 8.0, 11.0][i % 6]
			var low := center - extent
			var high := center + extent
			var nearby := traffic.turn_candidates(snapshot, low, high)
			if extent.x >= 8.0:
				assert(is_same(nearby, snapshot))
			assert(overlapping(nearby, low, high) == overlapping(boxes, low, high))
			checks += 1
		previous = snapshot
	assert(traffic.refresh(empty).is_empty())
	print("Parked turn candidates matched ", checks, " ordered scans")

func overlapping(boxes: Array[AABB], low: Vector3, high: Vector3) -> Array[AABB]:
	var hits: Array[AABB] = []
	for box in boxes:
		if box.position.x <= high.x and box.end.x >= low.x and box.position.z <= high.z and box.end.z >= low.z:
			hits.append(box)
	return hits
