extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game._change_seat()
	game.weather.snow = 0.0
	var valid := true
	var spot := Vector3.INF
	for x in range(-48, 48, 2):
		for z in range(8, 70, 2):
			if game._grass_underfoot(Vector3(x, -.2, z)) and game._grass_underfoot(Vector3(x, -.2, z+1)):
				spot = Vector3(x, -.2, z+.5)
				break
		if spot.is_finite():
			break
	if not spot.is_finite():
		printerr("No grass found")
		game._finish_quit(false, 1)
		return
	print("Grass at ", spot)
	for alma in [false, true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game.walker.position = spot
		game.walker.rotation.y = 0
		var contacts := 0
		for frame in 150:
			var before: AudioStream = game.footstep.stream
			game._animate_steps(game.walker, 1.5 / 60.0, 1.0 / 60.0)
			if game.footstep.stream != before:
				contacts += 1
				valid = valid and game.footstep.stream in game.GRASS_STEPS
		print("Grass contacts ", contacts, " Alma ", alma)
		valid = valid and contacts >= 3
	game._play_footstep(true, .5, false, spot)
	valid = valid and game.footstep.stream in game.SNOW_STEPS
	game._play_footstep(false, 1.0, true, spot)
	valid = valid and game.footstep.stream in game.GRASS_STEPS
	game._play_footstep(false, .5, false, Vector3(28, game._foot_height(28, 0), 0))
	valid = valid and game.footstep.stream in game.DRY_STEPS
	print("Grass step checks ", valid)
	game._finish_quit(false, int(not valid))
