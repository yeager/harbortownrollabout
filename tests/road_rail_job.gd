extends SceneTree

func _initialize() -> void: run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game,"road_rail")
	game._start_game()
	var job = game.road_rail_job
	assert(job.driving and job.pose_allowed(job.machine.transform))
	for frame in 12: job.advance(Vector2.RIGHT,.05)
	assert(absf(job.steering_angle) > .4)
	for wheel in job.rail_wheels:
		var rim = wheel.get_node("Machined guide wheel")
		var flange := false
		for vertex in rim.mesh.get_faces():
			var point: Vector3 = rim.transform * vertex
			if Vector2(point.y,point.z).length() > .251:
				flange = true
				assert(signf(wheel.position.x)*point.x < -.0475)
		assert(flange)
	job.toggle_rail()
	for frame in 40:
		job.advance(Vector2.ZERO,.05)
		assert(job.rail_wheels.size() == 4)
		for wheel: Node3D in job.rail_wheels:
			var center: Vector3 = job.to_local(wheel.global_position)
			assert(is_equal_approx(absf(center.z), .7175))
			var gap := center.y - .25 - .1175
			assert(gap >= -.0001)
			if job.machine.position.y > 0 or job.deployment == 1:
				assert(absf(gap) < .0001)
		for gear: Node3D in [job.front_gear, job.rear_gear]:
			var barrel: Node3D = gear.get_meta("barrel")
			var rod: Node3D = gear.get_meta("rod")
			var pin := gear.to_global(Vector3(0,0,signf(gear.rotation.x)*.62))
			assert(rod.to_global(Vector3.UP*.21).distance_to(pin) < .0001)
			var overlap := barrel.to_local(rod.to_global(Vector3.DOWN*.21))
			assert(absf(overlap.x)+absf(overlap.z) < .0001 and overlap.y > 0 and overlap.y < .51)
	assert(is_equal_approx(job.deployment,1))
	for pivot in job.knuckles: assert(is_zero_approx(pivot.rotation.y))
	assert(job.front_gear.rotation.x < 0 and job.rear_gear.rotation.x > 0)
	for frame in 200:
		if job.stage >= 1: break
		job.advance(Vector2(0,-1),.05)
	assert(job.stage == 1, "The rail truck must reach the far end")
	for frame in 200:
		if job.stage >= 2: break
		job.advance(Vector2(0,1),.05)
	assert(job.stage == 2, "The rail truck must return")
	for frame in 40: job.advance(Vector2.ZERO,.05)
	var saved: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(saved) and job.driving and job.stage == 2)
	job.toggle_rail()
	for frame in 40: job.advance(Vector2.ZERO,.05)
	assert(job.stage == 3 and job.deployment == 0)
	var points: int = game.delivery_points
	for frame in 10: job.advance(Vector2.ZERO,.05)
	assert(game.delivery_points == points)
	var done: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(done,false) and job.stage == 3)
	job.reset()
	assert(job.stage == 0 and not job.rail_requested)
	print("ROAD_RAIL_JOB_PASS deployment track inspection restore reset")
	game._finish_quit(false)
