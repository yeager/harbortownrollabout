extends RefCounted
## Distance-driven foot placement in a character's local space. Forward is -Z.

const WALK_SPEED := 2.25
const RUN_SPEED := 6.4
const THIGH := 0.37
const SHIN := 0.325
const HIP_HEIGHT := 0.77
const SOLE_HEIGHT := 0.054
const STANCE := 0.55
const UPPER_ARM := 0.34
const BALANCE_FREQUENCY := 18.0
const CUFF_BONE := 3
const RELAXED_HAND = preload("res://characters/RelaxedHand.obj")
const RUNNING_HAND = preload("res://characters/RunningHand.obj")
static var trousers: ArrayMesh
static var sleeve_mesh: ArrayMesh

var tread_run := 0.0
var actor: Node3D
var ground_height: Callable
var phase := 0.0
var walking_backwards := false
var travel_direction := 1.0
var pose_pace := 0.0
var weight := 0.0
var lateral_shift := 0.0
var wave_weight := 0.0
var lateral_speed := 0.0
var forward_lean := 0.0
var hip_centres := PackedFloat32Array()
# The two leg solves share a pelvis height. Reuse per-actor targets between passes.
var standing_legs := false
var feet: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var hip_offsets: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var shoe_angles := PackedFloat32Array([0.0, 0.0])
const Contact := preload("res://characters/stance_contact.gd")
var contact: Contact
var stance_width := PackedFloat32Array([0.0, 0.0])
var elbows: Array[Skeleton3D] = []
var wrist_angles := PackedFloat32Array([0.0, 0.0])
var palms: Array[Node3D] = []
var palm_rest: Array[Transform3D] = []
var handle_bases: Array[Basis] = []
var handle_frame: Node3D
var handle_wrist := Vector3.ZERO
var pelvis: Node3D
var jacket: Node3D
var legs: Array
var arms: Array
var upper_body: Array[Node3D] = []
var rest_positions: Array[Vector3] = []
var arm_parts: Array[bool] = []
var jacket_index := -1
var upright_bases: Array[Basis] = []
var knees: Array[Skeleton3D] = []
var shoes: Array[Node3D] = []

func _init(person: Node3D, initial_phase: float, terrain := Callable()) -> void:
	actor = person
	ground_height = terrain
	phase = fposmod(initial_phase, 1.0)
	pelvis = person.get_node("TrouserSeat")
	jacket = person.get_node("Jacket")
	legs = person.get_meta("legs")
	arms = person.get_meta("arms")
	for child in person.get_children():
		if child is Node3D and child.position.y > 0.6 and child not in legs:
			register_body_part(child)
	for hip: Node3D in legs:
		var cloth: MeshInstance3D = hip.get_child(0)
		if not trousers:
			trousers = _weight_mesh(cloth.mesh, -(THIGH + cloth.position.y), .095, true)
		cloth.mesh = trousers
		knees.append(_create_joint(cloth, THIGH, "Thigh", "Shin", true))
		hip_centres.append(hip.position.x)
		shoes.append(hip.get_child(1))
	for shoulder: Node3D in arms:
		var sleeve: MeshInstance3D = shoulder.get_child(0)
		var hand := shoulder.get_child(1) as Node3D
		if not sleeve_mesh:
			sleeve_mesh = _weight_mesh(sleeve.mesh, -(UPPER_ARM + sleeve.position.y), .07)
		sleeve.mesh = sleeve_mesh
		elbows.append(_create_joint(sleeve, UPPER_ARM, "UpperArm", "Forearm"))
		palms.append(hand)
		palm_rest.append(hand.transform)

func register_body_part(part: Node3D) -> void:
	var index := upper_body.find(part)
	if index < 0:
		if part == jacket:
			jacket_index = upper_body.size()
		upper_body.append(part)
		rest_positions.append(part.position)
		arm_parts.append(part in arms)
	else:
		rest_positions[index] = part.position
		if index < upright_bases.size():
			upright_bases[index] = part.basis

