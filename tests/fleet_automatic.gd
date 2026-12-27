extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	game.ui.hide()
	var lot = game.fleet_apron
	var player := Vector3(-298, -.1, -85)
	game.ambulance.position = player
	var ids := [game.CLASSIC_ESTATE, game.CLASSIC_FASTBACK, game.ELECTRIC_SEDAN]
	# Keep the only available destination occupied across the first timer.
	var blocker: Node3D = game.shoe_owner
	var before := blocker.transform
	var was_visible := blocker.visible
	blocker.position = game.parked_cars[ids[0]].position + Vector3.LEFT * game.WESTERN_PITCH
	blocker.show()
	for frame in 901:
		lot.tick(game, .05)
	assert(lot.active == -1 and game._fleet_parked_snapshot().is_empty())
	blocker.transform = before
	blocker.visible = was_visible
	for inbound in [false, true]:
		if inbound:
			ids.reverse()
		for id in ids:
			var car: Node3D = game.parked_cars[id]
			var start := car.transform
			assert(lot.active == -1)
			while lot.delay > .05:
				lot.tick(game, .05)
			game._process(.05)
			assert(lot.active == id, str("Scheduled ",lot.active," expected ",id))
			assert(car.transform == start)
			var route = game.fleet_apron_route
			assert(route.returning == inbound)
			game.paused = true
			for i in 5:
				lot.tick(game, .05)
			assert(route.cursor == 0)
			game.paused = false
			var foot: Node3D = game.walker
			var original := foot.transform
			foot.show()
			foot.position = car.position + Vector3.LEFT * 2.0
			for i in 5:
				lot.tick(game, .05)
			assert(car.transform == start)
			foot.hide()
			foot.transform = original
			var person: Node3D = game.shoe_owner
			var saved := person.transform
			var visible := person.visible
			person.show()
			person.position = car.position
			for i in 10:
				lot.tick(game, .05)
			assert(route.cursor == 0)
			person.transform = saved
			person.visible = visible
			var frames := 0
			while lot.active >= 0 and frames < 850:
				var previous := car.position
				game._process(.05)
				assert(car.position.distance_to(previous) < .07)
				frames += 1
				if frames == 98 and DisplayServer.get_name() != "headless":
					game.camera.look_at_from_position(car.position + Vector3(3, 5, 8), car.position)
					game._update_parked_render_distance()
					for j in 6:
						await process_frame
						await RenderingServer.frame_post_draw
					assert(root.get_texture().get_image().save_png("user://auto-%d-%d.png" % [id, int(inbound)]) == OK)
			assert(lot.active < 0 and route.cursor == route.count, str("Stopped ", id, " at ", route.cursor, " ", car.position))
			assert(game.fleet_apron_route == null)
			assert(car.get_node_or_null("Driver") == null)
			assert(car.position.distance_to(route.sample(route.count).origin) < .001)
			print("Parked ", id, " ", car.position, " in ", frames, " frames")
	assert(game._fleet_parked_snapshot().is_empty())
	print("Automatic parking passed")
	game._finish_quit(false)
