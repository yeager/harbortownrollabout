@tool
extends "res://tools/model_surface_import.gd"

# Solid colour enamel uses the shell UVs. The generic triplanar colour tile
# repeats in visible bands and metallic reflections tint downward-facing sills.
func apply_finish(mat: StandardMaterial3D) -> void:
	if mat.resource_name == "School yellow enamel":
		# Keep the factory yellow. Large side panels reveal repetition in the paint tile.
		mat.normal_enabled = true
		mat.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
		mat.normal_scale = .28
		mat.uv1_scale = Vector3.ONE * 12.0
		Surface.apply_microfinish(mat, "paint")
		return
	if mat.resource_name == "BWM Y5 N70i body finish":
		# Narrow the shoulder highlight while keeping the workshop tint.
		mat.metallic = 0.0
		mat.metallic_specular = .32
		mat.roughness = .26
		return
	# The red enamel on this SUV belongs to the brake calipers.
	if get_source_file().get_file() == "luxury_suv.glb":
		super.apply_finish(mat)
		return
	if mat.resource_name == "White satin bodywork":
		# Keep the bonnet crease in direct sun. Shared panels can visit this
		# finish repeatedly, so assign the factory colour only in absolute terms.
		mat.albedo_color = Color("#9d9f9c")
		mat.metallic = 0.0
		mat.metallic_specular = .32
		mat.roughness = .42
		return
	var turbo := get_source_file().get_file() == "porsje_911_turbo86.glb"
	if turbo and mat.resource_name != "Body enamel":
		return
	if not turbo and mat.resource_name not in ["Rescue red enamel", "city_bus enamel", "sport_sedan enamel", "classic_estate enamel", "classic_fastback enamel", "electric_sedan enamel"]:
		super.apply_finish(mat)
		return
	# Multiple panels can share a material during import.
	if mat.normal_enabled:
		return
	var glossy := turbo or mat.resource_name in ["sport_sedan enamel", "classic_estate enamel"]
	# Keep the original workshop red and the default mip filter on the coupe.
	if not turbo:
		var value := .8225 if glossy else .82 if mat.resource_name == "electric_sedan enamel" else .875
		mat.albedo_color *= Color(value, value, value)
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.metallic = 0.0
	mat.metallic_specular = .48 if glossy else .32
	mat.roughness = .255 if glossy else .32
	mat.normal_enabled = true
	mat.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
	mat.normal_scale = .52 if glossy else .28
	mat.uv1_scale = Vector3.ONE * 12.0
	Surface.apply_microfinish(mat, "paint")
