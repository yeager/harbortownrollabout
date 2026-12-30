extends RefCounted

# Straight-line preview for the two local rest-rig conventions. Metres, facing -Z.
const STRIDE := 1.04
const STANCE := .55
var rig: Skeleton3D
var hips: int
var thighs: Array[int]
var shins: Array[int]
var feet: Array[int]
var arms: Array[int]

func setup(skeleton: Skeleton3D) -> bool:
	rig = skeleton
	var mixamo := rig.find_bone("mixamorig_Hips") >= 0
	hips = rig.find_bone("mixamorig_Hips" if mixamo else "Pelvis")
	if hips < 0:
		return false
	for side in 2:
		var prefix := "mixamorig_Left" if side == 0 else "mixamorig_Right"
		var suffix := ".L" if side == 0 else ".R"
		thighs.append(rig.find_bone(prefix + "UpLeg" if mixamo else "Thigh" + suffix))
		shins.append(rig.find_bone(prefix + "Leg" if mixamo else "Shin" + suffix))
		feet.append(rig.find_bone(prefix + "Foot" if mixamo else "Foot" + suffix))
		arms.append(rig.find_bone(prefix + "Arm" if mixamo else "UpperArm" + suffix))
	return not (-1 in thighs or -1 in shins or -1 in feet or -1 in arms)

func _aim(bone: int, endpoint: Vector3, start: Vector3, end: Vector3) -> void:
	var pose := rig.get_bone_global_rest(bone)
	var turn := Quaternion((endpoint - pose.origin).normalized(), (end - start).normalized())
	rig.set_bone_global_pose(bone, Transform3D(Basis(turn) * pose.basis, start))

func pose_at(distance: float) -> void:
	var cycle := distance / STRIDE
	var offset := Vector3(-.022 * sin(TAU * cycle), -.046 - .036 * cos(2 * TAU * (cycle - .025)), 0)
	rig.set_bone_global_pose(hips, rig.get_bone_global_rest(hips).translated(offset))
	for side in 2:
		var phase := fposmod(cycle + .5 * side, 1.0)
		var swing := maxf(0, (phase - STANCE) / (1 - STANCE))
		var thigh := rig.get_bone_global_rest(thighs[side]).origin
		var shin := rig.get_bone_global_rest(shins[side]).origin
		var foot := rig.get_bone_global_rest(feet[side])
		var upper := thigh.distance_to(shin)
		var lower := shin.distance_to(foot.origin)
		# Cancel forward travel while planted. Match velocity at both transitions.
		foot.origin.z += STRIDE * (phase - STANCE / 2 - smoothstep(0, 1, swing))
		foot.origin.y += .105 * sin(PI * swing) ** 2
		var hip := thigh + offset
		var reach := foot.origin - hip
		var axis := reach.normalized()
		var along := (upper * upper - lower * lower + reach.length_squared()) / (2 * reach.length())
		var bend := sqrt(maxf(0, upper * upper - along * along))
		var knee := hip + axis * along + Vector3.FORWARD.slide(axis).normalized() * bend
		_aim(thighs[side], shin, hip, knee)
		_aim(shins[side], rig.get_bone_global_rest(feet[side]).origin, knee, foot.origin)
		rig.set_bone_global_pose(feet[side], foot)
		var arm := rig.get_bone_global_rest(arms[side]).translated(offset)
		arm.basis = arm.basis.rotated(Vector3.RIGHT, -.32 * cos(TAU * (phase - .025)))
		rig.set_bone_global_pose(arms[side], arm)

# Keep the sole rigid, blending back to the original ankle weights above it.
# Rebuild only the preview instance, leaving the source GLB unchanged.
func fit_shoes(body: MeshInstance3D) -> bool:
	var arrays := body.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	if weights.size() != 4 * vertices.size():
		return false
	var bindings := {}
	for j in body.skin.get_bind_count():
		bindings[body.skin.get_bind_bone(j)] = j
	for side in 2:
		if not bindings.has(feet[side]) or not bindings.has(shins[side]):
			return false
	for i in vertices.size():
		var vertex := vertices[i]
		if vertex.y >= .12:
			continue
		var side := int(vertex.x > 0)
		var shin := -1
		var foot := -1
		var empty := -1
		for j in range(i * 4, i * 4 + 4):
			if weights[j] == 0:
				empty = j
			elif indices[j] == bindings[shins[side]]:
				shin = j
			elif indices[j] == bindings[feet[side]]:
				foot = j
		if shin < 0:
			continue
		if foot < 0:
			if empty < 0:
				return false
			foot = empty
			indices[foot] = bindings[feet[side]]
		var transfer := weights[shin] * (1 - smoothstep(.045, .12, vertex.y))
		weights[shin] -= transfer
		weights[foot] += transfer
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	arrays[Mesh.ARRAY_BONES] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, body.get_active_material(0))
	body.mesh = mesh
	return true
