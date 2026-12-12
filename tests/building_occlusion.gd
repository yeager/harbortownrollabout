extends SceneTree
## Every registered static core must occlude conservatively inside its real shell.
func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	assert(game.building_occluder_cores.size() == 7, "All five townhouses and both tower cores must be registered")
	var renamed := 0
	for core: MeshInstance3D in game.building_occluder_cores:
		if String(core.name) not in ["Townhouse", "Tower core"]: renamed += 1
	assert(renamed == 5, "Exercise generated sibling names rather than only the first matching node")
	var count: int = game._add_building_occluders()
	var instances: Array[Node] = game.find_children("Building occluder*", "OccluderInstance3D", true, false)
	assert(count == 22 and instances.size() == count)
	for core: MeshInstance3D in game.building_occluder_cores:
		assert(core.find_children("*", "OccluderInstance3D", false, false).size() == 1)
	for item: OccluderInstance3D in instances:
		var core: MeshInstance3D = item.get_parent()
		var shape := item.occluder as BoxOccluder3D
		assert(shape != null and shape.size.x > 0 and shape.size.y > 0 and shape.size.z > 0)
		var faces := core.mesh.get_faces()
		assert(not faces.is_empty())
		for face in range(0, faces.size(), 3):
			var normal := (faces[face + 1] - faces[face]).cross(faces[face + 2] - faces[face]).normalized()
			if normal.length_squared() < .5: continue
			if normal.dot(item.position - faces[face]) > 0: normal = -normal
			for corner in 8:
				var at := item.position + shape.size * Vector3(1 if corner & 1 else -1, 1 if corner & 2 else -1, 1 if corner & 4 else -1) * .5
				assert(normal.dot(at - faces[face]) <= .0001, "Occluder protrudes through the visible shell: %s" % core.name)
	print("Building occlusion: all seven procedural cores and 15 imported shells covered; all 22 occluders fit inside the actual convex mesh faces")
	game._finish_quit(false)
