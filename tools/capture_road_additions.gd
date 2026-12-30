extends SceneTree
## Capture road cards at distinct street locations using the in-game driver and vehicle.
func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.disable_3d = true
	seed(634)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.TUK_TUK)
	await game._start_game()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	game.time_mode = 0
	game._update_daylight(0.0)
	game.city_sun.rotation_degrees = Vector3(-49,58,0)
	for item in game.traffic_data + game.tram.road_cars + game.walker_data:
		if item.has("actor"): item.actor.hide()
	for parked in game.parked_cars: parked.hide()
	var car: Node3D = game.ambulance
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.fov = 33.0
	cam.far = 85.0
	root.disable_3d = false
	# Street x, street z, target height and framing distance for the 2:1 crop.
	var shots := {
		game.TUK_TUK: Vector4(-8, 2.35, .94, 5.6),
		game.PERFORMANCE_4X4: Vector4(-91, -45.65, 1.03, 6.9),
		game.MOTOCROSS: Vector4(-252, 2.35, .91, 4.65),
		game.TRAIL_BUGGY: Vector4(-461, -45.65, .86, 5.25),
		game.MUSCLE_COUPE: Vector4(-134, 2.35, .76, 6.42),
		game.CLASSIC_PICKUP: Vector4(-279, 2.35, .97, 7.24),
		game.TRAIL_SUV: Vector4(-397, -42, 1.1, 7.1),
		game.GRAND_TOURER: Vector4(-69, 2.35, .76, 6.5),
		game.STAINLESS_COUPE: Vector4(-184, 2.35, .72, 5.86),
	}
	for id: int in shots:
		var key := String(game.VEHICLE_SCENES_ALL[id]).get_basename()
		if not OS.get_cmdline_user_args().is_empty() and not OS.get_cmdline_user_args().has(key.get_file()):
			continue
		var shot: Vector4 = shots[id]
		game.vehicle_index = id
		game._load_vehicle_model()
		game._refresh_ui()
		game.ui.hide()
		car.position = Vector3(shot.x,game._surface_height(shot.x,shot.y),shot.y)
		car.rotation.y = -PI*.5
		var aim := car.position + Vector3.UP*shot.z
		var angle := Vector3(1,.27,-1.25)
		cam.look_at_from_position(aim+angle.normalized()*shot.w*root.size.y*2/root.size.x,aim)
		cam.make_current()
		for frame in 4: await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		var size := img.get_size()
		img = img.get_region(Rect2i(0,(size.y-size.x/2)/2,size.x,size.x/2))
		if OS.has_environment("EVERYDAY_REVIEW"):
			img.save_png(OS.get_environment("EVERYDAY_REVIEW").path_join(key.get_file()+".png"))
		img.resize(256,128,Image.INTERPOLATE_LANCZOS)
		if img.save_png(key+"_thumbnail.png") != OK:
			quit(1)
			return
		print("Captured ", key)
	game._finish_quit(false)
