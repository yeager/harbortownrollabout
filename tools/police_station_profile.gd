extends SceneTree
## Use fresh XDG data, --fixed-fps 60 and --disable-vsync.
## Default tests the station wall in Compatibility. --city-occlusion compares
## the full viewport with building occlusion initially enabled. Add --night
## for midnight. --no-seat is only for a private Wayland compositor with no input.
## Add --held for stationary off/off/on/on/off image checks instead of timing.
## Compare with a second run using -- --flip. Compare captures by block number.
const FRAMES := 48
const SETTLE := 16
const ORDER := [1,0, 0,1,1,0, 1,0,0,1, 0,1,1,0, 1,0,0,1]

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var city := "--city-occlusion" in OS.get_cmdline_user_args()
	var no_seat := "--no-seat" in OS.get_cmdline_user_args() and DisplayServer.get_name() == "Wayland"
	var flip := "--flip" in OS.get_cmdline_user_args()
	root.disable_3d = true
	root.unfocusable = false
	root.mode = Window.MODE_WINDOWED
	root.borderless = true
	root.size = Vector2i(960,760)
	root.position = Vector2i.ZERO
	var viewport := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport, true)
	seed(74)
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	game.traffic_colour_offset = 0
	root.add_child(game)
	game.vehicle_selector.get_child(game._road_card(0)).pressed.emit()
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	game.process_mode = Node.PROCESS_MODE_DISABLED
	game.graphics_quality.select("adaptive_resolution", 0)
	game.time_mode = 1 if "--night" in OS.get_cmdline_user_args() else 0
	game._update_daylight(0.0)
	game.ui.hide()
	game.mouse_gas = true
	Engine.max_fps = 0
	var core := game.find_child("Police station occluder", true, false) as OccluderInstance3D
	if (not city and not core) or not game.solid_core_camera_guard or not root.use_occlusion_culling:
		printerr("Enable building occlusion and the selected wall before profiling")
		game._finish_quit(false, 1)
		return
	root.size = Vector2i(960,760)
	for frame in 4:
		await process_frame
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	root.grab_focus()
	var actors := [game.ambulance, game.camera]
	actors.append_array(game.player_wheels)
	for item in game.traffic_data + game.tram.road_cars + game.walker_data:
		actors.append(item.actor)
	var step := 0
	var trace := HashingContext.new()
	trace.start(HashingContext.HASH_SHA256)
	game._update_camera(.016, true)
	print("Replay ", root.size, " scale ", root.scaling_3d_scale, " far ", game.camera.far)
	var focused := DisplayServer.window_is_focused()
	print("Occluders ", game.building_occluder_count, " focus ", focused, " time ", game.time_mode)
	var order := ORDER.slice(0, 10) if city else ORDER
	for site in ([330,600,900] if city else [330,390,450]):
		root.disable_3d = true
		var route := []
		while step <= site:
			game._process(1.0/60)
			if step > site - FRAMES:
				var transforms := []
				for actor in actors:
					transforms.append(actor.transform)
				route.append(transforms)
				trace.update(var_to_bytes(transforms))
			step += 1
		print("Route ", site, " ", route[0][0].origin, " ", game.ambulance.position)
		assert(not game.paused and route[0][0].origin.distance_to(game.ambulance.position) > .5)
		root.disable_3d = false
		if "--held" in OS.get_cmdline_user_args():
			for i in [19,31,47]:
				for k in actors.size():
					actors[k].transform = route[i][k]
				var states = [false,false,true,true,false]
				for block in states.size():
					if city:
						game.solid_core_camera_guard.requested_enabled = states[block]
					else:
						core.set_enabled(states[block])
					game.solid_core_camera_guard.refresh()
					for frame in 20:
						await RenderingServer.frame_post_draw
					assert(root.use_occlusion_culling == (states[block] if city else true))
					print("HELD ", site, " ", i, " ", block, " ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
					var status := root.get_texture().get_image().save_png("user://%s-%s-%s.png" % [site,i,block])
					assert(status==OK)
			continue
		for block in order.size():
			var enabled := bool(order[block]) != flip
			if city:
				game.solid_core_camera_guard.requested_enabled = enabled
			else:
				core.set_enabled(enabled)
			var wall_us := 0
			var gpu_ms := 0.0
			var cpu_ms := 0.0
			var draws := 0
			var primitives := 0
			for i in FRAMES:
				var start := Time.get_ticks_usec()
				for k in actors.size():
					actors[k].transform = route[i][k]
				game.solid_core_camera_guard.refresh()
				await RenderingServer.frame_post_draw
				if i < SETTLE:
					continue
				wall_us += Time.get_ticks_usec() - start
				gpu_ms += RenderingServer.viewport_get_measured_render_time_gpu(viewport)
				cpu_ms += RenderingServer.viewport_get_measured_render_time_cpu(viewport)
				draws += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
				primitives += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
				if (game.paused or DisplayServer.window_is_focused() != focused or (not focused and not no_seat)
					or root.size != Vector2i(960,760) or root.use_occlusion_culling != (enabled if city else true)):
					printerr("Focus, resolution or culling changed")
					game._finish_quit(false, 1)
					return
				# Readbacks disturb timing. Reserve two complete blocks for images.
				if block < 2 and i in [19,31,47]:
					var path := "user://%s-%s-%s.png" % [site,i,block]
					var status := root.get_texture().get_image().save_png(path)
					assert(status == OK)
			if block >= 2:
				var n := float(FRAMES - SETTLE)
				print("SITE ", site, " ", block, " ", int(enabled), " ", wall_us/(1000*n),
					" ", gpu_ms/n, " ", cpu_ms/n, " ", draws/n, " ", primitives/n)
	print("TRACE ", trace.finish().hex_encode())
	game._finish_quit(false)
