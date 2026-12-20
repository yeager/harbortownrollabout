extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var fountain := preload("res://environment/field_fountain.gd").new()
	root.add_child(fountain)
	var count := 0
	var shared: Mesh
	for child in fountain.get_children():
		if child is MeshInstance3D and child.mesh is ArrayMesh:
			var bounds: AABB = child.get_aabb()
			assert(absf(bounds.position.y) < .001)
			assert(absf(bounds.size.x - .918) < .001)
			assert(child.mesh.get_surface_count() == 2)
			if not shared:
				shared = child.mesh
			assert(shared == child.mesh)
			var tip := bounds.get_center() + Vector3.UP * bounds.size.y * .5
			assert(child.to_global(tip).distance_to(fountain.jets[count].global_position) < .001)
			var cover := fountain.covers.get_child(count) as MeshInstance3D
			assert(cover.mesh == fountain.covers.get_child(0).mesh)
			var hood: AABB = cover.get_aabb()
			assert(absf(hood.size.x - .47) < .001)
			assert(cover.global_position.distance_to(child.to_global(Vector3.UP * .398)) < .001)
			count += 1
	assert(count == 16 and count == fountain.jets.size())
	print("All 16 emitters align with the shared two-surface outlet within 1 mm.")
	var lid: Mesh = fountain.covers.get_child(0).mesh
	var finish := lid.surface_get_material(0) as StandardMaterial3D
	assert(finish.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
	assert(finish.albedo_color.v > .8 and finish.albedo_color.s < .1)
	assert(finish.emission_enabled and finish.emission.v > .3)
	var stone: PackedVector3Array = shared.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var rim := 0
	for vertex: Vector3 in lid.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if absf(vertex.y) < .001:
			var seat := vertex + Vector3.UP * .398
			assert(Array(stone).any(func(point: Vector3): return point.distance_to(seat) < .001))
			rim += 1
	assert(rim >= 40)
	print("Winter hood rim matches the basalt shoulder within 1 mm at ", rim, " vertices.")
	quit()
