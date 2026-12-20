extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	for frame in 5:
		await process_frame
	game.set_process(false)
	game.set_physics_process(false)
	game.ui.hide()
	var fountain: Node3D = game.field_fountain
	var outlet: Vector3 = fountain.jets[-1].global_position
	for label in ["detail", "spray", "square", "winter", "winter-night", "winter-square"]:
		var wide: bool = label.ends_with("square")
		game.time_mode = 1 if label in ["winter-night", "winter-square"] else 0
		var season := 4 if label.begins_with("winter") else 1 if label == "detail" else 2
		game.weather.season_setting = season
		game._update_daylight(0)
		assert(fountain.season == season)
		game.camera.global_position = fountain.global_position + Vector3(5, 3.1, 7) if wide else outlet + Vector3(.42,.78,.7)
		game.camera.look_at(fountain.global_position if wide else outlet - Vector3.UP * .12)
		for frame in 24:
			await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(OS.get_environment("NOZZLE_OUT").path_join(label + ".png")) == OK)
		print("Captured ", label)
	quit()
