extends SceneTree

func _initialize() -> void:
	check.call_deferred()


func check() -> void:
	var game = load("res://main.tscn").instantiate()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(game)
	current_scene = game
	game._on_vehicle_selected(game.TIPPER)
	await game._start_game()
	var wipers = game.tipper_wipers
	var pane := game.vehicle_model.find_child("Wide windscreen", true, false) as MeshInstance3D
	var glass := TriangleMesh.new()
	glass.create_from_faces(pane.transform * pane.mesh.get_faces())
	var parked: Array[Transform3D] = []
	for link in wipers.links:
		parked.append(link.transform)
	if parked.size() != 14:
		printerr("Missing tipper wiper parts")
		quit(1)
		return
	game.weather.intensity = Vector2.RIGHT
	for i in 129:
		game._advance_wipers(0.0 if i == 0 else PI / (128 * 5.4))
		for link: MeshInstance3D in wipers.links:
			var blade := link.name.begins_with("Tipper wiper blade")
			var nearest := INF
			var faces := link.mesh.get_faces()
			for j in range(0, faces.size(), 3):
				var center := (faces[j] + faces[j + 1] + faces[j + 2]) / 3.
				for sample: Vector3 in [faces[j], faces[j + 1], faces[j + 2], center]:
					var point := link.transform * sample
					var hit := glass.intersect_ray(point + Vector3.BACK, Vector3.FORWARD)
					if not hit.is_empty():
						nearest = minf(nearest, point.z - hit.position.z)
					elif blade:
						printerr("Blade outside pane at ", i)
						quit(1)
						return
			if nearest < 0. or (blade and nearest > .005):
				printerr(link.name, " clearance ", nearest, " at ", i)
				quit(1)
				return
	for i in parked.size():
		if wipers.links[i].transform.is_equal_approx(parked[i]):
			printerr("Wiper failed to sweep")
			quit(1)
			return
	game.weather.intensity = Vector2.ZERO
	game._advance_wipers(2.)
	for i in parked.size():
		if not wipers.links[i].transform.is_equal_approx(parked[i]):
			printerr("Wiper failed to park")
			quit(1)
			return
	print("Checked both tipper wipers through 129 poses and dry parking.")
	game._finish_quit(false)
