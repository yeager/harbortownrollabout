extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var pet := preload("res://characters/komodo.gd").new()
	root.add_child(pet)
	var tail := pet.get_node("TaperedTail") as MeshInstance3D
	var arrays := tail.mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var lowest := INF
	var edges := {}
	for point in points:
		lowest = minf(lowest, point.y + tail.position.y)
		assert(pet.BODY_BOUNDS.has_point(tail.transform * point))
	assert(lowest > 0.0 and lowest < .01)
	assert(indices.size() <= 768 * 3)
	for i in range(0, indices.size(), 3):
		var a := uv[indices[i]]
		var b := uv[indices[i+1]]
		var c := uv[indices[i+2]]
		assert(absf((b - a).cross(c - a)) > 1e-8)
		for j in 3:
			# Weld the duplicated UV seam before checking both edge directions.
			var start := points[indices[i+j]].snappedf(.000001)
			var end := points[indices[i+(j+1)%3]].snappedf(.000001)
			var edge := [start, end]
			assert(start != end and not edges.has(edge))
			edges[edge] = true
	for edge in edges:
		assert(edges.has([edge[1], edge[0]]))
	print("Closed tail, ", indices.size()/3, " triangles, minimum clearance ", lowest, " m")
	pet.free()
	quit()
