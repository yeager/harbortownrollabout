extends RefCounted
## Both game avatars retain their natural stature in the open operator station.
var owner: Node3D
var city: Node3D
var machine: Node3D
var actor: Node3D
var steering_wheel: Node3D
var steering_rest := Basis.IDENTITY
var left_grip: Node3D
var lever_grip: Node3D

func build(rink: Node3D) -> void:
	owner = rink
	city = owner.city
	machine = owner.machine
	city._make_walker("Combine driver", 0, 0, 1, Color("#648faa"), Color("#30414d"))
	actor = city.walker_data.pop_back().actor
	actor.name = "ResurfacerOperator"
	actor.reparent(machine, false)
	actor.rotation = Vector3.ZERO
	city._add_gripping_hands(actor)
	for arm: Node3D in actor.get_meta("arms"):
		arm.get_child(1).hide()
	for leg: Node3D in actor.get_meta("legs"):
		leg.hide()
	steering_wheel = machine.find_child("Steering wheel", true, false)
	steering_rest = steering_wheel.basis
	left_grip = machine.find_child("Left grip", true, false)
	lever_grip = machine.find_child("Lever grip", true, false)
	actor.hide()

func seat() -> void:
	var stature := .88 if city.play_as_alma else 1.0
	actor.scale = Vector3.ONE * stature
	var marker := machine.find_child("Operator seat", true, false) as Node3D
	actor.position = machine.to_local(marker.global_position) - Vector3.UP * .66 * stature
	var previous := actor.get_node_or_null("Resurfacer driving legs")
	if previous:
		actor.remove_child(previous)
		previous.queue_free()
	var sole: float = preload("res://characters/Trainer.obj").get_aabb().position.y
	var ankle := (.801 - actor.position.y) / stature + .045 - sole
	city._build_driving_legs(actor, "Resurfacer driving legs", Vector3(.158, .735, -.37), Vector3(.147, ankle, -.47))
	actor.get_node("Resurfacer driving legs").show()
	pose(0.0)
	actor.show()

func pose(steer: float) -> void:
	steering_wheel.basis = steering_rest * Basis(Vector3(0, .698, .716).normalized(), -steer * PI * .85)
	for arm: Node3D in actor.get_meta("arms"):
		city._fit_combine_hand(arm, (left_grip if arm.position.x < 0 else lever_grip).global_position)

func eye() -> Vector3:
	return actor.position + Vector3(0, 1.67, -.23) * actor.scale.x
