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
	var socket: Vector3 = job.forks.to_global(job.PALLET_SOCKET)
	var pickup_z: float = job.machine.position.z + job.pallet.global_position.z - socket.z
	_drive_straight(job, pickup_z)
	job.transfer()
	if not job.attached:
		printerr("Pickup failed ",job.forks.to_global(job.PALLET_SOCKET).distance_to(job.pallet.global_position))
		quit(1)
		return
	job.toggle_lift()
	for frame in 30: job.advance(Vector2.ZERO, .05)
	_drive_straight(job, 2.1)
	var target := Vector3(5, 0, -3.5)
	for frame in 600:
		var local: Vector3 = job.machine.to_local(job.to_global(target))
		var distance := Vector2(local.x, local.z).length()
		if distance < .35: break
		var turn := clampf(atan2(local.x, -local.z) * 2.5, -1, 1)
		job.advance(Vector2(turn, -minf(1, distance * .65)), .05)
	for frame in 30: job.advance(Vector2.ZERO, .05)
	job.toggle_lift()
	for frame in 40: job.advance(Vector2.ZERO, .05)
	var error: float = job.pallet.global_position.distance_to(job.to_global(job.BAY))
	job.transfer()
	if not job.delivered:
		printerr("Delivery failed, pallet distance ",error," machine ",job.machine.position)
		quit(1)
		return
	print("TELEHANDLER_ROUTE_PASS driven pickup reverse turn delivery distance=",error)
	game._finish_quit(false)

func _drive_straight(job, target_z: float) -> void:
	for frame in 200:
		var error: float = target_z - job.machine.position.z
		var speed := clampf(-error * 1.6, -1.7, 3.0)
		job.advance(Vector2(0, -speed / (3.0 if speed > 0 else 1.7)), .05)
	for frame in 30: job.advance(Vector2.ZERO, .05)
