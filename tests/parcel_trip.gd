extends SceneTree
## Run from the project root with --headless --script res://tests/parcel_trip.gd -- 44 2
## Pass 57 for the Maybar chauffeur trip. The optional second argument is a traffic seed.
## Add --trace to print positions and route arrows.

const STEP := 1.0 / 60.0

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or not args[0].is_valid_int():
		printerr("Pass a parcel vehicle index")
		quit(2)
		return
	var traffic_seed := int(args[1]) if args.size() > 1 else 2
	var trace := args.has("--trace")
	seed(traffic_seed)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var selected := int(args[0])
	if selected < 0 or selected >= game.VEHICLE_NAMES_ALL.size():
		printerr("Unknown vehicle index: ", selected)
		quit(2)
		return
	game._on_vehicle_selected(selected)
	game.start_button.pressed.emit()
	if not game.phone.take_job.visible:
		printerr("No road job offered for ", game.VEHICLE_NAMES_ALL[selected])
		quit(2)
		return
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	var car := game.ambulance as Node3D
	var initial_wallet: int = game.wallet
	var initial_receipts: int = game.phone.delivery_receipts.size()
	var expected := PackedStringArray([game.phone.PARCEL_PICKUP_RECEIPT,
		game.phone.CLINIC_RECEIPT, game.phone.MARINA_RECEIPT])
	var reward := 30
	if selected == game.MAYBAR:
		expected = PackedStringArray([game.phone.LIMOUSINE_RECEIPT])
		reward = 20
	var goal := Vector3.INF
	var reverse := false
	var last := car.position
	var stalled := 0.0
	for frame in 27000:
		if game.mode == "complete":
			var receipts: PackedStringArray = game.phone.delivery_receipts.slice(initial_receipts)
			if receipts != expected or game.wallet != initial_wallet + reward:
				printerr(game.VEHICLE_NAMES_ALL[selected], " completed with unexpected mission status, receipts or reward")
				quit(1)
				return
			print(game.VEHICLE_NAMES_ALL[selected], " completed the full route with ", expected.size(), " receipt(s) and ", reward, " coins")
			quit(0)
			return
		var destination: Vector3 = game._mission_destination()
		var distance := Vector2(car.position.x - destination.x, car.position.z - destination.z).length()
		if frame % 8 == 0:
			game._update_route_arrows()
			reverse = game.turn_preview.visible and game.turn_preview.text == tr("Reverse")
			goal = Vector3.INF
			for arrow: Node3D in game.route_arrows:
				if arrow.visible:
					goal = arrow.position
					break
		game.mouse_gas = false
		game.mouse_brake = false
		if goal.is_finite() and distance > 1.3:
			var offset := goal - car.position
			offset.y = 0.0
			var heading := car.basis.z * (1.0 if reverse else -1.0)
			heading.y = 0.0
			var error := heading.normalized().signed_angle_to(offset.normalized(), Vector3.UP)
			game.mouse_steering = clampf(error * (2.4 if reverse else -2.4), -1.0, 1.0)
			var desired_speed := 1.6 if reverse else lerpf(6.0, 1.4, clampf(absf(error) * 2.1, 0.0, 1.0))
			desired_speed = minf(desired_speed, maxf(1.0, (distance - 0.8) * 0.8))
			game.mouse_gas = not reverse and game.speed < desired_speed
			game.mouse_brake = reverse and game.speed > -desired_speed and not (game.brake_held and is_zero_approx(game.speed))
		game._process(STEP)
		if trace and frame % 60 == 0:
			print("Stage ", game.mission_index, " at ", car.position, " heading ", -car.basis.z,
				" speed ", game.speed, " arrow ", goal, " lane ", game.navigator.remaining_lane.slice(0, 7))
		if car.position.distance_to(last) > .3:
			stalled = 0.0
			last = car.position
		else:
			stalled += STEP
		if stalled > 18:
			break
	printerr(game.VEHICLE_NAMES_ALL[selected], " stage ", game.mission_index, " at ", car.position, " target ", game._mission_destination(), " heading ", -car.basis.z, " guidance ", goal, " seed ", traffic_seed)
	if trace:
		print("Waiting for signal: ", game.waiting_for_signal,
			"; waiting for intersection: ", game.waiting_for_clear_crossing)
		if game.semitrailer:
			var trailer = game.semitrailer
			var step := -car.basis.z * .10
			var obstacles: Array[AABB] = game._road_obstacles(game._visible_parked_bounds())
			print("Trailer pose: ", trailer.last_pose,
				"; trailer contact in a straight 10 cm probe: ", game._semitrailer_hits_obstacle(step, obstacles))
			var predicted: Transform3D = trailer.predicted_pose(step)
			var predicted_bounds: AABB = predicted * trailer.local_bounds
			for obstacle in obstacles:
				if not predicted_bounds.intersects(obstacle):
					continue
				var previous_overlap: float = trailer.overlap_depth(trailer.last_pose, obstacle)
				var next_overlap: float = trailer.overlap_depth(predicted, obstacle)
				if next_overlap > previous_overlap + .00001:
					print("Road obstacle at ", obstacle.get_center(), " size ", obstacle.size,
						"; trailer overlap grows from ", previous_overlap, " to ", next_overlap)
		for item in game.traffic_data:
			if item.actor.position.distance_squared_to(car.position) < 16.0 ** 2:
				print("Nearby traffic: ", item.model.scene_file_path, " at ", item.actor.position,
					" speed ", item.speed, " heading ", -item.actor.basis.z)
	quit(1)
