extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._on_vehicle_selected(game.HARLY)
	game._start_game()
	var bike: Node3D = game.ambulance
	var straight: float = game.player_half_size.x
	var failures := 0
	for side in [-1, 1]:
		var origin := bike.global_transform
		var point := bike.to_global(Vector3(side * .575, 0, -.35))
		var post := AABB(point - Vector3(.055, .5, .055), Vector3(.11, 2, .11))
		game.roadside_solids.append(post)
		# Swept-back bars swing their outer end out as the front wheel turns.
		game.mouse_steering = -side
		for i in 45: game._drive(1.0/60)
		var fork: Node3D = game.front_knuckles[0]
		for part: MeshInstance3D in fork.find_children("*", "MeshInstance3D", true, false):
			for surface in part.mesh.get_surface_count():
				for vertex in part.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
					if post.has_point(part.to_global(vertex)):
						failures += 1
		print("Steering ", side, " width ", game.player_half_size.x, " angle ", game.steering)
		if game.player_half_size.x > .5201 or game.player_half_size.x <= straight or not bike.global_transform.is_equal_approx(origin):
			failures += 1
		game.mouse_steering = 0.0
		for i in 45: game._drive(1.0/60)
		if not is_zero_approx(game.steering): failures += 1
		game.mouse_steering = -side
		game.roadside_solids.pop_back()
		for i in 45: game._drive(1.0/60)
		if not is_equal_approx(game.steering, -side): failures += 1
		game._change_seat()
		if not game.walker.visible: failures += 1
		game._change_seat()
		if game.vehicle_index != game.HARLY or game.walker.visible or game.steering != 0.0 or not is_equal_approx(game.player_half_size.x, straight):
			failures += 1
	print("Harly post and remount failures ", failures)
	game._finish_quit(false, int(failures != 0))
