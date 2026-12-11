extends RefCounted
## Low-speed hooklift animation in the imported truck's local axes. Progress
## runs from a grounded container behind the truck to the locked transport seat.

const GROUND_OFFSET := Vector3(0, 0, -7.99)
const REAR_ROLLER := Vector3(0, .107, -2.88)
const LIFT_ANGLE := deg_to_rad(22.0)

var chassis: Node3D
var tilt: Node3D
var reach_arm: Node3D
var joint: Node3D
var slide: Node3D
var hook: Node3D
var seat: Node3D
var slide_home := Vector3.ZERO

func _init(truck: Node3D) -> void:
	tilt = truck.find_child("Hooklift tilt axle", true, false)
	reach_arm = truck.find_child("Hooklift reach arm", true, false)
	joint = truck.find_child("Hooklift jib joint", true, false)
	slide = truck.find_child("Hooklift telescoping slide", true, false)
	hook = truck.find_child("Hook bar contact", true, false)
	seat = truck.find_child("Container transport seat", true, false)
	chassis = tilt.get_parent()
	slide_home = slide.position


func ground_pose() -> Transform3D:
	return chassis.global_transform * Transform3D(Basis.IDENTITY, GROUND_OFFSET)


func pose(container: Node3D, bar: Node3D, progress: float) -> void:
	var angle := 0.0
	var shoulder_limit := deg_to_rad(-6.0)
	var offset := GROUND_OFFSET
	var raised_rear := Basis(Vector3.RIGHT, -LIFT_ANGLE) * REAR_ROLLER
	var lifted := GROUND_OFFSET + REAR_ROLLER - raised_rear
	if progress < .24:
		var t := smoothstep(0.0, .24, progress)
		angle = -LIFT_ANGLE * t
		offset = GROUND_OFFSET + REAR_ROLLER - Basis(Vector3.RIGHT, angle) * REAR_ROLLER
	elif progress < .53:
		var t := smoothstep(.24, .53, progress)
		angle = -LIFT_ANGLE
		offset = lifted.lerp(Vector3(0, lifted.y, -5.60), t)
	elif progress < .79:
		var t := smoothstep(.53, .79, progress)
		angle = -LIFT_ANGLE * (1.0 - t)
		offset = Vector3(0, lifted.y, -5.60).lerp(Vector3(0, seat.position.y, -3.4), t)
	else:
		offset = Vector3(0, seat.position.y, -3.4).lerp(seat.position, smoothstep(.79, 1.0, progress))
	container.global_transform = chassis.global_transform * Transform3D(Basis(Vector3.RIGHT, angle), offset)
	var target := chassis.to_local(bar.global_position) - tilt.position
	var contact := Vector2(target.z, target.y)
	var reach := joint.position.z
	var hook_rise := slide_home.y + hook.position.y
	var full_link := Vector2(slide_home.z + hook.position.z, hook_rise).length()
	var elbow := acos(clampf((contact.length_squared() - reach * reach - full_link * full_link) 		/ (2 * reach * full_link), -1.0, 1.0))
	var shoulder := maxf(shoulder_limit, contact.angle() - Vector2(reach + full_link * cos(elbow), full_link * sin(elbow)).angle())
	var remainder := contact - Vector2.from_angle(shoulder) * reach
	var stem := sqrt(maxf(0.0, remainder.length_squared() - hook_rise * hook_rise))
	var jib_angle := remainder.angle() - atan2(hook_rise, stem)
	tilt.rotation.x = angle
	reach_arm.rotation.x = -shoulder - angle
	joint.rotation.x = shoulder - jib_angle
	slide.position.z = stem - hook.position.z
