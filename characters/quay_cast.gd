extends RefCounted
## Fitted pedestrian and ferry rigs stored as raw GLBs in the game pack.
const ROOT := "res://characters/quay_cast"
const COATS := ["Blue", "Rust", "Green", "Teal"]
const Gait := preload("res://characters/quay_cast_gait.gd")

static func files() -> PackedStringArray:
	var paths := PackedStringArray()
	for level in ["Models", "Street"]:
		var folder := ROOT.path_join(level)
		for coat in COATS:
			paths.append(folder.path_join(coat + "-rest.glb"))
		paths.append(folder.path_join("Deckhand.glb"))
	return paths

# Install after loading the saved profile and before building the world.
# Keep the cast stable for the whole session, including mid-game outfit changes.
static func install(game, folder := ROOT) -> void:
	if not game.quay_resident_factory.is_valid():
		var teal: bool = game.play_as_alma and folder == ROOT
		game.quay_resident_factory = _build_resident.bind(teal, folder)
	if not game.ferry_crew_factory.is_valid():
		game.ferry_crew_factory = _build_deckhand.bind(folder)

# A passing passenger can catch the crew member's eye once per approach.
# Both positions are relative to the ferry, so swell and turns cancel out.
class DeckWatch extends Node:
	var game
	var boat_to_crew: Transform3D
	var rig: Skeleton3D
	var head: int
	var pier_pose: Quaternion
	var up_axis: Vector3
	var level_pose: Quaternion
	var elapsed := 0.0
	var yaw := 0.0
	var lift := 0.0

	func _init(model: Node3D, skeleton: Skeleton3D, owner_game: Node) -> void:
		name = "DeckWatch"
		game = owner_game
		boat_to_crew = model.transform.affine_inverse()
		rig = skeleton
		head = rig.find_bone("Head")
		pier_pose = rig.get_bone_pose_rotation(head)
		level_pose = rig.get_bone_rest(head).basis.get_rotation_quaternion()
		var axis := rig.get_bone_global_rest(head).basis.inverse() * Vector3.UP
		up_axis = level_pose * axis.normalized()

	func _process(delta: float) -> void:
		if game.paused:
			return
		var walk = game.ferry_walk
		var present: bool = walk.active and walk.deck == "promenade"
		if not present and elapsed == 0.0 and yaw == 0.0 and lift == 0.0:
			return
		var target := 0.0
		var look_up := false
		if present:
			var offset: Vector3 = boat_to_crew * walk.local_position
			var distance := offset.length_squared()
			if distance > 6.25 or offset.z > .25:
				elapsed = 0.0
			elif offset.z < -.15 and distance < 4.0:
				elapsed += delta
				if elapsed < 1.6:
					target = clampf(atan2(-offset.x, -offset.z), -.62, .62)
					look_up = true
		else:
			elapsed = 0.0
		var next_yaw := move_toward(yaw, target, 2.0 * delta)
		var next_lift := move_toward(lift, 0.65 if look_up else 0.0, 2.0 * delta)
		if next_yaw == yaw and next_lift == lift:
			return
		yaw = next_yaw
		lift = next_lift
		rig.set_bone_pose_rotation(head, Quaternion(up_axis, yaw) * pier_pose.slerp(level_pose, lift))


# Lotten carries one crew member on the promenade.
static func _build_deckhand(boat: Node3D, folder: String) -> void:
	var path := folder.path_join("Models/Deckhand.glb")
	if not FileAccess.file_exists(path):
		return
	var model := _candidate(path, 15)
	if not model:
		return
	var rig := model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	for bone in ["Head", "UpperArm.L", "UpperArm.R", "Forearm.L", "Forearm.R"]:
		if rig.find_bone(bone) < 0:
			model.free()
			return
	var body := model.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	body.add_to_group(&"ferry_crew_body")
	body.visibility_range_end = 36.0
	body.visibility_range_end_margin = 2.0
	var street := folder.path_join("Street/Deckhand.glb")
	var reduced := _candidate(street, 15) if FileAccess.file_exists(street) else null
	if reduced:
		var distant := _attach_street(model, reduced)
		reduced.free()
		if distant:
			distant.visibility_range_end = body.visibility_range_end
			distant.visibility_range_end_margin = body.visibility_range_end_margin
			distant.add_to_group(&"ferry_crew_lod")
	model.name = "Deckhand"
	var deck := boat.find_child("Promenade deck reference", true, false) as Node3D
	model.position = Vector3(-.78, boat.to_local(deck.global_position).y - body.get_aabb().position.y, 2.31)
	model.rotation.y = PI * .5
	boat.add_child(model)
	# Relax the exported A-pose, then look down toward the landing.
	for side in [".L", ".R"]:
		_turn_joint(rig, "UpperArm" + side, Vector3.BACK, -.135 if side == ".R" else .135)
		_turn_joint(rig, "Forearm" + side, Vector3.RIGHT, .41)
	_turn_joint(rig, "Head", Vector3.RIGHT, -.16)
	model.add_child(DeckWatch.new(model, rig, boat.get_parent()))

