extends SceneTree

func _initialize() -> void: run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game,"watering_tanker")
	game._start_game()
	var job = game.tanker_job
	assert(job.driving and job.pose_allowed(job.machine.transform))
	var home: Vector3 = job.machine.position
	job.set_spray(true)
	for frame in 30: job.advance(Vector2(0,-1),.05)
	assert(job.machine.position.distance_to(home) > .3)
	assert(job.moisture.count(255) > 0, "Rear fans must water while driving")
	job.toggle_mode()
	assert(job.gun_mode)
	var saved: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(saved) and job.driving and job.spraying)
	for x in [-4.0,0.0,4.0]:
		job.machine.transform = Transform3D(Basis.IDENTITY,Vector3(x,0,-1))
		game.replace_building_bound(job.machine_bound,job.machine.global_transform * job.HULL)
		for frame in 160:
			if job.completed: break
			job.advance(Vector2.ZERO,.1)
	assert(job.completed, "The gun must reach the entire nursery")
	var points: int = game.delivery_points
	var finished: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(finished,false) and job.completed)
	assert(game.delivery_points == points)
	assert(not job.restore({"version":1,"position":Vector3.INF}))
	job.reset()
	assert(not job.completed and job.moisture.count(255) == 0)
	print("WATERING_TANKER_JOB_PASS driving fans gun coverage restore reset")
	game._finish_quit(false)