func _create_joint(cloth: MeshInstance3D, length: float, upper: String, lower: String, support_knee := false) -> Skeleton3D:
	var rig := Skeleton3D.new()
	cloth.add_child(rig)
	rig.add_bone(upper)
	rig.add_bone(lower)
	rig.set_bone_parent(1, 0)
	rig.set_bone_rest(1, Transform3D(Basis.IDENTITY, Vector3.DOWN * (length + cloth.position.y)))
	if support_knee:
		rig.add_bone("Knee")
		rig.set_bone_parent(2, 0)
		rig.set_bone_rest(2, rig.get_bone_rest(1))
		rig.add_bone("Cuff")
		rig.set_bone_parent(CUFF_BONE, 1)
		rig.set_bone_rest(CUFF_BONE, Transform3D(Basis.IDENTITY, Vector3.DOWN * SHIN))
	rig.reset_bone_poses()
	cloth.skeleton = cloth.get_path_to(rig)
	cloth.skin = rig.create_skin_from_rest_transforms()
	return rig

func _weight_mesh(source: Mesh, joint_y: float, blend: float, support_knee := false) -> ArrayMesh:
	var result := ArrayMesh.new()
	for surface in source.get_surface_count():
		var arrays := source.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var bones := PackedInt32Array()
		var weights := PackedFloat32Array()
		bones.resize(vertices.size() * 4)
		weights.resize(vertices.size() * 4)
		for i in vertices.size():
			var lower_weight := 1.0 - smoothstep(joint_y - blend, joint_y + blend, vertices[i].y)
			bones[i * 4 + 1] = 1
			weights[i * 4] = 1.0 - lower_weight
			weights[i * 4 + 1] = lower_weight
			if support_knee:
				# Blend via the half-angle joint to retain cloth volume when the knee folds.
				bones[i * 4 + 2] = 2
				weights[i * 4] = maxf(0, 1.0 - 2.0 * lower_weight)
				weights[i * 4 + 1] = maxf(0, 2.0 * lower_weight - 1.0)
				weights[i * 4 + 2] = 1.0 - absf(2.0 * lower_weight - 1.0)
				var cuff_weight := smoothstep(.035, .185, joint_y - vertices[i].y)
				bones[i * 4 + 3] = CUFF_BONE
				weights[i * 4 + 3] = weights[i * 4 + 1] * cuff_weight
				weights[i * 4 + 1] *= 1.0 - cuff_weight
		if support_knee:
			_taper_trouser_cuff(arrays, vertices, joint_y)
		arrays[Mesh.ARRAY_BONES] = bones
		arrays[Mesh.ARRAY_WEIGHTS] = weights
		# Skinning preserves vertex order. Keep the three finest imported
		# reductions so distant joints still have enough geometry to bend.
		var lods := {}
		if source is ArrayMesh and DisplayServer.get_name() != "headless":
			var levels := preload("res://scripts/native_mesh_lods.gd").decode(source, surface, 3)
			var edge := 0.015
			for level in levels:
				lods[edge] = levels[level]
				edge *= 2.0
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], lods)
	return result

func _taper_trouser_cuff(arrays: Array, vertices: PackedVector3Array, joint_y: float) -> void:
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var tangents: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT]
	const TAPER_LENGTH := .29
	const TAPER_WIDTH := .22
	const HEM_BLEND_LENGTH := .145
	const HEM_LIFT := .028
	for i in vertices.size():
		var vertex := vertices[i]
		var t := clampf((joint_y - vertex.y) / TAPER_LENGTH, 0.0, 1.0)
		var width := 1.0 - TAPER_WIDTH * t * t * (3.0 - 2.0 * t)
		var shear := vertex.x * TAPER_WIDTH * 6.0 * t * (1.0 - t) / TAPER_LENGTH
		# Shorten the lower shin gradually so the cuff clears the sole during toe-off.
		var hem := clampf((-.235 - vertex.y) / HEM_BLEND_LENGTH, 0.0, 1.0)
		var height_scale := 1.0 - HEM_LIFT * 6.0 * hem * (1.0 - hem) / HEM_BLEND_LENGTH
		vertices[i].x *= width
		vertices[i].y += HEM_LIFT * hem * hem * (3.0 - 2.0 * hem)
		var normal_x := normals[i].x / width
		var normal_y := (normals[i].y - shear * normal_x) / height_scale
		normals[i] = Vector3(normal_x, normal_y, normals[i].z).normalized()
		if not tangents.is_empty():
			var j := i * 4
			var tangent := Vector3(width * tangents[j] + shear * tangents[j + 1],
				height_scale * tangents[j + 1], tangents[j + 2]).normalized()
			tangents[j] = tangent.x
			tangents[j + 1] = tangent.y
			tangents[j + 2] = tangent.z
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TANGENT] = tangents

