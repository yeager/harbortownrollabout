extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.ambulance.hide()
	game.walker.show()
	for police in [false, true]:
		var pier: Vector2 = game.POLICE_BOAT_LANDING if police else game.LAUNCH_LANDING
		game.walker.position = Vector3(pier.x, 0, pier.y)
		game._change_seat()
		assert(game.boating and game.police_boating == police)
		assert(game.footstep.playing and game.footstep.stream == preload("res://audio/deck_step.wav"))
		assert(is_equal_approx(game.footstep.pitch_scale, .88 if police else 1.0))
		game.footstep.stop()
		var berth: Vector3 = game.launch.position
		game.launch.position = Vector3(71, 0, 25)
		game._change_seat()
		assert(game.boating and not game.footstep.playing)
		game.launch.position = berth
		game._change_seat()
		assert(not game.boating and game.footstep.playing)
		print("Landing ", pier, " ", game.footstep.stream.resource_path)
		assert(game.footstep.stream in game.TIMBER_STEPS)
		game.footstep.stop()
	game._finish_quit(false)
