extends SceneTree
## Same-process diagnostic of hidden pose transform propagation; not a driving FPS test.
var lost_focus := false
var records: Array[Dictionary] = []
var cache: Node3D

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var output := ""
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
	root.size = Vector2i(960, 600)
	root.focus_exited.connect(func(): lost_focus = true)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	seed(74)
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(960, 600)
	game.time_mode = 2
	game.day_phase = .18
	game.weather.season_setting = 2
	game.weather.weather_setting = 1
	game.weather.tick(160)
	game._process(0)
	for frame in 3:
		await process_frame
	cache = Node3D.new()
	cache.name = "Benchmark stationary pose cache"
	game.add_child(cache)
	cache.hide()
	for pose in game.road_driver.get_children():
		if pose is Node3D and "legs" in str(pose.name).to_lower() and not pose.visible:
			var placeholder := Node3D.new()
			placeholder.name = pose.name
			placeholder.transform = pose.transform
			placeholder.hide()
			cache.add_child(placeholder)
			records.append({"pose": pose, "placeholder": placeholder})
	if records.size() != 66:
		printerr("Unexpected hidden pose count: ", records.size())
		game._finish_quit(false, 1)
		return
	var csv := FileAccess.open(output.path_join("paired.csv"), FileAccess.WRITE)
	if csv == null:
		game._finish_quit(false, 1)
		return
	csv.store_csv_line(PackedStringArray(["snapshot", "block", "isolated", "sample", "world_x", "world_z", "frame_ms", "transform_write_ms", "render_cpu_ms", "render_gpu_ms", "render_setup_cpu_ms", "draw_calls", "primitives", "focused"]))
	game.ambulance.position = Vector3(-209.0, game._surface_height(-209.0, -42.0), -42.0)
	game.ambulance.rotation.y = -PI / 2.0
	game.speed = 7.0
	print("Held pose profile | window ", root.size, " | scale ", root.scaling_3d_scale, " | camera range ", game.camera.far, " | sun shadows ", game.city_sun.directional_shadow_max_distance, " | lights ", game.lights_on, " | siren ", game.sound_on)
	var unfocused := 0
	var image_mismatches := 0
	for snapshot in 4:
		set_isolated(game, false)
		for step in 20:
			if game.paused: game._toggle_pause()
			game.mouse_gas = true
			game.mouse_steering = 0.0
			game._process(1.0 / 60.0)
		game._update_camera(0, true)
		# Freeze independent shader/child animation clocks in this held-state test.
		Engine.time_scale = 0.0
		var position: Vector3 = game.ambulance.position
		var control_image: Image
		var order := [false, true, true, false] if snapshot % 2 == 0 else [true, false, false, true]
		for block in 4:
			set_isolated(game, order[block])
			for warmup in 6:
				game.ambulance.position.x = position.x + (.003 if warmup % 2 == 0 else -.003)
				await process_frame
				await RenderingServer.frame_post_draw
			for sample in 20:
				lost_focus = false
				var focused_before := root.has_focus()
				var started := Time.get_ticks_usec()
				game.ambulance.position.x = position.x + (.003 if sample % 2 == 0 else -.003)
				var write_ms := (Time.get_ticks_usec() - started) / 1000.0
				await process_frame
				await RenderingServer.frame_post_draw
				var frame_ms := (Time.get_ticks_usec() - started) / 1000.0
				var focused := focused_before and root.has_focus() and not lost_focus
				unfocused += int(not focused)
				csv.store_csv_line(PackedStringArray([str(snapshot), str(block), str(int(order[block])), str(sample), str(game.ambulance.position.x), str(position.z), str(frame_ms), str(write_ms), str(RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid())), str(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())), str(RenderingServer.get_frame_setup_time_cpu()), str(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)), str(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)), str(int(focused))]))
			var captured := root.get_texture().get_image()
			if block == 0:
				control_image = captured
			elif captured.get_data() != control_image.get_data():
				image_mismatches += 1
			captured.save_png(output.path_join("snapshot-%d-block-%d.png" % [snapshot, block]))
		game.ambulance.position = position
		Engine.time_scale = 1.0
		print("Hidden pose snapshot ", snapshot + 1, "/4 | ", position)
	set_isolated(game, false)
	csv.close()
	print("Hidden pose paired samples: 320 | unfocused: ", unfocused, " | image mismatches: ", image_mismatches)
	game._finish_quit(false, int(unfocused != 0 or image_mismatches != 0))

func set_isolated(game, isolated: bool) -> void:
	for record in records:
		var pose: Node3D = record.pose
		var placeholder: Node3D = record.placeholder
		if (pose.get_parent() == cache) == isolated:
			continue
		pose.get_parent().remove_child(pose)
		placeholder.get_parent().remove_child(placeholder)
		(cache if isolated else game.road_driver).add_child(pose)
		(game.road_driver if isolated else cache).add_child(placeholder)
