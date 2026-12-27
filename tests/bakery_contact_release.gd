extends SceneTree
## Drive slightly right of centre behind the wide car on the Bakery approach.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	game.traffic_colour_offset = 0
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game._start_game()
	game.set_process(false)
	game.ambulance.position = Vector3(-36, game._surface_height(-36, 2.35), 2.35)
	game.ambulance.rotation.y = -PI / 2
	game.speed = 7.0
	game.time_mode = 0
	game.day_phase = 0.0
	game._update_daylight(0)
	var contact := false
	var maximum := 0.0
	var graphical := DisplayServer.get_name() != "headless"
	for frame in 480:
		game.mouse_gas = true
		game.mouse_steering = .12 if frame > 0 and frame < 30 else (-.12 if frame >= 30 and frame < 59 else 0.0)
		game._process(1.0 / 60)
		for item in game.traffic_data:
			if item.has("contact_yield_time"):
				contact = true
				maximum = maxf(maximum, absf(item.get("yield_offset", 0.0)))
		await process_frame
		if graphical and frame in [180, 300, 479]:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://bakery-%d.png" % frame)
	print("Contact ", contact, " maximum offset ", maximum, " endpoint ", game.ambulance.position)
	if not contact or maximum <= 2.8 or maximum > 3.201 or game.ambulance.position.x < 0:
		printerr("The ambulance did not pass the yielding car within eight seconds")
		quit(1)
		return
	game._finish_quit(false)
