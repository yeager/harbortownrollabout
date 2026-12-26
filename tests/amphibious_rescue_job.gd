extends SceneTree

func _initialize() -> void: run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game,"amphibious_rescue")
	game._start_game()
	var job = game.amphibious_rescue_job
	assert(job.driving and job.pose_allowed(job.machine.transform))
	job.rescue()
	assert(not job.carrying)
	for frame in 260:
		if job.machine.position.x >= 7: break
		job.advance(Vector2(0,-1),.05)
	assert(job.machine.position.x >= 7, "Vehicle must cross the ramp and float to the marker")
	assert(job.machine.position.y < -.65)
	for frame in 40: job.advance(Vector2.ZERO,.05)
	job.rescue()
	assert(job.carrying and not job.marker.visible and job.carried_marker.visible)
	var saved: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(saved) and job.carrying and job.driving)
	for frame in 320:
		if job.machine.position.x < -7.5: break
		job.advance(Vector2(0,1),.05)
	assert(job.machine.position.x < -7, "Vehicle must return to the dry apron")
	for frame in 40: job.advance(Vector2.ZERO,.05)
	job.rescue()
	assert(job.completed and not job.carrying)
	var points: int = game.delivery_points
	job.rescue()
	assert(game.delivery_points == points)
	var done: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(done,false) and job.completed)
	assert(not job.restore({"version":1,"position":Vector3.INF}))
	job.reset()
	assert(not job.completed and not job.carrying)
	print("AMPHIBIOUS_RESCUE_JOB_PASS land water rescue restore reset")
	game._finish_quit(false)
