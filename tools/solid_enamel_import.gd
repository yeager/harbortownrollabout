@tool
extends "res://tools/model_surface_import.gd"

# Solid colour enamel uses the shell UVs. The generic triplanar colour tile
# repeats in visible bands and metallic reflections tint downward-facing sills.
func apply_finish(mat: StandardMaterial3D) -> void:
	if mat.resource_name not in ["Rescue red enamel", "city_bus enamel", "sport_sedan enamel", "classic_estate enamel", "classic_fastback enamel", "electric_sedan enamel"]:
		super.apply_finish(mat)
		return
	# Multiple panels can share a material during import.
	if mat.normal_enabled:
		return
	var glossy := mat.resource_name in ["sport_sedan enamel", "classic_estate enamel"]
	var value := .8225 if glossy else .82 if mat.resource_name == "electric_sedan enamel" else .875
	mat.albedo_color *= Color(value, value, value)
	mat.metallic = 0.0
	mat.metallic_specular = .48 if glossy else .32
	mat.roughness = .255 if glossy else .32
	mat.normal_enabled = true
	mat.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
	mat.normal_scale = .52 if glossy else .28
	mat.uv1_scale = Vector3.ONE * 12.0
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	Surface.apply_microfinish(mat, "paint")
