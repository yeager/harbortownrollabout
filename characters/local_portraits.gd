extends RefCounted
## Ship only fitted game assets. A player's personal files still take precedence.
const ROOT := "res://characters/players"
const PARTS := ["lod.glb", "outfit.glb", "portrait.png", "jacket.png"]
const Gait := preload("res://characters/walking_gait.gd")
var meshes := {}

static func files() -> PackedStringArray:
	var paths := PackedStringArray()
	for who in ["Axel", "Alma"]:
		for part in PARTS:
			paths.append(ROOT.path_join(who + "-" + part))
	return paths

static func asset(who: String, part: String) -> String:
	var name := who + "-" + part
	var custom := "user://portraits".path_join(name)
	return custom if FileAccess.file_exists(custom) else ROOT.path_join(name)

func _load_mesh(who: String) -> Mesh:
	if meshes.has(who):
		return meshes[who]
	var path := asset(who, "lod.glb")
	meshes[who] = null
	if not FileAccess.file_exists(path):
		return null
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(path, state) != OK:
		return null
	var scene := doc.generate_scene(state)
	if scene:
		var parts := scene.find_children("*", "MeshInstance3D", true, false)
		if parts.size() == 1 and not parts[0].skin:
			meshes[who] = parts[0].mesh
		scene.free()
	return meshes[who]

func fit(figure: Node3D, alma: bool, walking: bool) -> void:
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
		# Fit the walking collar from the crown down. Seated rigs have shorter necks.
		var size := .35 if alma else .34
		if walking:
			size = .367 if alma else .374
		portrait.rotation = Vector3(0, PI, 0)
		portrait.scale = Vector3.ONE * size
		portrait.position = Vector3(0, 1.794 - size * mesh.get_aabb().end.y, .0 if alma else -.009)
		if figure.has_meta("gait"):
			figure.get_meta("gait").register_body_part(portrait)
	figure.get_node("Face").visible = not active
	figure.get_node("Hair").visible = not active
	figure.get_node("AxelPortrait").visible = not active and not alma
	figure.get_node("AlmaPortrait").visible = not active and alma
	for part in figure.get_children():
		if part is MeshInstance3D and part.mesh and part.mesh.resource_path.ends_with("Pinna.obj"):
			part.visible = not active

var joints: Array[int] = []
var rest: Array[Transform3D] = []
var arm_down: Array[Basis] = []
var arm_length: Array[float] = []
var rig: Skeleton3D
var clothing: Node3D
var active_name := ""
var originals := {}
var collar_fill: MeshInstance3D
var outfits: Dictionary[String, Node3D] = {}

func _outfit(who: String) -> Node3D:
	if outfits.has(who):
		return outfits[who]
	var path := asset(who, "outfit.glb")
	if not FileAccess.file_exists(path) or not meshes.get(who):
		return null
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(path, state) != OK:
		return null
	var scene := doc.generate_scene(state)
	if not scene:
		return null
	return scene

func dress(actor: Node3D, alma: bool) -> void:
	var who := "Alma" if alma else "Axel"
	if active_name == who:
		return
	active_name = who
	if clothing:
		clothing.hide()
		clothing.process_mode = Node.PROCESS_MODE_DISABLED
	rig = null
	if collar_fill:
		collar_fill.hide()
	for part in originals:
		if is_instance_valid(part):
			part.layers = originals[part]
	originals.clear()
	clothing = _outfit(who)
	if not clothing:
		return
	var rigs := clothing.find_children("*", "Skeleton3D", true, false)
	if rigs.size() != 1:
		clothing.free()
		clothing = null
		return
	rig = rigs[0]

	# Store each side in pose order. Bone indices can differ between profiles.
	joints.clear()
	rest.clear()
	arm_down.clear()
	arm_length.clear()
	for key in ["Core", "LHip", "LKnee", "LShoe", "LArm", "LElbow", "RHip", "RKnee", "RShoe", "RArm", "RElbow"]:
		var index := rig.find_bone(key)
		if index < 0:
			clothing.free()
			clothing = null
			rig = null
			return
		joints.append(index)
		rest.append(rig.get_bone_global_rest(index))
	for side in 2:
		var arm_index := 4 + side * 5
		var axis := rest[arm_index + 1].origin - rest[arm_index].origin
		arm_down.append(Basis(Quaternion(axis.normalized(), Vector3.DOWN)))
		arm_length.append(axis.length())
	var parts: Array = [actor.get_node("Jacket"), actor.get_node("TrouserSeat")] + actor.get_meta("arms") + actor.get_meta("legs")
	for part in actor.get_children():
		if part is MeshInstance3D and part.mesh and part.mesh.resource_path.ends_with("Neck.obj"):
			parts.append(part)
			if not alma and not collar_fill:
				# Follow the stock neck pivot without changing the gait's rest transform.
				collar_fill = MeshInstance3D.new()
				var neck := CylinderMesh.new()
				neck.top_radius = .054
				neck.bottom_radius = .073
				neck.height = .19
				neck.radial_segments = 24
				neck.rings = 1
				collar_fill.mesh = neck
				collar_fill.scale = Vector3(1, 1, 1.03)
				collar_fill.position = Vector3(0, -.006, .004)
				var skin := part.material_override.duplicate() as StandardMaterial3D
				skin.albedo_color = Color("d6a585")
				collar_fill.material_override = skin
				part.add_child(collar_fill)
	for node: Node3D in parts:
		var pieces := node.find_children("*","MeshInstance3D",true,false)
		if node is MeshInstance3D:
			pieces.append(node)
		for piece in pieces:
			if piece == collar_fill:
				continue
			originals[piece] = piece.layers
			piece.layers = 0
	if collar_fill:
		collar_fill.visible = not alma
	# Keep at most two fitted bodies. The walker owns both until teardown.
	if not outfits.has(who):
		actor.add_child(clothing)
		outfits[who] = clothing
	clothing.process_mode = Node.PROCESS_MODE_INHERIT
	clothing.show()
	pose(actor)

