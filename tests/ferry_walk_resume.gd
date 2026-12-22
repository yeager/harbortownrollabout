extends SceneTree

func _initialize() -> void:
	call_deferred("probe")

func probe() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game._change_seat()
	var points: Array[Vector3] = [Vector3(0,.68,0),Vector3(1.135,1.73,4.75),Vector3(-1.414,2.785,3.28),Vector3(-.5,2.8,1.3)]
	for alma in [false,true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		var original_scale: Vector3 = game.walker.global_basis.get_scale()
		for index in points.size():
			game.ferry_passenger = false
			game.ferry_walk.reset(game)
			game.wave_time = 11.0 + index
			game.ferry_delay = 0
			game._update_moorings(0)
			assert(game.ferry_walk.begin(game,points[index]))
			game.ferry_passenger = true
			game.ferry_exit_requested = index % 2 == 1
			game.ferry_walk.local_heading = .72
			game.ferry_walk.sync(game)
			var saved_point: Vector3 = game.ferry_walk.local_position
			var requested: bool = game.ferry_exit_requested
			game._save_checkpoint()
			assert(game.road_checkpoint.ferry_walk_v1.local_position.is_equal_approx(saved_point))
			game.ferry_walk.reset(game)
			game.ferry_passenger = false
			game.mode = "menu"
			game._resume_road_checkpoint()
			assert(game.ferry_passenger and game.ferry_walk.active)
			assert(game.ferry_walk.local_position.is_equal_approx(saved_point))
			assert(is_equal_approx(game.ferry_walk.local_heading,.72))
			assert(game.ferry_exit_requested == requested)
			assert(game.walker.global_basis.get_scale().is_equal_approx(original_scale))
			assert(game.ferry_walk.clear(game,game.ferry_walk.local_position))
			print("FERRY_RESUME_POINT_OK alma=",alma," point=",saved_point," deck=",game.ferry_walk.deck)
	# Older and malformed local records migrate onto supported lower-deck space.
	for value in [null,{"version":1,"local_position":Vector3(100,100,100),"heading":0.0,"deck":"promenade"}]:
		if value == null: game.road_checkpoint.erase("ferry_walk_v1")
		else: game.road_checkpoint.ferry_walk_v1 = value
		game._save_preferences("checkpoint")
		game.ferry_walk.reset(game)
		game.ferry_passenger = false
		game.mode = "menu"
		game._resume_road_checkpoint()
		assert(game.ferry_passenger and game.ferry_walk.active and game.ferry_walk.deck == "lower")
		assert(game.ferry_walk.clear(game,game.ferry_walk.local_position))
	game._save_checkpoint()
	var final_point: Vector3 = game.ferry_walk.local_position
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	assert(game.ferry_passenger and game.ferry_walk.active)
	assert(game.ferry_walk.local_position.is_equal_approx(final_point))
	assert(game.play_as_alma and game.ferry_walk.clear(game,final_point))
	print("FERRY_RESUME_OK: both avatars on saloon, stairs, promenade and wheelhouse; actual checkpoint reload; legacy and malformed safe migration")
	game._finish_quit(false)
