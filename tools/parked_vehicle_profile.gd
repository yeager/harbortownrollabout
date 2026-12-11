extends SceneTree
## Same-process held-city comparison of the existing seven-vehicle batch candidate.
## Uses fresh user data and -- --output-dir=/absolute/path; no normal-game change.
var lost_focus := false
var records: Array[Dictionary] = []
var distance_lod := false
var distance_game: Node

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var output := ""
	distance_lod = "--distance-lod" in OS.get_cmdline_user_args()
	var near_depot := "--near-depot" in OS.get_cmdline_user_args()
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output-dir="):
			output = argument.trim_prefix("--output-dir=")
	if DisplayServer.get_name() == "headless" or not output.is_absolute_path():
		printerr("Requires graphics and --output-dir=/absolute/path")
		quit(2)
		return
	if FileAccess.file_exists(preload("res://l10n/localization.gd").SETTINGS_PATH) or FileAccess.file_exists("user://graphics.cfg"):
		printerr("Use fresh isolated user data")
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(2)
		return
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	root.focus_exited.connect(func(): lost_focus = true)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	seed(74)
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	root.add_child(game)
	distance_game = game
	game._start_game()
	game.set_process(false)
	root.mode = Window.MODE_WINDOWED
	for frame in 3: await process_frame
	root.size = Vector2i(960, 600)
	for frame in 3: await process_frame
	if root.size != Vector2i(960, 600):
		printerr("Requested 960x600, actual ", root.size)
		game._finish_quit(false, 1)
		return
	game.time_mode = 2
	game.day_phase = .18
	game.weather.season_setting = 2
	game.weather.weather_setting = 1
	game.weather.tick(160)
	game._process(0)
	var indices := [game.QUATTRO, game.RECOVERY, game.BUS, game.LADDER_TRUCK, game.PORSJE_917, 2, game.DAM_PICKUP]
	for index in indices:
		var car: Node3D = game.parked_cars[index]
		var previous_layers := {}
		for part in car.find_children("*", "MeshInstance3D", true, false):
			previous_layers[part] = part.layers
		var separate: Array[Node3D] = []
		if car.has_meta("ladder_wheels"):
			separate.append_array(car.get_meta("ladder_wheels"))
		if index == 2:
			separate.append(game.parked_fire_locker.panel)
			separate.append_array(game.parked_fire_locker.fittings)
			separate.append_array(car.find_children("Floodlight reflector*", "MeshInstance3D", true, false))
		if index == game.LADDER_TRUCK:
			separate.append_array(car.find_children("Ribbed*locker*shutter*", "MeshInstance3D", true, false))
		var count: Vector2i = game._prepare_parked_geometry_lod(index) if distance_lod else preload("res://scripts/parked_vehicle_batch.gd").build(car, "", separate)
		var batch := car.get_node_or_null("Batched park geometry") as MeshInstance3D
		if batch == null or count.x == 0:
			printerr("No candidate for parked vehicle ", index)
			game._finish_quit(false, 1)
			return
		var originals: Array[MeshInstance3D] = []
		if distance_lod:
			var record: Dictionary = game.parked_geometry_lod.records.back()
			originals.assign(record.originals)
			records.append(record)
		else:
			for part: MeshInstance3D in previous_layers:
				if previous_layers[part] != part.layers:
					assert(previous_layers[part] == 1 and part.layers == 0)
					originals.append(part)
			records.append({"batch": batch, "originals": originals})
		assert(originals.size() == count.x)
		print("Parked candidate | index ", index, " | original meshes ", count.x, " | batch surfaces ", count.y)
	set_batched(false)
	var csv := FileAccess.open(output.path_join("paired.csv"), FileAccess.WRITE)
	if csv == null:
		game._finish_quit(false, 1)
		return
	csv.store_csv_line(PackedStringArray(["snapshot", "block", "batched", "sample", "world_x", "world_z", "frame_ms", "render_cpu_ms", "render_gpu_ms", "render_setup_cpu_ms", "draw_calls", "primitives", "focused", "viewport_width", "viewport_height"]))
	game.ambulance.position = Vector3(-209.0, game._surface_height(-209.0, -42.0), -42.0)
	game.ambulance.rotation.y = -PI / 2.0
	game.speed = 7.0
	print("Parked profile | distance LOD ", distance_lod, " | near depot ", near_depot, " | window ", root.size, " | mesh LOD threshold ", root.mesh_lod_threshold)
	var unfocused := 0
	for snapshot in 4:
		set_batched(false)
		for step in 20:
			if game.paused: game._toggle_pause()
			game.mouse_gas = true
			game.mouse_steering = 0.0
			game._process(1.0 / 60.0)
		game._update_camera(0, true)
		var hidden_cars: Array[Node3D] = []
		var station := game.get_node("Brandstationen") as Node3D
		var station_was_visible := station.visible
		if near_depot:
			# Isolated visual QA, not a representative city-performance camera.
			# Other parked vehicles and the fire-house shell can obscure the subject.
			var subject: Node3D = game.parked_cars[[game.QUATTRO, game.LADDER_TRUCK, game.BUS, game.RECOVERY][snapshot]]
			for car: Node3D in game.parked_cars:
				if car != subject and car.visible:
					car.hide()
					hidden_cars.append(car)
			if snapshot == 1: station.hide()
			var bounds: AABB = game._model_bounds(subject, subject)
			var center: Vector3 = subject.to_global(bounds.get_center())
			game.camera.global_position = center + subject.global_basis * Vector3(10, 4.5, 12)
			game.camera.look_at(center)
		Engine.time_scale = 0.0
		var position: Vector3 = game.ambulance.position
		var order := [false, true, true, false] if snapshot % 2 == 0 else [true, false, false, true]
		for block in 4:
			set_batched(order[block])
			for warmup in 8:
				await process_frame
				await RenderingServer.frame_post_draw
			for sample in 20:
				lost_focus = false
				var focused_before := root.has_focus()
				var started := Time.get_ticks_usec()
				await process_frame
				await RenderingServer.frame_post_draw
				var frame_ms := (Time.get_ticks_usec() - started) / 1000.0
				var focused := focused_before and root.has_focus() and not lost_focus
				unfocused += int(not focused)
				assert(game.ambulance.position == position)
				csv.store_csv_line(PackedStringArray([str(snapshot), str(block), str(int(order[block])), str(sample), str(position.x), str(position.z), str(frame_ms), str(RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid())), str(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())), str(RenderingServer.get_frame_setup_time_cpu()), str(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)), str(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)), str(int(focused)), str(root.size.x), str(root.size.y)]))
			if root.get_texture().get_image().save_png(output.path_join("snapshot-%d-block-%d.png" % [snapshot, block])) != OK:
				printerr("Could not save snapshot")
				game._finish_quit(false, 1)
				return
		Engine.time_scale = 1.0
		for car in hidden_cars: car.show()
		station.visible = station_was_visible
		print("Parked batch snapshot ", snapshot + 1, "/4 | ", position)
	set_batched(false)
	csv.close()
	print("Parked paired samples: 320 | unfocused: ", unfocused)
	game._finish_quit(false, int(unfocused != 0))

func set_batched(enabled: bool) -> void:
	if distance_lod:
		if enabled:
			distance_game.parked_geometry_lod.update(distance_game.camera.global_position)
		else:
			for record in records:
				record.far = false
				record.batch.hide()
				for part: MeshInstance3D in record.originals:
					part.show()
		return
	for record in records:
		record.batch.layers = 1 if enabled else 0
		for part: MeshInstance3D in record.originals:
			part.layers = 0 if enabled else 1
