extends SceneTree
## Continuous fixed-step junction replay. See junction-route-reach-cache-20261226.md.
## Linux process writes are optional. The timestamps allow offline cache attribution.

func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("This replay needs a graphical renderer.")
		quit(2)
		return
	run.call_deferred()

func write_bytes() -> int:
	if OS.get_name() != "Linux":
		return -1
	var file := FileAccess.open("/proc/self/io", FileAccess.READ)
	if file:
		for i in 8:
			var line := file.get_line()
			if line.begins_with("write_bytes: "):
				return line.get_slice(": ", 1).to_int()
	return -1

func run() -> void:
	root.disable_3d = true
	seed(74)
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	game.traffic_colour_offset = 0
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	game.process_mode = Node.PROCESS_MODE_DISABLED
	game.graphics_quality.select("adaptive_resolution", 0)
	game.time_mode = 0
	game._update_daylight(0.0)
	game.ui.hide()
	game.mouse_gas = true
	Engine.max_fps = 0
	if "--warm-equipment" in OS.get_cmdline_user_args():
		var start := Time.get_ticks_usec()
		preload("res://scripts/equipment_warmup.gd").schedule(root, game)
		await RenderingServer.frame_post_draw
		print("Equipment first draw us ", Time.get_ticks_usec() - start)

	var trace := HashingContext.new()
	trace.start(HashingContext.HASH_SHA256)
	var rows := []
	for i in 560:
		game._process(1.0 / 60.0)
	root.disable_3d = false
	for i in 40:
		await RenderingServer.frame_post_draw
	print("START ", game.ambulance.position, " ", root.size, " adaptive ", game.graphics_quality.adaptive_enabled())
	var last := Time.get_ticks_usec()
	for i in 320:
		var tick := Time.get_ticks_usec()
		game._process(1.0 / 60.0)
		var sim := Time.get_ticks_usec() - tick
		var before := write_bytes()
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		if now - last > 300000 or i in [164, 169, 219]:
			print("SPIKE ", i, " ", game.ambulance.position, " ", game.camera.position,
					" ", now - last, " ", before, " ", write_bytes(), " ", Time.get_unix_time_from_system())
		rows.append([i, now - last, sim, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
		last = now
		var state := [game.ambulance.transform, game.speed, game.camera.global_transform]
		for item in game.traffic_data + game.tram.road_cars:
			state.append_array([item.actor.transform, item.speed, item.get("distance", item.get("offset")),
					item.get("yield_offset"), item.get("junction_reverse")])
		trace.update(var_to_bytes(state))
	for row in rows:
		print("ROW ", row)
	var image := root.get_texture().get_image()
	if image == null or image.save_png("user://junction-end.png") != OK:
		printerr("Could not save final junction view.")
		quit(1)
		return
	print("END ", game.ambulance.position, " TRACE ", trace.finish().hex_encode())
	game._finish_quit(false)
