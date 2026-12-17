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
	quit()