# Keep the saved orientations aligned with upper_body, including portraits
# registered during a lean. Arms and pelvis have separate pose solvers.
func _save_upright() -> void:
	for index in range(upright_bases.size(), upper_body.size()):
		upright_bases.append(upper_body[index].basis)

func _restore_upright(jacket_restored := false) -> void:
	for index in upright_bases.size():
		var part := upper_body[index]
		if not arm_parts[index] and part != pelvis and not (jacket_restored and part == jacket):
			part.basis = upright_bases[index]
	upright_bases.clear()

## Set hands_will_be_fitted only when the caller immediately fits both hands.
func advance(distance: float, delta: float, pushing: bool, tuck := 0.0, crouch := 0.0, apply_pose := true, hands_will_be_fitted := false, motion := Vector3.INF) -> void:
	if delta <= 0.0:
		_restore_upright()
		return
	var pace := absf(distance) / delta
	# Keep the last running pose from collapsing on the first frame of a stop.
	pose_pace = lerpf(pose_pace, pace, 1.0 - exp(-16.0 * delta))
	var world_speed := pose_pace * actor.scale.y
	if not is_zero_approx(distance):
		walking_backwards = distance < 0.0
	# Crossing zero speed gives the legs time to reverse their swing.
	travel_direction = move_toward(travel_direction, -1.0 if walking_backwards else 1.0, delta * 16.0)
	var running := smoothstep(2.6, 5.8, world_speed) * weight if not pushing and not walking_backwards else 0.0
	var sprint := smoothstep(WALK_SPEED, RUN_SPEED, world_speed) * weight
	# Running covers more ground between contacts while each planted foot
	# remains within leg reach. Stride is measured between same-foot landings.
	var stride := clampf(0.64 + pose_pace * 0.41, 0.78, 1.57) + 1.55 * sprint
	if tread_run > 0.0:
		stride = 2.0 * tread_run
		running = 0.0
		sprint = 0.0
	var track := motion.is_finite() and tuck <= 0 and crouch <= 0 and delta < .15
	var turning := minf(1.0, absf(motion.y)/(2.5*delta)) if track else 0.0
	var forward := minf(1.0, pace / .55)
	var phase_step := maxf(absf(distance)/stride, turning * delta * 1.62)
	phase = fposmod(phase + phase_step, 1.0)
	weight = move_toward(weight, maxf(forward, .45 * turning), delta * 7.0)
	if track and (weight > 0.0 or turning > 0.0):
		if not contact:
			contact = Contact.new()
	else:
		track = false
		if contact:
			contact.reset()
	# Critical damping gives the centre of mass inertia when a new foot takes the load.
	var target_shift := -sin(TAU * phase) * .037 * weight
	var error := lateral_shift - target_shift
	var slope := lateral_speed + BALANCE_FREQUENCY * error
	var decay := exp(-BALANCE_FREQUENCY * delta)
	lateral_shift = target_shift + (error + slope * delta) * decay
	lateral_speed = (lateral_speed - BALANCE_FREQUENCY * slope * delta) * decay
	var lean_target := -running * .18 - weight * .028
	if walking_backwards or pushing:
		lean_target = 0.0
	forward_lean = lerpf(forward_lean, lean_target, 1.0 - exp(-9.0 * delta))
	# Keep all time-dependent walking state current, even outside both cameras.
	# Running hand meshes have hysteresis, so always evaluate fast transitions.
	if not apply_pose and running == 0.0 and not pushing and not ground_height.is_valid():
		_restore_upright()
		for i in 2:
			var swing := cos(TAU * (phase + .5 * i - .04)) * weight * travel_direction
			_advance_wrist(i, swing, running, delta, false)
		return
	var twist := cos(TAU * phase) * weight * travel_direction
	var pelvis_rotation := pelvis.rotation
	pelvis_rotation.y = -.07 * twist
	if pelvis.rotation != pelvis_rotation: pelvis.rotation = pelvis_rotation
	var shoulder_yaw := .11 * twist
	if pushing:
		shoulder_yaw *= .2
	# Only the jacket needs its original orientation to calculate yaw.
	# Head pieces can move directly from the previous tilt to the new one.
	if jacket_index >= 0 and jacket_index < upright_bases.size():
		jacket.basis = upright_bases[jacket_index]
	var jacket_rotation := jacket.rotation
	jacket_rotation.y = shoulder_yaw
	if jacket.rotation != jacket_rotation: jacket.rotation = jacket_rotation
	var stance := lerpf(STANCE, .30, sprint)
	var reach := stride * stance * 0.5 * weight
	var lead := 0.0
	var settle := 0.0
	if track:
		lead = clampf(motion.y * stance * .5 / maxf(.00001, phase_step), -.38, .38)
		if turning > 0:
			reach *= lerpf(1.0, forward, turning)
		if forward == 0.0 and turning == 0.0:
			settle = 1.0 - smoothstep(0.0, .50, weight)
	var hip_y := SOLE_HEIGHT + THIGH + SHIN - 0.002
	# Waiting NPCs can wave without solving the same flat-ground stance again.
	# Always solve terrain contacts, residual weight shifts and transitions.
	# Damping can outlast the precision of the Vector3 hip offsets. Keep the
	# simulation state intact and compare at the precision used by the leg solve.
	var standing := weight == 0.0 and Vector3(lateral_shift, 0, 0).x == 0.0 \
		and running == 0.0 and tuck == 0.0 and crouch == 0.0 and not ground_height.is_valid()
	var reuse_legs := standing and standing_legs
	standing_legs = standing
	for i in (0 if reuse_legs else 2):
		var cycle := fposmod(phase + 0.5 * i, 1.0)
		var foot := Vector2.ZERO # Forward distance and clearance above ground
		var shoe_angle: float
		if cycle < stance:
			var support := cycle / stance
			var heel_lift := 1.0 - smoothstep(0.0, .13 / STANCE, support)
			var toe_off := smoothstep(.35 / STANCE, 1.0, support)
			shoe_angle = (.20 * heel_lift - .36 * toe_off) * weight
			foot.x = lerpf(reach, -reach, support)
		else:
			var swing := (cycle - stance) / (1.0 - stance)
			foot.x = lerpf(-reach, reach, smoothstep(0.0, 1.0, swing))
			var swing_height := sin(PI * swing)
			foot.y = swing_height * (0.085 + 0.025 * pose_pace) * weight
			# During a run the heel folds up early, before the knee drives forward.
			var heel_recovery := swing_height * (1.0 - swing) * running
			foot.y += .16 * heel_recovery
			foot.x -= .10 * heel_recovery
			shoe_angle = lerpf(-.36, .20, smoothstep(0.0, .78, swing)) * weight - .36 * heel_recovery
		foot.x *= travel_direction
		shoe_angle *= travel_direction
		var axis := Basis.IDENTITY
		var lateral := 0.0
		if track:
			var nominal := Vector3(hip_centres[i], 0, -foot.x-.025)
			var planted := contact.solve(i, nominal, motion, cycle, stance, lead, settle)
			axis = Basis(Vector3.UP, contact.yaw[i])
			lateral = planted.x - hip_centres[i]
			foot.x = -planted.z-.025
			foot.y += contact.lift[i]
		# Raise the ankle about the heel or forefoot while that end of the sole bears weight.
		var sole_pivot := Vector3(0, -SOLE_HEIGHT, .075 if shoe_angle >= 0.0 else -.155)
		var ankle_offset := axis * (sole_pivot - sole_pivot.rotated(Vector3.RIGHT, shoe_angle))
		lateral += ankle_offset.x
		stance_width[i] = lateral
		foot += Vector2(-ankle_offset.z, ankle_offset.y)
		shoe_angles[i] = shoe_angle
		if tuck > 0.0:
			foot.y += .145 * tuck
			foot.x += .065 * tuck
		elif ground_height.is_valid():
			# A shoe can straddle two treads. Check both ends of the pitched sole.
			var elevation := -INF
			for sole_z: float in [.075, -.155]:
				var sole := axis * Vector3(0, -SOLE_HEIGHT, sole_z).rotated(Vector3.RIGHT, shoe_angle)
				var point := actor.to_global(Vector3(hip_centres[i] + lateral + sole.x, 0, -foot.x - .025 + sole.z))
				var ground := (float(ground_height.call(point.x, point.z)) - actor.global_position.y) / actor.scale.y
				elevation = maxf(elevation, ground - (SOLE_HEIGHT + ankle_offset.y + sole.y))
			var step_limit := .46/actor.scale.y if tread_run > 0 else .22
			foot.y += clampf(elevation, -step_limit, step_limit)
		var hip_rest := Vector3.RIGHT * hip_centres[i]
		var offset := hip_rest.rotated(Vector3.UP, pelvis.rotation.y) - hip_rest
		offset.x += lateral_shift
		hip_offsets[i] = offset
		# Solve from the rotating hip to the original ground-space ankle target.
		foot.x += offset.z
		feet[i] = foot
		hip_y = minf(hip_y, SOLE_HEIGHT + foot.y + sqrt(maxf(0.0, (THIGH + SHIN) ** 2 - foot.x ** 2 - (offset.x-lateral) ** 2)) - 0.002)
	hip_y -= .46*crouch
	# The shoulders counter the side-to-side shift as weight transfers.
	var shoulder_roll := lateral_shift * lerpf(.85, 1.30, running)
	if pushing:
		shoulder_roll = 0.0
	var leans := crouch > 0 or not is_zero_approx(forward_lean) or not is_zero_approx(shoulder_roll)
	if leans:
		if upright_bases.size() < upper_body.size():
			_save_upright()
	elif not upright_bases.is_empty():
		_restore_upright(true)
	var body_pitch := forward_lean - .95 * crouch
	var lean := Basis(Vector3.BACK, shoulder_roll) * Basis(Vector3.RIGHT, body_pitch)
	var head_lean := Basis(Vector3.BACK, shoulder_roll * .28) * Basis(Vector3.RIGHT, body_pitch * .36)
	var body_offset := Vector3(lateral_shift, hip_y - HIP_HEIGHT, 0)
	var shoulders := Basis(Vector3.UP, shoulder_yaw)
	for index in upper_body.size():
		var child := upper_body[index]
		var rest := rest_positions[index]
		var is_arm := arm_parts[index]
		if is_arm:
			rest = shoulders * rest
		if child != pelvis and leans:
			rest = Vector3.UP * HIP_HEIGHT + lean * (rest - Vector3.UP * HIP_HEIGHT)
			if not is_arm:
				# The head follows the torso while keeping the gaze nearer level.
				if child == jacket:
					upright_bases[index] = child.basis
					child.rotation = Vector3(body_pitch, child.rotation.y, shoulder_roll)
				else:
					# Apply the tilt and walking offset with one transform notification.
					child.transform = Transform3D(head_lean * upright_bases[index], rest + body_offset)
					continue
		var body_position := rest + body_offset
		if child.position != body_position: child.position = body_position
	for i in 2:
		if not reuse_legs:
			var foot := feet[i]
			var down := hip_y - SOLE_HEIGHT - foot.y
			var cross_step := stance_width[i]-hip_offsets[i].x
			var lateral_angle := atan2(cross_step, down)
			down = Vector2(down, cross_step).length()
			var length := Vector2(down, foot.x).length()
			var thigh_angle := atan2(foot.x, down) + acos(clampf((THIGH ** 2 + length ** 2 - SHIN ** 2) / (2.0 * THIGH * length), -1.0, 1.0))
			var bend := acos(clampf((length ** 2 - THIGH ** 2 - SHIN ** 2) / (2.0 * THIGH * SHIN), -1.0, 1.0))
			var leg_basis := Basis(Vector3.BACK, lateral_angle) * Basis(Vector3.RIGHT, thigh_angle)
			var leg_pose := Transform3D(leg_basis, Vector3(hip_centres[i], hip_y, 0) + hip_offsets[i])
			var leg: Node3D = legs[i]
			if leg.transform != leg_pose: leg.transform = leg_pose
			var knee_rotation := Quaternion(Vector3.RIGHT, -bend)
			var shin_rotation := Quaternion(Vector3.RIGHT, -.5 * bend)
			if knees[i].get_bone_pose_rotation(1) != knee_rotation: knees[i].set_bone_pose_rotation(1, knee_rotation)
			if knees[i].get_bone_pose_rotation(2) != shin_rotation: knees[i].set_bone_pose_rotation(2, shin_rotation)
			var shin := Vector3.DOWN * SHIN
			var inverse_leg := leg_basis.inverse()
			var shoe_position := Vector3.DOWN * THIGH + shin.rotated(Vector3.RIGHT, -bend)
			shoe_position += inverse_leg * (Vector3.FORWARD * 0.025)
			var sole_turn := Basis(Vector3.RIGHT, shoe_angles[i])
			if track:
				sole_turn = Basis(Vector3.UP, contact.yaw[i]) * sole_turn
			var shoe_pose := Transform3D(inverse_leg * sole_turn, shoe_position)
			if shoes[i].transform != shoe_pose: shoes[i].transform = shoe_pose
			_align_cuff(i, bend)
		# Swing through the stride independently of ankle corrections on stairs.
		var arm_swing := cos(TAU * (phase + .5 * i - .04)) * weight * travel_direction
		if not pushing:
			# Compare the final float32 pose rather than writing each Euler component.
			var arm_rotation := Vector3(-arm_swing * lerpf(.34, .68, running) - .30 * running + .40 * tuck + forward_lean,
				shoulder_yaw, signf(hip_centres[i]) * .10)
			var arm: Node3D = arms[i]
			if arm.rotation != arm_rotation: arm.rotation = arm_rotation
		var palm := palms[i] as MeshInstance3D
		# Keep authored grip meshes on the hands that hold equipment.
		if palm.mesh == RELAXED_HAND and running >= .48:
			palm.mesh = RUNNING_HAND
		elif palm.mesh == RUNNING_HAND and (running <= .30 or pushing):
			palm.mesh = RELAXED_HAND
		_advance_wrist(i, arm_swing, running, delta, pushing)
		if hands_will_be_fitted:
			continue
		var flex := .15 + .78 * running + .32 * tuck + .11 * weight - arm_swing * lerpf(.11, .26, running)
		if pushing:
			flex = .12
		var elbow_rotation := Basis(Vector3.RIGHT, flex)
		var elbow_quaternion := elbow_rotation.get_rotation_quaternion()
		if elbows[i].get_bone_pose_rotation(1) != elbow_quaternion: elbows[i].set_bone_pose_rotation(1, elbow_quaternion)
		var joint := Vector3.DOWN * UPPER_ARM
		var rest := palm_rest[i]
		# The wrist sits at the cuff, above the palm mesh origin. Rotate about
		# that point so the back of the hand stays joined to the sleeve.
		var wrist_offset := Vector3.UP * .06
		var wrist_rotation := Basis(Vector3.RIGHT, wrist_angles[i]) * Basis(Vector3.DOWN, signf(hip_centres[i]) * .17 * running)
		var palm_origin := rest.origin + wrist_offset - wrist_rotation * wrist_offset
		var palm_pose := Transform3D(elbow_rotation * wrist_rotation * rest.basis, joint + elbow_rotation * (palm_origin - joint))
		if palms[i].transform != palm_pose: palms[i].transform = palm_pose

