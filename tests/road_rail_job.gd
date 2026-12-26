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
	job.toggle_rail()
	for frame in 40: job.advance(Vector2.ZERO,.05)
	assert(is_equal_approx(job.deployment,1))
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
