extends SceneTree
## Exercise the central crossing with ordinary town traffic, signals and parked actors.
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
	var person: Node3D = game.crossing_pedestrian
	var lights = game.street_signals
	var direction: float = game.crossing_direction
	var crossings := 0
	var max_motion := 0.0
	var start: Vector3 = game.traffic_data[0].actor.position
	var elapsed := 0.0
	var entries := 0
	var red_waits := 0
	var frame := 0
	var variable := "--variable" in OS.get_cmdline_user_args()
	while elapsed < 90.0:
		var step: float = [.016, .025, .04, .052, .067][frame % 5] if variable else .05
		frame += 1
		elapsed += step
		var before := person.position
		game._process(step)
		max_motion = maxf(max_motion, start.distance_to(game.traffic_data[0].actor.position))
		if absf(before.z) >= 6.31 and absf(person.position.z) < 6.31:
			entries += 1
			if lights.phase != 3 or not lights.pedestrian_may_enter(before, person.position):
				printerr("Crossing entered against signal or occupied lane")
				quit(1)
				return
		elif absf(before.z) >= 6.31 and game.crossing_wait <= 0 and lights.phase != 3:
			red_waits += 1
		for vehicle in game.traffic_data:
			var local: Vector3 = vehicle.actor.to_local(person.global_position)
			if absf(local.x) < vehicle.width + .2 and absf(local.z) < vehicle.length + .2:
				printerr("Pedestrian overlapped traffic at ", elapsed, " s ", vehicle.actor.name)
				quit(1)
				return
		if absf(person.position.z-before.z) > 1.25 * step + .00001:
			printerr("Unexpected crossing jump")
			quit(1)
			return
		if game.crossing_direction != direction:
			direction = game.crossing_direction
			crossings += 1
			print("Reached curb ",crossings," at ",elapsed," s")
			if crossings == 2:
				break
	print("Crossings ",crossings," traffic displacement ",max_motion)
	print("Green entries ", entries, " red wait frames ", red_waits)
	if crossings != 2 or entries != 2 or red_waits == 0 or max_motion < 1:
		quit(1)
		return
	game._finish_quit(false)
