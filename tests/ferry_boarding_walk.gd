extends SceneTree

func _initialize() -> void:
	call_deferred("probe")

func walk_to(game, target: Vector3, aboard := false) -> void:
	var forward_action: String = "pad_forward" if game.tablet_controls else "ui_up"
	game.walking_velocity = Vector3.ZERO
	game.ferry_walk.velocity = Vector3.ZERO
	# Observe the released touch/stick between generated presses after alighting.
	game._process(.001)
	Input.action_press(forward_action)
	for frame in 900:
		var point: Vector3 = game.ferry_walk.local_position if aboard else game.walker.position
		var offset := Vector2(target.x - point.x, target.z - point.z)
		if offset.length() < .10: break
		var heading := atan2(-offset.x, -offset.y)
		if aboard: game.ferry_walk.local_heading = heading
		else: game.walker.rotation.y = heading
		game._process(.025)
		assert(not aboard or (game.ferry_passenger and game.ferry_walk.active))
	Input.action_release(forward_action)
	var reached: Vector3 = game.ferry_walk.local_position if aboard else game.walker.position
	print("WALK_ROUTE aboard=", aboard, " target=", target, " reached=", reached)
	assert(Vector2(reached.x-target.x, reached.z-target.z).length() < .12)
	assert(game.ferry_walk.clear(game,reached) if aboard else game._feet_supported(reached))

func await_open_gate(game, landing: int) -> void:
	for frame in 2600:
		if game.ferry_access.docked_at(game) == landing and game.ferry_access.opening[landing] >= .98: return
		game._process(.025)
	assert(false, "Lotten never arrived and opened the connected gate")

func probe() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game._change_seat()
	var forward_action: String = "pad_forward" if game.tablet_controls else "ui_up"
	for alma in [false,true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		var original_scale: Vector3 = game.walker.global_basis.get_scale()
		for landing in [0,1]:
			var sign_z: float = game.ferry_access.SIGNS[landing]
			var z: float = game.FERRY_LANDINGS[landing]
			game.walker.position = Vector3(54,game._foot_height(54,z),z)
			for point in [Vector3(60.5,0,z),Vector3(64.75,0,z),Vector3(64.75,0,z+sign_z*8),Vector3(68,0,z+sign_z*8),Vector3(68,0,z+sign_z*7.4)]:
				walk_to(game,point)
			await_open_gate(game,landing)
			Input.action_press(forward_action)
			game.walker.rotation.y = 0 if sign_z > 0 else PI
			for frame in 180:
				game._process(.025)
				if game.ferry_passenger: break
			Input.action_release(forward_action)
			assert(game.ferry_passenger and game.ferry_walk.active)
			if game.tablet_controls:
				assert(game.tablet_controls.walking.visible and game.tablet_controls.steering.visible)
				assert(not game.tablet_controls.pedals.visible and not game.tablet_scooter_button.visible)
			assert(game.walker.global_basis.get_scale().is_equal_approx(original_scale))
			if landing == 0:
				var route: Array[Vector3] = [Vector3(0,.68,-5.2),Vector3(0,.68,5.79),Vector3(1.135,.68,5.79),Vector3(1.135,2.785,3.28),Vector3(-1.414,2.785,3.28),Vector3(-1.414,2.785,.46),Vector3(-.5,2.8,.46),Vector3(-.5,2.8,1.30),Vector3(.68,2.8,1.30),Vector3(-.5,2.8,1.30),Vector3(-.5,2.8,.46),Vector3(-1.414,2.785,.46),Vector3(-1.414,2.785,-2.95),Vector3(0,2.785,-2.95),Vector3(-1.414,2.785,-2.95),Vector3(-1.414,2.785,3.28),Vector3(1.135,2.785,3.28),Vector3(1.135,.68,5.79),Vector3(0,.68,5.79)]
				for point in route: walk_to(game,point,true)
			# Wait inside the saloon so the inward gate has room to open.
			walk_to(game,Vector3(0,.68,sign_z*4.12),true)
			await_open_gate(game,landing)
			Input.action_press(forward_action)
			game.ferry_walk.local_heading = PI if sign_z > 0 else 0
			for frame in 240:
				game._process(.025)
				if not game.ferry_passenger: break
			Input.action_release(forward_action)
			assert(not game.ferry_passenger and not game.ferry_walk.active)
			assert(game._feet_supported(game.walker.position))
			assert(game.walker.global_basis.get_scale().is_equal_approx(original_scale))
			print("FERRY_WALK_END_OK landing=",landing," shore=",game.walker.position)
	print("FERRY_WALK_OK: ordinary approaches, both end gates, complete saloon, stairs, promenade, wheelhouse, supported alighting and unchanged scale")
	game._finish_quit(false)
