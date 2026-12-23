extends RefCounted
## Four-wheel steering about a reference point between the overhangs.
const Coverage := preload("res://environment/rink_ice_coverage.gd")
const PIVOT_Z := .514
const MAX_CURVATURE := .31
const BOARD_OFFSET := .05
const APRON := Rect2(30, -4, 15, 18)
const GATE := Rect2(30.0, 1.93, 2.65, 4.14)
const HULL := AABB(Vector3(-1.066, 0, -2.006), Vector3(2.132, 2.2, 5.034))

static func point_allowed(point: Vector3, gate_open: bool) -> bool:
	var flat := Vector2(point.x, point.z)
	return inside_boards(flat, .02) or APRON.has_point(flat) or gate_open and GATE.has_point(flat)

static func inside_boards(point: Vector2, margin: float) -> bool:
	if not point.is_finite():
		return false
	var outer := point.abs() - (Coverage.HALF_SIZE - Vector2.ONE * Coverage.CORNER_RADIUS)
	var distance := outer.max(Vector2.ZERO).length() + minf(maxf(outer.x, outer.y), 0.0)
	return distance <= Coverage.CORNER_RADIUS + BOARD_OFFSET - margin

static func wheel_angle(at: Vector3, curvature: float) -> float:
	return atan(curvature * (at.z - PIVOT_Z) / (1.0 - curvature * at.x))

static func footprint(pose: Transform3D) -> PackedVector2Array:
	var points := PackedVector2Array()
	for point: Vector3 in [Vector3(HULL.position.x, 0, HULL.position.z), Vector3(HULL.end.x, 0, HULL.position.z),
			Vector3(HULL.end.x, 0, HULL.end.z), Vector3(HULL.position.x, 0, HULL.end.z)]:
		var transformed := pose * point
		points.append(Vector2(transformed.x, transformed.z))
	return points

static func overlaps(pose: Transform3D, rectangle: Rect2) -> bool:
	var body := footprint(pose)
	var obstacle := PackedVector2Array([rectangle.position, rectangle.position + Vector2(rectangle.size.x, 0),
		rectangle.end, rectangle.position + Vector2(0, rectangle.size.y)])
	for axis: Vector2 in [Vector2.RIGHT, Vector2.DOWN,
			Vector2(pose.basis.x.x, pose.basis.x.z), Vector2(pose.basis.z.x, pose.basis.z.z)]:
		var body_low := INF
		var body_high := -INF
		var obstacle_low := INF
		var obstacle_high := -INF
		for point in body:
			body_low = minf(body_low, point.dot(axis))
			body_high = maxf(body_high, point.dot(axis))
		for point in obstacle:
			obstacle_low = minf(obstacle_low, point.dot(axis))
			obstacle_high = maxf(obstacle_high, point.dot(axis))
		if body_high <= obstacle_low or obstacle_high <= body_low:
			return false
	return true

static func felt_allowed(pose: Transform3D, gate_open: bool) -> bool:
	# The drawbar keeps the outside edge above its ice footprint while
	# lifting. This convex envelope includes both sides, raised or lowered.
	# The outward boards leave 5 cm around the 8.5 m ice corner.
	# A 1.12 m circle encloses the 2.22 m wide, 0.21 m deep wings.
	var centre := pose.origin + pose.basis.z * 2.965
	if absf(centre.x) <= 20.37 and absf(centre.z) <= 13.87:
		return true
	var low := Vector2(INF, INF)
	var high := Vector2(-INF, -INF)
	for side: int in [-1, 1]:
		var across: Vector3 = pose.basis.x * side
		for edge: Vector2 in [Vector2(1.11005, 2.860), Vector2(1.11005, 2.95805),
				Vector2(1.091, 3.019), Vector2(1.062, 3.06505)]:
			var point := pose.origin + across * edge.x + pose.basis.z * edge.y
			var flat := Vector2(point.x, point.z)
			low = low.min(flat)
			high = high.max(flat)
			if not inside_boards(flat, .02) and not APRON.has_point(flat) and not (gate_open and GATE.has_point(flat)):
				return false
	if high.x >= 30.05 and low.x <= 32.52:
		if low.x <= 30.22 and (not gate_open or low.y <= 1.93 or high.y >= 6.07):
			return false
		if gate_open and ((low.y <= 1.93 and high.y >= 1.75) or (low.y <= 6.25 and high.y >= 6.07)):
			return false
	return true

static func pose_allowed(pose: Transform3D, curvature: float, gate_open: bool) -> bool:
	if not pose.is_finite() or not is_finite(curvature) or absf(curvature) > MAX_CURVATURE:
		return false
	for x in [HULL.position.x, HULL.end.x]:
		for z in [HULL.position.z, HULL.end.z]:
			if not point_allowed(pose * Vector3(x, 0, z), gate_open):
				return false
	if not felt_allowed(pose, gate_open):
		return false
	var corners := footprint(pose)
	for index in 4:
		var first := corners[index]
		var last := corners[(index + 1) % 4]
		if minf(first.x, last.x) < 30.05 and maxf(first.x, last.x) >= 30.05:
			var crossing_z := lerpf(first.y, last.y, (30.05 - first.x) / (last.x - first.x))
			if not gate_open or crossing_z < GATE.position.y or crossing_z > GATE.end.y:
				return false
	if gate_open:
		for leaf: Rect2 in [Rect2(30.22, 1.75, 2.3, .18), Rect2(30.22, 6.07, 2.3, .18)]:
			if overlaps(pose, leaf):
				return false
	elif overlaps(pose, Rect2(30.05, 1.75, .344, 4.5)):
		return false
	# Check the actual turning tyre rectangles, beyond the fixed body envelope.
	for x in [-.866, .866]:
		for z in [-.98, .98]:
			var axle := Vector3(x, 0, z)
			var angle := wheel_angle(axle, curvature)
			for lateral in [-.111, .111]:
				for longitudinal in [-.32, .32]:
					var point := axle + Vector3(lateral, 0, longitudinal).rotated(Vector3.UP, angle)
					if not point_allowed(pose * point, gate_open):
						return false
	return true

static func moved_pose(pose: Transform3D, distance: float, curvature: float) -> Transform3D:
	var pivot := pose * Vector3(0, 0, PIVOT_Z)
	var angle := distance * curvature
	var step := Vector3(0, 0, -distance)
	if absf(curvature) > .000001:
		step = Vector3((1.0 - cos(angle)) / curvature, 0, -sin(angle) / curvature)
	var turned := pose.basis.rotated(Vector3.UP, -angle)
	return Transform3D(turned, pivot + pose.basis * step - turned.z * PIVOT_Z)
