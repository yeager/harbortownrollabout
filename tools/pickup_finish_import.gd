@tool
extends "res://tools/model_surface_import.gd"

func apply_finish(mat: StandardMaterial3D) -> void:
	# Keep the original material names so the workshop can still recolour the body.
	match mat.resource_name:
		"Silver metallic body":
			mat.metallic = .42
			mat.roughness = .29
			mat.clearcoat_enabled = true
			mat.clearcoat = .32
			mat.clearcoat_roughness = .21
			mat.normal_scale = .19
		"Satin graphite grille", "Textured graphite polymer":
			mat.metallic = 0.0
			mat.normal_scale = .42
		_:
			return
	mat.normal_enabled = true
	mat.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
	mat.uv1_scale = Vector3.ONE * 12.0
	Surface.apply_microfinish(mat, "paint")
