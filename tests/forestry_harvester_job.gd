extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game, "forestry_harvester")
	game._start_game()
	var job = game.forestry_harvester_job
	assert(job.driving and not game.walker.visible, "Workplace selection must board the harvester")
	assert(job.pose_allowed(job.machine.transform), "Initial harvester pose must be clear")
	var home: Vector3 = job.machine.position
	for frame in 15: job.advance(Vector2(.6, -1), .05)
	assert(job.machine.position.distance_to(home) > .3, "Harvester must drive")
	var saved: Dictionary = job.checkpoint()
	assert(job.leave(true) and game.walker.visible, "Operator must be able to exit")
	assert(job.restore(saved) and job.driving, "Driving checkpoint must restore")
	assert(not job.restore({"version": 1, "position": Vector3.INF}), "Invalid checkpoint must be rejected")
	job.drive_speed = 0
	for index in job.trees.size():
		var target: Vector3 = job.trees[index].position
		var approach := Transform3D.IDENTITY
		var found := false
		for direction in 16:
			var angle := TAU * direction / 16.0
			var offset := Vector3(sin(angle), 0, cos(angle)) * 4.7
			approach = Transform3D(Basis(Vector3.UP, angle), target + offset)
			if job.pose_allowed(approach):
				found = true
				break
		assert(found, "Each marked tree must have a clear approach")
		job.machine.transform = approach
		game.replace_building_bound(job.machine_bound, job.machine.global_transform * job.HULL)
		for frame in 30: job.advance(Vector2.ZERO, .05)
		assert(job.nearest_tree() == index, "Head must acquire the intended tree")
		var reward: int = game.delivery_points
		job.harvest()
		assert(job.cut[index], "Harvest must mark the target cut")
		assert(game.delivery_points == reward + (30 if index == 2 else 0), "Reward must occur only on completion")
		job.harvest()
		assert(game.delivery_points == reward + (30 if index == 2 else 0), "Repeated harvest must not duplicate reward")
		for frame in 45:
			job.advance(Vector2.ZERO, .05)
			var left: Transform3D = job.rollers.poses[0]
			var right: Transform3D = job.rollers.poses[1]
			if DisplayServer.get_name() != "headless":
				assert(left.is_equal_approx(job.rollers.get_instance_transform(0)))
				assert(right.is_equal_approx(job.rollers.get_instance_transform(1)))
			assert(left.origin.is_equal_approx(Vector3(-.35,-.59,-.25)))
			assert(right.origin.is_equal_approx(Vector3(.35,-.59,-.25)))
			assert(left.basis.is_equal_approx(right.basis.transposed()))
			if frame == 3:
				assert(left.basis.x.z > .1 and right.basis.x.z < -.1)
			if frame >= 28:
				assert(not job.saw_audio.playing)
				assert(left.basis.is_equal_approx(Basis.IDENTITY))
		assert(not job.trees[index].visible and job.logs[index].visible, "Processed tree must become logs")
	assert(job.completed and job.cut.count(true) == 3)
	var finished: Dictionary = job.checkpoint()
	assert(job.leave(true))
	assert(job.restore(finished, false) and job.completed and not job.driving)
	assert(not job.restore({"version": 1, "position": Vector3.INF}))
	job.restore(null, false)
	assert(not job.completed and job.cut.count(true) == 0)
	assert(job.machine.position.is_equal_approx(job.HOME))
	game.walker.global_position = job.boarding.global_position
	assert(job.board())
	for frame in 100:
		if job.nearest_tree() >= 0: break
		job.advance(Vector2(0, -1), .05)
	assert(job.nearest_tree() >= 0, "A tree must be reachable by driving from home")
	for frame in 24: job.advance(Vector2.ZERO, .05)
	var first: int = job.nearest_tree()
	job.harvest()
	assert(first >= 0 and job.cut[first], "A driven approach must allow harvesting")
	job.advance(Vector2.ZERO, .2)
	assert(job.saw_time > 0 and job.leave(true))
	assert(job.saw_time == 0 and not job.saw_audio.playing)
	for index in 2:
		assert(job.rollers.poses[index].basis.is_equal_approx(Basis.IDENTITY))
	print("FORESTRY_HARVESTER_JOB_PASS boarding driving harvesting rewards save reset")
	game._finish_quit(false)
