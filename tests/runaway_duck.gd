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
	game.launch.position = activity.START + Vector3(3, 0, 0)
	activity.advance(game, 1.0 / 60)
	assert(activity.stage == activity.Stage.TOWING and activity.towline.visible)
	assert(activity.ducklings.size() == 3 and activity.ducklings[2].visible)
	assert(game.phone.current_job == activity.TOW)
	game.launch.position = game.POLICE_BOAT_BERTH
	game.launch_speed = 0
	for frame in 130:
		activity.advance(game, 1.0 / 60)
	assert(activity.stage == activity.Stage.HOME and game.police_boat_lights_on)
	assert(not activity.towline.visible and game.phone.messages.front() == activity.DONE)
	assert(game.phone.town_activity.visible)
	game.phone.town_activity.pressed.emit()
	assert(activity.stage == activity.Stage.SEARCHING and not activity.ducklings[0].visible)
	print("Duck rescue: phone, towline, ducklings, return, escort and replay verified.")
	game._finish_quit(false)
