extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game._change_seat()
	game.last_night = 0
	game.weather.season = 2
	game.weather.intensity.x = 0
	game.walker.position = game.bird_perches[0] - Vector3.UP * 3
	game._update_tree_audio(4, false)
	var bird: AudioStreamPlayer3D = game.songbird
	var valid: bool = bird.playing and bird.global_position in game.bird_perches
	var first := bird.stream
	game._update_tree_audio(1, false)
	valid = valid and first == bird.stream
	game._update_tree_audio(16, false)
	valid = valid and first != bird.stream and bird.stream in game.BIRD_CALLS
	for state in ["night", "winter", "rain", "shelter", "far"]:
		game.last_night = 0
		game.weather.season = 3
		game.weather.intensity.x = 0
		game._update_tree_audio(31, false)
		valid = valid and bird.playing and game.bird_delay >= 12
		if state == "far":
			bird.stop() # Simulate the end of the last phrase.
		game.last_night = 1 if state == "night" else 0
		game.weather.season = 4 if state == "winter" else 2
		game.weather.intensity.x = 1 if state == "rain" else 0
		if state == "far":
			game.walker.position = Vector3(900, 0, 900)
		game._update_tree_audio(30, state == "shelter")
		valid = valid and not bird.playing
	print("Tree audio ", valid, " perches ", game.bird_perches.size())
	game._finish_quit(false, int(not valid))
