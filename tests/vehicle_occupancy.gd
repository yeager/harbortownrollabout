extends SceneTree
## Every moving vehicle needs an assigned driver/operator in exterior view.
var failed := false

func _initialize() -> void:
	verify.call_deferred()

func check_person(person: Node3D, context: String) -> void:
	if not is_instance_valid(person) or not person.is_visible_in_tree():
		printerr("Missing visible driver/operator: ", context)
		failed = true
		return
	var geometry := person.find_children("*", "GeometryInstance3D", true, false)
	if person is GeometryInstance3D:
		geometry.append(person)
	if not geometry.any(func(part): return part.is_visible_in_tree() and part.layers != 0):
		printerr("Driver has no visible body geometry: ", context)
		failed = true

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var checked := 0
	for alma in ([] if "--warehouse-only" in OS.get_cmdline_user_args() else [false, true]):
		game.play_as_alma = alma
		for index in game.VEHICLE_SCENES_ALL.size():
			game.mode = "menu"
			game._on_vehicle_selected(index)
			game._start_game()
			game.set_process(false)
			game.cockpit_view = false
			game.speed = 3.0
			game._refresh_ui()
			check_person(game.road_driver, "%s / %s" % [game.VEHICLE_NAMES_ALL[index], "Alma" if alma else "Axel"])
			var seat_parent: Node = game.dumper_vehicle.rig.roles.front if index == game.DUMPER else game.road_driver_mount
			if game.road_driver.get_parent() != seat_parent or not game.ambulance.is_ancestor_of(seat_parent):
				printerr("Driver must move with the driven vehicle: ", index)
				failed = true
			var before: Vector3 = game.road_driver.global_position
			game.ambulance.position.x += .25
			if not game.road_driver.global_position.is_equal_approx(before + Vector3.RIGHT * .25):
				failed = true
			checked += 1
			await process_frame
		for extra in game.EXTRA_GALLERY_NAMES.size():
			game.mode = "menu"
			game.vehicle_selector.get_child(game.LEGACY_ROAD_COUNT + extra).pressed.emit()
			game.start_button.pressed.emit()
			game.set_process(false)
			game._refresh_ui()
			var person: Node3D
			match extra:
				0: person = game.excavator_operator.get_node_or_null("Driver")
				1: person = game.tram.sections[0].find_child("TramDriver", true, false).get_node_or_null("Driver")
				2: person = game.skipper
			check_person(person, "Gallery activity: " + game.EXTRA_GALLERY_NAMES[extra])
			await process_frame
	# Return to a road drive before inspecting the independent NPC vehicles.
	game.mode = "menu"
	game._on_vehicle_selected(0)
	game._start_game()
	game.set_process(false)
	for item in game.traffic_data + game.tram.road_cars:
		var person: Node3D = item.model.get_node_or_null("TrafficOccupants/Driver")
		if item.pedals != null:
			person = item.pedals.rider
		elif item.has("rider"):
			person = item.rider
		check_person(person, "Automatic traffic: " + item.model.scene_file_path)
	check_person(game.courier.find_child("Commuter",true,false), "Café courier")
	for boat_police in [false, true]:
		game._select_police_boat(boat_police)
		game.boating = true
		game.boat_cab_view = false
		game._refresh_ui()
		check_person(game.skipper, "Police boat" if boat_police else "Motorboat")
	game.boating = false
	game._select_police_boat(false)
	game._refresh_ui()
	for train in [game.tram.sections, game.tram.return_sections]:
		var cab: Node3D = train[0].find_child("TramDriver", true, false)
		check_person(cab.get_node_or_null("Driver") if cab != null else null, "Autonomous tram")
	var ferry_driver := game.ferry.find_child("Driver", true, false) as Node3D
	check_person(ferry_driver, "Ferry")
	for aircraft in [game.helicopter, game.medical_helicopter]:
		var crew: Node3D = aircraft.find_child("FlightCrew", true, false)
		check_person(crew.get_node_or_null("Driver") if crew != null else null, "Helicopter")
	var warehouse = game.warehouse
	for title in ["LoadingTruck", "StandbyTruck"]:
		var truck := warehouse.get_node(title) as Node3D
		var crew: Node3D = truck.find_child("TrafficOccupants", true, false)
		check_person(crew.get_node_or_null("Driver") if crew != null else null, "Warehouse " + title)
		if crew != null:
			var driver: Node3D = crew.get_node("Driver")
			var hips := driver.to_global(Vector3(0, .66, 0))
			var nearest := INF
			for cushion: MeshInstance3D in truck.find_children("Construction truck seat cushion*", "MeshInstance3D", true, false):
				var box: AABB = cushion.global_transform * cushion.get_aabb()
				if absf(box.get_center().x - hips.x) < .1:
					nearest = minf(nearest, absf(box.end.y - hips.y))
			if nearest > .02:
				printerr("Warehouse driver must sit on the actual cushion: ", title)
				failed = true
	var forklift_crew := warehouse.find_child("ForkliftCrew", true, false) as Node3D
	check_person(forklift_crew.get_node_or_null("Driver") if forklift_crew != null else null, "Forklift")
	var construction_crew := game.construction_site.mixer.find_child("TrafficOccupants", true, false) as Node3D
	check_person(construction_crew.get_node_or_null("Driver") if construction_crew != null else null, "Construction mixer")
	game.harvest_landmark.board()
	check_person(game.harvest_landmark.operator, "Combine")
	game.harvest_landmark.leave()
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--warehouse-images=") and DisplayServer.get_name() != "headless":
			await capture_warehouse(game, argument.trim_prefix("--warehouse-images="))
	print("Vehicle occupancy checked: ", checked, " player road selections, special activities and autonomous road/rail/water/air/work vehicles | failed: ", failed)
	game._finish_quit(false, int(failed))

func capture_warehouse(game, output: String) -> void:
	if not output.is_absolute_path() or DirAccess.make_dir_recursive_absolute(output) != OK:
		failed = true
		return
	game.ui.hide()
	game.warehouse.set_process(false)
	root.mode = Window.MODE_WINDOWED
	for frame in 3: await process_frame
	root.size = Vector2i(1280, 800)
	for frame in 3: await process_frame
	var truck: Node3D = game.warehouse.truck
	var driver: Node3D = truck.find_child("TrafficOccupants", true, false).get_node("Driver")
	for view in ["front-day", "driver-day", "driver-night"]:
		game.time_mode = 2
		game.day_phase = .65 if view == "driver-night" else .18
		game.weather.season_setting = 2
		game.weather.weather_setting = 1
		game.weather.tick(160)
		game._process(0)
		var head := driver.to_global(Vector3(0, 1.635, -.003))
		if view == "front-day":
			game.camera.global_position = truck.to_global(Vector3(-5, 3.8, -8))
			game.camera.look_at(truck.to_global(Vector3(0, 2.2, -2.7)))
		else:
			game.camera.global_position = head + truck.global_basis * Vector3(-2.2, .35, -2.8)
			game.camera.look_at(head + Vector3(0, -.2, 0))
		for frame in 12: await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(output.path_join(view + ".png")) != OK:
			failed = true
