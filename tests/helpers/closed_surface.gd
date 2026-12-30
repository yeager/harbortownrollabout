extends RefCounted

static func check(mesh: Mesh, surface: int, unique_edges := false) -> void:
	# Use only the selected surface. Adjacent surfaces may have open edges.
	var arrays := mesh.surface_get_arrays(surface)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var edges := {}
	for i in range(0, indices.size(), 3):
		for j in 3:
			var edge := [points[indices[i+j]], points[indices[i+(j+1)%3]]]
			if unique_edges:
				assert(not edges.has(edge))
			# Some tread blocks share a quantized edge after import. Count both directions.
			edges[edge] = edges.get(edge, 0) + 1
	assert(not edges.is_empty())
	for edge in edges:
		assert(edges[edge] == edges.get([edge[1], edge[0]], 0))