func _advance_wrist(i: int, arm_swing: float, running: float, delta: float, pushing: bool) -> void:
	# Let a relaxed hand trail the forearm as its swing reverses.
	var target_angle := -arm_swing * .14 + .09 * running
	wrist_angles[i] = 0.0 if pushing else lerpf(wrist_angles[i], target_angle, 1.0 - exp(-12.0 * delta))

## Raise the right hand to hail a vehicle, bending the elbow above the shoulder.
func wave(time: float, raised: bool, delta: float) -> void:
	wave_weight = move_toward(wave_weight, 1.0 if raised else 0.0, delta * 2.5)
	if wave_weight == 0.0:
		return
	var blend := smoothstep(0.0, 1.0, wave_weight)
	var palm := palms[1] as MeshInstance3D
	if palm.mesh == RUNNING_HAND:
		palm.mesh = RELAXED_HAND
	var beat := sin(time * 5.2)
	arms[1].rotation = arms[1].rotation.lerp(Vector3(.18, 0, 1.65), blend)
	var forearm := Basis(elbows[1].get_bone_pose_rotation(1)).slerp(Basis(Vector3.BACK, .99 + .22 * beat), blend)
	elbows[1].set_bone_pose_rotation(1, forearm.get_rotation_quaternion())
	var rest := palm_rest[1]
	var wrist := Basis(Vector3.BACK, blend * .19 * sin(time * 5.2 - .5)) * Basis(Vector3.UP, blend * 1.25)
	var cuff := Vector3.UP * .06
	var joint := Vector3.DOWN * UPPER_ARM
	palms[1].transform = Transform3D(forearm * wrist * rest.basis, joint + forearm * (rest.origin + cuff - wrist * cuff - joint))

