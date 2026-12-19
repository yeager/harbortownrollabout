extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(3)
	await game._start_game()
	game.set_process(false)
	game.allow_crashes = false
	var car: Dictionary = game.traffic_data[1]
	game.traffic_data.clear()
	var sweeper: Node3D = game.street_sweeper.vehicle
	var failures := 0
	for player in [true, false]:
		game.ambulance.visible = player
		if not player:
			game.traffic_data.append(car)
		for heading in [1, -1]:
			var direction: Vector3 = Vector3.RIGHT * heading
			var start := Vector3(69, game._surface_height(69, -48), -48)
			for state in ["same", "below", "hidden"]:
				var route := Curve3D.new()
				route.add_point(start)
				route.add_point(start + direction * 24)
				car.route = route
				car.distance = 0.0
				car.speed = 3.0
				game._place_traffic(car)
				game.ambulance.transform = Transform3D(Basis.looking_at(direction), start)
				game.speed = 3
				game.mouse_gas = true
				sweeper.transform = Transform3D(Basis.looking_at(direction), start + direction * 6)
				sweeper.visible = state != "hidden"
				if state == "below":
					sweeper.position.y = 0
				for frame in 75:
					if player:
						game._drive(1.0 / 60)
					else:
						game._update_traffic(1.0 / 60)
				var travel: float = direction.dot(game.ambulance.position - start) if player else car.distance
				print("Player ", player, " heading ", heading, " ", state, " travel ", travel)
				if travel < 0 or (travel > 2.1 if state == "same" else travel < 3.5):
					failures += 1
	print("Sweeper deck failures ", failures)
	game._finish_quit(false, int(failures != 0))
