extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func fresh() -> Node3D:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	return game

func run() -> void:
	var game := fresh()
	await game._start_game()
	var rail: Array[AABB] = game.tram.rail_bounds()
	var entry: Dictionary = game.wheelchair_entry
	for frame in 400:
		game._update_pedestrians(.05,rail)
		if entry.direction < 0 and entry.actor.rotation.y < -PI:
			break
	var expected: Array = entry.chair.checkpoint(entry)
	print("Before ", expected)
	game._save_checkpoint()
	var saved: Dictionary = game.road_checkpoint.duplicate(true)
	var ok: bool = entry.direction < 0 and entry.actor.rotation.y < -PI and game._valid_checkpoint(saved)
	for bad in [null, [], [1.0], "invalid"]:
		saved.wheelchair = bad
		if game._valid_checkpoint(saved):
			ok = false
	for i in expected.size():
		saved.wheelchair = expected.duplicate()
		saved.wheelchair[i] = NAN
		if game._valid_checkpoint(saved):
			ok = false
	saved.erase("wheelchair")
	if not game._valid_checkpoint(saved):
		ok = false
	game._update_pedestrians(.05,rail)
	var next: Array = entry.chair.checkpoint(entry)
	game.queue_free()
	await process_frame
	game = fresh()
	game._resume_road_checkpoint()
	entry = game.wheelchair_entry
	for state in [expected, next]:
		var actual: Array = entry.chair.checkpoint(entry)
		print("After ", actual)
		for i in state.size():
			if absf(state[i] - actual[i]) > .0001:
				ok = false
		game._update_pedestrians(.05,game.tram.rail_bounds())
	game._finish_quit(false, 0 if ok else 1)
