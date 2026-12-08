extends RefCounted
## Drives the imported A35 door pivots and low-platform boarding step.

const Geometry := preload("res://scripts/full_tram_geometry.gd")
const BoardingStep := preload("res://scripts/full_tram_boarding_step.gd")
const OUTWARD_TRAVEL := .092
const SLIDE_TRAVEL := .66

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

func doorway_centers_toward(world_position: Vector3) -> Array[Vector3]:
	var centers: Array[Vector3] = []
	for index in _leaves.size():
		var car := _leaves[index].get_parent() as Node3D
		var closed := _closed[index]
		if _slide_directions[index] > 0.0 and signf(closed.x) == signf(car.to_local(world_position).x):
			centers.append(car.to_global(_doorway_centers[index]))
	return centers

func pose(route: Curve3D, at: float, stop_offset: float, speed: float,
		deck: MeshInstance3D, requested_opening: float) -> void:
	var opening := 0.0
	if deck != null and Geometry.at_platform_stop(route, at, stop_offset, speed):
		opening = clampf(requested_opening, 0.0, 1.0)
	var deck_center := deck.to_global(deck.get_aabb().get_center()) if deck != null else Vector3.ZERO
	for index in _leaves.size():
		var leaf := _leaves[index]
		var car := leaf.get_parent() as Node3D
		var closed := _closed[index]
		var side := signf(closed.x)
		leaf.position = closed
		if opening <= 0.0 or side != signf(car.to_local(deck_center).x):
			continue
		leaf.position.x += side * OUTWARD_TRAVEL * minf(opening * 4.0, 1.0)
		leaf.position.z += _slide_directions[index] * SLIDE_TRAVEL * maxf((opening - .25) / .75, 0.0)

	_step.hide()
	if opening <= 0.0:
		return
	var platform_side := signf(_centre.to_local(deck_center).x)
	var deck_bounds := deck.get_aabb()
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
