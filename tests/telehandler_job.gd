extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game, "telescopic_handler")
	game._start_game()
	var job = game.telehandler_job
	assert(job.driving and not game.walker.visible)
	var home: Vector3 = job.machine.position
	for frame in 15: job.advance(Vector2(.6, -1), .05)
	assert(job.machine.position.distance_to(home) > .5)
	assert(job.knuckles[0].rotation.y < 0 and job.knuckles[1].rotation.y > 0)
	job.drive_speed = 0
	job.machine.rotation.y = 0
	var socket: Vector3 = job.forks.to_global(job.PALLET_SOCKET)
	job.machine.global_position += job.pallet.global_position - socket
	game.replace_building_bound(job.machine_bound, job.machine.global_transform * job.HULL)
	job.transfer()
	assert(job.attached and job.pallet.get_parent() == job.forks)
	job.toggle_lift()
	job.toggle_reach()
	var low: float = job.pallet.global_position.y
	for frame in 30: job.advance(Vector2.ZERO, .05)
	assert(job.lift > .3 and job.reach > 1 and job.pallet.global_position.y > low + 1)
	var saved: Dictionary = job.checkpoint()
	assert(job.leave(true))
	assert(job.restore(saved) and job.driving and job.attached)
	job.toggle_lift()
	for frame in 40: job.advance(Vector2.ZERO, .05)
	var bay: Vector3 = job.to_global(job.BAY)
	var shift: Vector3 = bay - job.pallet.global_position
	job.machine.global_position += Vector3(shift.x, 0, shift.z)
	game.replace_building_bound(job.machine_bound, job.machine.global_transform * job.HULL)
	var reward: int = game.delivery_points
	job.transfer()
	assert(job.delivered and not job.attached and game.delivery_points == reward + 25)
	job.transfer()
	assert(game.delivery_points == reward + 25)
	assert(job.restore(job.checkpoint()) and job.delivered)
	assert(job.leave(true) and game.walker.visible)
	job.restore(null, false)
	assert(not job.delivered and not job.attached and job.machine.position.is_equal_approx(job.HOME))
	print("TELEHANDLER_JOB_PASS boarding steering lift extension pallet reward save exit")
	game._finish_quit(false)
