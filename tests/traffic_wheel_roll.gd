extends SceneTree
## Check cached wheel rotation against the original calculation on real traffic rigs.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	game.time_mode = 1
	game.radio_enabled = false
	game.mouse_gas = true
	for frame in 250:
		game._process(1.0 / 60.0)
	var checks := 0
	for item: Dictionary in game.traffic_data:
		if item.has("scooter") or item.wheels.is_empty():
			continue
		var actor: Node3D = item.actor
		var route: Curve3D = item.route
		for sample in 48:
			item.distance = route.get_baked_length() * sample / 48.0
			game._place_traffic(item)
			var forward := -actor.global_basis.z
			var poses: Dictionary = {}
			var expected: Dictionary = {}
			for wheel: Node3D in item.wheels:
				poses[wheel] = wheel.transform
			for distance: float in [0.07, -0.07]:
				game._roll_wheels(item.wheels, distance, forward)
				for wheel: Node3D in item.wheels:
					expected[wheel] = wheel.transform
					wheel.transform = poses[wheel]
				game._roll_traffic_wheels(item, distance, forward)
				for wheel: Node3D in item.wheels:
					assert(wheel.transform.basis.is_equal_approx(expected[wheel].basis), "Wheel rotation differs")
					var index: int = item.wheels.find(wheel) * 2
					assert(game._wheel_spin_sign(wheel, forward) == item.wheel_roll_parameters[index],
						"Wheel spin sign changed along route")
					wheel.transform = poses[wheel]
					checks += 1
	assert(checks > 1000)
	print("TRAFFIC_WHEEL_ROLL_PASS checks=", checks)
	game._finish_quit(false)
