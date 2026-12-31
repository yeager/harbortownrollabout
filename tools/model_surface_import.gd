@tool
extends EditorScenePostImport

# Separate detail coordinates preserve authored artwork and the density of grain across UV seams.
const Surface := preload("res://art/surfaces/model_finish.gd")
const FINISHES := {
	"skin": ["lid rim", "lips"],
	"wood": ["timber", "oak", "wood", "beech", "bark"],
	"mineral": ["stone", "concrete", "plaster", "brick", "roof tile"],
	"rubber": ["tire", "tyre", "rubber", "sidewall", "tread"],
	"denim_fabric_04": ["denim", "trousers"],
	"cotton_jersey": ["cotton", "jacket", "collar lining"],
	"weave": ["fabric", "seat cloth", "upholstery", "zipper tape"],
	"brushed": ["brushed", "steel", "copper", "aluminium", "aluminum", "wheel forging"],
	"leaf": ["leaves", "leaf green", "spruce", "needles"],
	"paint": ["enamel", "lacquer", "paint", "rear bumper anthracite", "ceramic white", "gloss black", "traffic car", "rescue red"]
}

# Only the travelling truck has a permanently latched shutter.
const ENCLOSED_KITCHEN := [
	"Cast iron griddle", "Cheddar centre", "Clear prep worktop",
	"Draped cheddar", "Faucet aerator", "Faucet lever",
	"Faucet mounting collar", "Gooseneck faucet", "Griddle cabinet",
	"Pan contents", "Prep counter front", "Prep counter rear",
	"Recessed wash bowl", "Seared burger patty", "Seasoning tin",
	"Shelf brace", "Sink bottom", "Sink strainer",
	"Spatula grip", "Spatula hook", "Spatula shank",
	"Spice shelf", "Tin label", "Tin lid",
	"Turner blade", "Utensil rail", "Utensil rail mount",
	"Worktop end return", "Brushed steel splashback", "Pass shelf",
]

func _post_import(scene: Node) -> Object:
	if get_source_file().get_file() == "food_truck_road.glb":
		_fit_closed_kitchen(scene)
	var meshes := scene.find_children("*", "MeshInstance3D", true, false)
	var masonry_finishes: Dictionary[String, ShaderMaterial] = {}
	var porsje_instrument_finishes: Dictionary[String, StandardMaterial3D] = {}
	var is_freezer := get_source_file().get_file() == "ice_cream_van.glb"
	var van_finishes: Dictionary[String, StandardMaterial3D] = {}
	var is_mower := get_source_file().get_file() == "ride_on_mower.glb"
	var is_loader := get_source_file().get_file() == "wheel_loader.glb"
	var is_porsje_917 := get_source_file().get_file() == "porsje_917.glb"
	if scene is MeshInstance3D:
		meshes.append(scene)
	for mesh: MeshInstance3D in meshes:
		# The paired bumper inserts span the car, but their ribs are only 3.6 mm wide.
		if mesh.name == "Passive ruby reflector" and get_source_file().get_file() == "compact_convertible.glb":
			mesh.lod_bias = .65
		for i in mesh.mesh.get_surface_count():
			var mat := mesh.get_active_material(i) as StandardMaterial3D
			if is_freezer and mat:
				_apply_van_finish(mesh, i, mat, van_finishes)
			if is_mower and mat and _apply_mower_finish(mat):
				continue
			if is_loader and mat and not mat.roughness_texture:
				_apply_loader_finish(mat)
			if is_porsje_917:
				if mat and mat.resource_name in ["917 warm white fibreglass", "917 fern green enamel", "917 flank racing paint"]:
					# Preserve the exported coat when the GLTF importer omits it.
					mat.clearcoat_enabled = true
					mat.clearcoat = .26
					mat.clearcoat_roughness = .24
				elif mat and mat.resource_name == "917 clear headlamp acrylic":
					# Draw the outer shell after the transparent optics inside its bowl.
					mat.render_priority = 1
				elif mat:
					_apply_porsje_instrument_finish(mesh, i, mat, porsje_instrument_finishes)
				continue
			if mat and mat.resource_name == "Woven hair with root shading":
				mat.vertex_color_use_as_albedo = true
				mat.vertex_color_is_srgb = true
			elif mat and mat.resource_name in ["Library clay masonry", "Police clay masonry"]:
				var label := mat.resource_name
				if not masonry_finishes.has(label):
					var masonry := ShaderMaterial.new()
					masonry.shader = preload("res://environment/library_brick.gdshader")
					if label == "Police clay masonry":
						masonry.set_shader_parameter("clay", Color("#8d513c"))
						masonry.set_shader_parameter("mortar", Color("#87766a"))
					masonry_finishes[label] = masonry
				mesh.set_surface_override_material(i, masonry_finishes[label])
			elif mat and not mat.detail_enabled and not mat.albedo_texture:
				apply_finish(mat)
	match get_source_file().get_file():
		"taxi.glb":
			_share_dial_marks(scene, "Taxi instrument graduation*")
		"porsje_911_turbo86.glb":
			_share_dial_marks(scene, "Turbo dial tick*")
	return scene

