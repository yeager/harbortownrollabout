extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var person: Node3D = game.crossing_pedestrian
	var start := Vector3(person.position.x, game._foot_height(person.position.x, 0), 0)
	for item in game.traffic_data:
		item.actor.hide()
	for parked in game.parked_cars:
		parked.hide()
	game.ambulance.position = start + Vector3.RIGHT * 20
	var target: Node3D = game.street_sweeper.vehicle
	var failures := 0
	var checks := 0
	for yaw in [-.78, 0.0, .78]:
		target.rotation = Vector3(0, yaw, 0)
		for state in ["blocked", "hidden", "bridge", "beside", "brush"]:
			target.visible = state != "hidden"
			target.global_position = start
			if state == "bridge":
				target.position.y += 7
			if state == "beside":
				target.position += target.basis.x * 1.3
			if state == "brush":
				target.position += target.basis.z * 2.09
			var clear: bool = state in ["hidden", "bridge", "beside"]
			if game._on_foot_clear(start) != clear:
				failures += 1
			checks += 1
			for direction in [-1, 1]:
				person.position = start
				game.crossing_wait = 0.0
				game.crossing_direction = direction
				game._advance_crossing(.05)
				if (absf(person.position.z) > .01) != clear:
					failures += 1
				checks += 1
	# Approach on the real pavement, then keep holding forward as the lane clears.
	var pavement := Vector3(-375, game._foot_height(-375, -6.73), -6.73)
	game.walker.show()
	for alma in [false, true]:
		game._select_player_profile(alma, false)
		for direction: int in [-1, 1]:
			for angle in [-.78, 0.0, .78]:
				target.rotation.y = PI / 2 + angle
				target.global_position = pavement
				game.walker.position = pavement + Vector3.RIGHT * (3 * direction)
				game.walker.rotation.y = direction * PI / 2
				game.walking_velocity = Vector3.ZERO
				Input.action_press("ui_up")
				for tick in 50:
					game._walk(.05)
				var gap: float = (game.walker.position.x - pavement.x) * direction
				var end_limit := 2.07 if direction == 1 else 2.10
				var edge := minf(end_limit / cos(angle), 1.02 / maxf(.01, absf(sin(angle))))
				target.position.x -= 12 * direction
				for tick in 50:
					game._walk(.05)
				Input.action_release("ui_up")
				if gap < edge - .001 or gap > edge + .17 or (game.walker.position.x - pavement.x) * direction >= 0:
					print("alma=", alma, " angle=", angle, " gap=", gap, " expected=", edge, " end=", game.walker.position)
					failures += 1
				checks += 1
	print("Sweeper pedestrian checks ", checks, " failures ", failures)
	game._finish_quit(false, int(failures != 0))
