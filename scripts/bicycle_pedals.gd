extends RefCounted

const RADIUS := .135
const METRES_PER_TURN := 2.65
const CYCLE_SAMPLES := 128
const RIDING_LEAN := deg_to_rad(61)
const HEIGHT := 1.94
const SEAT := Vector3(0, 1.245, -.175)
const RIDER := preload("res://characters/commuter.glb")

var grips: Dictionary[int, AABB] = {}
var cranks: Array[MeshInstance3D] = []
var treads: Array[MeshInstance3D] = []
var joints: Array[int] = []
static var cycle: Array[Quaternion] = []
var angle := 0.0
var culled := false
var legs: Array[Dictionary] = []
var rig: Skeleton3D
var rider: Node3D
var rest: Array[Transform3D] = []

func _init(world: Node, model: Node3D, parked := false, navy := false) -> void:
	var axle := model.find_child("Pedal crank", true, false) as MeshInstance3D
	var mount := axle.get_parent() as Node3D
	for handle: MeshInstance3D in mount.find_children("Textured handlebar grip*", "MeshInstance3D", true, false):
		var bounds := handle.transform * handle.get_aabb()
		grips[1 if bounds.get_center().x > 0 else -1] = bounds
	axle.rotation = Vector3(0,0,PI/2)
	rider = RIDER.instantiate()
	rider.name = "Commuter"
	mount.add_child(rider)
	if parked or navy:
		var body := rider.find_child("Commuter", true, false) as MeshInstance3D
		var source := body.get_active_material(0) as StandardMaterial3D
		var knit := ShaderMaterial.new()
		knit.shader = preload("res://characters/commuter_knit.gdshader")
		knit.set_shader_parameter("fabric", source.albedo_texture)
		knit.set_shader_parameter("normal_map", source.normal_texture)
		knit.set_shader_parameter("surface", source.roughness_texture)
		knit.set_shader_parameter("dye", Color("#ac4936" if parked else "#285583"))
		body.material_override = knit
	rig = rider.find_children("*","Skeleton3D",true,false)[0]
	for i in rig.get_bone_count():
		rest.append(rig.get_bone_global_rest(i))
	rider.scale = Vector3.ONE * HEIGHT
	if parked:
		# The courier stands beside the bike with both feet on the pavement.
		rider.position = Vector3(.44,0,.395)
	else:
		rider.position = SEAT - rest[_bone("Hips")].origin * HEIGHT
		var hips := _bone("Hips")
		rig.set_bone_pose_rotation(hips, Quaternion(Vector3.RIGHT,deg_to_rad(40)) * rest[hips].basis.get_rotation_quaternion())
		_turn(_bone("Spine"),Basis(Vector3.RIGHT,RIDING_LEAN))
		_turn(_bone("Neck"),Basis(Vector3.RIGHT,deg_to_rad(9)))
	var gaze := Basis.IDENTITY
	if parked:
		gaze = Basis(Vector3.UP,deg_to_rad(26))
		_turn(_bone("Head"),gaze)
	var head := _point(_bone("Head"))
	for part in mount.get_children():
		if part.name == "Cyclist helmet" or part.name.begins_with("Helmet") or part.name.begins_with("Chin strap"):
			var offset: Vector3 = Vector3(0,.17,.008) + (part.position - Vector3(0,1.925,.30)) * .69
			part.position = head + gaze * offset
			part.basis = gaze * part.basis.scaled(Vector3.ONE * .69)
			if (parked or navy) and part.name == "Cyclist helmet":
				var shell := part.get_active_material(0).duplicate() as StandardMaterial3D
				shell.albedo_color = Color("#ffc44d" if parked else "#e76632")
				part.material_override = shell
	for side in [-1,1]:
		var prefix := "Left" if side > 0 else "Right"
		if parked and side > 0:
			_lower_arm(prefix)
		else:
			_grasp(prefix,side,1 if parked else side)
		var crank = world._make_box("Crank arm",Vector3(.024,RADIUS,.028),Vector3.ZERO,Color("#98a0a5"),false,mount)
		var pedal = world._make_box("Pedal tread",Vector3(.102,.028,.074),Vector3.ZERO,Color("#292d30"),false,mount)
		cranks.append(crank)
		treads.append(pedal)
		legs.append({
			"side": side, "thigh": _bone(prefix+"UpLeg"), "shin": _bone(prefix+"Leg"),
			"shoe": _bone(prefix+"Foot"), "crank": crank, "pedal": pedal,
		})
	if not parked:
		joints = [_bone("Spine"), _bone("Neck")]
		for prefix in ["Right", "Left"]:
			for joint in ["Arm", "ForeArm", "Hand", "UpLeg", "Leg", "Foot"]:
				joints.append(_bone(prefix + joint))
		if cycle.is_empty():
			_bake_cycle()
	_pose()

