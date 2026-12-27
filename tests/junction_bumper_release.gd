extends SceneTree
## Reproduce the first crossing of parcel_trip with the vintage car and traffic seed 2.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	seed(2)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._on_vehicle_selected(game.FOORD_T)
	game.start_button.pressed.emit()
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	var car := game.ambulance as Node3D
	var minimum_speed := 0.0
	var rebound_speed := 0.0
	var reverse_travel := 0.0
	var maximum_depth := 0.0
	for frame in 540:
		# Never ask for reverse. The bumper must make room for the turning car.
		game.mouse_gas = game.speed < 6.0
		var previous := car.position
		game._process(1.0 / 60.0)
		minimum_speed = minf(minimum_speed, game.speed)
		if game.junction_rebound:
			rebound_speed = minf(rebound_speed, game.speed)
		reverse_travel += maxf(0.0, previous.x - car.position.x)
		for item in game.traffic_data:
			if item.actor.is_visible_in_tree():
				var half := Vector2(item.width, item.length)
				maximum_depth = maxf(maximum_depth, game._traffic_footprint_depth(
					car.transform, game.player_half_size, item.actor.transform, half))
	print("Junction release at ", car.position, ", minimum speed ", minimum_speed,
		", reverse travel ", reverse_travel, ", maximum traffic penetration ", maximum_depth)
	if minimum_speed < -1.201 or minimum_speed >= 0.0 or reverse_travel < .05 or reverse_travel > 1.5:
		printerr("Expected a limited bumper rebound without reverse input")
		quit(1)
		return
	if maximum_depth > .001 or car.position.x < 5.0 or game.speed <= 0.0:
		printerr("The vintage car did not clear the crossing safely")
		quit(1)
		return
	# Replay the observed rebound on the clear side of the junction. Holding
	# the shared brake/reverse control must stop the car and keep it stopped.
	if rebound_speed >= 0.0:
		printerr("No automatic rebound was recorded")
		quit(1)
		return
	game.mouse_gas = false
	game.mouse_brake = true
	game.speed = rebound_speed
	game.junction_rebound = true
	var stopped_at := Vector3.INF
	for frame in 60:
		var before: float = game.speed
		game._process(1.0 / 60.0)
		if game.speed < before or game.speed > 0.0 or not game.brake_held:
			printerr("Braking a rebound accelerated the car or released the brake")
			quit(1)
			return
		if game.speed == 0.0 and not stopped_at.is_finite():
			stopped_at = car.position
		if stopped_at.is_finite() and not car.position.is_equal_approx(stopped_at):
			printerr("The car moved again while the brake was held")
			quit(1)
			return
	if not stopped_at.is_finite() or game.junction_rebound:
		printerr("Braking failed to settle the automatic rebound")
		quit(1)
		return
	print("Held brake stopped the rebound from ", rebound_speed, " m/s without reversing")
	game._finish_quit(false)
