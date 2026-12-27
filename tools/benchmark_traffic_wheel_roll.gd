extends SceneTree
## Isolated traffic wheel update cost. Run with the pinned engine and fresh XDG paths.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var items: Array[Dictionary] = []
	var poses: Dictionary = {}
	var street_only := "--tram-street" in OS.get_cmdline_user_args()
	for item: Dictionary in (game.tram.road_cars if street_only else game.traffic_data):
		if item.has("scooter") or item.wheels.is_empty():
			continue
		items.append(item)
		for wheel: Node3D in item.wheels:
			poses[wheel] = wheel.transform
		game._roll_traffic_wheels(item, .01, -item.actor.global_basis.z)
	assert(not items.is_empty())
	var reference := {}
	for block in (8 if street_only else 4):
		for wheel: Node3D in poses:
			wheel.transform = poses[wheel]
		var cached := block in [1,2,4,7]
		var started := Time.get_ticks_usec()
		for step in (3000 if street_only else 300):
			for item: Dictionary in items:
				var forward: Vector3 = -item.actor.global_basis.z
				if cached:
					game._roll_traffic_wheels(item, .07, forward)
				else:
					game._roll_wheels(item.wheels, .07, forward)
		var elapsed := Time.get_ticks_usec() - started
		if block == 0:
			for wheel: Node3D in poses:
				reference[wheel] = wheel.transform
		else:
			for wheel: Node3D in poses:
				assert(wheel.transform.basis.is_equal_approx(reference[wheel].basis), "Rotation mismatch")
		print("WHEEL_ROLL_BENCH block=", block, " cached=", cached, " us=", elapsed)
	print("WHEEL_ROLL_BENCH_PASS items=", items.size(), " wheels=", poses.size())
	game._finish_quit(false)