## Fit a bent arm between the animated shoulder and a grip on the carried item.
func reach_with_hand(index: int, world_grip: Vector3) -> void:
	reach_local(index, actor.to_local(world_grip))

# Stroller and rollator handles already share the shoulder's parent space.
func reach_local(index: int, grip: Vector3, holding_handle := false) -> void:
	var shoulder: Node3D = arms[index]
	# The stroller pitches and lifts independently as its wheels cross kerbs.
	var fixed := Basis.IDENTITY
	if holding_handle:
		fixed = handle_bases[index]
		if handle_frame:
			grip = handle_frame.transform * grip
			fixed = handle_frame.basis * fixed
	var target := grip - shoulder.position
	var upper := Vector3.DOWN * UPPER_ARM
	var lower := palm_rest[index].origin - upper
	if holding_handle:
		# Solve to the cuff, then recover the palm origin after wrist rotation.
		target += fixed * handle_wrist
		lower += handle_wrist
	var axis := target.normalized()
	var span := clampf(target.length(), absf(UPPER_ARM-lower.length())+.001, UPPER_ARM+lower.length()-.001)
	var along := (span*span + upper.length_squared() - lower.length_squared()) / (2.0*span)
	# A forearm resting on a rollator reaches down to the cuff from above.
	var hint_y := 1.5 if holding_handle and handle_wrist != Vector3.ZERO else -1.0
	var outward := Vector3(signf(shoulder.position.x)*.45, hint_y, 0).slide(axis).normalized()
	var elbow := axis * along + outward * sqrt(maxf(0, UPPER_ARM*UPPER_ARM-along*along))
	shoulder.basis = Basis(Quaternion(upper.normalized(), elbow.normalized()))
	var forearm := shoulder.basis.inverse() * (axis*span-elbow)
	var turn := Quaternion(lower.normalized(), forearm.normalized())
	elbows[index].set_bone_pose_rotation(1, turn)
	var hand := shoulder.basis.inverse() * fixed if holding_handle else Basis(turn) * palm_rest[index].basis
	var origin := upper + turn * lower
	if holding_handle:
		origin -= hand * handle_wrist
	palms[index].transform = Transform3D(hand, origin)

