extends SceneTree

func _initialize() -> void:
	var model := preload("res://environment/rescue_hovercraft_model.gd").new()
	var path := model._skirt_path()
	var yard := preload("res://environment/work_vehicle_yard.gd").new()
	yard.city = preload("res://tools/site_model_views.gd").Studio.new()
	var vehicle := Node3D.new()
	var machine: Node3D = model.build(vehicle, yard).machine
	var hull := machine.get_node("Composite hull") as MeshInstance3D
	var skirt_node := machine.get_node("Inflatable skirt") as MeshInstance3D
	var skirt := skirt_node.mesh
	var shell := hull.mesh.generate_triangle_mesh()
	var lip := {}
	var edges := {}
	var faces := skirt.get_faces()
	for face in range(0, faces.size(), 3):
		var a := faces[face]
		var b := faces[face+1]
		var c := faces[face+2]
		assert((b-a).cross(c-a).length_squared() > 1e-12)
		for j in 3:
			var start := faces[face+j]
			var end := faces[face+(j+1)%3]
			if is_equal_approx(start.y, skirt.get_aabb().end.y):
				lip[start] = true
			var edge := [start, end]
			assert(not edges.has(edge))
			edges[edge] = true
	for edge in edges:
		assert(edges.has([edge[1], edge[0]]))
	assert(lip.size() == path.size()*2)
	for point: Vector3 in lip:
		var local := hull.transform.affine_inverse() * (skirt_node.transform * point)
		for direction: Vector3 in [Vector3.UP, Vector3.DOWN]:
			assert(not shell.intersect_segment(local + direction, local).is_empty())
	print("Closed skirt with ", faces.size()/3, " triangles and ", lip.size(), " lip points inside hull.")
	vehicle.free()
	yard.city.free()
	yard.free()
	quit()
