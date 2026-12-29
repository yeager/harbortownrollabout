extends SceneTree

func _initialize() -> void:
	var model := preload("res://environment/rescue_hovercraft_model.gd").new()
	var path := model._skirt_path()
	var yard := preload("res://environment/work_vehicle_yard.gd").new()
	yard.city = preload("res://tools/site_model_views.gd").Studio.new()
	var vehicle := Node3D.new()
	var rig := model.build(vehicle, yard)
	var machine: Node3D = rig.machine
	var guard := machine.get_node("Fixed fan guard") as MeshInstance3D
	var bounds := guard.transform * guard.get_aabb()
	assert(guard.mesh == model._fan_guard())
	assert(guard.mesh.get_surface_count() == 1 and guard.mesh.get_faces().size() <= 4096 * 3)
	var duct := machine.get_node("Fan shroud") as MeshInstance3D
	var aft := (duct.transform * duct.get_aabb()).end.z
	assert(bounds.position.z <= aft and bounds.end.z > aft)
	var rotor := machine.get_node("Thrust fan") as Node3D
	var blade_end := -INF
	# Rotation about local Z leaves every blade and hub vertex at its original depth.
	for part: MeshInstance3D in rotor.find_children("*", "MeshInstance3D", true, false):
		blade_end = maxf(blade_end, (rotor.transform * part.transform * part.get_aabb()).end.z)
	var rudder_start := INF
	var rudders: Array = rig.rudders
	assert(rudders.size() == 2)
	for rudder: Node3D in rudders:
		for step in range(-50, 51):
			rudder.rotation.y = step * .01
			for part: MeshInstance3D in rudder.find_children("*", "MeshInstance3D", true, false):
				for point in part.mesh.get_faces():
					rudder_start = minf(rudder_start, (rudder.transform * part.transform * point).z)
	print("Fan guard gaps in metres ", bounds.position.z - blade_end, " / ", rudder_start - bounds.end.z)
	assert(is_finite(blade_end) and blade_end < bounds.position.z)
	assert(is_finite(rudder_start) and rudder_start > bounds.end.z)
	var hull := machine.get_node("Composite hull") as MeshInstance3D
	var skirt_node := machine.get_node("Inflatable skirt") as MeshInstance3D
	assert(rig.steering.basis.z.y > .7 and rig.steering.basis.z.z > .6)
	for part in [hull, duct, skirt_node]:
		var finish := part.material_override as StandardMaterial3D
		assert(finish.normal_enabled and finish.normal_texture and finish.roughness_texture)
	var skirt := skirt_node.mesh
	var arrays := skirt.surface_get_arrays(0)
	assert(arrays[Mesh.ARRAY_TEX_UV].size() == arrays[Mesh.ARRAY_VERTEX].size())
	assert(arrays[Mesh.ARRAY_TANGENT].size() == arrays[Mesh.ARRAY_VERTEX].size()*4)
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