func _align_cuff(index: int, knee_bend: float) -> void:
	var ankle_rotation := Basis(Vector3.RIGHT, knee_bend) * shoes[index].basis
	var cuff_rotation := ankle_rotation.get_rotation_quaternion()
	if knees[index].get_bone_pose_rotation(CUFF_BONE) != cuff_rotation:
		knees[index].set_bone_pose_rotation(CUFF_BONE, cuff_rotation)


## Bend the trunk about the hip and let the gaze remain closer to level.
## A boarding tween can evaluate this from either end without accumulating roll.
func hip_hinge(angle: float, side_roll := 0.0, seated := 0.0) -> void:
	_save_upright()
	var hinge := Basis(Vector3.BACK, side_roll) * Basis(Vector3.RIGHT, angle)
	var pivot := Vector3.UP * HIP_HEIGHT
	for index in upper_body.size():
		var part := upper_body[index]
		var rest := rest_positions[index]
		part.position = pivot + hinge * (rest - pivot)
		if arm_parts[index]:
			part.position.x = lerpf(rest.x, signf(rest.x)*.22, seated)
		elif part != pelvis:
			var turn := hinge if part == jacket else Basis.IDENTITY.slerp(hinge, .35)
			part.basis = turn * upright_bases[index]

## Use the same footwell targets for the moving leg and the parked driver.
static func trike_foot(scale_y: float) -> Vector3:
	var forward := .345 if scale_y > .72 else .294
	return Vector3(.137/scale_y, HIP_HEIGHT - (.64-.251)/scale_y + SOLE_HEIGHT, -forward/scale_y)

