extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.traffic_data.clear()
	var car: Node3D = game.ambulance
	car.position = Vector3(28, game._surface_height(28, 0), 0)
	car.rotation.y = 0
	game.speed = 0.0
	var normal: Vector3 = game._road_exit_position(car, game.vehicle_index)
	var job = game.container_jobs
	job.restore_checkpoint(game, "done")
	# Place the inner wall just beyond the car, covering its usual landing.
	var edge: float = game.parked_footprints[game.vehicle_index].end.x
	job.cargo.position = car.position + Vector3(edge + 1.27, 0, 0)
	var box: AABB = job.ground_bounds()
	var valid: bool = normal.is_finite() and not game._on_foot_clear(normal)
	var start := box.get_center() - Vector3.RIGHT * 2
	var end := box.get_center() + Vector3.RIGHT * 2
	var blocked: bool = not game._road_door_path_clear(start, end)
	var above: bool = game._road_door_path_clear(start + Vector3.UP*5, end + Vector3.UP*5)
	game._change_seat()
	var safe_exit: bool = game.walker.visible and game.walker.position.x < car.position.x and game._on_foot_clear(game.walker.position)
	game._change_seat()
	valid = valid and safe_exit and not game.walker.visible and blocked and above
	print("Safe exit ",safe_exit," door blocked ",blocked," above clear ",above)
	car.hide()
	var person: Dictionary
	for item in game.walker_data:
		if not item.get("traffic_route", false) and not item.has("quay_route") and not item.has("pet") and not item.has("scooter") and not item.get("pushing", false) and item.actor.visible:
			person = item
			break
	game.walker_data.clear()
	game.walker_data.append(person)
	person.stretch = Vector2(18, 38)
	person.speed = 1.0
	person.direction = 1.0
	person.actor.rotation.y = -PI/2
	person.actor.position = Vector3(23, 0, 0)
	job.cargo.position = Vector3(28, 0, 0)
	var limit: float = job.ground_bounds().position.x - .4
	for step in 100:
		game._update_pedestrians(.05)
	var stop: float = person.actor.position.x
	job.reset()
	for step in 80:
		game._update_pedestrians(.05)
	var finish: float = person.actor.position.x
	print("Walking limit ",limit," stopped ",stop," continued to ",finish)
	valid = valid and stop <= limit and stop >= limit - .06 and finish > 29.22
	game._finish_quit(false, 0 if valid else 1)
