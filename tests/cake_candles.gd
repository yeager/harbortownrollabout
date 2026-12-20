extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	var candles := game.cake_box.find_child("Birthday cake candles", true, false) as MeshInstance3D
	assert(candles != null)
	var mesh_bounds := candles.get_aabb()
	var lowest := INF
	var highest := -INF
	for corner in 8:
		var local_point: Vector3 = game.cake_box.to_local(candles.to_global(mesh_bounds.get_endpoint(corner)))
		lowest = minf(lowest, local_point.y)
		highest = maxf(highest, local_point.y)
	assert(lowest >= .145 and highest < game.cake_lid.position.y - .015)
	game._change_seat()
	game.walker.position = game.cake_box.position
	game._update_birthday_delivery(.016)
	game.walker.position = game.birthday_host.position
	game._update_birthday_delivery(.016)
	var gait = game.birthday_host.get_meta("gait")
	var hand: Node3D = gait.palms[1]
	var meshes := hand.find_children("*", "MeshInstance3D", true, false)
	if hand is MeshInstance3D:
		meshes.push_front(hand)
	for angle in [0.0, .28, .56, .84, 1.12, 1.40, 1.68, 1.95]:
		game.cake_lid.rotation.x = angle
		gait.reach_with_hand(1, game.cake_lid.to_global(Vector3(.17, .08, -.45)))
		for node in meshes:
			var mesh: Mesh = node.mesh
			if mesh == null:
				continue
			for surface in mesh.get_surface_count():
				var vertices: PackedVector3Array = mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
				for vertex in vertices:
					var v: Vector3 = game.cake_lid.to_local(node.to_global(vertex))
					assert(not (absf(v.x) <= .24 and v.y >= 0.0 and v.y <= .018 and v.z >= -.475 and v.z <= .005))
					assert(not (absf(v.x) <= .236 and v.y >= -.0245 and v.y <= .0045 and absf(v.z + .475) <= .004))
					assert(not (absf(v.x) <= .055 and v.y >= -.017 and v.y <= .001 and v.z >= -.4945 and v.z <= -.4675))
	print("PASS: five candles clear the closed lid and host hand clears eight opening angles")
	game._finish_quit(false)
