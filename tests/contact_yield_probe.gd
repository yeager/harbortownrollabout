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
	item.actor.position.z = -25.0 # Probe the same lane clear of the junction.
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
	# A junction is a protected crossing. After contact, the traffic actor must
	# continue in its lane rather than pull sideways into crossing movement.
	item.actor.position = Vector3(-2.35, item.actor.position.y, -3.66)
	game.ambulance.position = item.actor.position + item.actor.basis.z * (float(item.length) + game.front_reach + .12)
	game.speed = 0.0
	item.contact_yield_time = 3.0
	# No active sirens. A stale request must clear even with contact recovery pending.
	game.lights_on = false
	game.sound_on = false
	assert(game._responding_road_vehicles().is_empty())
	item.yield_target = 1.5
	assert(game.street_signals.vehicle_in_junction(game._traffic_bounds(item)))
	var before_junction: Vector3 = item.actor.position
	game._update_traffic(.1)
	assert(is_zero_approx(float(item.get("yield_target", 0.0))))
	assert(is_zero_approx(float(item.get("yield_offset", 0.0))))
	assert(item.actor.position.distance_to(before_junction) > .05)
	assert(game._traffic_footprint_depth(item.actor.transform, Vector2(item.width, item.length), game.ambulance.transform, Vector2(game.player_half_size.x, game.front_reach)) <= 0.01)
	print("Junction contact advanced in lane without lateral yield or overlap")
	game._finish_quit(false)
