extends SceneTree
# Writes one line per node of each imported vehicle scene to the absolute path in SIG_OUT:
# path, node state, geometry and LOD digests and material digests. Run it before and after a
# model change that should not alter the import, then diff the two files.
func _initialize() -> void:
	var out := FileAccess.open(OS.get_environment("SIG_OUT"), FileAccess.WRITE)
	var geometry := 0
	for file in DirAccess.get_files_at("res://vehicles"):
		if not file.ends_with(".glb"): continue
		var scene := (load("res://vehicles/" + file) as PackedScene).instantiate()
		var nodes: Array[Node] = [scene]
		nodes.append_array(scene.find_children("*", "", true, false))
		for node in nodes:
			var line := [file, str(scene.get_path_to(node)), node.get_class()]
			if node is Node3D:
				line.append_array([var_to_str(node.transform), node.visible])
			if node is GeometryInstance3D:
				line.append_array([node.cast_shadow, node.lod_bias, node.layers, node.extra_cull_margin, node.visibility_range_end, var_to_str(node.custom_aabb), _material(node.material_override), _material(node.material_overlay)])
			if node is MeshInstance3D and node.mesh:
				var mesh: Mesh = node.mesh
				line.append_array([node.skin != null, mesh.get_blend_shape_count() if mesh is ArrayMesh else 0, var_to_str(mesh.get_aabb())])
				for s in mesh.get_surface_count():
					var arrays := mesh.surface_get_arrays(s)
					if arrays.size() and arrays[Mesh.ARRAY_VERTEX] != null and arrays[Mesh.ARRAY_VERTEX].size(): geometry += 1
					var lods := preload("res://scripts/native_mesh_lods.gd").decode(mesh, s) if mesh is ArrayMesh else {}
					line.append_array([hash(arrays), hash(lods), mesh.surface_get_primitive_type(s) if mesh is ArrayMesh else 0, mesh.surface_get_format(s) if mesh is ArrayMesh else 0,
						_material(mesh.surface_get_material(s)), _material(node.get_surface_override_material(s))])
			out.store_line("\t".join(line.map(func(v): return str(v))))
		scene.free()
	out.store_line("GEOMETRY_SURFACES\t%d" % geometry)
	quit()

func _material(mat: Material) -> String:
	if mat == null: return "-"
	var parts := [mat.get_class(), mat.resource_name]
	for property in mat.get_property_list():
		if not (property.usage & PROPERTY_USAGE_STORAGE) or property.name in ["resource_path", "resource_name", "script", "resource_local_to_scene", "resource_scene_unique_id"]: continue
		var value = mat.get(property.name)
		if value is Resource:
			value = value.resource_path if value.resource_path and not "::" in value.resource_path else value.get_class() + ":" + str(_resource_hash(value))
		parts.append("%s=%s" % [property.name, var_to_str(value)])
	return str(hash("|".join(parts)))

func _resource_hash(res: Resource) -> int:
	if res is Texture2D:
		var image: Image = res.get_image()
		return hash(image.get_data()) if image else 0
	if res is Shader: return hash(res.code)
	return hash(var_to_str(res))
