extends SceneTree
## Follow the campsite route using the same inputs and collision checks as a player.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	TranslationServer.set_locale("sv")
	game._on_vehicle_selected(game.AIRSTRIM)
	game.start_button.pressed.emit()
	game.set_process(false)
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	assert(game.phone.current_job == game.AIRSTRIM_CAMP_TASK)
	assert(game.mission_label.text.contains("1 / 1"))
	var receipts: int = game.phone.delivery_receipts.size()
	var coins: int = game.wallet
	var stop: Vector3 = game._mission_destination()
	game.ambulance.rotation.y = -PI / 2
	game.ambulance.position = stop
	game.semitrailer.reset(deg_to_rad(20.0))
	assert(not game._at_target())
	game.semitrailer.reset()
	game.speed = 2.0
	assert(not game._at_target())
	game.speed = 0.0
	var path := PackedVector2Array()
	for i in range(121):
		path.append(game._airstrim_camp_curve(i / 120.0))
	for i in range(1, 41):
		path.append(game.AIRSTRIM_CAMP_STRAIGHT.lerp(game.AIRSTRIM_CAMP_STOP, i / 40.0))
	var entry: Vector2 = path[0]
	game.ambulance.rotation.y = -PI / 2
	game.ambulance.position = Vector3(entry.x, game._surface_height(entry.x, entry.y), entry.y)
	game.semitrailer.reset()
	game._update_route_arrows()
	assert(game.route_arrows[0].visible)
	# Use a point ahead of the nearest route sample to steer through the bend.
	var nearest := 0
	var max_angle := 0.0
	for frame in range(2700):
		var pos := Vector2(game.ambulance.position.x, game.ambulance.position.z)
		while nearest < path.size() - 1 and pos.distance_squared_to(path[nearest + 1]) < pos.distance_squared_to(path[nearest]):
			nearest += 1
		var goal := path[mini(nearest + 13, path.size() - 1)]
		var forward := -Vector2(game.ambulance.basis.z.x, game.ambulance.basis.z.z).normalized()
		var look := goal - pos
		var wheel_angle := atan2(2.0 * game.VEHICLE_WHEELBASES[game.AIRSTRIM] * forward.cross(look), look.length_squared())
		game.mouse_steering = clampf(wheel_angle / deg_to_rad(33.0), -1.0, 1.0)
		var remaining: float = game.AIRSTRIM_CAMP_STOP.x - pos.x
		var stopping := remaining < .43
		game.mouse_gas = not stopping and game.speed < 2.3
		game.mouse_brake = stopping and game.speed > .12
		game._update_traffic_signals(1.0 / 60.0)
		game._drive(1.0 / 60.0)
		max_angle = maxf(max_angle, absf(game.semitrailer.hitch.rotation.y))
		if game._at_target(): break
	game.mouse_gas = false
	game.mouse_brake = false
	if not game._at_target():
		printerr("The camper could not park from Stationsallén. Position: ", game.ambulance.position,
			", hitch angle: ", rad_to_deg(game.semitrailer.hitch.rotation.y), ", speed: ", game.speed)
		quit(1)
		return
	print("Caravan hitch angle at the campsite: ", rad_to_deg(game.semitrailer.hitch.rotation.y),
		" degrees. Maximum angle on approach: ", rad_to_deg(max_angle), " degrees.")
	game._update_arrival(game.HELP_DURATION + .05)
	assert(game.mode == "complete" and game.wallet == coins + 10)
	assert(game.phone.delivery_receipts.size() == receipts + 1 and game.phone.delivery_receipts[-1] == game.phone.CAMP_PARKING_RECEIPT)
	game._update_arrival(game.HELP_DURATION + .05)
	assert(game.wallet == coins + 10)
	print("Airstrim campsite checked from the real phone, with alignment, stationary pose, reward and receipt.")
	quit()
