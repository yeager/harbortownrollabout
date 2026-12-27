extends SceneTree
## Every registered static core must occlude conservatively inside its real shell.
func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	assert(game.building_occluder_cores.size() == 15, "Seven original cores and eight opaque building sections")
	var renamed := 0
	for core: MeshInstance3D in game.building_occluder_cores:
		if String(core.name) not in ["Townhouse", "Tower core", "Station shell", "School building", "Shop back wall", "Paint booth side wall"]: renamed += 1
	assert(renamed == 9, "Exercise generated sibling names rather than only the first matching node")
	var count: int = game._add_building_occluders()
	var instances: Array[Node] = game.find_children("Building occluder*", "OccluderInstance3D", true, false)
	var signs := 4 if "--station-sign-occluders" in OS.get_cmdline_user_args() else 0
	assert(game.station_sign_cores.size() == signs)
	assert(count == 30 + signs and instances.size() == count)
	for sign_mesh: MeshInstance3D in game.station_sign_cores:
		var shape := sign_mesh.get_node("Building occluder").occluder as BoxOccluder3D
		assert(shape.size.is_equal_approx(Vector3(5.15, .83, .07)))
		assert(sign_mesh.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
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
	print("Building occlusion: ", count, " occluders fit inside the actual convex mesh faces")
	var homes := 0
	for home in game.get_children():
		if home.get_script() == preload("res://environment/stockholm_apartment.gd"):
			homes += 1
	assert(homes == 11, "Actual city Stockholm coverage changed")
	assert(game._add_stockholm_occluders() == homes)
	assert(game._add_stockholm_occluders() == 0, "Registration must be idempotent")
	var stockholm: Array[Node] = game.find_children("Stockholm core occluder", "OccluderInstance3D", true, false)
	assert(stockholm.size() == homes)
	for item: OccluderInstance3D in stockholm:
		var home = item.get_parent()
		var bounds: AABB = home.opaque_core_bounds.grow(-.18)
		assert(item.position.is_equal_approx(bounds.get_center()))
		assert(item.occluder.size.is_equal_approx(bounds.size))
	print("Stockholm candidate: all 11 actual city houses covered, idempotent, conservative bounds")
	game._finish_quit(false)
