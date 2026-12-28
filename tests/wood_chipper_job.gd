extends SceneTree

func _initialize() -> void: run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game,"wood_chipper")
	game._start_game()
	var job = game.wood_chipper_job
	assert(job.driving and job.pose_allowed(job.machine.transform))
	assert(job.nearest_bundle() == 1)
	var home: Vector3 = job.machine.position
	for frame in 20: job.advance(Vector2(0,-1),.05)
	assert(job.machine.position.distance_to(home) > .3)
	var saved: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(saved) and job.driving)
	for index in 3:
		job.machine.transform = Transform3D(Basis.IDENTITY, Vector3(job.LOGS[index].x,0,-4.55))
		game.replace_building_bound(job.machine_bound,job.machine.global_transform * job.HULL)
		assert(job.nearest_bundle() == index)
		job.feed_bundle()
		assert(job.feeding == index and job.chip_stream.visible)
		# Both contact surfaces must pull wood toward the rotor at local -Z.
		var lower: Basis = job.rollers[0].basis
		var upper: Basis = job.rollers[1].basis
		job.advance(Vector2.ZERO,.05)
		assert((job.rollers[0].basis * lower.inverse() * Vector3.UP).z < -.3)
		assert((job.rollers[1].basis * upper.inverse() * Vector3.DOWN).z < -.3)
		for frame in 54: job.advance(Vector2.ZERO,.05)
		assert(job.processed[index] and not job.chip_stream.visible)
	assert(job.completed)
	var points: int = game.delivery_points
	var finished: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(finished,false) and job.completed)
	assert(game.delivery_points == points)
	assert(not job.restore({"version":1,"position":Vector3.INF}))
	job.reset()
	assert(not job.completed and job.processed.count(true) == 0)
	print("WOOD_CHIPPER_JOB_PASS driving feeding discharge restore reset")
	game._finish_quit(false)
