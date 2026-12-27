extends RefCounted
## Places a three-section A35 consist. Arrays are ordered front to rear.

const OUTER_HINGE_TO_BOGIE := 7.3
const MIDDLE_BOGIE_OFFSET := 2.5
const BOGIE_HALF_WHEELBASE := .925
const MIDDLE_HALF_HINGE_SPAN := 4.8
const OUTER_HINGE_TO_BODY_CENTER := 5.55


static func _sample(route: Curve3D, at: float, length: float) -> Vector3:
	return route.sample_baked(fposmod(at, length))


static func bogie_pose(route: Curve3D, at: float, length: float,
		half_wheelbase: float = BOGIE_HALF_WHEELBASE) -> Transform3D:
	var forward := _sample(route, at + half_wheelbase, length)
	var rear := _sample(route, at - half_wheelbase, length)
	return Transform3D(Basis.looking_at(rear.direction_to(forward)), (forward + rear) * .5)


static func _bogie_center(route: Curve3D, at: float, length: float) -> Vector3:
	var forward := _sample(route, at + BOGIE_HALF_WHEELBASE, length)
	var rear := _sample(route, at - BOGIE_HALF_WHEELBASE, length)
	return (forward + rear) * .5


static func _middle_pose(front: Vector3, rear: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(rear.direction_to(front)), (front + rear) * .5)


static func _outer_bogie_offset(route: Curve3D, at: float, length: float, hinge: Vector3, side: int) -> float:
	# Search the same 15-bit interval as the original bisection. Interpolation
	# usually locates its final cell in a few track samples on straight sections.
	const CELLS := 32768
	# On straight track the two fixed spans predict the final search cell.
	# Check both boundaries against the baked rail before accepting it.
	const STRAIGHT := MIDDLE_HALF_HINGE_SPAN + OUTER_HINGE_TO_BOGIE
	const CELL := floori((STRAIGHT - 7.0) * CELLS / 9.0)
	const START := 7.0 + 9.0 * CELL / CELLS
	const END := 7.0 + 9.0 * (CELL + 1) / CELLS
	if _bogie_center(route, at - side * END, length).distance_to(hinge) >= OUTER_HINGE_TO_BOGIE \
			and _bogie_center(route, at - side * START, length).distance_to(hinge) < OUTER_HINGE_TO_BOGIE:
		return at - side * ((START + END) * .5)
	var low := 0
	var high := CELLS
	var low_distance := _bogie_center(route, at - side * 7.0, length).distance_to(hinge)
	var high_distance := _bogie_center(route, at - side * 16.0, length).distance_to(hinge)
	for iteration in 24:
		if high - low <= 1:
			break
		var cell := (low + high) >> 1
		if iteration < 6 and high_distance > low_distance:
			var fraction := clampf((OUTER_HINGE_TO_BOGIE - low_distance) / (high_distance - low_distance), 0.0, 1.0)
			cell = clampi(low + roundi((high - low) * fraction), low + 1, high - 1)
		var along := 7.0 + 9.0 * cell / CELLS
		var distance := _bogie_center(route, at - side * along, length).distance_to(hinge)
		if distance < OUTER_HINGE_TO_BOGIE:
			low = cell
			low_distance = distance
		else:
			high = cell
			high_distance = distance
	return at - side * (7.0 + 9.0 * (low + high) * .5 / CELLS)


static func _outer_pose(hinge: Vector3, bogie: Vector3, side: int) -> Transform3D:
	var outward := hinge.direction_to(bogie)
	return Transform3D(Basis.looking_at(-side * outward), hinge + outward * OUTER_HINGE_TO_BODY_CENTER)


static func front_pose(route: Curve3D, at: float, length: float) -> Transform3D:
	var front := _bogie_center(route, at + MIDDLE_BOGIE_OFFSET, length)
	var rear := _bogie_center(route, at - MIDDLE_BOGIE_OFFSET, length)
	var middle := _middle_pose(front, rear)
	var hinge := middle * Vector3(0, 0, -MIDDLE_HALF_HINGE_SPAN)
	var outer := _outer_bogie_offset(route, at, length, hinge, -1)
	return _outer_pose(hinge, _bogie_center(route, outer, length), -1)


static func place(route: Curve3D, at: float, length: float, cars: Array[Node3D],
		joints: Array[Node3D], bogies: Array[Node3D]) -> void:
	bogies[1].transform = bogie_pose(route, at + MIDDLE_BOGIE_OFFSET, length)
	bogies[2].transform = bogie_pose(route, at - MIDDLE_BOGIE_OFFSET, length)
	var middle := _middle_pose(bogies[1].position, bogies[2].position)
	cars[1].transform = middle
	for side in [-1, 1]:
		var car_index := 0 if side < 0 else 2
		var joint_index := 0 if side < 0 else 1
		var bogie_index := 0 if side < 0 else 3
		var hinge := cars[1].transform * Vector3(0, 0, side * MIDDLE_HALF_HINGE_SPAN)
		var bogie_offset := _outer_bogie_offset(route, at, length, hinge, side)
		bogies[bogie_index].transform = bogie_pose(route, bogie_offset, length)
		var outer := _outer_pose(hinge, bogies[bogie_index].position, side)
		cars[car_index].transform = outer
		var folded := Basis.looking_at(-(middle.basis.z + outer.basis.z).normalized())
		joints[joint_index].transform = Transform3D(folded, hinge)


static func body_bounds(car: Transform3D, half_width: float, front: float, rear: float) -> AABB:
	return car * AABB(Vector3(-half_width, -.3, -front), Vector3(half_width * 2.0, 3.5, front + rear))
