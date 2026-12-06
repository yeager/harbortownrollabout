extends RefCounted
## The trailer follows its coupling while its bogie rolls along the road.

const MAX_ARTICULATION := deg_to_rad(35.0)

var hitch: Node3D
var wheels: Array[Node3D] = []
var wheel_offsets: Array[Vector3] = []
var axle_offset: Vector3
var last_pose: Transform3D
var local_bounds: AABB

func _init(model: Node3D) -> void:
	hitch = model.find_child("Trailer articulation", true, false) as Node3D
	for wheel: Node3D in hitch.find_children("*", "Node3D", true, false):
		if not String(wheel.name).begins_with("Rolling wheel") and not String(wheel.name).begins_with("WheelLeft") and not String(wheel.name).begins_with("WheelRight"):
			continue
		var tire := wheel.find_child("Road tire*", false, false) as MeshInstance3D
		if tire == null:
			tire = wheel.find_child("Tire*", false, false) as MeshInstance3D
		wheel.set_meta("radius", (tire.transform * tire.get_aabb()).size.y * .5)
		wheels.append(wheel)
		var offset := hitch.to_local(wheel.global_position)
		wheel_offsets.append(offset)
		axle_offset.z += offset.z
	axle_offset.z /= wheels.size()
	var to_local := hitch.global_transform.affine_inverse()
	for mesh: MeshInstance3D in hitch.find_children("*", "MeshInstance3D", true, false):
		local_bounds = local_bounds.merge((to_local * mesh.global_transform) * mesh.get_aabb())
	reset()

func reset(angle := 0.0) -> void:
	hitch.rotation.y = angle
	last_pose = hitch.global_transform

func predicted_angle(displacement: Vector3) -> float:
	var kingpin := hitch.global_position + displacement
	var parent := hitch.get_parent() as Node3D
	var forward := kingpin - last_pose * axle_offset
	var heading := Vector2(forward.x, forward.z)
	var right := Vector2(parent.global_basis.x.x, parent.global_basis.x.z)
	var back := Vector2(parent.global_basis.z.x, parent.global_basis.z.z)
	# Solve in the road plane. An inverse 3D basis would amplify yaw on a grade
	# because the horizontal heading has no vertical component.
	var lateral := heading.cross(back)
	var longitudinal := right.cross(heading)
	return clampf(atan2(lateral, longitudinal), -MAX_ARTICULATION, MAX_ARTICULATION)

func predicted_pose(displacement: Vector3) -> Transform3D:
	var parent := hitch.get_parent() as Node3D
	var pose := parent.global_transform * Transform3D(Basis(Vector3.UP, predicted_angle(displacement)), hitch.position)
	pose.origin += displacement
	return pose

func overlap_depth(pose: Transform3D, obstacle: AABB) -> float:
	# Test face normals and edge cross products for the two boxes.
	var offset := obstacle.get_center() - pose * local_bounds.get_center()
	var half_obstacle := obstacle.size * .5
	var half_trailer := local_bounds.size * .5
	var world_axes := [Vector3.RIGHT, Vector3.UP, Vector3.BACK]
	var trailer_axes := [pose.basis.x, pose.basis.y, pose.basis.z]
	var axes := world_axes + trailer_axes
	for world_axis: Vector3 in world_axes:
		for trailer_axis: Vector3 in trailer_axes:
			axes.append(world_axis.cross(trailer_axis))
	var depth := INF
	for axis: Vector3 in axes:
		if axis.length_squared() < .000001:
			continue
		axis = axis.normalized()
		var trailer_reach := absf(axis.dot(pose.basis.x)) * half_trailer.x \
			+ absf(axis.dot(pose.basis.y)) * half_trailer.y + absf(axis.dot(pose.basis.z)) * half_trailer.z
		var overlap := trailer_reach + axis.abs().dot(half_obstacle) - absf(axis.dot(offset))
		if overlap <= 0.0:
			return 0.0
		depth = minf(depth, overlap)
	return depth

func aligned_bounds() -> AABB:
	var parent := hitch.get_parent() as Node3D
	return (parent.global_transform * Transform3D(Basis.IDENTITY, hitch.position)) * local_bounds

func advance() -> void:
	if hitch.global_transform.is_equal_approx(last_pose):
		return
	hitch.rotation.y = predicted_angle(Vector3.ZERO)
	var pose := hitch.global_transform
	var tangent := last_pose.basis.z + pose.basis.z
	tangent.y = 0.0
	tangent = tangent.normalized()
	for i in wheels.size():
		var offset := wheel_offsets[i]
		var travel := (pose * offset - last_pose * offset).dot(tangent)
		wheels[i].rotate_x(travel / float(wheels[i].get_meta("radius")))
	last_pose = pose
