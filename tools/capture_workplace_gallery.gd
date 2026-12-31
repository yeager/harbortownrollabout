extends SceneTree
## Render playable machines in their authored workplaces at a 2:1 resolution.
## Set WORKPLACE_CAPTURE_OUT to an absolute staging directory and optionally
## WORKPLACE_CAPTURE_KEYS to comma-separated site IDs. Inspect before copying.

func _initialize() -> void:
	run.call_deferred()

func _subject(game, key: String) -> Node3D:
	match key:
		"combine": return game.harvest_landmark.combine
		"mobile_crane": return game.mobile_crane
		"warehouse_forklift": return game.warehouse.loader
		"ice_resurfacer": return game.hockey_rink.machine
		"round_baler": return game.baler_job.machine
		"watering_tanker": return game.tanker_job.machine
		"telescopic_handler": return game.telehandler_job.machine
	return game.get(key + "_job").machine

func _direction(key: String) -> Vector3:
	# Seed each site independently so partial recaptures use the same angle.
	var rng := RandomNumberGenerator.new()
	rng.seed = key.hash()
	var angle := deg_to_rad(rng.randf_range(42, 66))
	var side := 1.0 if rng.randf() > .5 else -1.0
	var direction := Vector3(side * sin(angle), rng.randf_range(.25, .48), -cos(angle))
	match key:
		"warehouse_forklift": return Vector3(-4.3, 2.4, 5.3).rotated(Vector3.UP, rng.randf_range(-.10, .10))
		"mobile_crane": return Vector3(11, 6, -10).rotated(Vector3.UP, rng.randf_range(-.10, .10))
	return direction

func _frame(camera: Camera3D, subject: Node3D, key: String) -> void:
	var points: Array[Vector3] = []
	for part: GeometryInstance3D in subject.find_children("*", "GeometryInstance3D", true, false):
		if not part.is_visible_in_tree(): continue
		var bounds: AABB
		if part is MeshInstance3D and part.mesh: bounds = part.get_aabb()
		elif part is MultiMeshInstance3D and part.multimesh: bounds = part.get_aabb()
		else: continue
		for corner in 8: points.append(part.global_transform * bounds.get_endpoint(corner))
	assert(not points.is_empty())
	var box := AABB(points[0], Vector3.ZERO)
	for point in points: box = box.expand(point)
	var target := box.get_center()
	var direction := (subject.global_basis * _direction(key)).normalized()
	camera.fov = 52 if key == "warehouse_forklift" else 40
	camera.current = true
	var safe := root.get_visible_rect().grow(-32)
	var distance := box.size.length() * .36
	for attempt in 60:
		camera.look_at_from_position(target + direction * distance, target)
		var fitted := true
		for point in points:
			if camera.is_position_behind(point) or not safe.has_point(camera.unproject_position(point)):
				fitted = false
				break
		if fitted:
			print("WORKPLACE_CAPTURE ", key, " subject=", subject.get_path(), " target=", target,
				" camera=", camera.global_position, " fitted_visible_corners=", points.size())
			return
		distance *= 1.04
	assert(false, "Visible machine geometry would be cropped")

func run() -> void:
	assert(DisplayServer.get_name() != "headless")
	root.size = Vector2i(1280, 640)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var output := OS.get_environment("WORKPLACE_CAPTURE_OUT")
	assert(output.is_absolute_path())
	DirAccess.make_dir_recursive_absolute(output)
	var requested := OS.get_environment("WORKPLACE_CAPTURE_KEYS")
	for entry in game.workplace_activities.ENTRIES:
		var key: String = entry.id
		if not requested.is_empty() and key not in requested.split(","): continue
		game.mode = "menu"
		game._on_vehicle_selected(0)
		game.workplace_activities.select(game, key)
		game._start_game()
		assert(game.workplace_activities.active(game) == key)
		game.time_mode = 0
		game._update_daylight(0)
		game.weather.season_setting = 4 if key in ["ice_resurfacer", "snow_groomer"] else 2
		game.weather.weather_setting = 1
		for tick in 100: game.weather.tick(1)
		game._process(.01)
		game.paused = true
		game.ui.hide()
		_frame(game.camera, _subject(game, key), key)
		for frame in 2: await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		assert(image.get_width() == image.get_height() * 2)
		assert(image.save_png(output.path_join(key + "-full.png")) == OK)
		image.resize(512, 256, Image.INTERPOLATE_LANCZOS)
		assert(image.save_png(output.path_join(key + ".png")) == OK)
	game._finish_quit(false)
