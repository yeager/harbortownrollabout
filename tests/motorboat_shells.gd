extends SceneTree
## Audit the imported base surfaces before experimenting with one-sided materials.
## Match by position across split UV and normal seams, not by vertex index.

func _initialize() -> void:
	var model := preload("res://vehicles/motorboat.glb").instantiate()
	var cover := model.find_child("Outboard cowling", true, false) as MeshInstance3D
	var shell := cover.mesh.surface_get_arrays(0)
	var positions: PackedVector3Array = shell[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = shell[Mesh.ARRAY_NORMAL]
	var by_position: Dictionary[Vector3, Vector3] = {}
	for i in positions.size():
		var point := positions[i]
		if by_position.has(point):
			assert(by_position[point].dot(normals[i]) > .999, "Hard normal seam across the cowling UV islands")
		by_position[point] = normals[i]
	assert(positions.size() < 400)
	# Measure the shoulder in front and side projections, including the flat crown.
	for axis in [Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		var extent: Dictionary[float, float] = {}
		for point: Vector3 in by_position:
			if point.y > .71:
				extent[point.y] = maxf(extent.get(point.y, -INF), point.dot(axis))
		var heights := extent.keys()
		heights.sort()
		assert(heights.size() > 2)
		var slope := 0.0
		for i in range(1, heights.size()):
			var low: float = heights[i - 1]
			var high: float = heights[i]
			var angle := atan2(extent[low] - extent[high], high - low)
			assert(absf(angle - slope) < deg_to_rad(23.0))
			slope = angle
		assert(absf(PI / 2 - slope) < deg_to_rad(23.0))
	print("Cowling vertices ", positions.size(), " at ", by_position.size(), " positions")
	var closed := 0
	var open := 0
	var failed := false
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for surface in part.mesh.get_surface_count():
			var data := part.mesh.surface_get_arrays(surface)
			var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
			var indices: PackedInt32Array = data[Mesh.ARRAY_INDEX]
			var edges := {}
			var volume := 0.0
			for i in range(0, indices.size(), 3):
				var a := points[indices[i]]
				var b := points[indices[i + 1]]
				var c := points[indices[i + 2]]
				# Godot uses clockwise winding. Only the sign of six times the volume matters.
				volume += (a - points[0]).dot((c - points[0]).cross(b - points[0]))
				for edge in [[a,b], [b,c], [c,a]]:
					var reverse := [edge[1], edge[0]]
					if edges.has(reverse):
						edges[reverse] -= 1
						if edges[reverse] == 0:
							edges.erase(reverse)
					else:
						edges[edge] = edges.get(edge, 0) + 1
			if part.name == "Open V hull":
				open += 1
				if edges.is_empty() or part.get_active_material(surface).cull_mode != BaseMaterial3D.CULL_DISABLED:
					printerr("Review the open hull surface ", surface)
					failed = true
			elif not edges.is_empty() or volume <= 0.0:
				printerr("Check boundary or winding on ", part.name, " surface ", surface)
				failed = true
			else:
				closed += 1
	model.free()
	print("Motorboat surfaces with paired edges and positive volume ", closed, ", open hull surfaces ", open)
	quit(1 if failed or open == 0 or closed == 0 else 0)
