extends RefCounted

# Walking and pivot preview for the two local rest-rig conventions. Metres, facing -Z.
const STRIDE := 1.04
var stride := STRIDE
const STANCE := .55
var rig: Skeleton3D
var hips: int
var thighs: Array[int]
var shins: Array[int]
var feet: Array[int]
var arms: Array[int]

var rest: Array[Transform3D]
var rotation: Array[Quaternion]
var parent_inverse: Array[Quaternion]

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
	if hips != 0 or rig.get_bone_parent(hips) != -1 or -1 in thighs or -1 in shins or -1 in feet or -1 in arms:
		return false
	for side in 2:
		if rig.get_bone_parent(thighs[side]) != hips or rig.get_bone_parent(shins[side]) != thighs[side] \
				or rig.get_bone_parent(feet[side]) != shins[side]:
			return false
	for bone in rig.get_bone_count():
		var pose := rig.get_bone_global_rest(bone)
		rest.append(pose)
		rotation.append(pose.basis.get_rotation_quaternion())
		var parent := rig.get_bone_parent(bone)
		parent_inverse.append(rig.get_bone_global_rest(parent).basis.get_rotation_quaternion().inverse() if parent >= 0 else Quaternion.IDENTITY)
	return true

# Apply a change in model space relative to the parent change. Writing only
# local rotation keeps segment lengths fixed and defers skeleton evaluation.
func _rotate(bone: int, change: Quaternion) -> void:
	rig.set_bone_pose_rotation(bone, (parent_inverse[bone] * change * rotation[bone]).normalized())

# Fit whole cycles between the two quarter-stride approaches. The actor
# remains the owner of the position, including any rejected collision step.
var turn_time := 0.0
var last_contact := -1

func fit_route(span: float) -> void:
	stride = span / (ceilf(span / STRIDE - .5) + .5)

func route_step(z: float, bounds: Vector2, direction: float, travel: float) -> float:
	var remaining := (bounds.y - z) if direction > 0 else (z - bounds.x)
	var covered := bounds.y - bounds.x - remaining
	var quarter := stride * .25
	# Constant acceleration over the first quarter stride and braking over
	# the last. Express elapsed time as distance at cruise speed.
	if covered < quarter:
		var elapsed := 2 * sqrt(maxf(0, covered) * quarter) + travel
		if elapsed < 2 * quarter:
			return elapsed * elapsed / stride - covered
		return elapsed - quarter - covered
	if remaining <= quarter + travel:
		var left := (2 * sqrt(maxf(0, remaining) * quarter) if remaining < quarter else remaining + quarter) - travel
		if left <= 0:
			return remaining
		return remaining - left * left / stride
	return travel

func route_turn(direction: float, delta: float) -> float:
	turn_time = minf(turn_time + delta, TURN_SECONDS)
	var start := PI if direction < 0 else 0.0
	return start + pivot(turn_time / TURN_SECONDS, int(direction))

func route_pose(z: float, bounds: Vector2, direction: float, visible: bool) -> int:
	turn_time = 0.0
	var remaining := (bounds.y - z) if direction > 0 else (z - bounds.x)
	var covered := bounds.y - bounds.x - remaining
	var quarter := stride * .25
	var contact := -1
	if minf(remaining, covered) < quarter:
		var leaving := covered < remaining
		var distance := maxf(0, minf(remaining, covered))
		if visible:
			_half_step(sqrt(distance / quarter), distance, leaving)
		contact = 1 if leaving or distance == 0 else 0
	else:
		var distance := covered - quarter + stride * JOIN_PHASE
		if visible:
			pose_at(distance)
		contact = int(fposmod(distance / stride, 1.0) >= .5)
	var landed := last_contact >= 0 and last_contact != contact
	last_contact = contact
	return contact if landed else -1

func pose_at(distance: float) -> void:
	var cycle := distance / stride
	var offset := Vector3(-.022 * sin(TAU * cycle), -.046 - .036 * cos(2 * TAU * (cycle - .025)), 0)
	rig.set_bone_pose_position(hips, rest[hips].origin + offset)
	for side in 2:
		var phase := fposmod(cycle + .5 * side, 1.0)
		var swing := maxf(0, (phase - STANCE) / (1 - STANCE))
		var foot := rest[feet[side]]
		# Cancel forward travel while planted. Match velocity at both transitions.
		foot.origin.z += stride * (phase - STANCE / 2 - smoothstep(0, 1, swing))
		foot.origin.y += .105 * sin(PI * swing) ** 2
		_solve_leg(side, offset, foot)
		_rotate(arms[side], Quaternion(Vector3.RIGHT, -.32 * cos(TAU * (phase - .025))))

