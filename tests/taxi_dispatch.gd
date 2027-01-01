extends SceneTree
## Run from the imported project with godot --headless --script res://tests/taxi_dispatch.gd

func _initialize() -> void:
	call_deferred("check_fare")

func check_seated_fare(game: Node3D, expected_scale: float) -> void:
	var group := game.vehicle_model.get_node_or_null("TaxiFareOccupant") as Node3D
	assert(group and group.is_visible_in_tree() and group.get_child_count() == 1)
	var rider := group.get_child(0) as Node3D
	assert(is_equal_approx(rider.scale.x, expected_scale))
	var cabin := game.ambulance as Node3D
	var hip := cabin.to_local(rider.to_global(Vector3(0, .66, 0)))
	assert(hip.x > .25 and hip.z > .80)
	var nearest := INF
	var front_back := INF
	var seats: Array[Node] = game.vehicle_model.find_children("Seat cushion*", "MeshInstance3D", true, false)
	seats.append_array(game.vehicle_model.find_children("Contoured seat back*", "MeshInstance3D", true, false))
	for part: MeshInstance3D in seats:
		var bounds := (cabin.global_transform.affine_inverse() * part.global_transform) * part.get_aabb()
		var top := bounds.get_center()
		top.y = bounds.end.y
		if String(part.name).begins_with("Seat cushion"):
			if hip.z >= bounds.position.z and hip.z <= bounds.end.z:
				nearest = minf(nearest, Vector2(top.x - hip.x, top.y - hip.y).length())
		elif bounds.get_center().z < hip.z and absf(bounds.get_center().x - hip.x) < .20:
			for leg: MeshInstance3D in rider.find_children("Bent trouser leg", "MeshInstance3D", true, false):
				var leg_bounds := (cabin.global_transform.affine_inverse() * leg.global_transform) * leg.get_aabb()
				front_back = minf(front_back, leg_bounds.position.z - bounds.end.z)
	assert(nearest < .02, "Taxi fare must sit on the rear cushion")
	assert(not is_inf(front_back) and front_back > .25, "Taxi fare's legs must clear the front seat")

	check_fare_headroom(cabin, game.vehicle_model, rider)


func check_fare_headroom(cabin: Node3D, model: Node3D, rider: Node3D) -> void:
	var to_cabin := cabin.global_transform.affine_inverse()
	var face := rider.get_node("Face") as MeshInstance3D
	var head := (to_cabin * face.global_transform) * face.get_aabb()
	var hair := rider.get_node_or_null("Hair") as MeshInstance3D
	if hair and hair.is_visible_in_tree():
		head = head.merge((to_cabin * hair.global_transform) * hair.get_aabb())
	var roof := model.find_child("Roof and cabin", true, false) as MeshInstance3D
	assert(roof, "Taxi roof mesh is missing")
	var to_roof := roof.global_transform.affine_inverse() * cabin.global_transform
	var to_cabin_from_roof := to_roof.affine_inverse()
	var faces := roof.mesh.get_faces()
	var minimum := INF
	var hit_count := 0
	for x in [.15, .5, .85]:
		for z in [.15, .5, .85]:
			var sample := head.position + head.size * Vector3(x, .5, z)
			var start := to_roof * sample
			var finish := to_roof * Vector3(sample.x, head.end.y + .5, sample.z)
			var clearance := INF
			for i in range(0, faces.size(), 3):
				var hit: Variant = Geometry3D.segment_intersects_triangle(start, finish,
					faces[i], faces[i + 1], faces[i + 2])
				if hit != null:
					clearance = minf(clearance, (to_cabin_from_roof * hit).y - head.end.y)
			if not is_inf(clearance):
				hit_count += 1
				minimum = minf(minimum, clearance)
	assert(hit_count == 9 and minimum > .01,
		"Taxi fare headroom: %d/9 roof hits, minimum %.3f m" % [hit_count, minimum])
	print("Taxi fare headroom: %d/9 roof hits, minimum %.3f m" % [hit_count, minimum])


