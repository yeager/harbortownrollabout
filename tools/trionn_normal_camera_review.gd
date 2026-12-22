extends SceneTree

var game
var farm
var output: String

func _initialize() -> void:
	call_deferred("review")

func capture(label: String) -> void:
	game._refresh_ui()
	game._update_entry_button()
	game._refresh_status()
	game._update_camera(0.0,true)
	for frame in 3: await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image.get_size() == Vector2i(1280,800))
	assert(image.save_png(output.path_join(label+".png")) == OK)
	print("TRIONN_NORMAL_CAMERA ",label," player=",game.walker.position," eye=",game.camera.position)

func review() -> void:
	assert(DisplayServer.get_name() != "headless")
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280,800)
	root.disable_3d = true
	output = OS.get_user_data_dir().path_join("trionn-normal-camera")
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
	farm = game.harvest_landmark
	game.walker.global_position = farm.combine.to_global(farm.CAB_LADDER_FOOT)
	game.walker.position.y = game._foot_height(game.walker.position.x,game.walker.position.z)
	var direction: Vector3 = farm.combine.global_position-game.walker.global_position
	game.walker.rotation.y = atan2(-direction.x,-direction.z)
	assert(farm.can_board())
	farm._process(.5)
	root.disable_3d = false
	for frame in 3: await process_frame
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280,800)
	await capture("approach-axel")
	game._change_seat()
	farm._process(.5)
	assert(farm.driving and not game.walker.visible and farm.operator.visible)
	assert(is_zero_approx(farm.cab_hinge.rotation.y))
	farm.cab_view = false
	await capture("exterior-axel")
	farm.cab_view = true
	await capture("driver-axel")
	game._look_around(Vector2(170,75))
	await capture("controls-axel")
	game.cockpit_look = Vector2.ZERO
	game._toggle_pause()
	game._select_player_profile(true,false)
	game._toggle_pause()
	assert(farm.driving and not game.walker.visible and farm.operator.visible)
	await capture("driver-alma")
	game._look_around(Vector2(170,75))
	await capture("controls-alma")
	game.cockpit_look = Vector2.ZERO
	farm.cab_view = false
	await capture("exterior-alma")
	# A valid full-load checkpoint isolates the normal view from route timing.
	var saved: Dictionary = farm.checkpoint()
	var cut: Array = []
	for index in farm.LOAD_TARGET: cut.append(Vector2i(index,0))
	saved.cut = cut
	saved.delivered = false
	saved.driving = true
	farm.restore(saved)
	assert(farm.driving and farm.loaded == farm.LOAD_TARGET and farm.barley_load.visible)
	await capture("loaded-exterior-alma")
	game._finish_quit(false)
