extends SceneTree
## Check full-detail positions after Godot splits materials into surfaces.

func _initialize() -> void:
	var checked := 0
	for filename in DirAccess.get_files_at("res://characters"):
		if not filename.ends_with(".obj"):
			continue
		var mesh := load("res://characters/" + filename) as Mesh
		# get_faces() snaps some positions to a grid. Use the actual render buffers.
		var faces := PackedVector3Array()
		for surface in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(surface)
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			if arrays[Mesh.ARRAY_INDEX] == null:
				faces.append_array(vertices)
			else:
				for index in arrays[Mesh.ARRAY_INDEX]:
					faces.append(vertices[index])
		assert(not faces.is_empty(), filename)
		var edges := {}
		for i in range(0, faces.size(), 3):
			var normal := (faces[i+1] - faces[i]).cross(faces[i+2] - faces[i])
			assert(normal.length_squared() > 0.0, filename + " has a collapsed triangle")
			for j in 3:
				var a := faces[i + j]
				var b := faces[i + (j + 1) % 3]
				assert(a != b and not edges.has([a, b]), filename + " has a collapsed or repeated edge")
				edges[[a, b]] = true
		for edge: Array in edges:
			assert(edges.has([edge[1], edge[0]]), filename + " has an open seam at " + str(edge))
		checked += 1
	assert(checked > 0)
	print("Verified paired edges across %d imported character meshes." % checked)
	quit()