static func trike_angles(leg_x: float, foot: Vector3) -> Vector3:
	var down := HIP_HEIGHT - foot.y
	var side := foot.x - leg_x
	var reach := foot.distance_to(Vector3(leg_x, HIP_HEIGHT, 0))
	var thigh := atan2(-foot.z, Vector2(down, side).length()) + acos(clampf(
		(THIGH*THIGH + reach*reach - SHIN*SHIN)/(2*THIGH*reach), -1, 1))
	var knee := acos(clampf((reach*reach - THIGH*THIGH - SHIN*SHIN)/(2*THIGH*SHIN), -1, 1))
	return Vector3(thigh, knee, atan2(side, down))

func trike_step(i: int, step: float, riding_scale: float) -> void:
	var hip := hip_centres[i]
	var target := trike_foot(riding_scale)
	target.x *= signf(hip)
	var foot := Vector3(hip, HIP_HEIGHT-THIGH-SHIN+.002, -.025).lerp(target, step)
	foot.y += .14*sin(PI*step)
	var pose := trike_angles(hip, foot)
	legs[i].position = Vector3(hip, HIP_HEIGHT, 0)
	legs[i].basis = Basis(Vector3.BACK, pose.z) * Basis(Vector3.RIGHT, pose.x)
	knees[i].set_bone_pose_rotation(1, Quaternion(Vector3.RIGHT, -pose.y))
	knees[i].set_bone_pose_rotation(2, Quaternion(Vector3.RIGHT, -pose.y*.5))
	shoes[i].position = Vector3.DOWN*THIGH + (Vector3.DOWN*SHIN).rotated(Vector3.RIGHT, -pose.y)
	shoes[i].basis = legs[i].basis.inverse()
	_align_cuff(i, pose.y)

