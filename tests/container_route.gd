extends SceneTree

const STEP := 1.0 / 60.0

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready():
		await process_frame
	game.set_process(false)
	game.set_physics_process(false)
	game.vehicle_selector.get_child(game.CONTAINER_TRUCK).pressed.emit()
	game.start_button.pressed.emit()
	var job = game.container_jobs
	var starting_coins: int = game.wallet
	game.phone.town_activity.pressed.emit()
	for stage in [job.Stage.PICKUP, job.Stage.DELIVERY]:
		if job.stage != stage or not drive_to_bay(game, job):
			quit(1)
			return
		game._refresh_ui()
		game.phone.town_activity.pressed.emit()
		if not job.moving():
			printerr("The reached container bay did not accept the loading or unloading action.")
			quit(1)
			return
		job.advance(game, job.TOTAL_TIME + .01)
	if job.stage != job.Stage.DONE or game.wallet != starting_coins + 15:
		printerr("The container route did not finish its delivery and reward.")
		quit(1)
		return
	print("The container truck followed the game arrows from its parking bay to pickup and delivery.")
	game._finish_quit(false)

func drive_to_bay(game: Node3D, job: RefCounted) -> bool:
	var truck := game.ambulance as Node3D
	var destination: Vector3 = job.target()
	var target := Vector2(destination.x, destination.z)
	var start := truck.position
	var stopping := false
	for frame in range(2400):
		var position := Vector2(truck.position.x, truck.position.z)
		if not game.work_vehicle_yard.CONTAINER_APRON.has_point(position):
			printerr("The container truck left the asphalt apron at ", truck.position)
			return false
		stopping = stopping or position.distance_to(target) < job.ALIGN_RADIUS - .55
		var aim := target
		game._update_route_arrows()
		var arrow: Node3D = game.route_arrows[0]
		if arrow.visible:
			aim = Vector2(arrow.position.x, arrow.position.z)
			if not game.work_vehicle_yard.CONTAINER_APRON.has_point(aim):
				printerr("The container guide points out of the apron at ", aim)
				return false
		elif not stopping and position.distance_to(target) > job.ALIGN_RADIUS:
			printerr("The container guide disappeared before reaching the bay at ", truck.position)
			return false
		var forward := -truck.basis.z
		var reverse: bool = game.turn_preview.visible and game.turn_preview.text == game.tr("Reverse")
		var travel := Vector2(forward.x, forward.z) * (-1.0 if reverse else 1.0)
		var error := travel.angle_to(position.direction_to(aim))
		game.mouse_steering = clampf(error * (-2.6 if reverse else 2.6), -1.0, 1.0)
		if stopping:
			game.mouse_brake = game.speed > 0.0
			game.mouse_gas = game.speed < 0.0
		else:
			game.mouse_brake = reverse and (not game.brake_held or game.speed > .02)
			game.mouse_gas = not reverse and game.speed < 2.8
		game.street_signals.advance(STEP)
		game.tram.advance(STEP, false, 0.0, 0.0)
		game._update_traffic(STEP)
		game._drive(STEP)
		if job.ready(game):
			game.mouse_steering = 0.0
			game.mouse_gas = false
			game.mouse_brake = false
			print("Container leg ", job.stage, ": ", start, " to ", truck.position)
			return true
	printerr("Container truck could not reach ", target, " from ", truck.position)
	return false
