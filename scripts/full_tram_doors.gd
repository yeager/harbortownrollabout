extends RefCounted
## Drives the imported A35 door pivots and low-platform boarding step.

const Geometry := preload("res://scripts/full_tram_geometry.gd")
const BoardingStep := preload("res://scripts/full_tram_boarding_step.gd")
const OUTWARD_TRAVEL := .092
const SLIDE_TRAVEL := .66
const PLATFORM_EDGE_REACH := .45
const DOOR_HALF_WIDTH := .65

var _leaves: Array[Node3D] = []
var _closed: Array[Vector3] = []
var _slide_directions: Array[float] = []
var _doorway_centers: Array[Vector3] = []
var _centre: Node3D
var _step: Node3D

func _init(cars: Array[Node3D]) -> void:
	_centre = cars[0]
	for car in cars:
		var leaves := car.find_children("Passenger sliding door leaf*", "Node3D", false, false)
		var center_z := 0.0
		for leaf: Node3D in leaves:
			center_z += leaf.position.z
		center_z /= maxf(leaves.size(), 1)
		for leaf: Node3D in leaves:
			_leaves.append(leaf)
			_closed.append(leaf.position)
			_slide_directions.append(signf(leaf.position.z - center_z))
			_doorway_centers.append(Vector3(leaf.position.x, leaf.position.y, center_z))
	_step = BoardingStep.new()
	_centre.add_child(_step)

func doorway_centers_at(deck: MeshInstance3D) -> Array[Vector3]:
	var centers: Array[Vector3] = []
	var bounds := deck.get_aabb()
	var deck_to_local := deck.global_transform.affine_inverse()
	var deck_center := deck.to_global(bounds.get_center())
	for index in _leaves.size():
		if _slide_directions[index] <= 0.0:
			continue
		var car := _leaves[index].get_parent() as Node3D
		if _door_faces_platform(index, car, bounds, deck_to_local, deck_center):
			centers.append(car.to_global(_doorway_centers[index]))
	return centers

func _door_faces_platform(index: int, car: Node3D, bounds: AABB, deck_to_local: Transform3D,
		deck_center: Vector3) -> bool:
	var side := signf(_closed[index].x)
	if side != signf(car.to_local(deck_center).x):
		return false
	var car_to_deck := deck_to_local * car.global_transform
	for edge in [-DOOR_HALF_WIDTH, DOOR_HALF_WIDTH]:
		var point := car_to_deck * (_doorway_centers[index] + Vector3(0, 0, edge))
		var gap := maxf(bounds.position.x - point.x, point.x - bounds.end.x)
		if gap < 0.0 or gap > PLATFORM_EDGE_REACH or point.z < bounds.position.z or point.z > bounds.end.z:
			return false
	return true

func pose(route: Curve3D, at: float, stop_offset: float, speed: float,
		deck: MeshInstance3D, requested_opening: float) -> void:
	var opening := 0.0
	if deck != null and Geometry.at_platform_stop(route, at, stop_offset, speed):
		opening = clampf(requested_opening, 0.0, 1.0)
	var deck_bounds := AABB()
	var deck_to_local := Transform3D.IDENTITY
	var deck_center := Vector3.ZERO
	if opening > 0.0:
		deck_bounds = deck.get_aabb()
		deck_to_local = deck.global_transform.affine_inverse()
		deck_center = deck.to_global(deck_bounds.get_center())
	var platform_side := 0.0
	for index in _leaves.size():
		var leaf := _leaves[index]
		var car := leaf.get_parent() as Node3D
		var closed := _closed[index]
		var side := signf(closed.x)
		leaf.position = closed
		if opening <= 0.0 or not _door_faces_platform(index, car, deck_bounds, deck_to_local, deck_center):
			continue
		if car == _centre:
			platform_side = side
		leaf.position.x += side * OUTWARD_TRAVEL * minf(opening * 4.0, 1.0)
		leaf.position.z += _slide_directions[index] * SLIDE_TRAVEL * maxf((opening - .25) / .75, 0.0)

	_step.hide()
	if platform_side == 0.0:
		return
	for threshold: MeshInstance3D in _centre.find_children("Centre entry threshold*", "MeshInstance3D", false, false):
		if signf(threshold.position.x) != platform_side:
			continue
		var bounds := threshold.get_aabb()
		var edge_x := bounds.position.x if platform_side < 0 else bounds.end.x
		var world_edge := threshold.to_global(Vector3(edge_x, bounds.end.y, bounds.get_center().z))
		var contact := deck.to_local(world_edge)
		contact.x = deck_bounds.position.x if contact.x < deck_bounds.get_center().x else deck_bounds.end.x
		contact.y = deck_bounds.end.y
		_step.pose(_centre.to_local(world_edge), _centre.to_local(deck.to_global(contact)), opening)
		return
