extends SceneTree

func _initialize() -> void:
	for scene: PackedScene in [preload("res://vehicles/polisbil.glb"), preload("res://vehicles/taxi.glb")]:
		verify(scene.instantiate(), scene.resource_path.ends_with("/polisbil.glb"))
	print("Patrol and taxi glazing have distinct sorting centres and intact shadow surfaces.")
	quit()

func verify(model: Node, patrol: bool) -> void:
	var cabin := model.find_child("Roof and cabin", true, false) as MeshInstance3D
	var rear := cabin.get_node("Rear privacy glazing") as MeshInstance3D
	assert(rear.transform == Transform3D.IDENTITY)
	assert(cabin.sorting_use_aabb_center and rear.sorting_use_aabb_center)
	assert(cabin.get_aabb().get_center().z > rear.get_aabb().get_center().z + .5)
	for part: MeshInstance3D in [cabin, rear]:
		var expected := [1410, 96] if part == cabin else [144]
		var mesh := part.mesh as ArrayMesh
		assert(mesh.get_surface_count() == expected.size())
		assert(mesh.shadow_mesh.get_surface_count() == expected.size())
		for i in expected.size():
			assert(mesh.surface_get_array_index_len(i) == expected[i])
			assert(mesh.shadow_mesh.surface_get_array_index_len(i) == expected[i])
		var glass := part.get_active_material(expected.size() - 1) as StandardMaterial3D
		assert(glass.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS)
		assert(is_equal_approx(glass.albedo_color.a, .39 if part == cabin else .85))
		if part == rear and patrol:
			assert(glass.metallic == 0.0 and is_equal_approx(glass.roughness, .18))
			assert(is_equal_approx(glass.metallic_specular, .27))
		else:
			assert(is_equal_approx(glass.metallic, .43) and is_equal_approx(glass.roughness, .13))
	if patrol:
		_check_badge(model)
		var wheels := model.find_children("Five double spokes*", "MeshInstance3D", true, false)
		assert(wheels.size() == 4)
		for wheel: MeshInstance3D in wheels:
			var satin := wheel.get_active_material(0) as StandardMaterial3D
			var edge := wheel.get_active_material(1) as StandardMaterial3D
			assert(satin.albedo_color.is_equal_approx(Color("#99a1aa")))
			assert(satin.albedo_color.v < edge.albedo_color.v and satin.roughness > edge.roughness)
		var patches := model.find_children("Blågul reflex*", "MeshInstance3D", true, false)
		assert(patches.size() == 32)
		for patch: MeshInstance3D in patches:
			assert(patch.visible and patch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	model.free()

# Sample the entire lettering plane, including spaces used by other locales.
func _check_badge(model: Node) -> void:
	var badge := model.find_child("Bakluckans märkning", true, false) as MeshInstance3D
	var panel := model.find_child("Split tailgate", true, false) as MeshInstance3D
	var triangles := panel.transform * preload("res://tests/support/render_geometry.gd").triangles(panel.mesh)
	var box := badge.get_aabb()
	var centre := badge.transform * box.get_center()
	assert(absf(centre.x) < .001 and badge.basis.y.normalized().z < -.95)
	var low := INF
	var high := 0.0
	for x in 9:
		for z in 7:
			var point := badge.transform * (box.position + box.size * Vector3(x / 8.0, 0, z / 6.0))
			var depth := INF
			for i in range(0, triangles.size(), 3):
				var hit = Geometry3D.ray_intersects_triangle(point, Vector3.BACK, triangles[i], triangles[i+1], triangles[i+2])
				if hit != null:
					depth = minf(depth, hit.z - point.z)
			low = minf(low, depth)
			high = maxf(high, depth)
	print("Rear badge clearance in mm ", low * 1000, " to ", high * 1000)
	assert(low > .0005 and high < .01)