static func _turn_joint(rig: Skeleton3D, bone: String, axis: Vector3, angle: float) -> void:
	var i := rig.find_bone(bone)
	var local := rig.get_bone_global_rest(i).basis.inverse() * axis
	rig.set_bone_pose_rotation(i, rig.get_bone_rest(i).basis.get_rotation_quaternion() * Quaternion(local.normalized(), angle))


static func _candidate(path: String, bones: int) -> Node3D:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(path, state) != OK:
		return null
	var model := doc.generate_scene(state) as Node3D
	if not model:
		return null
	var rigs := model.find_children("*", "Skeleton3D", true, false)
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	if rigs.size() != 1 or meshes.size() != 1 or rigs[0].get_bone_count() != bones:
		model.free()
		return null
	var body := meshes[0] as MeshInstance3D
	if not body.skin or not body.mesh or body.mesh.get_surface_count() != 1:
		model.free()
		return null
	var finish := body.get_active_material(0) as StandardMaterial3D
	if not finish or not finish.albedo_texture or not finish.normal_texture or not finish.roughness_texture:
		model.free()
		return null
	# These exports use metre units, with the origin between the feet.
	var soles := Vector2(INF, INF)
	var vertices: PackedVector3Array = body.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for v in vertices:
		if v.x > 0:
			soles.x = minf(soles.x, v.y)
		else:
			soles.y = minf(soles.y, v.y)
	if maxf(absf(soles.x), absf(soles.y)) >= .001:
		model.free()
		return null
	return model

# Share the near skeleton and textures. The reduced export may have a
# different bind order, so retain its own skin after checking the rig.
static func _attach_street(model: Node3D, reduced: Node3D) -> MeshInstance3D:
	var rig := model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var other := reduced.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	if rig.get_bone_count() != other.get_bone_count():
		return null
	for i in rig.get_bone_count():
		if rig.get_bone_name(i) != other.get_bone_name(i) or not rig.get_bone_global_rest(i).is_equal_approx(other.get_bone_global_rest(i)):
			return null
	var near_body := model.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var body := reduced.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var gait := Gait.new()
	if not gait.setup(rig) or not gait.fit_shoes(body):
		return null
	var distant := MeshInstance3D.new()
	distant.name = "Street"
	distant.mesh = body.mesh
	distant.mesh.surface_set_material(0, near_body.get_active_material(0))
	distant.skin = body.skin
	distant.transform = near_body.transform
	near_body.get_parent().add_child(distant)
	distant.skeleton = distant.get_path_to(rig)
	distant.visibility_range_begin = 9.0
	near_body.visibility_parent = near_body.get_path_to(distant)
	return distant

static func _build_resident(actor: Node3D, i: int, teal: bool, folder: String) -> RefCounted:
	var file: String = COATS[3 if i == 0 and teal else i] + "-rest.glb"
	var count := 15 if i == 0 else 65
	var model := _candidate(folder.path_join("Models").path_join(file), count)
	if not model:
		return null
	actor.add_child(model)
	var gait := Gait.new()
	if not gait.setup(model.find_children("*", "Skeleton3D", true, false)[0]) \
			or not gait.fit_shoes(model.find_children("*", "MeshInstance3D", true, false)[0]):
		return null
	var reduced := _candidate(folder.path_join("Street").path_join(file), count)
	if not reduced:
		return null
	var distant := _attach_street(model, reduced)
	reduced.free()
	return gait if distant else null
