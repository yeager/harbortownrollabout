extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var ferry: Node3D = load("res://vehicles/lotten.glb").instantiate()
	root.add_child(ferry)
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var material: Material
	var count := 0
	for node in ferry.find_children("*", "MeshInstance3D", true, false):
		var part := node as MeshInstance3D
		if part.mesh == null or part.mesh.get_surface_count() != 1:
			continue
		var mat := part.get_active_material(0)
		if mat == null or mat.resource_name != "Galvanised fittings":
			continue
		assert(part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
		if material == null:
			material = mat
		assert(material == mat)
		var source: Array = part.mesh.surface_get_arrays(0)
		var xf: Transform3D = ferry.global_transform.affine_inverse() * part.global_transform
		var normal_basis: Basis = xf.basis.inverse().transposed()
		var offset := vertices.size()
		for k in source[Mesh.ARRAY_VERTEX].size():
			vertices.append(xf * source[Mesh.ARRAY_VERTEX][k])
			normals.append((normal_basis * source[Mesh.ARRAY_NORMAL][k]).normalized())
			uvs.append(source[Mesh.ARRAY_TEX_UV][k] if source[Mesh.ARRAY_TEX_UV] != null else Vector2.ZERO)
		for index in source[Mesh.ARRAY_INDEX]:
			indices.append(index + offset)
		count += 1
	assert(count == 296)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	# The separate parts get levels of detail from the scene importer. Keep them after merging.
	var importer := ImporterMesh.new()
	importer.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, material)
	importer.generate_lods(60.0, 25.0, [])
	assert(importer.get_surface_lod_count(0) > 0)
	var merged := importer.get_mesh()
	assert(ResourceSaver.save(merged, "res://vehicles/lotten_galvanised_batch.res") == OK)
	print("LOTTEN_BATCH_BUILD parts=", count, " vertices=", vertices.size(), " triangles=", indices.size() / 3)
	for level in importer.get_surface_lod_count(0):
		print("LOD ", level, " triangles=", importer.get_surface_lod_indices(0, level).size() / 3, " error=%.4f m" % importer.get_surface_lod_size(0, level))
	quit()
