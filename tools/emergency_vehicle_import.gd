@tool
extends "res://tools/model_surface_import.gd"

const Trim := preload("res://scripts/ambulance_trim_batch.gd")


func _post_import(scene: Node) -> Object:
	super._post_import(scene)
	# Keep shared finishes intact for the runtime ambulance batches.
	var protected_meshes := {}
	if get_source_file().get_file() == "ambulance.glb":
		var textured := {}
		for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
			_finish_ambulance_paint(part, textured)
			var label := String(part.name).get_slice(".", 0).get_slice("_", 0)
			# The painted skins already cast the shadow beneath the flat vinyl.
			if label in ["Bakre ambulansmärkning", "Enhetsnummer bak", "Enhetsnummer på vårdmodul"]:
				part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if Trim.is_patient_fitting(part) or label in Trim.FIXED_TRIM or label in Trim.FIXED_FINISHES:
				protected_meshes[part.mesh] = true
	preload("res://tools/closed_enamel_import.gd").cull_closed_parts(scene, protected_meshes)
	return scene


# Only the bonnet and patient module have UVs. Split their enamel before
# closed-part culling so the other five panels keep a uniform finish.
func _finish_ambulance_paint(part: MeshInstance3D, textured: Dictionary) -> void:
	for i in part.mesh.get_surface_count():
		var paint := part.get_active_material(i) as StandardMaterial3D
		if not paint or paint.resource_name != "Ambulans citrongul":
			continue
		paint.albedo_color = Color("#a6b63c")
		paint.metallic = 0.0
		paint.metallic_specular = .32
		paint.roughness = .4
		if not (part.mesh.surface_get_format(i) & Mesh.ARRAY_FORMAT_TEX_UV):
			continue
		if not textured.has(paint):
			var coat := paint.duplicate() as StandardMaterial3D
			coat.normal_enabled = true
			coat.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
			coat.normal_scale = .28
			coat.uv1_scale = Vector3.ONE * 12.0
			Surface.apply_microfinish(coat, "paint")
			textured[paint] = coat
		part.mesh.surface_set_material(i, textured[paint])
