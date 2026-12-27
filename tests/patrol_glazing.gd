extends SceneTree

func _initialize() -> void:
	for scene: PackedScene in [preload("res://vehicles/polisbil.glb"), preload("res://vehicles/taxi.glb")]:
		verify(scene.instantiate())
	print("Patrol and taxi glazing have distinct sorting centres and intact shadow surfaces.")
	quit()

func verify(model: Node) -> void:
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
	model.free()
