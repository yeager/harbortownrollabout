extends SceneTree

var game
var output: String

func _initialize() -> void:
	call_deferred("review")

func capture(landing: int, aboard: bool) -> void:
	game.ferry_passenger = false
	game.ferry_exit_requested = false
	game.ferry_walk.reset(game)
	game.wave_time = landing*29.0+1.0
	game.ferry_delay = 0.0
	game._update_moorings(.5)
	if aboard:
		assert(game.ferry_walk.begin(game,Vector3(0,.68,game.ferry_access.SIGNS[landing]*5.2)))
		game.ferry_passenger = true
	else:
		var z: float = game.FERRY_LANDINGS[landing]+game.ferry_access.SIGNS[landing]*8
		game.walker.position = Vector3(68,game._foot_height(68,z,-.28),z)
		game.walker.rotation.y = PI if landing == 0 else 0
	game._refresh_ui()
	game._update_camera(0,true)
	# Hold trip position while the real wave pose and its carried avatar advance.
	for frame in 1500:
		game.wave_time += 1.0/60
		game.ferry_delay += 1.0/60
		game._update_moorings(0)
		game._update_camera(1.0/60)
	assert(game.idle_camera_active,"Stationary wave motion prevented the idle view")
	for frame in 3: await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image.get_size() == Vector2i(1280,720))
	var label := ("south" if landing == 0 else "north")+"-"+("aboard" if aboard else "jetty")
	assert(image.save_png(output.path_join(label+".png")) == OK)
	print("LOTTEN_IDLE_VIEW ",label," eye=",game.camera.position)

func review() -> void:
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280,720)
	root.disable_3d = true
	output = OS.get_user_data_dir().path_join("lotten-idle-review")
	DirAccess.make_dir_recursive_absolute(output)
	seed(74)
	game = load("res://main.tscn").instantiate()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(game)
	game.restoring_radio = true
	game._start_game()
	game.radio_enabled = false
	game.restoring_radio = false
	game._sync_radio()
	game.time_mode = 2
	game.day_phase = .18
	game._update_daylight(0)
	game._change_seat()
	root.disable_3d = false
	for frame in 3: await process_frame
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280,720)
	for landing in [0,1]:
		await capture(landing,false)
		await capture(landing,true)
	game._finish_quit(false)