# Identical dimensions can hide differences in the exported vertex data.
# Compare at import so assembling a parked car needs no GPU mesh readback.
func _share_dial_marks(scene: Node, pattern: String) -> void:
	var originals := {}
	for mark: MeshInstance3D in scene.find_children(pattern, "MeshInstance3D", true, false):
		var mesh := mark.mesh as ArrayMesh
		if not mesh or mesh.get_surface_count() != 1 or mesh.get_blend_shape_count() != 0:
			continue
		var key := [mesh.surface_get_material(0), mesh.surface_get_primitive_type(0),
			mesh.surface_get_arrays(0), preload("res://scripts/native_mesh_lods.gd").decode(mesh, 0)]
		if originals.has(key):
			mark.mesh = originals[key]
		else:
			originals[key] = mesh

func _apply_mower_finish(mat: StandardMaterial3D) -> bool:
	# Use the authored UVs on the closed covers instead of projecting a colour tile.
	match mat.resource_name:
		"Tangerine enamel", "Bonnet orange enamel", "Bonnet satin service cover":
			mat.albedo_color = Color("#d85816")
			mat.roughness = .46 if mat.resource_name == "Bonnet satin service cover" else .37
		"Cutting deck powder coat":
			mat.albedo_color = Color("#c54d13")
		"Cutting deck rolled edge":
			mat.albedo_color = Color("#963810")
		"Seat vinyl":
			mat.albedo_color = Color("#282b2d")
			mat.roughness = .55
		_:
			return false
	mat.cull_mode = BaseMaterial3D.CULL_BACK
	mat.metallic = 0.0
	mat.metallic_specular = .32
	mat.normal_enabled = true
	mat.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
	mat.normal_scale = .55 if mat.resource_name == "Seat vinyl" else .22
	mat.roughness_texture = preload("res://art/surfaces/fine_grain_rm.png")
	mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	mat.uv1_scale = Vector3.ONE * 12.0
	return true

func _fit_closed_kitchen(scene: Node) -> void:
	var shutter := scene.find_child("Latched service shutter", true, false) as MeshInstance3D
	if not shutter:
		return
	# Bridge the inset body and the projecting shutter, including the gap above the plinth.
	var backing := MeshInstance3D.new()
	backing.name = "Recessed shutter frame"
	var box := BoxMesh.new()
	box.size = Vector3(.118, 1.695, 3.914)
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color("#171b1c")
	rubber.roughness = .82
	box.material = rubber
	backing.mesh = box
	backing.position = Vector3(1.129, 1.9925, -1.19)
	shutter.get_parent().add_child(backing)
	backing.owner = scene
	var enamel := StandardMaterial3D.new()
	enamel.resource_name = "Satin charcoal"
	enamel.albedo_color = Color("#41484e")
	enamel.roughness = .46
	enamel.metallic_specular = .32
	enamel.normal_enabled = true
	enamel.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
	enamel.normal_scale = .24
	enamel.roughness_texture = preload("res://art/surfaces/fine_grain_rm.png")
	enamel.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	enamel.uv1_scale = Vector3.ONE * 18.0
	for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		if str(part.name).get_slice("_", 0) in ENCLOSED_KITCHEN and part.get_child_count() == 0:
			part.free()
		elif part == shutter or part.name.begins_with("Rear access door"):
			part.mesh.surface_set_material(0, enamel)

