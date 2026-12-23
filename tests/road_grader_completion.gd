extends SceneTree

func _initialize() -> void:
	probe.call_deferred()

func probe() -> void:
	var game: Node3D = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.mode = "menu"
	game.workplace_activities.select(game, "road_grader")
	game._start_game()
	var grader = game.road_grader_job
	grader.set_blade_lowered(true)
	var first_reward: int = game.delivery_points
	_drive_all_lanes(grader)
	assert(grader.completed_earth and grader.coverage.complete(false), "Both soil and sand must be graded")
	assert(game.delivery_points == first_reward + 25, "Earth mission must reward exactly once")
	_drive_all_lanes(grader)
	assert(game.delivery_points == first_reward + 25, "Repeating the earth pass duplicated its reward")
	game.weather.season = 4
	game.weather.snow = 1.0
	_drive_all_lanes(grader)
	print("GRADER_WINTER_COVERAGE ", grader.coverage.fraction(true), " nearby=", grader.nearby_bounds.size())
	assert(grader.completed_snow and grader.coverage.complete(true), "Winter lane must be cleared")
	assert(game.delivery_points == first_reward + 50, "Winter mission must reward exactly once")
	var saved: Dictionary = grader.checkpoint()
	assert(grader.leave(true))
	assert(grader.restore(saved) and grader.driving and grader.completed_earth and grader.completed_snow)
	_drive_all_lanes(grader)
	assert(game.delivery_points == first_reward + 50, "Restored winter progress duplicated its reward")
	print("ROAD_GRADER_COMPLETION_PASS soil_sand_snow_one_reward_each_save_resume")
	game._finish_quit(false)

func _drive_all_lanes(grader) -> void:
	for lane in 10:
		grader.machine.position = Vector3(-13.2 + lane * 2.93, 0, 9)
		grader.machine.rotation.y = 0.0
		grader.drive_speed = 0.0
		grader.steering = 0.0
		for frame in 140: grader.advance(Vector2(0, -1), .05)
