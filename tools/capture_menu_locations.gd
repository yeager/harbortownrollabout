extends SceneTree

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	assert(DisplayServer.get_name() != "headless")
	root.size = Vector2i(1280, 720)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	for frame in 20:
		await process_frame
	game._start_game()
	game.time_mode = 0
	game._update_daylight(0.0)
	for frame in 10:
		await process_frame
	game.set_process(false)
	game.set_physics_process(false)
	game.ui.hide()
	# Keep the town scenery but remove transient road users from portraits.
	for item in game.traffic_data:
		if item.has("actor"): item.actor.visible = false
	for item in game.walker_data:
		if item.has("actor"): item.actor.visible = false
	var out := OS.get_environment("MENU_CAPTURE_OUT")
	assert(not out.is_empty())
	DirAccess.make_dir_recursive_absolute(out)
	var count: int = game.VEHICLE_NAMES_ALL.size()
	var sites := [Vector2(-485, 2.35), Vector2(-455, 2.35), Vector2(-425, 2.35), Vector2(-395, 2.35), Vector2(-365, 2.35), Vector2(-335, 2.35), Vector2(-305, 2.35), Vector2(-275, 2.35), Vector2(-245, 2.35), Vector2(-215, 2.35), Vector2(-185, 2.35), Vector2(-155, 2.35), Vector2(-125, 2.35), Vector2(-95, 2.35), Vector2(-65, 2.35), Vector2(-35, 2.35), Vector2(-5, 2.35), Vector2(25, 2.35), Vector2(-20, 2.35), Vector2(-10, 2.35)]
	for index in range(count):
		var only := OS.get_environment("MENU_CAPTURE_ONLY")
		if not only.is_empty() and not ("," + only + ",").contains(",%d," % index): continue
		var car: Node3D = game.ambulance
		game.vehicle_index = index
		game._load_vehicle_model()
		# Gameplay seats the driver during UI refresh after a vehicle switch.
		game._refresh_ui()
		game.ui.hide()
		var site: Vector2 = sites[index % sites.size()]
		if index == 39: site = Vector2(-155, 2.35)
		if index == 55: site = Vector2(-95, 2.35)
		if index == 52: site = Vector2(-365, 2.35)
		if index == 51: site = Vector2(-365, 2.35)
		if index == 58: site = Vector2(-185, 2.35)
		if index == 20: site = Vector2(-485.0, -45.65)
		if index == 22: site = Vector2(-445.0, -45.65)
		if index == 23: site = Vector2(-415.0, -45.65)
		if index == 24: site = Vector2(-395.0, -53.50)
		if index == 25: site = Vector2(-375.0, -53.50)
		if index == 26: site = Vector2(-355.0, -53.50)
		if index == 28: site = Vector2(-305.0, -53.50)
		if index == 29: site = Vector2(-285.0, -53.50)
		if index == 30: site = Vector2(-265.0, -53.50)
		if index == 33: site = Vector2(-195.0, -53.50)
		if index == 35: site = Vector2(-145.0, -45.65)
		if index == 36: site = Vector2(-125.0, -45.65)
		if index == 37: site = Vector2(-105.0, -45.65)
		if index == 38: site = Vector2(-85.0, -45.65)
		if index == 39: site = Vector2(-65.0, -45.65)
		if index == 40: site = Vector2(-485.0, 32.65)
		if index == 41: site = Vector2(-465.0, 32.65)
		if index == 42: site = Vector2(-445.0, 32.65)
		if index == 45: site = Vector2(-375.0, 29.50)
		if index == 46: site = Vector2(-355.0, 29.50)
		if index == 47: site = Vector2(-325.0, 29.50)
		if index == 48: site = Vector2(-305.0, 29.50)
		if index == 49: site = Vector2(-285.0, 29.50)
		if index == 50: site = Vector2(-265.0, 29.50)
		if index == 55: site = Vector2(-145.0, 37.35)
		if index == 56: site = Vector2(-125.0, 37.35)
		if index == 57: site = Vector2(-105.0, 37.35)
		if index == 58: site = Vector2(-85.0, 37.35)
		if index == 60: site = Vector2(-470.0, 2.35)
		if index == 61: site = Vector2(-440.0, 2.35)
		if index == 62: site = Vector2(-410.0, 2.35)
		if index == 63: site = Vector2(-380.0, 2.35)
		if index == 64: site = Vector2(-350.0, 2.35)
		if index == 65: site = Vector2(-320.0, 2.35)
		if index == 27: site = Vector2(-100.0, 37.35)
		if index == 31: site = Vector2(-505.0, -45.65)
		if index == 32: site = Vector2(-110.0, 37.35)
		if index == 34: site = Vector2(-450.0, -48.00)
		if index == 43: site = Vector2(-475.0, 32.65)
		if index == 44: site = Vector2(-135.0, -45.65)
		if index == 51: site = Vector2(-100.0, -45.65)
		if index == 52: site = Vector2(-80.0, -45.65)
		if index == 53: site = Vector2(-215.0, -53.50)
		if index == 54: site = Vector2(-80.0, 37.35)
		if index == 21: site = Vector2(-470.0, -45.65)
		if index == 19: site = Vector2(-135.0, 37.35)
		car.global_position = Vector3(site.x, game._surface_height(site.x, site.y), site.y)
		for other in game.parked_cars:
			other.visible = false
		car.visible = true
		var pos := car.global_position
		var d: float = 3.5 + game.VEHICLE_WHEELBASES[index] * 0.9
		if index in [5, 34, 49]: d *= 1.3
		if index == 52: d *= 3.0
		if index == 51: d *= 2.6
		if index == 64: d *= 1.6
		var offsets := [Vector3(-1, .40, -1), Vector3(1, .42, -1), Vector3(-1, .38, 1), Vector3(1, .45, 1)]
		game.camera.global_position = pos + offsets[0].normalized() * d
		game.camera.fov = 52.0
		var aim := pos + Vector3.UP * 1.4
		if index == 36:
			# Frame the front apron and leave room for the basket after cropping.
			game.camera.global_position = pos + Vector3(1, .41, -1.12).normalized() * d * 1.12
			aim = pos + Vector3.UP * 1.66
		if index == 17:
			# Leave room for the horns after the 2:1 crop.
			game.camera.global_position = pos + Vector3(-1, .57, -1).normalized() * d * 1.26
			aim = pos + Vector3.UP * 1.78
		if index in [15, 45]:
			game.camera.global_position = pos + Vector3(-1, .42, 1).normalized() * d
			aim = pos + Vector3.UP * .72
		if index == 60:
			# The shared atlas cannot switch lettering with the player locale.
			for pattern in ["Windscreen POLIS marking", "Translated marking"]:
				for marking in car.find_children(pattern, "MeshInstance3D", true, false):
					marking.hide()
			game.camera.global_position = pos + Vector3(1, .32, -1).normalized() * d * .88
			aim = pos + Vector3.UP * .99
		if index == 51: aim += Vector3(0, 0, 5.0)
		if index == 52: aim += Vector3(0, 0, 8.5)
		game.camera.look_at(aim)
		game.camera.current = true
		game.city_sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
		if index == 21: game.city_sun.rotation_degrees = Vector3(-78.0, -28.0, 0.0)
		for frame in 12:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		if index in [7, 8, 13, 15, 17, 18, 36, 45, 60]:
			assert(img.save_png(out.path_join("vehicle-%02d-high.png" % index)) == OK)
		assert(img.get_used_rect().has_area())
		var size := img.get_size()
		var crop_w := mini(size.x, size.y * 2)
		var crop_h := mini(size.y, size.x / 2)
		var crop := Rect2i((size.x - crop_w) / 2, (size.y - crop_h) / 2, crop_w, crop_h)
		print("MENU_CAPTURE_SOURCE ", size, " crop=", crop)
		img = img.get_region(crop)
		img.resize(256, 128, Image.INTERPOLATE_LANCZOS)
		assert(img.save_png(out.path_join("vehicle-%02d.png" % index)) == OK)
		print("MENU_CAPTURE ", index, " ", pos)
	quit()
