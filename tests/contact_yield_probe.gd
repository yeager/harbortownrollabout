extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var item: Dictionary = game.traffic_data[0]
	game.traffic_data.clear()
	game.traffic_data.append(item)
	for car: Node3D in game.parked_cars:
		car.hide()
	# Keep this live traffic actor in its authored lane and approach from behind.
	game.ambulance.show()
	game.walker.hide()
	game.ambulance.transform = Transform3D(item.actor.basis, item.actor.position + item.actor.basis.z * (float(item.length) + game.front_reach + .12))
	game.speed = 0.15
	var rails: Array[AABB] = []
	game.mouse_gas = true
	var contact_frame := -1
	for frame in 100:
		game._drive(.0167, rails)
		if float(item.get("contact_yield_time", 0.0)) > 0.0:
			contact_frame = frame
			print("first contact frame=", frame, " player=", game.ambulance.position, " AI=", item.actor.position)
			break
	assert(contact_frame >= 0)
	assert(float(item.get("contact_yield_time", 0.0)) > 2.0)
	game.speed = 0.0
	var before: Vector3 = item.actor.position
	game._update_traffic(.1)
	print("live yield target=", item.get("yield_target", 0.0), " offset=", item.get("yield_offset", 0.0), " AI=", item.actor.position)
	assert(float(item.get("yield_target", 0.0)) > .1 and float(item.get("yield_offset", 0.0)) > 0.0)
	assert(game._traffic_footprint_depth(item.actor.transform, Vector2(item.width, item.length), game.ambulance.transform, Vector2(game.player_half_size.x, game.front_reach)) <= 0.01)
	assert(item.actor.position.distance_to(before) > .05)
	if DisplayServer.get_name() != "headless":
		game._update_camera(0.0, true)
		await process_frame
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(OS.get_cache_dir().path_join("contact-yield.png")) == OK)
	game.ambulance.position += Vector3(0, 0, 100)
	for frame in 40:
		game._update_traffic(.1)
	assert(float(item.get("contact_yield_time", 0.0)) <= .001)
	assert(absf(float(item.get("yield_target", 0.0))) < .001)
	assert(absf(float(item.get("yield_offset", 0.0))) < .01)
	print("Low-speed contact moved traffic aside without overlap; yield expired and car returned to its lane")
	game._finish_quit(false)
