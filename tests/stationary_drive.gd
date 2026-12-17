extends SceneTree
## Isolated drive cost only. Freeze the rest of the city while testing departure.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.ambulance.rotation.y = -PI / 2
	game.ambulance.position = Vector3(68, game._surface_height(68, 2.35), 2.35)
	game.speed = 0
	var original: Vector3 = game.ambulance.position
	var rail: Array[AABB] = game.tram.rail_bounds()
	var times: Array[int] = []
	for i in 650:
		var start := Time.get_ticks_usec()
		game._drive(1.0 / 60, rail)
		if i >= 50:
			times.append(Time.get_ticks_usec() - start)
		assert(game.speed == 0 and game.ambulance.position.distance_to(original) < 0.001)
	times.sort()
	print("Stationary drive median us ", times[300], " p95 ", times[569])
	# A new obstacle can appear during the stop. The first moving step must see it.
	var wall_x: float = original.x + game.front_reach + 0.25
	game.building_bounds.append(AABB(Vector3(wall_x, original.y - 1, original.z - 3), Vector3(1, 4, 6)))
	game._drive(1.0 / 60, rail)
	game.mouse_gas = true
	for i in 60:
		game._drive(1.0 / 60, rail)
		assert(game.ambulance.position.x + game.front_reach <= wall_x + 0.001)
	game.building_bounds.pop_back()
	for i in 60:
		game._drive(1.0 / 60, rail)
	assert(game.ambulance.position.x > original.x + 0.5)
	print("Stopped at the new wall and drove away after removal.")
	game._finish_quit(false)
