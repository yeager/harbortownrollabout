extends RefCounted
## One shared center list per traffic tick, in parked obstacle order.
static func prepare(boxes: Array[AABB], centers: PackedVector3Array) -> float:
	centers.resize(boxes.size())
	var radius_squared := 0.0
	for i in boxes.size():
		var box := boxes[i]
		centers[i] = box.get_center()
		radius_squared = maxf(radius_squared, box.size.length_squared())
	return sqrt(radius_squared) * .5 + .01

static func clearance_ahead(pose: Transform3D, reach: float, half_width: float,
		parked_bounds: Array[AABB], clearance: float, centers: PackedVector3Array, radius: float) -> float:
	var right := pose.basis.x
	var back := pose.basis.z
	var across_x := absf(right.x)
	var across_z := absf(right.z)
	var along_x := absf(back.x)
	var along_z := absf(back.z)
	# A box cannot project farther onto the side axis than its half diagonal
	# times the axis length. Only fetch the full AABB inside that strip.
	var limit := half_width + radius * right.length()
	var index := -1
	for center in centers:
		index += 1
		var offset := center - pose.origin
		var side := absf(right.dot(offset))
		if side >= limit:
			continue
		var ahead := -back.dot(offset)
		if ahead <= 0.0:
			continue
		var bounds := parked_bounds[index]
		var extent_x := bounds.size.x * .5
		var extent_z := bounds.size.z * .5
		var along := along_x * extent_x + along_z * extent_z
		var gap := ahead - reach - along
		# A farther obstacle cannot lower the gap already found.
		if gap >= clearance:
			continue
		var across := across_x * extent_x + across_z * extent_z
		if side < half_width + across:
			clearance = gap
	return clearance
