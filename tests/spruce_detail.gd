extends SceneTree

func _initialize() -> void:
	var scene := preload("res://environment/gran.glb").instantiate()
	var tree := scene.find_child("Oregelbundna grengrenar", true, false) as MeshInstance3D
	var surfaces: Array = tree.mesh.get("_surfaces")
	for i in 2:
		var levels: Array = surfaces[i].lods
		assert(levels.size() >= 4 and is_equal_approx(levels[0], .026) and levels[2] > levels[0])
		var arrays := tree.mesh.surface_get_arrays(i)
		var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		var original: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var compact: PackedByteArray = levels[1]
		var simplified := compact.to_int32_array() if uv.size() >= 65536 else PackedInt32Array()
		if uv.size() < 65536:
			for offset in range(0, compact.size(), 2):
				simplified.append(compact.decode_u16(offset))
		assert(simplified.size() == [43544, 9352][i] * 3)
		assert(_outline(original, uv) == _outline(simplified, uv))
	scene.free()
	print("Spruce detail retains shoot outlines and winding on both surfaces.")
	quit()

func _outline(indices: PackedInt32Array, uv: PackedVector2Array) -> Dictionary:
	# The export splits vertices at face normals. Compare directed boundary edges
	# in atlas space so shared edges between two triangles cancel.
	var boundary := {}
	for j in range(0, indices.size(), 3):
		var a := uv[indices[j]]
		var b := uv[indices[j + 1]]
		var c := uv[indices[j + 2]]
		assert((b - a).cross(c - a) < 0.0)
		assert((a * 51).floor() == (b * 51).floor() and (a * 51).floor() == (c * 51).floor())
		for k in 3:
			var start := uv[indices[j + k]]
			var end := uv[indices[j + (k + 1) % 3]]
			if not boundary.erase(Vector4(end.x, end.y, start.x, start.y)):
				var edge := Vector4(start.x, start.y, end.x, end.y)
				assert(not boundary.has(edge))
				boundary[edge] = true
	return boundary
