extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	if DisplayServer.get_name() != "headless":
		await process_frame
		await RenderingServer.frame_post_draw
	await game._start_game()
	game.set_process(false)
	game.traffic_data.clear()
	game.lights_on = false
	game.sound_on = false
	var tram = game.tram
	var car: Dictionary = tram.road_cars.front()
	for item in tram.road_cars:
		item.actor.visible = item.actor == car.actor
	var empty: Array[AABB] = []
	var failures := 0
	var checks := 0
	for person: Node3D in game._mission_pedestrians():
		var saved := person.global_transform
		var shown := person.visible
		person.show()
		for route: Curve3D in [tram.track, tram.return_track]:
			var offset := route.get_closest_offset(Vector3(-330, 0, tram.SOUTH))
			var lead: Node3D = tram.sections.front() if route == tram.track else tram.return_sections.front()
			var original := lead.transform
			lead.transform = preload("res://scripts/tram_articulation.gd").front_pose(route, offset, route.get_baked_length())
			for side in [0, 5]:
				person.global_position = lead.transform * Vector3(side, 0, -6.5)
				var step: float = tram._safe_long_step(3, tram._street_users(empty), route, offset)
				if (step > 1.1 if side == 0 else step != 3):
					failures += 1
				checks += 1
			lead.transform = original
		for direction in [-1, 1]:
			var offset: float = tram.street_axis.get_closest_offset(Vector3(-280, 0, tram.SOUTH))
			var start: Transform3D = tram._carriageway_pose(offset, direction)
			for side in [0, 5]:
				car.direction = direction
				car.offset = offset
				car.actor.transform = start
				car.speed = 16.0
				car.cruise = 16.0
				person.global_position = start * Vector3(side, 0, -car.length - 2)
				tram._advance_road_cars(.5, tram._street_users(empty), empty, true)
				var moved := start.origin.distance_to(car.actor.position)
				if (moved > 1.68 if side == 0 else moved < 7.9):
					failures += 1
				checks += 1
		person.global_transform = saved
		person.visible = shown
	print("Mission pedestrian checks ", checks, " failures ", failures)
	game._finish_quit(false, 1 if failures or checks < 64 else 0)
