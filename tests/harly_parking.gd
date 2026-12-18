extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var failures := 0
	for alma in [false, true]:
		for side in [-1, 1]:
			game.mode = "menu"
			game.play_as_alma = alma
			game._apply_player_appearance()
			game._on_vehicle_selected(0)
			game._start_game()
			game._change_seat()
			var bike: Node3D = game.parked_cars[game.HARLY]
			var moped: Node3D = game.parked_cars[game.PUCH_DAKOTA]
			var home := bike.global_transform
			var approach := bike.to_global(Vector3(side * .85,0,-.12))
			approach.y = game._foot_height(approach.x,approach.z)
			if not game.walker.visible or not game._on_foot_clear(approach):
				print("Approach blocked ", approach)
				failures += 1
			game.walker.position = approach
			for attempt in 2:
				game._change_seat()
				if game.vehicle_index != game.HARLY or game.walker.visible or bike.visible or not moped.visible or not game.moped_pose.is_visible_in_tree():
					print("Mount failed ", alma, " ", side, " ", attempt, " vehicle ", game.vehicle_index)
					failures += 1
					break
				game._change_seat()
				if not game.walker.visible or not bike.visible or not game._on_foot_clear(game.walker.position) or not home.is_equal_approx(bike.global_transform):
					print("Dismount failed ", alma, " ", side, " ", attempt, " ", game.walker.position, " home ", home.origin, " parked ", bike.position)
					failures += 1
	print("Harly parking failures ", failures)
	game._finish_quit(false, int(failures != 0))
