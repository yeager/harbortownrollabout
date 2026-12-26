extends SceneTree
const Model := preload("res://environment/snow_groomer_model.gd")

func _initialize() -> void: run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game,"snow_groomer")
	game._start_game()
	var job = game.snow_groomer_job
	assert(job.driving and job.pose_allowed(job.machine.transform))
	# Compare the shared track path with the independent pose calculation.
	Model.pose_tracks(job.tracks,1.234,1.234)
	var expected: Array[Transform3D] = []
	for index in Model.CLEATS:
		expected.append(job.tracks[0].multimesh.get_instance_transform(index))
	Model._pose_links(job.tracks[0],1.234)
	for index in Model.CLEATS:
		assert(expected[index].is_equal_approx(job.tracks[0].multimesh.get_instance_transform(index)))
	job.advance(Vector2(0,-1),.2)
	assert(job.machine.position.z < job.HOME.z)
	job.toggle_tiller()
	# Four overlapping passes cover the training rectangle.
	for z in [-4.5,-1.0,2.5,6.0]:
		job.machine.transform = Transform3D(Basis(Vector3.UP,-PI/2),Vector3(-12,0,z))
		job.speed = 3
		job.turn = 0
		for frame in 165: job.advance(Vector2(0,-1),.05)
	assert(job.completed, "Grooming passes must cover the field")
	var points: int = game.delivery_points
	var saved: Dictionary = job.checkpoint()
	assert(job.leave(true) and job.restore(saved) and job.completed and job.driving)
	assert(game.delivery_points == points)
	assert(not job.restore({"version":1,"position":Vector3.INF}))
	job.reset()
	assert(not job.completed and job.coverage.covered == 0)
	print("SNOW_GROOMER_JOB_PASS tracks driving grooming restore reset")
	game._finish_quit(false)
