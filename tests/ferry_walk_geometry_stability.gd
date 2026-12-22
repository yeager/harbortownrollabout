extends SceneTree

func _initialize() -> void:
	call_deferred("probe")

func probe() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	var redundant_changes := 0
	var redundant_queries := 0
	game._change_seat()
	for landing in [0,1]:
		game.ferry_passenger = false
		game.ferry_walk.reset(game)
		game.wave_time = landing*29.0+1
		game.ferry_delay = 0
		game._update_moorings(.5)
		if not game.ferry_walk.begin(game,Vector3(0,.68,game.ferry_access.SIGNS[landing]*5.2)):
			printerr("FERRY_GEOMETRY_STABILITY_FAIL fixture could not board")
			game._finish_quit(false,1)
			return
		game.ferry_passenger = true
		var changes := 0
		var queries := 0
		var relative: Array[Transform3D] = []
		for item in game.ferry_walk.moving: relative.append(item.transform)
		for frame in 1500:
			var before: int = game.ferry_walk.query_count
			game.wave_time += 1.0/60
			game.ferry_delay += 1.0/60
			game._update_moorings(0)
			queries += game.ferry_walk.query_count-before
			for index in relative.size():
				var pose: Transform3D = game.ferry_walk.moving[index].transform
				if not pose.is_equal_approx(relative[index]): changes += 1
				relative[index] = pose
		redundant_changes += changes
		redundant_queries += queries
		print("FERRY_GEOMETRY_PROBE landing=",landing," local_changes=",changes," collision_queries=",queries," recoveries=",game.ferry_walk.recovery_count)
	if redundant_changes != 0 or redundant_queries != 0:
		printerr("FERRY_GEOMETRY_STABILITY_FAIL redundant_changes=",redundant_changes," redundant_queries=",redundant_queries)
		game._finish_quit(false,1)
		return
	print("FERRY_GEOMETRY_STABILITY_PASS both_landings=1500")
	game._finish_quit(false)
