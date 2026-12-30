extends "res://tools/review_quay_residents.gd"

# Exercise both direct play and the local source menu.
func _review() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or args[0] not in ["--play", "--menu"] or not args[1].is_absolute_path():
		printerr("Supply --play or --menu and the absolute resident folder")
		quit(2)
		return
	await super._review()
	var game = current_scene
	if not game or game.shutting_down:
		return
	if args[0] == "--menu":
		assert(game.start_button.is_visible_in_tree())
		game._on_vehicle_selected(2)
		await game._start_game()
		assert(game.vehicle_index == 2)
	game.set_process(false)
	game._change_seat()
	var player: Node3D = game.walker
	player.position = Vector3(88.85, game._foot_height(88.85, -17), -17)
	player.rotation.y = 0
	game.walking_velocity = Vector3.ZERO
	var routes: Array[Dictionary] = []
	for entry: Dictionary in game.walker_data:
		if entry.has("route_gait"):
			assert(not entry.actor.has_meta("gait") and not entry.actor.has_node("Jacket"))
			assert(entry.actor.find_children("*", "Skeleton3D", true, false).size() == 1)
			assert(entry.actor.find_children("*", "MeshInstance3D", true, false).size() == 2)
			routes.append(entry)
	assert(routes.size() == 3)
	var reversals := [0, 0, 0]
	var encounters := {}
	var closest := INF
	Input.action_press("ui_up")
	for frame in 1600:
		if player.position.z > -37:
			game._walk(1.0 / 60)
		else:
			Input.action_release("ui_up")
		var positions := routes.map(func(entry): return entry.actor.position)
		var directions := routes.map(func(entry): return entry.direction)
		game._update_pedestrians(1.0 / 60)
		for i in routes.size():
			var entry := routes[i]
			var actor: Node3D = entry.actor
			var distance := player.position.distance_to(actor.position)
			closest = minf(closest, distance)
			if distance < 2.4:
				encounters[i] = true
			assert(game._on_foot_clear(actor.position))
			assert(actor.position.distance_to(positions[i]) <= entry.speed / 60 + .00001)
			if entry.route_gait.turn_time > 0:
				assert(actor.position == positions[i])
			if entry.direction != directions[i]:
				var endpoint: float = entry.stretch.y if directions[i] > 0 else entry.stretch.x
				assert(is_equal_approx(actor.position.z, endpoint))
				reversals[i] += 1
	Input.action_release("ui_up")
	assert(player.position.z <= -37 and closest > .55 and encounters.size() == 3)
	assert(reversals.min() >= 2)
	for entry in routes:
		var actor: Node3D = entry.actor
		player.position = actor.position + Vector3.LEFT * 1.25
		if actor.has_meta(&"greeted"):
			actor.remove_meta(&"greeted")
		game.greeting_timer = 0
		game._greet_nearby_player(actor)
		assert(game.greeting.get_parent() == actor and game.greeting.is_visible_in_tree())
	print("Quay greetings passed, reversals ", reversals, ", closest centre distance ", closest)
	game._finish_quit(false)
