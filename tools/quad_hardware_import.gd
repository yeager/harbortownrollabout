@tool
extends EditorScenePostImport

# Keep each transform and pivot, sharing only identical opaque hardware.
func _post_import(scene: Node) -> Object:
	for pattern in ["Block tread lug*", "Radial spoke*", "Raised footboard traction rib*"]:
		var first: ArrayMesh
		var arrays: Array
		var lods: Array
		for part: MeshInstance3D in scene.find_children(pattern, "MeshInstance3D", true, false):
			var mesh := part.mesh as ArrayMesh
			if not mesh or mesh.get_surface_count() != 1 or mesh.get_blend_shape_count() != 0:
				continue
			var levels: Array = RenderingServer.mesh_get_surface(mesh.get_rid(), 0).get("lods", [])
			if first == null:
				first = mesh
				arrays = mesh.surface_get_arrays(0)
				lods = levels
			elif first.surface_get_material(0) == mesh.surface_get_material(0) \
					and first.surface_get_primitive_type(0) == mesh.surface_get_primitive_type(0) \
					and first.surface_get_format(0) == mesh.surface_get_format(0) \
					and levels == lods and arrays == mesh.surface_get_arrays(0):
				part.mesh = first
	# The saddle shares its source material with the metal trim. Replace only the cushions.
	for label in ["Padded two-up seat", "Passenger backrest cushion"]:
		var cushion := scene.find_child(label, true, false) as MeshInstance3D
		var vinyl := ShaderMaterial.new()
		vinyl.shader = preload("res://vehicles/quad_vinyl.gdshader")
		vinyl.set_shader_parameter("grain", preload("res://art/surfaces/rubber.png"))
		vinyl.set_shader_parameter("backrest", label == "Passenger backrest cushion")
		cushion.set_surface_override_material(0, vinyl)
	return scene
