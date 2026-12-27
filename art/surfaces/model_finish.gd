extends RefCounted

const TILES := {
	"avatar_jacket_twill": preload("res://art/surfaces/avatar_jacket_twill.jpg"),
	"jacket_windowpane": preload("res://art/surfaces/jacket_windowpane.png"),
	"jacket_ripstop": preload("res://art/surfaces/jacket_ripstop.png"),
	"wool_boucle": preload("res://art/surfaces/wool_boucle_Diffuse.jpg"),
	"denim_fabric_04": preload("res://art/surfaces/denim_fabric_04_Diffuse.jpg"),
	"cotton_jersey": preload("res://art/surfaces/cotton_jersey_Diffuse.jpg"),
	"brushed": preload("res://art/surfaces/brushed.png"),
	"leaf": preload("res://art/surfaces/leaf.png"),
	"mineral": preload("res://art/surfaces/mineral.png"),
	"paint": preload("res://art/surfaces/paint.png"),
	"rubber": preload("res://art/surfaces/rubber.png"),
	"skin": preload("res://art/surfaces/skin.png"),
	"weave": preload("res://art/surfaces/weave.png"),
	"wood": preload("res://art/surfaces/wood.png"),
}

const FABRIC_NORMALS := {
	"cotton_jersey": preload("res://art/surfaces/cotton_jersey_nor_gl.jpg"),
	"denim_fabric_04": preload("res://art/surfaces/denim_fabric_04_nor_gl.jpg"),
	"wool_boucle": preload("res://art/surfaces/wool_boucle_nor_gl.jpg"),
}

static func apply(mat: StandardMaterial3D, finish: String) -> void:
	mat.detail_albedo = TILES[finish]
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
	mat.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
	mat.uv2_triplanar = true
	mat.uv2_scale = Vector3.ONE * (1.5 if finish in ["wood", "mineral", "leaf"] else 5.0)
	if FABRIC_NORMALS.has(finish):
		mat.detail_normal = FABRIC_NORMALS[finish]
	mat.detail_enabled = true
	apply_microfinish(mat, finish)

static func apply_microfinish(mat: StandardMaterial3D, finish: String) -> void:
	if finish not in ["brushed", "paint", "rubber", "mineral", "wood"]:
		return
	if mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
		return
	# Detail coordinates are independent of authored colour, decal and emission UVs.
	var steel := finish == "brushed"
	if not mat.normal_texture and not mat.detail_normal:
		mat.detail_normal = preload("res://art/surfaces/machined_normal.png") if steel else preload("res://art/surfaces/fine_grain_normal.png")
	var grain := preload("res://art/surfaces/machined_rm.png") if steel else preload("res://art/surfaces/fine_grain_rm.png")
	if not mat.roughness_texture:
		mat.roughness_texture = grain
		mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	# Preserve dielectric paint and rubber. Only exposed metal loses reflectivity in pits.
	if steel and mat.metallic > 0.0 and not mat.metallic_texture:
		mat.metallic_texture = grain
		mat.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
