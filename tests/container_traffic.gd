extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.ambulance.hide()
	var car: Dictionary = game.traffic_data[0]
	game.traffic_data.clear()
	game.traffic_data.append(car)
	var route := Curve3D.new()
	route.add_point(Vector3(-216, 0, 2.35))
	route.add_point(Vector3(-177, 0, 2.35))
	car.route = route
	car.distance = 1.0
	car.speed = 5.0
	game._place_traffic(car)
	var job = game.container_jobs
	job.restore_checkpoint(game, "done")
	job.cargo.position = Vector3(-200, 0, 2.35)
	var box: AABB = job.ground_bounds()
	for step in 240:
		game._update_traffic(.05)
		if game._traffic_bounds(car).intersects(box):
			printerr("Traffic entered the delivered container at step ", step)
			game._finish_quit(false, 1)
			return
	var gap: float = box.position.x - game._traffic_bounds(car).end.x
	var stopped: float = car.actor.position.x
	var parked: Array[AABB] = game._visible_parked_bounds()
	var valid: bool = gap >= .9 and gap <= 1.2 and car.speed < .1
	valid = valid and game._junction_vehicle_obstacles(car.actor, parked).count(box) == 1
	valid = valid and game.tram._street_users(parked).count(box) == 1
	job.reset()
	for step in 100:
		game._update_traffic(.05)
	valid = valid and car.actor.position.x > box.end.x
	print("Container clearance ", gap, " stopped at ", stopped, " cleared to ", car.actor.position.x, " valid ", valid)
	# Reuse the boulevard exit from the junction queue scenario. A cargo
	# beside the exit must leave the lane clear even while still on the ground.
	job.restore_checkpoint(game, "done")
	for lane_z in [2.35, -4.7]:
		job.cargo.position = Vector3(18.5, 0, lane_z)
		var obstacles: Array[AABB] = game._junction_vehicle_obstacles(car.actor, game._visible_parked_bounds())
		var blocker: Array[AABB] = []
		var queue_gap: float = game.street_signals.junction_queue_gap(Vector3(-27, 0, 2.35),
			Vector3.RIGHT, 2.5, 5.0, 1.0, obstacles, null, 0.0, false, blocker)
		print("Exit container z ", lane_z, " queue gap ", queue_gap)
		if lane_z > 0:
			valid = valid and is_finite(queue_gap) and blocker == [job.ground_bounds()]
		else:
			valid = valid and is_inf(queue_gap) and blocker.is_empty()
	game._finish_quit(false, 0 if valid else 1)
