@tool
extends EditorScenePostImport

func _post_import(scene: Node) -> Object:
	for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		for index in part.mesh.get_surface_count():
			var mat := part.mesh.surface_get_material(index) as StandardMaterial3D
			if not mat:
				continue
			match mat.resource_name:
				"Brushed equipment metal", "Polished cutting steel":
					mat.metallic = .88
					mat.roughness = .38 if mat.resource_name == "Brushed equipment metal" else .29
					mat.normal_enabled = true
					mat.normal_texture = preload("res://art/surfaces/machined_normal.png")
					mat.normal_scale = .32
					mat.roughness_texture = preload("res://art/surfaces/machined_rm.png")
					mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
					mat.metallic_texture = mat.roughness_texture
					mat.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
					mat.uv1_scale = Vector3.ONE * 9.0
				"Cab glazing":
					# Each pane is a closed solid with separate inner and outer faces.
					mat.cull_mode = BaseMaterial3D.CULL_BACK
					mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					mat.albedo_color = Color(.39, .53, .58, .32)
					mat.metallic = 0.0
				"Ochre machine enamel", "Sunlit yellow panels":
					mat.albedo_color = Color("#c28521") if mat.resource_name == "Ochre machine enamel" else Color("#d39424")
					mat.metallic = 0.0
					mat.metallic_specular = .32
					mat.roughness = .49
					mat.normal_enabled = true
					mat.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
					mat.normal_scale = .25
					mat.roughness_texture = preload("res://art/surfaces/fine_grain_rm.png")
					mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
					mat.uv1_scale = Vector3.ONE * 14.0
	return scene
