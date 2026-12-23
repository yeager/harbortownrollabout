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
	assert(grader.driving and not game.walker.visible and not game.ambulance.visible)
	assert(grader.pose_allowed(grader.machine.transform), "Initial grader pose intersects a building bound")
	print("ROAD_GRADER_NEARBY_BOUNDS ", grader.nearby_bounds.size())
	assert(grader.snowplow.visible and is_equal_approx(grader.snowplow.position.y, grader.snowplow.get_meta("raised_y")))
	var plow_tip: Vector3 = grader.machine.to_local(grader.snowplow.to_global(Vector3(1.59, -.37, -.10)))
	assert(grader.HULL.has_point(plow_tip), "Grader collision hull misses the front plow")
	for frame in 70: grader.advance(Vector2(0, -1), .05)
	assert(grader.coverage.fraction(false) == 0.0, "Raised blade changed soil or sand")
	grader.machine.position = grader.HOME
	grader.drive_speed = 0.0
	grader.set_blade_lowered(true)
	assert(is_equal_approx(grader.snowplow.position.y, grader.snowplow.get_meta("raised_y")), "Summer plow must remain raised")
	for frame in 70: grader.advance(Vector2(0, -1), .05)
	assert(grader.coverage.fraction(false, 0) > 0.0, "Lowered blade did not grade soil")
	assert(grader.coverage.fraction(false, 1) == 0.0, "Soil pass graded distant sand")
	var soil: int = grader.coverage.earth_count[0]
	game.weather.season = 4
	game.weather.snow = 1.0
	grader._upload(true)
	assert(is_equal_approx(grader.snowplow.position.y, grader.snowplow.get_meta("working_y")), "Winter plow must lower with the blade")
	grader.machine.position = grader.HOME
	grader.drive_speed = 0.0
	for frame in 70: grader.advance(Vector2(0, -1), .05)
	assert(grader.coverage.snow_count > 0, "Winter blade pass did not clear snow")
	assert(grader.coverage.earth_count[0] == soil, "Winter pass changed saved soil progress")
	var saved: Dictionary = grader.checkpoint()
	assert(grader.leave(true))
	assert(grader.restore(saved) and grader.driving and grader.blade_lowered)
	assert(grader.coverage.snow_count > 0 and grader.coverage.earth_count[0] == soil)
	assert(not grader.restore({"version": 1, "position": Vector3.INF}))
	print("ROAD_GRADER_JOB_PASS earth_snow_blade_board_save_resume")
	game._finish_quit(false)
