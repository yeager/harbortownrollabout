extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game._select_gallery_activity(4)
	game._select_police_boat(true)
	game._refresh_dispatch()
	var activity = game.runaway_duck
	assert(game.phone.town_activity.visible)
	game.phone.open_button.pressed.emit()
	game.phone.town_activity.pressed.emit()
	assert(activity.stage == activity.Stage.SEARCHING and game.phone.current_job == activity.SEARCH)
	if not drive_to(game, Vector2(game.POLICE_BOAT_BERTH.x, 90), true, 1.0):
		quit(1)
		return
	if not drive_to(game, Vector2(activity.START.x + 3, 90), true, 1.0):
		quit(1)
		return
	assert(activity.stage == activity.Stage.TOWING and activity.towline.visible)
	assert(activity.ducklings.size() == 3 and activity.ducklings[2].visible)
	assert(game.phone.current_job == activity.TOW)
	if not drive_to(game, Vector2(79.65, 87), false, 1.0):
		quit(1)
		return
	if not drive_to(game, Vector2(79.65, game.POLICE_BOAT_BERTH.z), false, 0.9):
		quit(1)
		return
	for frame in 130:
		game._drive_launch(1.0 / 60)
		activity.advance(game, 1.0 / 60)
	assert(activity.stage == activity.Stage.HOME and game.police_boat_lights_on)
	assert(not activity.towline.visible and game.phone.messages.front() == activity.DONE)
	assert(game.phone.town_activity.visible)
	game.phone.open_button.pressed.emit()
	game.phone.town_activity.pressed.emit()
	assert(activity.stage == activity.Stage.SEARCHING and not activity.ducklings[0].visible)
	print("Duck rescue: drove from the landing to the duck and back, then replayed from the phone.")
	game._finish_quit(false)

func drive_to(game, target: Vector2, reverse: bool, radius: float) -> bool:
	var step := 1.0 / 60.0
	for frame in 2400:
		var offset := target - Vector2(game.launch.position.x, game.launch.position.z)
		if offset.length() <= radius:
			game.mouse_steering = 0.0
			game.mouse_gas = false
			game.mouse_brake = false
			return true
		var yaw: float = game.launch.rotation.y
		var heading := Vector2(sin(yaw), cos(yaw)) * (1.0 if reverse else -1.0)
		game.mouse_steering = clampf(heading.angle_to(offset) * (-2.4 if reverse else 2.4), -1.0, 1.0)
		game.mouse_gas = not reverse and game.launch_speed < 1.5
		game.mouse_brake = reverse
		game._drive_launch(step)
		game._update_moorings(step)
		game.runaway_duck.advance(game, step)
	printerr("Duck rescue missed ", target, " at ", game.launch.position)
	return false