func check_grips(game) -> void:
	var wheel: Node3D = game.cabin_wheel
	var original: bool = game.play_as_alma
	for alma in [false, true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game._refresh_ui()
		assert(game.road_driver.is_visible_in_tree())
		var arms: Array = game.road_driver.get_meta("arms")
		assert(arms.size() == 2)
		for step in range(-10, 11):
			wheel.basis = game.cabin_wheel_rest_basis * Basis(game.cabin_wheel_axis, -step * .12)
			game._pose_driver_arms(true)
			for index in 2:
				var hand: Node3D = arms[index].get_node("Hand")
				var grip := wheel.to_global(Vector3.RIGHT * game.grip_radius * (-1 if index == 0 else 1))
				assert(hand.to_global(game.PALM_GRIP).distance_to(grip) < .005)
	wheel.basis = game.cabin_wheel_rest_basis
	game.play_as_alma = original
	game._apply_player_appearance()
	game._refresh_ui()
	print("Taxi driver grips verified at 21 angles for both drivers.")


func check_dashboard(game) -> void:
	var cluster = game.taxi_instruments
	assert(cluster and cluster.speed == game.taxi_speed_needle)
	var wheel: Node3D = game.cabin_wheel
	var panel: Node3D = cluster.speed.get_parent()
	var print_layer := panel.get_node("Taxi dial printing") as MeshInstance3D
	assert(print_layer.mesh.get_surface_count() == 1)
	assert(panel.find_children("Taxi instrument graduation*", "GeometryInstance3D", true, false).is_empty())
	var centre: float = (cluster.speed.position.x + cluster.revs.position.x) * .5
	assert(absf(panel.to_local(wheel.global_position).x - centre) < .001)
	var column := panel.get_node("Taxi steering column") as MeshInstance3D
	assert(column.to_global(Vector3.UP * column.get_aabb().size.y * .5).distance_to(wheel.global_position) < .001)
	for kmh in [-24., 0., 50., 120., 240., 260.]:
		game._update_road_speed_needles(kmh / 3.6)
		var expected := deg_to_rad(270.0 * minf(absf(kmh) / 240., 1.))
		assert(absf(angle_difference(cluster.speed.rotation.z, expected)) < .0001)
	game._update_road_speed_needles(0.)
	var idle: float = cluster.revs.rotation.z
	cluster.update(0, 1)
	assert(cluster.revs.rotation.z > idle)
	cluster.update(0, 0)
	game._update_camera(.05, true)
	var rim := wheel.find_child("Steering wheel rim*", true, false) as MeshInstance3D
	var faces := rim.mesh.get_faces()
	var eye: Vector3 = rim.to_local(game.camera.global_position)
	for mark in 7:
		var angle := deg_to_rad(-135 + mark * 45)
		var offset := Vector3.UP.rotated(Vector3.BACK, angle) * .0262
		var point := rim.to_local(cluster.speed.to_global(offset))
		for j in range(0, faces.size(), 3):
			assert(Geometry3D.segment_intersects_triangle(eye, point, faces[j], faces[j+1], faces[j+2]) == null,
				"Wheel rim obscures the %d km/h label" % (mark * 40))
	print("Taxi panel centred, seven scale labels clear of the rim, speed and load verified.")


func check_fare() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.TAXI)
	game._start_game()
	check_grips(game)
	game.camera_button.pressed.emit()
	if not game.cockpit_view:
		printerr("Taxi camera button did not enter the driver view")
		quit(1)
		return
	check_dashboard(game)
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
	var pickup: Vector3 = game._mission_destination()
	var passenger_position: Vector3 = game.passenger.position
	assert(game.passenger.visible and game._vehicle_payload() == 0.0)
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	# Keep the saved curbside pose clear so traffic recovery cannot move the taxi.
	game.traffic_data.clear()
	var resume := game.find_child("ResumeCheckpoint", true, false) as Button
	assert(resume != null and resume.visible)
	resume.pressed.emit()
	assert(game.passenger.visible and game.passenger.position.is_equal_approx(passenger_position))
	assert(game._vehicle_payload() == 0.0 and game._mission_destination() == pickup)
	assert(game.wallet == initial_wallet and game.taxi_roof_diffuser.emission_enabled)
	assert(game._at_target(), "Restored taxi must be able to pick up at the saved stop: %s vs %s" % [game.ambulance.position, pickup])
	print("Taxi resumed at the pickup with its passenger still waiting and no fare paid.")
	help_key.keycode = KEY_SPACE
	game._unhandled_key_input(help_key)
	assert(game.passenger_door.playing and game.passenger_door.stream == preload("res://audio/taxi_board.wav"))
	var rear_seat: Vector3 = game.vehicle_model.to_local(game.passenger_door.global_position)
	assert(rear_seat.z < -.8 and rear_seat.x < -.3)
	if game._vehicle_payload() != 75.0:
		printerr("Incorrect passenger payload")
		quit(1)
		return
	assert(not game.taxi_roof_diffuser.emission_enabled)
	check_seated_fare(game, .42)
	var dropoff: Vector3 = game._mission_destination()

	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	assert(not game.passenger_door.playing)
	check_seated_fare(game, .42)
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
	assert(not game.vehicle_model.get_node("TaxiFareOccupant").visible)
	assert(game.passenger_door.playing and game.passenger_door.stream == preload("res://audio/taxi_leave.wav"))
	game.passenger_door.stop()
	if game.wallet != initial_wallet + 15:
		printerr("Saved Insert binding did not complete the fare")
		quit(1)
		return
	game._help_at_target()
	assert(not game.passenger_door.playing)
	if game.wallet != initial_wallet + 15 or game.phone.current_job != "A pupil is waiting at the square.":
		printerr("Expected one fare payment and the next school pickup")
		quit(1)
		return
	for expected_load in [35.0, 0.0]:
		game.ambulance.position = game._mission_destination()
		game._help_at_target()
		var cue := preload("res://audio/taxi_board.wav") if expected_load > 0.0 else preload("res://audio/taxi_leave.wav")
		assert(game.passenger_door.playing and game.passenger_door.stream == cue)
		if expected_load > 0.0:
			check_seated_fare(game, .36)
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
	print("Taxi resumed the correct fare and completed the five-fare rotation with seated adult and pupil checks.")
	game._finish_quit(false)
