extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game, "round_baler")
	game._start_game()
	var job = game.baler_job
	assert(job.driving and not game.walker.visible)
	assert(job.pose_allowed(job.machine.transform))
	var home: Vector3 = job.machine.position
	for frame in 15: job.advance(Vector2(.6, -1), .05)
	assert(job.machine.position.distance_to(home) > .3)
	assert(not is_zero_approx(job.knuckles[0].rotation.y))
	var saved: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(saved) and job.driving)
	assert(not job.restore({"version":1,"position":Vector3.INF}))
	job.reset()
	game.walker.global_position = job.boarding.global_position
	assert(job.board())
	for x in job.ROW_X:
		# Place at each row entrance, then collect through normal driving.
		var pose := Transform3D(Basis.IDENTITY, Vector3(x,0,3.2))
		assert(job.pose_allowed(pose))
		job.machine.transform = pose
		game.replace_building_bound(job.machine_bound, job.machine.global_transform * job.HULL)
		for frame in 190:
			job.advance(Vector2(0,-1), .05)
			if job.machine.position.z < -13.1: break
	assert(job.made == 3, "All windrows must produce three bales")
	for frame in 30: job.advance(Vector2.ZERO, .05)
	var points: int = game.delivery_points
	for i in 3: job.harvest()
	assert(job.completed and job.ejected == 3 and game.delivery_points == points + 30)
	job.harvest()
	assert(game.delivery_points == points + 30)
	var finished: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(finished, false) and job.completed)
	job.reset()
	assert(not job.completed and job.made == 0 and job.machine.position == job.HOME)
	print("ROUND_BALER_JOB_PASS driving steering collection eject reward restore reset")
	game._finish_quit(false)
