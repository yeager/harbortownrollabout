extends SceneTree
## Six seconds of fixed-step input for a fitted vacuum truck.
## Add --settle-fleet for steady driving comparisons with and without --no-distant-stand-ins.
## Use --fixed-fps 60 and an isolated user directory. See the fitted road review.
const STEP := 1.0 / 60.0


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("This replay needs a graphical renderer.")
		quit(1)
		return
	if "--plain" in OS.get_cmdline_user_args():
		# Unregister before loading the city, including its shared fleet assets.
		root.get_node("FittedBodyDetail").free()
	seed(74)
	root.disable_3d = true
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	game.traffic_colour_offset = 0
	root.add_child(game)
	var before := Time.get_ticks_usec()
	game._on_vehicle_selected(game.VACUUM_TRUCK)
	print("SELECTION ", (Time.get_ticks_usec() - before) * .001)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	game.time_mode = 0
	game._update_daylight(0.0)
	game.graphics_quality.select("adaptive_resolution", 0)
	if not game.local_bodies.shell or game.local_bodies.shell.get_meta("body_key", "") != "tridem":
		printerr("Set HARBORTOWN_VEHICLE_BODIES to a directory containing tridem.glb and tridem.png.")
		quit(1)
		return
	root.disable_3d = false
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var vp := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	for tick in 60:
		game._process(STEP)
		await RenderingServer.frame_post_draw
	if "--settle-fleet" in OS.get_cmdline_user_args():
		var fleet := game.get_node_or_null("Distant parked fleet") as Node3D
		if fleet:
			fleet.set_process(false)
			RenderingServer.render_loop_enabled = false
			var deadline := Time.get_ticks_msec() + 240000
			while not fleet.settled():
				if Time.get_ticks_msec() > deadline:
					printerr("Parked fleet failed to settle")
					quit(1)
					return
				fleet._process(0.0)
				if fleet.job.has("task"):
					await process_frame
			RenderingServer.render_loop_enabled = true
			fleet.set_process(true)
		elif "--no-distant-stand-ins" not in OS.get_cmdline_user_args():
			printerr("Missing distant parked fleet")
			quit(1)
			return
		print("STAND_INS ", fleet.get_child_count() if fleet else 0)
		for frame in 12:
			await RenderingServer.frame_post_draw
	var start: Vector3 = game.ambulance.global_position
	print("START ", start, " ", root.size, " ", game.camera.global_transform)
	var shots: Array[Image] = []
	game.mouse_gas = true
	for block in 6:
		var times := PackedFloat64Array()
		var gpu := PackedFloat64Array()
		var draws := 0
		var primitives := 0
		shots.append(root.get_texture().get_image())
		for step in 60:
			var stamp := Time.get_ticks_usec()
			game._process(STEP)
			await RenderingServer.frame_post_draw
			# Exclude readback recovery from the 57 measured frames.
			if step < 3:
				continue
			times.append((Time.get_ticks_usec() - stamp) * .001)
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
			draws += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			primitives += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
		times.sort()
		gpu.sort()
		print("LEG ", block, " ", times[28], " ", times[54], " ", gpu[28], " ",
				draws, " ", primitives, " ", game.ambulance.global_position)
	game.mouse_gas = false
	print("FINISH ", start.distance_to(game.ambulance.global_position))
	shots.append(root.get_texture().get_image())
	for i in shots.size():
		if shots[i].save_png("user://truck-%02d.png" % i) != OK:
			printerr("Could not save frame ", i)
			quit(1)
			return
	print("CAPTURES ", OS.get_user_data_dir())
	root.disable_3d = true
	await process_frame
	game._process(STEP)
	for frame in 48:
		await process_frame
		OS.delay_msec(12)
	game._finish_quit(false)
