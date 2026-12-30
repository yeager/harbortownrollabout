extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func sole(vertices: PackedVector3Array, pose: Transform3D) -> float:
	var lowest := INF
	for vertex in vertices:
		lowest = minf(lowest, (pose * vertex).y)
	return lowest

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	var original := preload("res://characters/Trainer.obj").get_faces()
	var revised := preload("res://characters/PassengerTrainer.obj").get_faces()
	var owner: Node3D = game.shoe_owner
	var clue := game.lost_shoe.get_child(0) as MeshInstance3D
	assert(clue.mesh == preload("res://characters/PassengerTrainer.obj"))
	assert(clue.material_override == preload("res://characters/red_trainer.tres"))
	assert(absf(sole(revised, clue.transform)) < .0001)
	assert(game.socked_foot.visible and not game.returned_trainer.visible)
	var sock: MeshInstance3D = game.socked_foot
	assert(absf(sole(sock.mesh.get_faces(), sock.transform) + game.Gait.SOLE_HEIGHT) < .0001)
	for leg: Node3D in owner.get_meta("legs"):
		var worn := leg.get_child(1).get_child(0) as MeshInstance3D
		assert(worn.mesh == clue.mesh and worn.material_override == clue.material_override)
		assert(absf(sole(revised, worn.transform) + game.Gait.SOLE_HEIGHT) < .0002)
	var walkers := 0
	for person in game.get_children():
		if not person.has_meta("legs"):
			continue
		var feet := 0
		for leg: Node3D in person.get_meta("legs"):
			var shoe := leg.get_child(1) as MeshInstance3D
			if shoe and shoe.mesh == clue.mesh:
				assert(shoe.material_override == game.STREET_TRAINER)
				feet += 1
		assert(feet != 1)
		if feet == 2:
			walkers += 1
	assert(walkers == 17)
	var maximum := 0.0
	var minimum := INF
	for label in ["Child", "JoggingNeighbour"]:
		var actor := game.get_node(label) as Node3D
		for frame in 180:
			var pace := 1.4 if frame < 90 else 3.6
			game._animate_steps(actor, pace/60.0, 1.0/60)
			for leg: Node3D in actor.get_meta("legs"):
				var foot := leg.get_child(1) as MeshInstance3D
				assert(foot.material_override == preload("res://characters/passenger_trainer.tres"))
				var pose := leg.transform * foot.transform
				var floor_y := sole(revised, pose)
				minimum = minf(minimum, floor_y)
				maximum = maxf(maximum, absf(floor_y - sole(original, pose)))
	assert(maximum < .0005 and minimum > -.002)
	print("Verified 17 street pairs, quest footwear and 720 foot positions. Maximum change in sole height ", maximum)
	game._finish_quit(false)