func _apply_van_finish(mesh: MeshInstance3D, surface: int, source: StandardMaterial3D,
		finishes: Dictionary[String, StandardMaterial3D]) -> void:
	# The original finishes also cover the candy artwork, seals and wipers.
	var label := source.resource_name
	var tyre := label == "Tire rubber" and mesh.name.begins_with("Däck")
	var panel := label == "Glacier blue enamel" and (mesh.name == "Freezer body"
			or mesh.name.begins_with("Freezer hatch") or mesh.name == "Pressed steel bonnet and cab")
	if not tyre and not panel:
		return
	if not finishes.has(label):
		var finish := source.duplicate() as StandardMaterial3D
		finish.resource_name = label
		finish.cull_mode = BaseMaterial3D.CULL_BACK
		if panel:
			finish.albedo_color = Color("#247fc5")
			finish.metallic = 0.0
			finish.roughness = .40
			finish.metallic_specular = .32
			# Sample the unwrapped enamel once without a repeating colour overlay.
			finish.detail_enabled = false
			finish.uv2_triplanar = false
			finish.normal_enabled = true
			finish.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
			finish.normal_scale = .24
			finish.roughness_texture = preload("res://art/surfaces/fine_grain_rm.png")
			finish.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
			finish.uv1_scale = Vector3.ONE * 18.0
		else:
			finish.albedo_color = Color("#222628")
			if not finish.detail_enabled:
				apply_finish(finish)
		finishes[label] = finish
	mesh.mesh.surface_set_material(surface, finishes[label])

func _apply_porsje_instrument_finish(mesh: MeshInstance3D, surface: int, source: StandardMaterial3D,
		finishes: Dictionary[String, StandardMaterial3D]) -> void:
	var name := ""
	for prefix: String in ["Racing dashboard shroud", "Dashboard auxiliary switch plate",
			"Round instrument bezel", "Dark instrument dial"]:
		if mesh.name.begins_with(prefix):
			name = prefix
			break
	if name.is_empty():
		return
	if not finishes.has(name):
		var finish := source.duplicate() as StandardMaterial3D
		finish.metallic_specular = .22
		match name:
			"Racing dashboard shroud":
				Surface.apply(finish, "weave")
				finish.uv2_scale = Vector3.ONE * 17.0
			"Dashboard auxiliary switch plate":
				finish.albedo_color = Color("#404545")
				finish.metallic = .10
				finish.roughness = .77
				Surface.apply(finish, "rubber")
				finish.uv2_scale = Vector3.ONE * 14.0
			"Round instrument bezel":
				finish.albedo_color = Color("#666a69")
				finish.metallic = .38
				finish.roughness = .68
			"Dark instrument dial":
				finish.metallic = 0.0
				finish.roughness = .85
		finishes[name] = finish
	mesh.set_surface_override_material(surface, finishes[name])

func apply_finish(mat: StandardMaterial3D) -> void:
	if mat.resource_name == "Woven hood textile":
		# The stowed roof has its own UV islands. Sample the weave once per pixel.
		mat.normal_enabled = true
		mat.normal_texture = preload("res://art/surfaces/denim_fabric_04_nor_gl.jpg")
		mat.normal_scale = .48
		mat.roughness_texture = preload("res://art/surfaces/fine_grain_rm.png")
		mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		mat.uv1_scale = Vector3.ONE * 32.0
		return
	var label := mat.resource_name.to_lower()
	for finish: String in FINISHES:
		for word: String in FINISHES[finish]:
			if not label.contains(word):
				continue
			Surface.apply(mat, finish)
			return

func _apply_loader_finish(mat: StandardMaterial3D) -> void:
	# The loader panels and wear parts have their own unwrapped UV islands.
	var painted := mat.resource_name == "Volvo construction yellow"
	var polished := mat.resource_name == "Polished cutting edge"
	if not painted and not polished and mat.resource_name != "Bucket gunmetal":
		return
	if painted:
		mat.albedo_color = Color("#cf8b10")
		mat.metallic = 0.0
		mat.roughness = .46
		mat.metallic_specular = .32
		mat.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
		mat.roughness_texture = preload("res://art/surfaces/fine_grain_rm.png")
	else:
		mat.roughness = .34 if polished else .62
		mat.normal_texture = preload("res://art/surfaces/machined_normal.png")
		mat.roughness_texture = preload("res://art/surfaces/machined_rm.png")
		mat.metallic_texture = mat.roughness_texture
		mat.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	mat.normal_enabled = true
	mat.normal_scale = .24 if painted or polished else .52
	mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	mat.uv1_scale = Vector3.ONE * (18.0 if painted else 9.0)