func trike_reach(i: int, target: Vector3, amount: float, grip_offset: Vector3) -> void:
	var shoulder := arms[i] as Node3D
	var palm := palms[i] as MeshInstance3D
	palm.mesh = preload("res://characters/GrippingHand.obj") if amount > .75 else RELAXED_HAND
	var start := shoulder.position + Vector3(signf(hip_centres[i])*.075, -.66, -.09)
	var point := actor.to_global(start).lerp(target, amount)
	reach_with_hand(i, point)
	if amount > 0.0:
		# Reach with the palm's actual bar contact instead of its origin.
		for pass_index in 3:
			reach_with_hand(i, point - palm.global_basis*grip_offset*amount)

func sit() -> void:
	hip_hinge(-.105)
	standing_legs = false
	for i in legs.size():
		var bend := PI / 2.0
		if ground_height.is_valid():
			var hip := actor.to_global(legs[i].position)
			var under_shoe := actor.to_global(legs[i].position + Vector3.FORWARD * THIGH)
			var ground := float(ground_height.call(under_shoe.x, under_shoe.z))
			var thigh_drop := (hip.y - ground) / actor.scale.y - SHIN - SOLE_HEIGHT
			bend = acos(clampf(thigh_drop / THIGH, -.4, .6))
		legs[i].rotation = Vector3.RIGHT * bend
		knees[i].set_bone_pose_rotation(1, Quaternion(Vector3.RIGHT, -bend))
		knees[i].set_bone_pose_rotation(2, Quaternion(Vector3.RIGHT, -.5 * bend))
		shoes[i].position = Vector3.DOWN * THIGH + (Vector3.DOWN * SHIN).rotated(Vector3.RIGHT, -bend)
		shoes[i].basis = legs[i].basis.inverse()
		_align_cuff(i, bend)
		var thigh: Vector3 = legs[i].to_global(Vector3.DOWN * (THIGH * .52))
		reach_with_hand(i, thigh + Vector3.UP * (.105 * actor.scale.y))
		var palm := palms[i]
		var cuff := Vector3.UP * .06
		var wrist := palm.to_global(cuff)
		var side := signf(hip_centres[i])
		var hands_down := Basis(Vector3.BACK, side * PI / 2.0) * Basis(Vector3.RIGHT, PI / 2.0)
		palm.global_basis = actor.global_basis * hands_down * palm_rest[i].basis
		palm.global_position += wrist - palm.to_global(cuff)