func _lower_arm(prefix: String) -> void:
	var arm := _bone(prefix+"Arm")
	var elbow := _bone(prefix+"ForeArm")
	var hand := _bone(prefix+"Hand")
	var wrist := _point(arm) + Vector3(.09,-.475,.078)
	_bend(arm,elbow,hand,wrist,Vector3(.2,0,-1))
	var relaxed := Basis(Quaternion(Vector3.RIGHT,Vector3.DOWN))
	_turn(hand,relaxed)
	for digit in ["Index","Middle","Ring","Pinky"]:
		for j in 3:
			var joint := _bone(prefix+"Hand"+digit+str(j+1))
			_turn(joint,Basis(Vector3.BACK,deg_to_rad(-12*(j+1))) * relaxed)

func _grasp(prefix: String, side: int, grip_side: int, fingers := true) -> void:
	var arm := _bone(prefix+"Arm")
	var elbow := _bone(prefix+"ForeArm")
	var hand := _bone(prefix+"Hand")
	var center := grips[grip_side].get_center()
	var rubber := grips[grip_side].size.y * .5
	var palm := rest[_bone(prefix+"HandMiddle1")].origin - rest[hand].origin
	var across := rest[_bone(prefix+"HandPinky1")].origin - rest[_bone(prefix+"HandIndex1")].origin
	var grip := Basis.looking_at(Vector3(0,-.078,.109), Vector3.RIGHT*side) * Basis.looking_at(palm,across).inverse()
	# The generated hands have different palm lengths. Anchor the middle
	# knuckle on the rubber first and work back to the wrist.
	var wrist := center + Vector3(0,rubber + (.013 if side > 0 else .011),.020) - grip * palm * HEIGHT
	_bend(arm,elbow,hand,wrist,Vector3(.34*side,-1,-1))
	_turn(hand,grip)
	if not fingers:
		return
	for digit in ["Index","Middle","Ring","Pinky","Thumb"]:
		var key: String = prefix+"Hand"+digit
		for j in 3:
			var joint := _bone(key+str(j+1))
			var tip := _bone(key+str(j+2))
			var current := _point(joint)
			var direction := grip * (rest[tip].origin-rest[joint].origin)
			var goal := center
			goal.x = current.x
			if digit == "Thumb":
				goal.x = center.x - side*.026
				goal += [Vector3(0,.018,-.036),Vector3(0,-.016,-.035),Vector3(0,-.033,-.0183 if side > 0 else -.017)][j]
			else:
				# Treat each bone as a chord around the grip, with room for skin.
				var radius := rubber + (.011 if side > 0 else .010)
				# The thicker proximal segments need more clearance, especially
				# on the left hand. Keep the fingertip and short pinky close.
				if digit != "Pinky":
					if j == 0:
						radius += .010 if side > 0 else .004
					elif j == 1:
						radius += .003
				# Clear the left proximal knuckles and right index fingertip.
				if digit == "Index" and j == (0 if side > 0 else 2):
					radius += .007 if side > 0 else .002
				if digit == "Middle" and j == 0:
					radius += .002
				var angle_now := atan2(current.z-center.z,current.y-center.y)
				var angle_next := angle_now + 2.0*asin(clampf(direction.length()*HEIGHT/(2.0*radius),0,1))
				goal += Vector3(0,cos(angle_next),sin(angle_next))*radius
			_turn(joint,Basis(Quaternion(direction.normalized(),(goal-current).normalized()))*grip)

