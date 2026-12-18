extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.weather.season_setting = 2
	game.weather.weather_setting = 2
	for second in 100:
		game.weather.tick(1.0)
	game._process(.016)
	var water = game.street_puddles
	print("Puddles ", water.pools.size(), " fill ", water.fill, " wheels ", game.player_wheels.size())
	var valid: bool = water.visible and not game.player_wheels.is_empty() and not water.pools.is_empty()
	if valid:
		var center: Vector3 = water.pools[0].get_center()
		for pool: AABB in water.pools:
			var c := pool.get_center()
			if absf(c.z) < 4 and c.x > -45 and c.x < -10:
				center = c
				break
		print("Testing ", center)
		var wheel: Node3D = game.player_wheels[0]
		var wheels: Array[Node3D] = [wheel]
		var vehicle: Node3D = game.ambulance
		vehicle.global_position += center - wheel.global_position
		vehicle.global_position.y = 0
		var pose := vehicle.global_transform
		var start := pose.translated(Vector3.LEFT * 3)
		valid = water.drive(start, pose, wheels, .2) and water.player.playing
		valid = valid and not water.drive(pose, pose, wheels, .4)
		valid = valid and not water.drive(pose.translated(Vector3.RIGHT * .1), pose, wheels, .01)
		var fast: float = water.player.volume_db
		valid = valid and water.drive(pose.translated(Vector3.RIGHT * 3), pose, wheels, 1.0)
		valid = valid and water.player.volume_db < fast
		vehicle.global_position += Vector3.LEFT * 8
		if DisplayServer.get_name() != "headless":
			game.camera.global_position = center + Vector3(3, 3, 5)
			game.camera.look_at(center)
			for i in 4:
				await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://puddles.png")
		vehicle.global_transform = pose
		game._change_seat()
		game.walker.position = center
		for alma in [false, true]:
			game.play_as_alma = alma
			game._apply_player_appearance()
			var contacts := 0
			for frame in 120:
				var previous: AudioStream = game.footstep.stream
				game._animate_steps(game.walker, 1.5 / 60.0, 1.0 / 60.0)
				if previous != game.footstep.stream:
					contacts += 1
					valid = valid and game.footstep.stream in game.PUDDLE_STEPS
			print("Puddle contacts ", contacts, " Alma ", alma)
			valid = valid and contacts >= 3
		valid = valid and not water.underfoot(center + Vector3.UP)
		for state in [Vector3(1,1,0), Vector3.ZERO]:
			water.update_weather(state.x, state.y, state.z)
			game._play_footstep(false, .7, false, center)
			valid = valid and game.footstep.stream in game.DRY_STEPS
			valid = valid and not water.visible and not water.drive(start, pose, wheels, .5)
	print("Puddle checks ", valid)
	game._finish_quit(false, int(not valid))
