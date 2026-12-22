extends SceneTree
## Capture the open cart at the avenue and both seated players at road height.
func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(832,468)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._on_vehicle_selected(game.GOLF_CART)
	game._start_game()
	game.time_mode = 0
	game._update_daylight(0.0)
	game.city_sun.rotation_degrees = Vector3(-49,58,0)
	for item in game.traffic_data + game.tram.road_cars + game.walker_data:
		if item.has("actor"): item.actor.hide()
	for parked in game.parked_cars: parked.hide()
	var car: Node3D = game.ambulance
	car.position = Vector3(-131,game._surface_height(-131,2.35),2.35)
	car.rotation.y = -PI*.5
	var views := [Vector3(.82,.30,-1),Vector3(.08,.11,-1),Vector3(-.87,.21,-.72)]
	for alma in [false,true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game._refresh_ui()
		game.ui.hide()
		for i in views.size():
			var aim := car.position+Vector3.UP*.958
			game.camera.position = aim+views[i].normalized()*5.82
			game.camera.fov = 33.0
			game.camera.look_at(aim)
			game.camera.current = true
			for frame in 3: await process_frame
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image()
			var size := img.get_size()
			img = img.get_region(Rect2i(0,(size.y-size.x/2)/2,size.x,size.x/2))
			if OS.has_environment("EVERYDAY_REVIEW"):
				img.save_png(OS.get_environment("EVERYDAY_REVIEW").path_join("cart-%s-%d.png" % [alma,i]))
			if i==0 and not alma:
				img.resize(256,128,Image.INTERPOLATE_LANCZOS)
				if img.save_png("res://vehicles/golf_cart_thumbnail.png") != OK:
					quit(1)
					return
	game._finish_quit(false)