# Five alternating steps. Each supporting shoe keeps its last world heading.
# Return the actor yaw so the preview can leave the route origin fixed.
func pivot(progress: float, direction: int) -> float:
	var time := clampf(progress, 0, 1) * 5
	var step := mini(4, floori(time))
	var t := time - step
	var unit := direction * PI / 4
	var yaw := unit * (time - .5)
	if time < 1:
		yaw = unit * .5 * time * time
	elif time > 4:
		yaw = direction * PI - unit * .5 * (5 - time) ** 2
	var lift := sin(PI * t) ** 2
	var moving := (step + int(direction < 0)) % 2
	var offset := Vector3((.025 if moving == 0 else -.025) * lift, -.012 - .01 * lift, 0)
	rig.set_bone_pose_position(hips, rest[hips].origin + offset)
	for side in 2:
		var planted := unit * step
		if side == moving:
			planted = unit * lerpf(maxi(0, step - 1), mini(4, step + 1), smoothstep(0, 1, t))
		var foot := rest[feet[side]]
		foot.origin = foot.origin.rotated(Vector3.UP, planted - yaw)
		if side == moving:
			foot.origin.y += .08 * lift
		_solve_leg(side, offset, foot, planted - yaw)
		_rotate(arms[side], Quaternion.IDENTITY)
	return yaw

# Time is relative to arrival at the endpoint. Plan the stride backwards
# from it so double support always starts a quarter stride before the turn.
const TURN_SECONDS := 1.5
const JOIN_PHASE := (STANCE - .5) * .5

func turnaround(seconds: float, speed: float, direction: int) -> Transform3D:
	if seconds >= 0 and seconds <= TURN_SECONDS:
		return Transform3D(Basis(Vector3.UP, pivot(seconds / TURN_SECONDS, direction)), Vector3.ZERO)
	var leaving := seconds > TURN_SECONDS
	var away := seconds - TURN_SECONDS if leaving else -seconds
	var duration := stride * .5 / speed
	var distance := stride * .25 + (away - duration) * speed
	if away >= duration:
		var travel := distance - stride * .25
		pose_at(JOIN_PHASE * stride + (travel if leaving else -travel))
	else:
		var t := away / duration
		distance = stride * .25 * t * t
		_half_step(t, distance, leaving)
	return Transform3D(Basis(Vector3.UP, direction * PI if leaving else 0.0), Vector3.BACK * distance)

func _half_step(t: float, distance: float, leaving: bool) -> void:
	var blend := smoothstep(0, 1, t)
	# Continue the lateral swing at the walking boundary, then ease to rest.
	var phase := JOIN_PHASE + (distance / stride - .25) * (1 if leaving else -1)
	var offset := Vector3(-.022 * sin(TAU * phase) * blend, lerpf(-.012, -.082, blend), 0)
	rig.set_bone_pose_position(hips, rest[hips].origin + offset)
	for side in 2:
		var foot := rest[feet[side]]
		# Only the free foot traverses the half stride in world space.
		var moving := side == (0 if leaving else 1)
		var travel := distance - (stride * .5 * blend if moving else 0.0)
		foot.origin.z += travel if leaving else -travel
		if moving:
			foot.origin.y += .085 * sin(PI * t) ** 2
		_solve_leg(side, offset, foot)
		_rotate(arms[side], Quaternion(Vector3.RIGHT, (-.32 if side == 0 else .32) * blend))

func _solve_leg(side: int, offset: Vector3, foot: Transform3D, yaw := 0.0) -> void:
	var thigh := rest[thighs[side]].origin
	var shin := rest[shins[side]].origin
	var upper := thigh.distance_to(shin)
	var lower := shin.distance_to(rest[feet[side]].origin)
	var hip := thigh + offset
	var reach := foot.origin - hip
	var axis := reach.normalized()
	var along := (upper * upper - lower * lower + reach.length_squared()) / (2 * reach.length())
	var bend := sqrt(maxf(0, upper * upper - along * along))
	var knee := hip + axis * along + Vector3.FORWARD.slide(axis).normalized() * bend
	var upper_turn := Quaternion((shin - thigh).normalized(), (knee - hip).normalized())
	var lower_turn := Quaternion((rest[feet[side]].origin - shin).normalized(), (foot.origin - knee).normalized())
	_rotate(thighs[side], upper_turn)
	_rotate(shins[side], upper_turn.inverse() * lower_turn)
	_rotate(feet[side], lower_turn.inverse() * Quaternion(Vector3.UP, yaw))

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
