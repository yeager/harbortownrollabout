extends SceneTree

func _initialize() -> void:
	call_deferred("probe")

func probe() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game._change_seat()
	var points: Array[Vector3] = [Vector3(0,.68,0),Vector3(1.135,1.73,4.75),Vector3(-1.414,2.785,3.28),Vector3(-.5,2.8,1.3)]
	for alma in [false,true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		var original_scale: Vector3 = game.walker.global_basis.get_scale()
		for index in points.size():
			game.ferry_passenger = false
			game.ferry_walk.reset(game)
			game.wave_time = 11.0 + index
			game.ferry_delay = 0
			game._update_moorings(0)
			assert(game.ferry_walk.begin(game,points[index]))
			game.ferry_passenger = true
			game.ferry_exit_requested = index % 2 == 1
			game.ferry_walk.local_heading = .72
			game.ferry_walk.sync(game)
			var saved_point: Vector3 = game.ferry_walk.local_position
			var requested: bool = game.ferry_exit_requested
			game._save_checkpoint()
			assert(game.road_checkpoint.ferry_walk_v1.local_position.is_equal_approx(saved_point))
			game.ferry_walk.reset(game)
			game.ferry_passenger = false
			game.mode = "menu"
			game._resume_road_checkpoint()
			assert(game.ferry_passenger and game.ferry_walk.active)
			assert(game.ferry_walk.local_position.is_equal_approx(saved_point))
			assert(is_equal_approx(game.ferry_walk.local_heading,.72))
			assert(game.ferry_exit_requested == requested)
			assert(game.walker.global_basis.get_scale().is_equal_approx(original_scale))
			assert(game.ferry_walk.clear(game,game.ferry_walk.local_position))
			game._update_camera(0, true)
			var face: MeshInstance3D = game.walker.get_node("LocalPortrait")
			assert(game.walker.visible and face.is_visible_in_tree() and face.layers != 0)
			assert((face.layers & game.camera.cull_mask == 0) == (index in [0, 3]))
			if index in [0, 3]:
				for choice in [not alma, alma]:
					game.play_as_alma = choice
					game._apply_player_appearance()
					for part: VisualInstance3D in game.walker.find_children("*","VisualInstance3D",true,false):
						assert((part.layers & game.camera.cull_mask) == 0)
				await check_cabin_view(game, index)
			print("FERRY_RESUME_POINT_OK alma=",alma," point=",saved_point," deck=",game.ferry_walk.deck)
	# Older and malformed local records migrate onto supported lower-deck space.
	for value in [null,{"version":1,"local_position":Vector3(100,100,100),"heading":0.0,"deck":"promenade"}]:
		if value == null: game.road_checkpoint.erase("ferry_walk_v1")
		else: game.road_checkpoint.ferry_walk_v1 = value
		game._save_preferences("checkpoint")
		game.ferry_walk.reset(game)
		game.ferry_passenger = false
		game.mode = "menu"
		game._resume_road_checkpoint()
		assert(game.ferry_passenger and game.ferry_walk.active and game.ferry_walk.deck == "lower")
		assert(game.ferry_walk.clear(game,game.ferry_walk.local_position))
	game._save_checkpoint()
	var final_point: Vector3 = game.ferry_walk.local_position
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	assert(game.ferry_passenger and game.ferry_walk.active)
	assert(game.ferry_walk.local_position.is_equal_approx(final_point))
	assert(game.play_as_alma and game.ferry_walk.clear(game,final_point))
	print("FERRY_RESUME_OK: both avatars on saloon, stairs, promenade and wheelhouse; actual checkpoint reload; legacy and malformed safe migration")
	game._finish_quit(false)

func check_cabin_view(game, index: int) -> void:
	var up: Vector3 = game.ferry.global_basis.y.normalized()
	var forward: Vector3 = -game.walker.global_basis.z.normalized()
	var initial_angle: float = game.orbit_angle
	var initial_height: float = game.orbit_height
	for yaw: float in [0.0, PI / 2, -PI / 2, PI]:
		for lift: float in [-1.0, 1.0]:
			game.orbit_angle = yaw
			game.orbit_height = lift
			game._update_camera(0, true)
			var view: Vector3 = -game.camera.global_basis.z
			var horizontal := view.slide(up).normalized()
			assert(horizontal.distance_to(forward.rotated(up, yaw)) < .001)
			assert(absf(view.dot(up) - sin(lift * .15)) < .001, str("Cabin pitch at ", yaw, " is ", view.dot(up)))
			if DisplayServer.get_name() != "headless" and yaw == PI / 2:
				for frame in 4:
					await process_frame
				await RenderingServer.frame_post_draw
				var path := "user://cabin-%s-%s-%s.png" % [game.play_as_alma, index, lift]
				assert(root.get_texture().get_image().save_png(path) == OK)
	game.orbit_angle = initial_angle
	game.orbit_height = initial_height
	game._update_camera(0, true)
