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

class Lane:
	var axis: Vector3
	var origin: Vector3
	var width := 0.0
	var boxes: Array[AABB] = []
	var centers := PackedVector3Array()

var _bounds: Array[AABB] = []
var _centers := PackedVector3Array()
var _radius := 0.0
var _extent := 0.0
var _lanes: Dictionary[int, Lane] = {}

func refresh(boxes: Array[AABB]) -> void:
	if boxes == _bounds:
		return
	_bounds = boxes.duplicate()
	_radius = prepare(_bounds, _centers)
	_extent = 0.0
	for center in _centers:
		_extent = maxf(_extent, center.length())
	_lanes.clear()

func lane_clearance(id: int, pose: Transform3D, reach: float, half_width: float, gap: float) -> float:
	var lane: Lane = _lanes.get(id)
	var axis := pose.basis.x
	if not lane:
		lane = Lane.new()
		_lanes[id] = lane
	# For any center c, the change in c dot axis is bounded by the
	# maximum center length times the change in the axis.
	var drift := absf(axis.dot(pose.origin) - lane.axis.dot(lane.origin))
	drift += (_extent + _radius) * axis.distance_to(lane.axis)
	if half_width + drift >= lane.width:
		if lane.axis.distance_squared_to(axis) > .0001:
			lane.axis = axis
			lane.width = 0.0
			return clearance_ahead(pose, reach, half_width, _bounds, gap, _centers, _radius)
		lane.axis = axis
		lane.origin = pose.origin
		lane.width = half_width + 1.0
		lane.boxes.clear()
		lane.centers.clear()
		# Leave room for sideways movement and rounding at the strip edge.
		var limit := lane.width + _radius * axis.length() + .01
		for i in _centers.size():
			if absf(axis.dot(_centers[i] - lane.origin)) < limit:
				lane.boxes.append(_bounds[i])
				lane.centers.append(_centers[i])
	return clearance_ahead(pose, reach, half_width, lane.boxes, gap, lane.centers, _radius)
