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

# Index each obstacle in every cell a turning vehicle could reach from its
# centre. Preserve insertion order for the exact footprint tests.
const TURN_CELL := 16.0
const TURN_MARGIN := 8.0
var _turn_cells: Dictionary[Vector2i, Array] = {}
var _empty: Array[AABB] = []

var _junction_zones: Array[AABB] = []
var _junction_margin := -1.0
var _junction_bounds: Array[AABB] = []

# All city drivers share one ordered list. Include both the entry vicinity
# and the extra millimetre used for the outlet test in junction_queue_gap.
func junction_candidates(zones: Array[AABB], largest_vehicle: float) -> Array[AABB]:
	if largest_vehicle <= _junction_margin and zones == _junction_zones:
		return _junction_bounds
	_junction_margin = ceilf(largest_vehicle)
	_junction_zones = zones.duplicate()
	var areas: Array[AABB] = []
	for zone in zones:
		areas.append(zone.grow(_junction_margin + 1.01))
	_junction_bounds = []
	for box in _bounds:
		for area in areas:
			if area.intersects(box):
				_junction_bounds.append(box)
				break
	_junction_bounds.make_read_only()
	return _junction_bounds

func refresh(boxes: Array[AABB]) -> Array[AABB]:
	if _bounds.is_read_only() and boxes == _bounds:
		return _bounds
	_bounds = boxes.duplicate()
	_radius = prepare(_bounds, _centers)
	_extent = 0.0
	for center in _centers:
		_extent = maxf(_extent, center.length())
	_lanes.clear()
	_junction_margin = -1.0
	_bounds.make_read_only()
	_turn_cells.clear()
	for box in _bounds:
		var low := box.position - Vector3.ONE * TURN_MARGIN
		var high := box.end + Vector3.ONE * TURN_MARGIN
		for x in range(floori(low.x / TURN_CELL), floori(high.x / TURN_CELL) + 1):
			for z in range(floori(low.z / TURN_CELL), floori(high.z / TURN_CELL) + 1):
				var key := Vector2i(x, z)
				if not _turn_cells.has(key):
					var cell: Array[AABB] = []
					_turn_cells[key] = cell
				_turn_cells[key].append(box)
	return _bounds

func turn_candidates(boxes: Array[AABB], low: Vector3, high: Vector3) -> Array[AABB]:
	# External queries may pass arbitrary boxes. Only use the index for the
	# immutable snapshot returned by refresh, including on repeated samples.
	if not is_same(boxes, _bounds):
		return boxes
	var center := (low + high) * .5
	if maxf(center.x - low.x, high.x - center.x) >= TURN_MARGIN \
		or maxf(center.z - low.z, high.z - center.z) >= TURN_MARGIN:
		return boxes
	var key := Vector2i(floori(center.x / TURN_CELL), floori(center.z / TURN_CELL))
	return _turn_cells.get(key, _empty)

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
