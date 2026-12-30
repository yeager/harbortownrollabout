extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	seed(634)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var worst_grip := 0.0
	for alma in [false, true]:
		game.mode = "menu"
		game.play_as_alma = alma
		game._apply_player_appearance()
		game.vehicle_selector.get_child(game._road_card(game.TUK_TUK)).pressed.emit()
		game._start_game()
		game._process(1.0/60)
		assert(game.vehicle_index == game.TUK_TUK and game._city_car())
		assert(game.player_wheels.size() == 3 and game.front_knuckles.size() == 1)
		assert(game.rear_tire_contacts.size() == 2)
		assert(game.player_brake_lens and game.reverse_lens and game.player_brake_lens != game.reverse_lens)
		assert(game.driven_turn_signals.left.size() == 2 and game.driven_turn_signals.right.size() == 2)
		var fork := game.vehicle_model.find_child("Front fork", true, false) as Node3D
		var pivot: Node3D = game.front_knuckles[0]
		assert(fork.get_parent() == pivot)
		for steer in [-1.0, -.5, 0.0, .5, 1.0, 0.0]:
			game.mouse_steering = steer
			game.steering = steer
			game._process(1.0/60)
			var angle: float = -game.steering * deg_to_rad(33)
			assert(absf(game.steering - steer) < .06)
			assert(is_equal_approx(pivot.rotation.y, angle))
			assert(is_equal_approx(game.cabin_wheel.rotation.y, angle))
			for i in 2:
				var arm: Node3D = game.road_driver.get_meta("arms")[i]
				var grip: Node3D = game.cabin_wheel.get_node("Right grip" if i else "Left grip")
				var palm: Vector3 = arm.get_node("Hand").to_global(game.PALM_GRIP)
				worst_grip = maxf(worst_grip, palm.distance_to(grip.global_position))
		assert(worst_grip < .002)
		game._toggle_camera_view()
		game._update_camera(.016, true)
		assert(game.cockpit_view and not game.road_driver.visible)
		var eye: Vector3 = game.road_driver.get_node("Face").to_global(Vector3(0,.0139,-.1073))
		assert(eye.distance_to(game.camera.global_position) < .001)
		game._toggle_camera_view()
		assert(game.road_driver.visible)
		var body: Node3D = game.ambulance
		for distance in [.15, -.15]:
			var resting: Array[Basis] = []
			for wheel: Node3D in game.player_wheels:
				resting.append(wheel.global_basis)
			game._roll_wheels(game.player_wheels, distance, -body.global_basis.z)
			for i in 3:
				var wheel: Node3D = game.player_wheels[i]
				var radius: float = wheel.get_meta("radius")
				assert(absf(radius - .227) < .001)
				var tread := wheel.global_basis * resting[i].inverse() * Vector3.DOWN * radius
				assert(absf(tread.dot(body.global_basis.z) - radius * sin(distance / radius)) < .001)
		assert(is_zero_approx(fork.rotation.x))
		print("Tuk-tuk ", "Alma" if alma else "Axel", " maximum grip gap in metres ", worst_grip)

	var worst_contact := 0.0
	for z in [-45.65, 2.35]:
		for i in 200:
			var x := 50.0 + i * .25
			game.ambulance.position = Vector3(x, game._surface_height(x,z), z)
			game.ambulance.rotation.y = -PI*.5
			game._align_model_to_bridge(game.ambulance, game.vehicle_model, game.VEHICLE_WHEELBASES[game.TUK_TUK], game.player_wheels)
			for wheel: Node3D in game.player_wheels:
				var hub := wheel.global_position
				var slope: float = (game._bridge_rise(hub.x+.01,z) - game._bridge_rise(hub.x-.01,z)) / .02
				var foot := hub - Vector3(-slope,1,0).normalized() * float(wheel.get_meta("radius"))
				worst_contact = maxf(worst_contact, absf(foot.y - game._surface_height(foot.x,foot.z)))
	print("Tuk-tuk 1200 bridge contacts, maximum gap in metres ", worst_contact)
	assert(worst_contact < .001)
	game._finish_quit(false)
