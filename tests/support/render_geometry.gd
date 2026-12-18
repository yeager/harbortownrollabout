extends RefCounted

# get_faces() snaps collision vertices to 0.1 mm. Compare render data directly.
static func triangles(mesh: Mesh) -> PackedVector3Array:
	assert(mesh.get_surface_count() == 1)
	return surface_triangles(mesh, 0)

static func surface_triangles(mesh: Mesh, surface: int) -> PackedVector3Array:
	var arrays := mesh.surface_get_arrays(surface)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	if arrays[Mesh.ARRAY_INDEX] == null:
		return vertices
	var points := PackedVector3Array()
	for index in arrays[Mesh.ARRAY_INDEX]:
		points.append(vertices[index])
	return points

# A joined surface must use one complete imported index stream per part
# at every distance. Never allow a small part to vanish or cross a seam.
static func preserves_levels(mesh: ArrayMesh, surface: int, parts: Array) -> bool:
	const Native = preload("res://scripts/native_mesh_lods.gd")
	var levels := Native.decode(mesh, surface)
	if levels.is_empty():
		return false
	var offset := 0
	var cursors := {}
	for part: MeshInstance3D in parts:
		var choices := Native.decode(part.mesh, 0).values()
		choices.append(part.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX])
		var end: int = offset + part.mesh.surface_get_array_len(0)
		for level in levels:
			var stream: PackedInt32Array = levels[level]
			var start: int = cursors.get(level, 0)
			var pos := start
			while pos < stream.size() and stream[pos] < end:
				pos += 1
			var local := stream.slice(start, pos)
			for i in local.size():
				local[i] -= offset
			if local.is_empty() or local not in choices:
				return false
			cursors[level] = pos
		offset = end
	for level in levels:
		if cursors.get(level, 0) != levels[level].size():
			return false
	return true
