extends SceneTree
## Capture the actual imported cars with the seated player and daylight town scenery.
func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(832, 468)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._start_game()
	game.time_mode = 0
	game._update_daylight(0.0)
	game.city_sun.rotation_degrees = Vector3(-49,58,0)
	for item in game.traffic_data + game.tram.road_cars + game.walker_data:
		if item.has("actor"): item.actor.hide()
	for parked in game.parked_cars: parked.hide()
	var sites := [Vector2(-225,2.35),Vector2(-469,-45.65),Vector2(-97,37.35),
		Vector2(-265,2.35),Vector2(-257,2.35),Vector2(-129,2.35),
		Vector2(-397,-42),Vector2(-80,-45.65),Vector2(-106,2.35),Vector2(-459,2.35)]
	for i in sites.size():
		var id: int = game.EVERYDAY[i]
		var car: Node3D = game.ambulance
		game.vehicle_index = id
		game._load_vehicle_model()
		game._refresh_ui()
		game.ui.hide()
		var site: Vector2 = sites[i]
		car.position = Vector3(site.x,game._surface_height(site.x,site.y),site.y)
		car.rotation.y = -PI*.5
		var angles := [Vector3(1.07,.293,-1),Vector3(0,.098,-1),Vector3(-1.32,.236,-1)]
		for view in (3 if OS.has_environment("EVERYDAY_REVIEW") else 1):
			var aim := car.position+Vector3.UP*1.0
			game.camera.position = aim+angles[view].normalized()*(4.15+game.VEHICLE_WHEELBASES[id])
			game.camera.fov = 34.0
			game.camera.look_at(aim)
			game.camera.current = true
			for frame in 2: await process_frame
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image()
			var size := img.get_size()
			img = img.get_region(Rect2i(0,(size.y-size.x/2)/2,size.x,size.x/2))
			var key := String(game.VEHICLE_SCENES_ALL[id]).get_basename()
			if OS.has_environment("EVERYDAY_REVIEW"):
				img.save_png(OS.get_environment("EVERYDAY_REVIEW").path_join("%s-%s.png" % [id,view]))
			if view != 0: continue
			img.resize(256,128,Image.INTERPOLATE_LANCZOS)
			if img.save_png(key+"_thumbnail.png") != OK:
				quit(1)
				return
			print("Captured ",key)
	game._finish_quit(false)
