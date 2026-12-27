extends SceneTree
## The same points on the rim must stay inside the palms through turns.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var worst := 0.0
	for index in [0, game.SWEEPER, game.SNOW_BLOWER, game.DOCTOR_CAR, game.DAM_PICKUP,
			game.FARM_TRACTOR, game.BUS, 2, game.WHEEL_LOADER, game.FAMILY_ESTATE]:
		game.paused = true
		game._on_vehicle_selected(index)
		game.paused = false
		assert(game.vehicle_index == index)
		for alma in [false, true]:
			game.play_as_alma = alma
			game._apply_player_appearance()
			game._refresh_ui()
			var actor: Node3D = game.road_driver
			var wheel: Node3D = game.cabin_wheel
			assert(actor.visible and wheel)
			var neutral: Array[Vector3] = []
			for angle in [0.0, 0.0, .85, .85, -.85, -.85, 0.0]:
				game.steering = angle
				game._drive(1.0 / 60.0)
				if angle != 0.0:
					assert(not wheel.basis.is_equal_approx(game.cabin_wheel_rest_basis))
				var pose := []
				for i in 2:
					var arm: Node3D = actor.get_meta("arms")[i]
					var grip: Vector3 = arm.get_node("Hand").to_global(game.PALM_GRIP)
					if neutral.size() < 2:
						neutral.append(wheel.to_local(grip))
					worst = maxf(worst, wheel.to_global(neutral[i]).distance_to(grip))
					for part: Node3D in [arm.get_child(0), arm.get_node("Forearm"), arm.get_node("Hand")]:
						pose.append([part, part.transform])
				assert(neutral[0].distance_to(neutral[1]) > .1)
				game._pose_driver_arms()
				for pair in pose:
					assert(pair[0].transform.is_equal_approx(pair[1]))
	assert(worst < .001)
	print("Ten vehicles, both profiles, maximum palm drift in metres ", worst)
	game._finish_quit(false)
