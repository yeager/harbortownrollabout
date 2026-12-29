extends SceneTree
## Reverse an actual city car around a bend, then back onto straight pavement.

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
	var parked: Array[AABB] = game._visible_parked_bounds()
	var rails: Array[AABB] = []
	var turns := 0
	var straight := 0
	for car: Dictionary in game.traffic_data:
		if not car.has("front_axle"):
			continue
		assert(car.front_axle.size() == 2)
		var actor: Node3D = car.actor
		var route: Curve3D = car.route
		for sample in 240:
			car.distance = route.get_baked_length() * sample / 240.0
			game._place_traffic(car)
			var heading := actor.rotation.y
			var start := actor.position
			car.junction_reverse = .34
			game._back_traffic_out(car, .2, parked, rails)
			if start == actor.position:
				continue
			var yaw := angle_difference(heading, actor.rotation.y)
			var expected := clampf(atan(float(car.wheelbase) * yaw / -.34), -.48, .48)
			if absf(expected) > .12:
				turns += 1
			elif turns > 0 and absf(expected) < .001:
				straight += 1
			for joint: Node3D in car.front_axle:
				assert(absf(joint.rotation.y - expected) < .00001, "Incorrect reverse steering")
		if turns and straight:
			break
	assert(turns > 0 and straight > 0)
	print("REVERSE_STEERING_PASS turns=", turns, " straight=", straight)
	game._finish_quit(false)
