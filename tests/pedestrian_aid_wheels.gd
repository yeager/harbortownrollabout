extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	var aids: Array[Dictionary] = []
	for item: Dictionary in game.walker_data:
		if item.get("pushing", false):
			aids.append(item)
	if aids.size() != 2 or not check_wheels(game, aids):
		quit(1)
		return
	print("The stroller and rollator each rolled on all four wheels in both directions.")
	game.queue_free()
	await process_frame
	quit()

func check_wheels(game: Node3D, aids: Array[Dictionary]) -> bool:
	var directions := [{}, {}]
	for item in aids:
		if item.wheels.size() != 4:
			printerr(item.actor.name, " needs four wheel pivots")
			return false
		for pivot: Node3D in item.wheels:
			if pivot.find_children("Wheel dish *spoke*", "MeshInstance3D", false, false).size() != 5:
				printerr(item.actor.name, " needs five spokes attached to each wheel pivot")
				return false
		var x: float = item.actor.position.x
		item.stretch = Vector2(x - .5, x + .5)
	for step in 90:
		var positions: Array[float] = []
		var poses: Array = []
		for item in aids:
			positions.append(item.actor.position.x)
			poses.append(item.wheels.map(func(wheel: Node3D): return wheel.basis))
		game._update_pedestrians(.1)
		for index in aids.size():
			var item := aids[index]
			var travel: float = item.actor.position.x - positions[index]
			if absf(travel) > .005:
				directions[index][signf(travel)] = true
			for i in item.wheels.size():
				var wheel: Node3D = item.wheels[i]
				var angle := -absf(travel) / float(wheel.get_meta("radius"))
				if not wheel.basis.is_equal_approx(poses[index][i] * Basis(Vector3.RIGHT, angle)):
					printerr(item.actor.name, " wheel ", i, " did not follow walking distance")
					return false
	for index in aids.size():
		if directions[index].size() != 2:
			printerr(aids[index].actor.name, " did not walk both ways")
			return false
	return true
