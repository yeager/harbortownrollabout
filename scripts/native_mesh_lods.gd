extends RefCounted

static func decode(mesh: ArrayMesh, surface: int, limit := 0) -> Dictionary:
	var data: Dictionary = RenderingServer.mesh_get_surface(mesh.get_rid(), surface)
	if not data.has("vertex_count"):
		return {}
	var width := 2 if int(data.vertex_count) <= 65536 else 4
	var result := {}
	for lod: Dictionary in data.get("lods", []):
		if limit > 0 and result.size() >= limit:
			break
		var bytes: PackedByteArray = lod.index_data
		assert(bytes.size() % width == 0)
		var indices := PackedInt32Array()
		indices.resize(bytes.size() / width)
		for i in indices.size():
			indices[i] = bytes.decode_u16(i * width) if width == 2 else bytes.decode_u32(i * width)
			assert(indices[i] >= 0 and indices[i] < int(data.vertex_count))
		result[float(lod.edge_length)] = indices
	return result
