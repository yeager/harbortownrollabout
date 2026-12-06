extends SceneTree
## Run with godot --headless --script res://tests/pump_trip.gd -- 2
## Follow the displayed guidance from the real spawn while normal traffic advances.

const STEP := 1.0 / 60.0

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var traffic_seed := int(args[0]) if not args.is_empty() else 2
	seed(traffic_seed)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._on_vehicle_selected(game.PUMP_TRUCK)
	game.start_button.pressed.emit()
	var car := game.ambulance as Node3D
	var pad: Vector3 = game.ConstructionSite.PUMP_PAD
	var timer := 0.0
	var last := car.position
	var goal := Vector3.ZERO
	var reverse := false
	for frame in 18000:
		if frame % 12 == 0:
			game._update_route_arrows()
			reverse = game.turn_preview.visible and game.turn_preview.text == tr("Reverse")
			goal = Vector3.INF
			for arrow: Node3D in game.route_arrows:
				if arrow.visible:
					goal = arrow.position
					break
			if car.position.distance_to(pad) < .75 and car.basis.z.z > .95:
				break
		if goal.is_finite():
			var offset := goal - car.position
			offset.y = 0.0
			var desired := offset.normalized()
			var forward := car.basis.z * (1.0 if reverse else -1.0)
			var error := forward.signed_angle_to(desired, Vector3.UP)
			game.mouse_steering = clampf(error * (2.4 if reverse else -2.4), -1.0, 1.0)
			var desired_speed := 1.65 if reverse else lerpf(5.5, 1.6, clampf(absf(error) * 2.1, 0.0, 1.0))
			if car.position.distance_to(pad) < 3.0:
				desired_speed = minf(desired_speed, 1.1)
			game.mouse_brake = reverse and game.speed > -desired_speed and not (game.brake_held and is_zero_approx(game.speed))
			game.mouse_gas = not reverse and game.speed < desired_speed
		else:
			game.mouse_brake = false
			game.mouse_gas = false
		game._process(STEP)
		if car.position.distance_to(last) > .3:
			timer = 0
			last = car.position
		else:
			timer += STEP
		if timer > 16.0:
			printerr("Pump stalled at ", car.position, " heading ", -car.basis.z, " arrow ", goal, " with traffic seed ", traffic_seed)
			break
	game.mouse_brake = false
	game.mouse_gas = false
	for frame in 90:
		game._process(STEP)
	var balance: int = game.wallet
	var receipt := "Concrete pour complete."
	var receipts: int = game.phone.delivery_receipts.count(receipt)
	game._help_at_target()
	for frame in 640:
		game._process(STEP)
	var passed: bool = game.construction_site.pump_fill >= 1.0 and game.wallet == balance + 20 \
		and game.phone.delivery_receipts.count(receipt) == receipts + 1
	if passed:
		game._help_at_target()
		for frame in 180:
			game._process(STEP)
		passed = not game.pump_boom.blocks_driving() and game.wallet == balance + 20 \
			and game.phone.delivery_receipts.count(receipt) == receipts + 1
	print("Pump trip seed ", traffic_seed, " final position ", car.position, " fill ", game.construction_site.pump_fill,
		", payout ", game.wallet - balance, ", receipts ", game.phone.delivery_receipts.count(receipt) - receipts)
	if passed:
		game._finish_quit(false)
	else:
		quit(1)
