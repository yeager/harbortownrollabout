extends RefCounted
## Optional fitted GLBs stay in the local player's profile, outside exported builds.
var meshes := {}

func _load_mesh(who: String) -> Mesh:
	if meshes.has(who):
		return meshes[who]
	var path := "user://portraits/%s-lod.glb" % who
	meshes[who] = null
	if not FileAccess.file_exists(path):
		return null
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(path), state) != OK:
		return null
	var scene := doc.generate_scene(state)
	if scene:
		var parts := scene.find_children("*", "MeshInstance3D", true, false)
		if parts.size() == 1 and not parts[0].skin:
			meshes[who] = parts[0].mesh
		scene.free()
	return meshes[who]

func fit(figure: Node3D, alma: bool) -> void:
	var mesh := _load_mesh("Alma" if alma else "Axel")
	var portrait := figure.get_node_or_null("LocalPortrait") as MeshInstance3D
	if not mesh and not portrait:
		return
	if not portrait:
		portrait = MeshInstance3D.new()
		portrait.name = "LocalPortrait"
		figure.add_child(portrait)
	var active := mesh != null
	portrait.mesh = mesh
	portrait.visible = active
	if active:
		var size := .35 if alma else .34
		portrait.rotation.y = PI
		portrait.scale = Vector3.ONE * size
		portrait.position = Vector3(0, 1.794 - size * mesh.get_aabb().end.y, .0 if alma else -.009)
		if figure.has_meta("gait"):
			figure.get_meta("gait").upper_body[portrait] = portrait.position
	figure.get_node("Face").visible = not active
	figure.get_node("Hair").visible = not active
	figure.get_node("AxelPortrait").visible = not active and not alma
	figure.get_node("AlmaPortrait").visible = not active and alma
	for part in figure.get_children():
		if part is MeshInstance3D and part.mesh and part.mesh.resource_path.ends_with("Pinna.obj"):
			part.visible = not active

var rig: Skeleton3D
var clothing: Node3D
var active_name := ""
var originals := {}

func dress(actor: Node3D, alma: bool) -> void:
	var who := "Alma" if alma else "Axel"
	if active_name == who:
		return
	active_name = who
	if clothing:
		clothing.free()
	clothing = null
	rig = null
	for part in originals:
		if is_instance_valid(part):
			part.layers = originals[part]
	originals.clear()
	var path := "user://portraits/%s-outfit.glb" % who
	if not FileAccess.file_exists(path) or not meshes.get(who):
		return
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(path), state) != OK:
		return
	clothing = doc.generate_scene(state)
	if not clothing:
		return
	var rigs := clothing.find_children("*", "Skeleton3D", true, false)
	if rigs.size() != 1:
		clothing.free()
		return
	rig = rigs[0]
	for key in ["Core","LArm","LElbow","LHip","LKnee","LShoe","RArm","RElbow","RHip","RKnee","RShoe"]:
		if rig.find_bone(key) < 0:
			clothing.free()
			return
	var parts: Array = [actor.get_node("Jacket"), actor.get_node("TrouserSeat")] + actor.get_meta("arms") + actor.get_meta("legs")
	for part in actor.get_children():
		if part is MeshInstance3D and part.mesh and part.mesh.resource_path.ends_with("Neck.obj"):
			parts.append(part)
	for node: Node3D in parts:
		var pieces := node.find_children("*","MeshInstance3D",true,false)
		if node is MeshInstance3D:
			pieces.append(node)
		for piece in pieces:
			originals[piece] = piece.layers
			piece.layers = 0
	actor.add_child(clothing)
	pose(actor)

func _joint(key: String, origin: Vector3, turn: Basis) -> void:
	var idx := rig.find_bone(key)
	rig.set_bone_global_pose(idx, Transform3D(turn * rig.get_bone_global_rest(idx).basis, origin))

func pose(actor: Node3D) -> void:
	if not is_instance_valid(rig) or not actor.visible:
		return
	var gait = actor.get_meta("gait") if actor.has_meta("gait") else null
	var torso: Node3D = actor.get_node("Jacket")
	var hips: Node3D = actor.get_node("TrouserSeat")
	_joint("Core", hips.position, torso.basis.orthonormalized())
	for i in 2:
		var key := "L" if i == 0 else "R"
		var leg: Node3D = actor.get_meta("legs")[i]
		var arm: Node3D = actor.get_meta("arms")[i]
		var hip := leg.basis.orthonormalized()
		var shin := hip
		var sleeve := arm.basis.orthonormalized()
		var lower := sleeve
		if gait:
			shin *= Basis(gait.knees[i].get_bone_pose_rotation(1))
			lower *= Basis(gait.elbows[i].get_bone_pose_rotation(1))
		_joint(key+"Hip", leg.position, hip)
		var knee := leg.position - hip.y * .37
		_joint(key+"Knee", knee, shin)
		_joint(key+"Shoe", knee - shin.y * .325, (leg.basis * leg.get_child(1).basis).orthonormalized())
		var axis := rig.get_bone_global_rest(rig.find_bone(key+"Elbow")).origin - rig.get_bone_global_rest(rig.find_bone(key+"Arm")).origin
		var down := Basis(Quaternion(axis.normalized(), Vector3.DOWN))
		_joint(key+"Arm", arm.position, sleeve * down)
		_joint(key+"Elbow", arm.position - sleeve.y * axis.length(), lower * down)
