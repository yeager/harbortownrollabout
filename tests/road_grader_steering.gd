extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game: Node3D = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game, "road_grader")
	game._start_game()
	var grader = game.road_grader_job
	grader.driving = true
	grader.operator.show()
	var neutral_hand: Vector3 = grader.operator.get_meta("arms")[0].get_node("Hand").global_position
	for angle in [.45, -.45, 0.0]:
		grader.steering = angle
		grader._pose_steering()
		for pivot: Node3D in grader.front_knuckles:
			assert(is_equal_approx(pivot.rotation.y, -angle))
		var expected: Basis = grader.steering_rest * Basis(grader.WHEEL_AXIS, -angle * 2.4)
		assert(grader.steering_wheel.basis.is_equal_approx(expected))
		for arm: Node3D in grader.operator.get_meta("arms"):
			var hand := arm.get_node("Hand") as Node3D
			var grip: Vector3 = grader.steering_wheel.to_global(Vector3.RIGHT * signf(arm.position.x) * .19)
			assert(hand.to_global(game.PALM_GRIP).distance_to(grip) < .001)
		if angle != 0:
			assert(grader.operator.get_meta("arms")[0].get_node("Hand").global_position.distance_to(neutral_hand) > .05)
	print("ROAD_GRADER_STEERING_PASS wheels wheel palms")
	game._finish_quit(false)