# The local mask shares the outfit's UV layout. Never tint an unmasked body.
func set_jacket_colour(colour: Color) -> void:
	if not clothing:
		return
	var parts := clothing.find_children("*", "MeshInstance3D", true, false)
	if parts.size() != 1:
		return
	var body: MeshInstance3D = parts[0]
	if not body.mesh or body.mesh.get_surface_count() != 1:
		return
	if colour.a == 0:
		body.material_override = null
		return
	var material: ShaderMaterial = clothing.get_meta(&"jacket_dye") if clothing.has_meta(&"jacket_dye") else null
	var light := .66 if active_name == "Alma" else .45
	if not material:
		var path := asset(active_name, "outfit.glb").get_base_dir().path_join(active_name + "-jacket.png")
		if not FileAccess.file_exists(path):
			return
		var base := body.mesh.surface_get_material(0) as StandardMaterial3D
		if not base or not base.albedo_texture or not base.normal_texture or not base.roughness_texture or base.metallic_texture != base.roughness_texture:
			return
		var mask := Image.load_from_file(path)
		if not mask or Vector2(mask.get_size()) != base.albedo_texture.get_size():
			return
		mask.convert(Image.FORMAT_R8)
		mask.generate_mipmaps()
		material = ShaderMaterial.new()
		material.shader = preload("res://characters/fitted_jacket.gdshader")
		material.set_shader_parameter("garment", ImageTexture.create_from_image(mask))
		material.set_shader_parameter("fabric", base.albedo_texture)
		material.set_shader_parameter("normal_map", base.normal_texture)
		material.set_shader_parameter("surface", base.roughness_texture)
		material.set_shader_parameter("base_luminance", light)
		clothing.set_meta(&"jacket_dye", material)
	material.set_shader_parameter("dye", Vector3(colour.r, colour.g, colour.b))
	var linear := colour.srgb_to_linear()
	material.set_shader_parameter("dye_linear", Vector3(linear.r, linear.g, linear.b) / Color(light, light, light).srgb_to_linear().r)
	body.material_override = material

func _joint(slot: int, origin: Vector3, turn: Basis) -> void:
	rig.set_bone_global_pose(joints[slot], Transform3D(turn * rest[slot].basis, origin))

func pose(actor: Node3D) -> void:
	if not is_instance_valid(rig) or not actor.visible:
		return
	var gait: Gait = actor.get_meta("gait") if actor.has_meta("gait") else null
	var torso: Node3D = gait.jacket if gait else actor.get_node("Jacket")
	var hips: Node3D = gait.pelvis if gait else actor.get_node("TrouserSeat")
	_joint(0, hips.position, torso.basis.orthonormalized())
	for i in 2:
		var base := 1 + i * 5
		var leg: Node3D = gait.legs[i] if gait else actor.get_meta("legs")[i]
		var arm: Node3D = gait.arms[i] if gait else actor.get_meta("arms")[i]
		var shoe: Node3D = gait.shoes[i] if gait else leg.get_child(1)
		var thigh := leg.basis
		var hip := thigh.orthonormalized()
		var shin := hip
		var sleeve := arm.basis.orthonormalized()
		var lower := sleeve
		if gait:
			shin *= Basis(gait.knees[i].get_bone_pose_rotation(1))
			lower *= Basis(gait.elbows[i].get_bone_pose_rotation(1))
		_joint(base, leg.position, hip)
		var knee := leg.position - hip.y * Gait.THIGH
		_joint(base + 1, knee, shin)
		_joint(base + 2, knee - shin.y * Gait.SHIN, (thigh * shoe.basis).orthonormalized())
		_joint(base + 3, arm.position, sleeve * arm_down[i])
		_joint(base + 4, arm.position - sleeve.y * arm_length[i], lower * arm_down[i])