func _bone(key: String) -> int:
	return rig.find_bone("mixamorig_" + key)

func _point(index: int) -> Vector3:
	return rider.position + rig.get_bone_global_pose(index).origin * HEIGHT

func _turn(index: int, rotation: Basis) -> void:
	var parent := rig.get_bone_global_pose(rig.get_bone_parent(index)).basis
	var local := parent.inverse() * rotation * rest[index].basis
	rig.set_bone_pose_rotation(index, local.orthonormalized().get_rotation_quaternion())

func _bend(a: int, b: int, c: int, goal: Vector3, pole: Vector3) -> void:
	var upper := rest[b].origin - rest[a].origin
	var lower := rest[c].origin - rest[b].origin
	var axis := (goal - _point(a)) / HEIGHT
	var d := axis.length()
	var along := (d*d + upper.length_squared() - lower.length_squared()) / (2*d)
	var height := sqrt(maxf(0,upper.length_squared() - along*along))
	var forward := axis.normalized()
	var joint := forward*along + pole.slide(forward).normalized()*height
	var base := rig.get_bone_global_pose(rig.get_bone_parent(a)).basis * rest[rig.get_bone_parent(a)].basis.inverse()
	_turn(a,Basis(Quaternion((base*upper).normalized(),joint.normalized()))*base)
	_turn(b,Basis(Quaternion((base*lower).normalized(),(axis-joint).normalized()))*base)

func set_culled(hidden: bool) -> void:
	culled = hidden
	if not hidden:
		_pose()

func advance(travel: float) -> void:
	if travel == 0.0:
		return
	# Chain audio and the first visible frame need the current phase even
	# while the traffic camera has culled this bicycle.
	angle = fposmod(angle+travel*TAU/METRES_PER_TURN,TAU)
	if not culled:
		_pose()

# Both commuters use the same skeleton, crank and seat. Solve one full
# revolution once, then interpolate local rotations as road distance changes.
func _bake_cycle() -> void:
	# Turn about the spine-to-neck axis so the helmet and gaze stay steady.
	var axis := (_point(_bone("Neck")) - _point(_bone("Spine"))).normalized()
	for sample in CYCLE_SAMPLES + 1:
		var phase := TAU * sample / CYCLE_SAMPLES
		var twist := Basis(axis, deg_to_rad(3.0) * sin(phase))
		_turn(_bone("Spine"), twist * Basis(Vector3.RIGHT,RIDING_LEAN))
		_turn(_bone("Neck"), Basis(Vector3.RIGHT,deg_to_rad(9)))
		var offset := Vector3(0,cos(phase),sin(phase)) * RADIUS
		for leg in legs:
			var axle := Vector3(leg.side*.12,.46,-.02)
			var ankle := axle + offset*float(leg.side) + Vector3(0,.14,-.095)
			_bend(leg.thigh,leg.shin,leg.shoe,ankle,Vector3(.08*leg.side,0,1))
			_turn(leg.shoe,Basis.IDENTITY)
			_grasp("Left" if leg.side > 0 else "Right", leg.side, leg.side, false)
		for index in joints:
			cycle.append(rig.get_bone_pose_rotation(index))

func _pose() -> void:
	var crank_offset := Vector3(0,cos(angle),sin(angle))*RADIUS
	var phase := angle * CYCLE_SAMPLES / TAU
	var sample := mini(floori(phase),CYCLE_SAMPLES-1)
	var blend := phase - sample
	var stride := joints.size()
	var slot := sample * stride
	for i in 2:
		var axle := Vector3(-.12 if i == 0 else .12, .46, -.02)
		var offset := -crank_offset if i == 0 else crank_offset
		cranks[i].position = axle + offset * .5
		cranks[i].rotation.x = angle + (PI if i == 0 else 0.)
		treads[i].position = axle + offset
	for index in joints:
		rig.set_bone_pose_rotation(index, cycle[slot].slerp(cycle[slot + stride], blend))
		slot += 1
