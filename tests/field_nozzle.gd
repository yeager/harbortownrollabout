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
			count += 1
	assert(count == 16 and count == fountain.jets.size())
	print("All 16 emitters align with the shared two-surface outlet within 1 mm.")
	quit()
