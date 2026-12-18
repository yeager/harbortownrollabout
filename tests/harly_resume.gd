extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func fresh() -> Node3D:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	return game

func run() -> void:
	var game := fresh()
	game._on_vehicle_selected(game.HARLY)
	game._start_game()
	var car: Node3D = game.ambulance
	game.mouse_gas = true
	for frame in 64:
		game._process(1.0/60)
	game.mouse_gas = false
	var ride := car.global_transform
	for walking in [false, true]:
		if walking:
			game._change_seat()
		var foot: Vector3 = game.walker.position
		game._save_checkpoint()
		var saved: Dictionary = game.road_checkpoint
		if game.walker.visible != walking or not game._valid_checkpoint(saved) or saved.get("vehicle_key") != "harly":
			printerr("Incorrect saved rider state ", walking)
			game._finish_quit(false, 1)
			return
		game.queue_free()
		await process_frame
		game = fresh()
		game._resume_road_checkpoint()
		var bike: Node3D = game.parked_cars[game.HARLY] if walking else game.ambulance
		if game.mode != "playing" or game.vehicle_index != game.HARLY or game.walker.visible != walking \
				or not bike.visible or game.moped_pose.is_visible_in_tree() == walking \
				or bike.position.distance_to(ride.origin) > .001 or not bike.basis.z.is_equal_approx(ride.basis.z) \
				or (walking and game.walker.position.distance_to(foot) > .001):
			printerr("Resume mismatch walking=",walking," vehicle=",game.vehicle_index," bike=",bike.position," expected=",ride.origin," walker=",game.walker.position," expected=",foot)
			game._finish_quit(false, 1)
			return
	game._change_seat()
	var ok: bool = game.vehicle_index == game.HARLY and game.moped_pose.is_visible_in_tree() and not game.walker.visible
	print("Harly disk saves, seated and on foot, remount ", ok)
	game._finish_quit(false, int(not ok))
