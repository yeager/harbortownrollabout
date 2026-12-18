extends SceneTree
## Short effects should never carry into the pause screen or replay on resume.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.parcel_audio.stream = preload("res://audio/parcel_load.wav")
	var effects := [game.parcel_audio, game.bumper_impact, game.star_chime, game.cat_meow]
	var valid := true
	for immediate in [true, false]:
		for effect in effects:
			effect.play()
		if not immediate:
			await physics_frame
			await physics_frame
		for effect in effects:
			valid = valid and effect.playing
		game._toggle_pause()
		for effect in effects:
			if effect.playing:
				print("Still playing during pause ", effect.stream.resource_path)
				valid = false
		game._toggle_pause()
		await physics_frame
		for effect in effects:
			if effect.playing:
				valid = false
			effect.stop()
	print("Short effects silent on pause and resume: ", valid)
	game._finish_quit(false, int(not valid))
