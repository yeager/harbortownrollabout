extends RefCounted
## Fits the existing playable figure to authored AX40 controls. The gameplay
## owner supplies the figure and existing arm/leg helpers; no avatar copy/factory.
const Rig = preload("res://scripts/articulated_dumper_rig.gd")
const WHEEL_AXIS := Vector3(0, 0.422618262, -0.906307787)
const GRIP_RADIUS := 0.19
const ALMA_SEAT_OFFSET := Vector3(0,0,.03)
const ALMA_FOOTREST_OFFSET := Vector3(0,.035,0)
var provider: Node3D
var rig: RefCounted
var figure: Node3D
var wheel_rest := Transform3D.IDENTITY
var stature := 0.78
var legs: Node3D


func bind(game_helpers: Node3D, assembly: RefCounted, actor: Node3D, alma: bool) -> void:
	provider = game_helpers
	rig = assembly
	figure = actor
	assert(figure.is_inside_tree())
	var front: Node3D = rig.roles.front
	figure.reparent(front, false)
	stature = 0.78 * (0.88 if alma else 1.0)
	figure.rotation = Vector3(0, PI, 0) # Production avatar faces -Z; model nose is +Z.
	figure.scale = Vector3.ONE * stature
	for role in ["driver_seat", "driver_footrest"]:
		var node: Node3D = rig.roles[role]
		if not node.has_meta("ax40_fit_rest"): node.set_meta("ax40_fit_rest", node.transform)
		node.transform = node.get_meta("ax40_fit_rest")
		if alma: node.position += ALMA_SEAT_OFFSET if role == "driver_seat" else ALMA_FOOTREST_OFFSET
	var hip := Rig.relative_transform(rig.roles.driver_hip, front).origin
	var trousers := figure.get_node("TrouserSeat") as MeshInstance3D
	var seat_bounds := trousers.transform * trousers.mesh.get_aabb()
	var bottom := Vector3(seat_bounds.get_center().x, seat_bounds.position.y, seat_bounds.get_center().z)
	figure.position = hip - figure.basis * bottom
	for leg: Node3D in figure.get_meta("legs"): leg.hide()
	for child in figure.get_children():
		if child is Node3D and "legs" in String(child.name).to_lower(): child.hide()
	var old_legs := figure.get_node_or_null("AX40 seated legs")
	if old_legs: old_legs.free()
	var foot := Rig.relative_transform(rig.roles.driver_foot_contact, front).origin
	for index in 4:
		var support: Node3D = rig.roles["driver_footrest_support_%d" % index]
		var base := Rig.relative_transform(support, front).origin
		var length: float = support.get_meta("extras").rest_length_m
		support.scale = Vector3(1, (foot.y - 0.04 - base.y) / length, 1)
	var sole := preload("res://characters/Trainer.obj").get_aabb().position.y
	var ankle_y := (foot.y - figure.position.y) / stature + 0.045 - sole
	var reach := (0.39 if alma else 0.40) / stature
	provider._build_driving_legs(figure, "AX40 seated legs", Vector3(0.16, 0.74 if alma else 0.76, -0.35), Vector3(0.15, ankle_y, -reach))
	legs = figure.get_node("AX40 seated legs")
	legs.show()
	if not figure.get_meta("arms")[0].has_node("Hand"): provider._add_gripping_hands(figure)
	var wheel: Node3D = rig.roles.steering_control
	if not wheel.has_meta("ax40_driver_wheel_rest"): wheel.set_meta("ax40_driver_wheel_rest", wheel.transform)
	wheel_rest = wheel.get_meta("ax40_driver_wheel_rest")
	pose_hands(0)


func pose_hands(angle_degrees: float) -> void:
	assert(is_finite(angle_degrees))
	var wheel: Node3D = rig.roles.steering_control
	wheel.transform = wheel_rest * Transform3D(Basis(WHEEL_AXIS.normalized(), deg_to_rad(angle_degrees)), Vector3.ZERO)
	var arms: Array = figure.get_meta("arms")
	for index in arms.size():
		var shoulder: Node3D = arms[index]
		var hand := shoulder.get_node("Hand") as Node3D
		var side := signf(shoulder.position.x)
		var radial := Vector3.RIGHT * -side # Avatar is turned PI relative to the import.
		var across := shoulder.global_basis.orthonormalized().inverse() * (wheel.global_basis.orthonormalized() * radial)
		var toward := shoulder.global_basis.orthonormalized().inverse() * (wheel.global_basis.orthonormalized() * WHEEL_AXIS.normalized())
		hand.basis = Basis(across, toward, across.cross(toward) * side)
		var grip := wheel.to_global(radial * GRIP_RADIUS)
		var hand_origin: Vector3 = shoulder.to_local(grip) - hand.basis * provider.PALM_GRIP
		var wrist := Vector3.UP * 0.060
		assert((hand_origin + hand.basis * wrist).length() < 0.74, "AX40 wheel outside the figure's two-segment arm reach")
		provider._fit_driver_arm(shoulder, grip, wrist)
