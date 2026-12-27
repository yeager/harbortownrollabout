extends RefCounted
## Temporary driver for the three western parking bays. Restore the original
## cabin transforms before returning control to a player or parking the car.

var person: Node3D
var car: Node3D
var center: Vector3
var axis: Vector3
var radius := 0.0
var rest := {}
var cabin: MeshInstance3D
var glazing := {}
var grips: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]

func _init(game, actor: Node3D, id: int) -> void:
	car = actor
	var estate: bool = id == game.CLASSIC_ESTATE
	var sedan: bool = id == game.ELECTRIC_SEDAN
	assert(estate or sedan or id == game.CLASSIC_FASTBACK)
	var prefix := "Steering " if estate else ("Teslo steering " if sedan else "Saav steering ")
	var rim := car.find_child(prefix + "rim", true, false) as MeshInstance3D
	for part: MeshInstance3D in car.find_children(prefix + "*", "MeshInstance3D", true, false):
		if part == rim or "hub" in part.name or "spoke" in part.name:
			rest[part] = part.transform
	center = car.to_local(rim.to_global(rim.get_aabb().get_center()))
	var relative := car.global_transform.affine_inverse() * rim.global_transform
	var cross := 0.0
	var difference := 0.0
	for surface in rim.mesh.get_surface_count():
		for vertex: Vector3 in rim.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
			var p := relative * vertex - center
			radius = maxf(radius, absf(p.x))
			cross += 2.0 * p.y * p.z
			difference += p.y * p.y - p.z * p.z
	axis = Vector3.BACK.rotated(Vector3.RIGHT, .5 * atan2(cross, difference))
	radius *= .9
	if id == game.CLASSIC_FASTBACK:
		cabin = car.find_child("Cabin", true, false)
		for surface in cabin.mesh.get_surface_count():
			if cabin.mesh.surface_get_material(surface).resource_name.begins_with("Smoked blue glazing"):
				glazing[surface] = cabin.get_surface_override_material(surface)
		game._fit_occupant_glazing(car, "Cabin", "Smoked blue glazing")
	var state: int = game.traffic_occupant_random.state
	person = game._add_seated_occupant(car, "Parking", Vector3.ZERO, true, false)
	game.traffic_occupant_random.state = state
	person.rotation = Vector3.ZERO
	person.scale = Vector3.ONE * (.59 if estate else .60)
	person.position = game.PLAYER_DRIVER_HEADS[id] - person.basis * Vector3(0, 1.635, -.003)
	if estate:
		# Keep the hips on the cushion while lifting the eyes above the high rim.
		person.scale = Vector3.ONE * .65
		person.position.y = .526 - .66 * person.scale.y
	var knee := Vector3(.16,.76,-.35) if estate else Vector3(.16,.77,-.35)
	var ankle := Vector3(.15,.389,-.52) if estate else Vector3(.15,.465 if sedan else .46,-.55)
	game._build_driving_legs(person, "Seated legs", knee, ankle)
	person.get_node("Seated legs").show()
	game._add_gripping_hands(person)
	for arm: Node3D in person.get_meta("arms"):
		arm.rotation = Vector3.ZERO
	pose(game, 0.0)
	game._move_parked_render_state(person, null, game._parked_snapshot_owner(car))

func pose(game, angle: float) -> void:
	var turn := Basis(axis, clampf(angle / .46, -1.0, 1.0) * 1.2)
	var pivot := Transform3D(turn, center - turn * center)
	for part: MeshInstance3D in rest:
		var parent := car.global_transform.affine_inverse() * part.get_parent_node_3d().global_transform
		part.transform = parent.affine_inverse() * pivot * parent * rest[part]
	for arm: Node3D in person.get_meta("arms"):
		var side := signf(arm.position.x)
		var radial := turn.x * side
		var hand: Node3D = arm.get_node("Hand")
		hand.basis = Basis(radial, axis, radial.cross(axis) * side)
		var grip := car.to_global(center + radial * radius)
		grips[int(side > 0)] = grip
		game._fit_driver_arm(arm, grip, Vector3.UP * .060)

func detach(game) -> void:
	game._move_parked_render_state(person, game._parked_snapshot_owner(car), null)
	for part: MeshInstance3D in rest:
		part.transform = rest[part]
	for surface: int in glazing:
		cabin.set_surface_override_material(surface, glazing[surface])
	person.free()
