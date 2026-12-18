extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var valid: bool = not game.timber_decks.is_empty()
	for point in [Vector3(85.8, -.505, -24), Vector3(64.9, -.66, -72), Vector3(88.75, 0, 92)]:
		for step in 8:
			var previous: AudioStream = game.footstep.stream
			game._play_footstep(false, .7, step == 7, point)
			valid = valid and game.footstep.stream in game.TIMBER_STEPS and game.footstep.stream != previous
		game._play_footstep(true, .7, false, point)
		valid = valid and game.footstep.stream in game.SNOW_STEPS
	for point in [Vector3(55.02, -.18, -72), Vector3(85.8, 3, -24), Vector3.ZERO]:
		game._play_footstep(false, .7, false, point)
		valid = valid and game.footstep.stream in game.DRY_STEPS
	game._change_seat()
	game.weather.snow = 0.0
	for alma in [false, true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game.walker.position = Vector3(85.8, -.505, -24)
		game.walker.rotation.y = 0
		var contacts := 0
		for frame in 150:
			var before: AudioStream = game.footstep.stream
			game._animate_steps(game.walker, 1.5 / 60.0, 1.0 / 60.0)
			if game.footstep.stream != before:
				contacts += 1
				valid = valid and game.footstep.stream in game.TIMBER_STEPS
		print("Timber contacts ", contacts, " Alma ", alma)
		valid = valid and contacts >= 3
	print("Decks ", game.timber_decks.size(), " timber, granite and snow steps ", valid)
	game._finish_quit(false, int(not valid))
