extends SceneTree
## Run from the imported project with godot --headless --script res://tests/taxi_dispatch.gd

func _initialize() -> void:
	call_deferred("check_fare")

func check_fare() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.TAXI)
	game._start_game()
	game.camera_button.pressed.emit()
	if not game.cockpit_view:
		printerr("Taxi camera button did not enter the driver view")
		quit(1)
		return
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	assert(game.taxi_roof_diffuser.emission_enabled)
	var initial_wallet: int = game.wallet
	game.ambulance.position = game._mission_destination()
	var help_key := InputEventKey.new()
	help_key.pressed = true
	help_key.keycode = KEY_INSERT
	game._unhandled_key_input(help_key)
	if game._vehicle_payload() != 0:
		printerr("Insert should be inactive by default")
		quit(1)
		return
	game.find_child("InsertHelp", true, false).button_pressed = true
	game.phone.open_button.pressed.emit()
	for key in [KEY_SPACE, KEY_INSERT]:
		help_key.keycode = key
		game._unhandled_key_input(help_key)
		if game._vehicle_payload() != 0:
			printerr("A mission shortcut collected a passenger while the phone was open")
			quit(1)
			return
	game.phone.toggle()
	help_key.keycode = KEY_SPACE
	game._unhandled_key_input(help_key)
	if game._vehicle_payload() != 75.0:
		printerr("Incorrect passenger payload")
		quit(1)
		return
	assert(not game.taxi_roof_diffuser.emission_enabled)
	var dropoff: Vector3 = game._mission_destination()

	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	assert(not game.taxi_roof_diffuser.emission_enabled)
	if not game.cockpit_view:
		printerr("Taxi did not restore the driver view")
		quit(1)
		return
	game.camera_button.pressed.emit()
	if game.cockpit_view:
		printerr("Taxi camera button did not return to the exterior view")
		quit(1)
		return
	if game._vehicle_payload() != 75.0 or game._mission_destination() != dropoff:
		printerr("Lost current taxi fare after restart")
		quit(1)
		return

	game.paused = true
	game._on_vehicle_selected(game.BUS)
	if game.phone.current_job != "Collect passengers at the square.":
		printerr("Bus dispatch did not replace the taxi fare")
		quit(1)
		return
	game._on_vehicle_selected(game.TAXI)
	game.paused = false
	if game.phone.current_job != "Please take me to the marina." or game._mission_destination() != dropoff:
		printerr("Returning to the taxi lost the passenger's destination")
		quit(1)
		return

	# Drive past the marina and approach it again before requesting the handoff.
	game.traffic_data.clear()
	game.ambulance.position = dropoff + Vector3(2.35, 0, 7.0)
	game.ambulance.rotation.y = 0.0
	game._update_route_arrows()
	var marina_arrows := PackedVector3Array()
	for arrow: Node3D in game.route_arrows:
		if arrow.visible:
			marina_arrows.append(arrow.position)
	if marina_arrows.is_empty():
		printerr("Expected visible route guidance before reaching the marina")
		quit(1)
		return
	game.mouse_gas = true
	for frame in 180:
		game._drive(1.0 / 60.0)
		if game.ambulance.position.z < dropoff.z - 4.8:
			break
	game.mouse_gas = false
	if game.ambulance.position.z >= dropoff.z - 4.8 or game._at_target() or game.taxi_leg != 1 or game.wallet != initial_wallet:
		printerr("Driving past the marina must leave the passenger and fare active: ", game.ambulance.position, " target ", dropoff, " leg ", game.taxi_leg, " speed ", game.speed)
		quit(1)
		return
	game.speed = 0.0
	game.ambulance.rotation.y = PI
	game.mouse_gas = true
	for frame in 180:
		game._drive(1.0 / 60.0)
		if game._at_target():
			break
	game.mouse_gas = false
	game.speed = 0.0
	if not game._at_target() or game.taxi_leg != 1 or game.wallet != initial_wallet:
		printerr("Returning to the marina without a handoff changed the fare")
		quit(1)
		return
	TranslationServer.set_locale("sv")
	game.message_timer = 0
	game.gentle_driving = false
	game._refresh_ui()
	if not game.driving_hints.text.contains("Mellanslag / Insert för att hjälpa") or game.status_label.text != "Tryck på Mellanslag / Insert för att släppa av passageraren.":
		printerr("Unexpected Swedish driving or drop-off hint: ", game.status_label.text, " / ", game.driving_hints.text)
		quit(1)
		return
	help_key.keycode = KEY_INSERT
	game._unhandled_key_input(help_key)
	assert(game.taxi_roof_diffuser.emission_enabled)
	if game.wallet != initial_wallet + 15:
		printerr("Saved Insert binding did not complete the fare")
		quit(1)
		return
	game._help_at_target()
	if game.wallet != initial_wallet + 15 or game.phone.current_job != "A pupil is waiting at the square.":
		printerr("Expected one fare payment and the next school pickup")
		quit(1)
		return
	for expected_load in [35.0, 0.0]:
		game.ambulance.position = game._mission_destination()
		game._help_at_target()
		if expected_load > 0.0:
			game.ambulance.rotation.y = -PI * .5
			game._update_route_arrows()
			var school_arrows := 0
			for arrow: Node3D in game.route_arrows:
				if not arrow.visible:
					continue
				school_arrows += 1
				if arrow.position in marina_arrows:
					printerr("A marina route arrow stayed visible during the school fare")
					quit(1)
					return
			if school_arrows == 0:
				printerr("Expected visible guidance for the school fare")
				quit(1)
				return
		if game._vehicle_payload() != expected_load:
			printerr("Incorrect school fare payload at leg ", game.taxi_leg)
			quit(1)
			return
	game.queue_free()
	await process_frame
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	if game.taxi_leg != 4 or game.wallet != initial_wallet + 30 \
			or game.phone.delivery_receipts.count(game.phone.TAXI_RECEIPT) != 2:
		printerr("The saved school fare and payment did not restore together")
		quit(1)
		return
	for leg in range(4, 10):
		game.ambulance.position = game._mission_destination()
		game._help_at_target()
		var fares := floori((leg + 1) / 2.0)
		if game.taxi_leg != leg + 1 or game.wallet != initial_wallet + fares * 15 \
				or game.phone.delivery_receipts.count(game.phone.TAXI_RECEIPT) != fares:
			printerr("Incorrect taxi fare or receipt at leg ", leg + 1)
			quit(1)
			return
	if game.phone.current_job != "Taxi requested at the square." or game._vehicle_payload() != 0:
		printerr("The completed taxi rotation did not return to the first pickup")
		quit(1)
		return
	print("Taxi resumed the correct fare and completed the five-fare rotation with five receipts.")
	game._finish_quit(false)
