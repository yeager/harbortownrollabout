extends SceneTree

var output := OS.get_user_data_dir().path_join("lotten-review")
var game

func _initialize() -> void:
	call_deferred("review")

func snapshot(label: String, local_point: Vector3, heading: float, trip: float, wide := false) -> void:
	game.ferry_passenger = false
	game.ferry_exit_requested = false
	game.ferry_walk.reset(game)
	game.wave_time = trip
	game.ferry_delay = 0
	game.ferry_speed_factor = 1
	game._update_moorings(.5)
	if local_point.is_finite():
		assert(game.ferry_walk.begin(game,local_point), "Review pose has no real standing clearance: " + label)
		game.ferry_passenger = true
		game.ferry_walk.local_heading = heading
		game.ferry_walk.sync(game)
	else:
		var landing: int = 0 if trip < 29 else 1
		var z: float = game.FERRY_LANDINGS[landing] + game.ferry_access.SIGNS[landing] * 8
		game.walker.position = Vector3(68,game._foot_height(68,z),z)
		game.walker.rotation.y = PI if landing == 0 else 0
	game.orbit_angle = 0
	game.orbit_height = 0
	game._refresh_ui()
	game._update_camera(0,true)
	if wide:
		# These explicitly labeled inspection views complement the normal camera views.
		game.camera.global_position = game.ferry.position + Vector3(10,9,-16 if label.begins_with("north") or label.begins_with("underway") else 16)
		game.camera.look_at(game.ferry.position + Vector3(-1,1.8,0))
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image.get_size() == Vector2i(1280,720))
	assert(image.save_png(output.path_join(label + ".png")) == OK)
	print("LOTTEN_VIEW_OK ",label," position=",game.walker.position," camera=",game.camera.position)

func review() -> void:
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280,720)
	root.disable_3d = true
	DirAccess.make_dir_recursive_absolute(output)
	seed(74)
	game = load("res://main.tscn").instantiate()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(game)
	current_scene = game
	game._start_game()
	game._change_seat()
	root.disable_3d = false
	await snapshot("south-boarding-normal",Vector3.INF,0,1)
	await snapshot("south-jetty-inspection",Vector3.INF,0,1,true)
	await snapshot("saloon-normal",Vector3(0,.68,-2.5),PI,1)
	await snapshot("stairs-normal",Vector3(1.135,1.73,4.75),0,1)
	await snapshot("promenade-normal",Vector3(-1.414,2.785,3.28),0,1)
	await snapshot("wheelhouse-outbound-normal",Vector3(-.5,2.8,.46),-PI*.5,1)
	await snapshot("wheelhouse-return-normal",Vector3(-.5,2.8,.46),-PI*.5,30)
	await snapshot("north-boarding-normal",Vector3.INF,0,30)
	await snapshot("north-jetty-inspection",Vector3.INF,0,30,true)
	await snapshot("underway-gates-inspection",Vector3(0,.68,-5.2),0,12,true)
	game.play_as_alma = true
	game._apply_player_appearance()
	await snapshot("alma-saloon-normal",Vector3(0,.68,-2.5),PI,1)
	await snapshot("alma-promenade-normal",Vector3(-1.414,2.785,3.28),0,1)
	game.time_mode = 1
	game._update_daylight(0)
	await snapshot("south-boarding-night-normal",Vector3.INF,0,1)
	await snapshot("north-boarding-night-normal",Vector3.INF,0,30)
	game._finish_quit(false)
