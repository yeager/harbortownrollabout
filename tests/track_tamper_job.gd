extends SceneTree

func _initialize() -> void: run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game,"track_tamper")
	game._start_game()
	var job = game.track_tamper_job
	assert(job.driving and job.pose_allowed(job.machine.transform))
	job.toggle_tamp()
	for frame in 600:
		if job.mask == job.FULL: break
		job.advance(Vector2(0,-1),.05)
	assert(job.mask == job.FULL, "Every sleeper must receive a tamping cycle")
	assert(job.count_tamped() == job.COUNT)
	var points: int = game.delivery_points
	var saved: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(saved) and job.driving and job.mask == job.FULL)
	for frame in 10: job.advance(Vector2.ZERO,.05)
	assert(game.delivery_points == points)
	assert(not job.restore({"version":1,"position":Vector3.INF}))
	job.reset()
	assert(job.mask == 0 and not job.lowered)
	print("TRACK_TAMPER_JOB_PASS bank cycles coverage restore reset")
	game._finish_quit(false)
