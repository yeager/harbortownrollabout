extends SceneTree
## Compare the active Supercar's opaque shell draw order at two fixed city views.
## Keep vehicle assembly, traffic and shadows identical between treatments.

const OFFSETS := [Vector3(-4, 1.9, 4), Vector3(-1, 2.4, 6.6)]
const ORDER := [0, 1, 1, 0, 1, 0, 0, 1, 1, 0, 0, 1]

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var output := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output-dir="):
			output = arg.trim_prefix("--output-dir=")
	if DisplayServer.get_name() == "headless" or RenderingServer.get_current_rendering_method() != "gl_compatibility":
		printerr("The supercar profile requires a graphical Compatibility renderer")
		quit(2)
		return
	if not output.is_absolute_path() or DirAccess.make_dir_recursive_absolute(output) != OK:
		printerr("Pass --output-dir=/absolute/writable/path")
		quit(2)
		return
	if FileAccess.file_exists(preload("res://l10n/localization.gd").SETTINGS_PATH) or FileAccess.file_exists("user://graphics.cfg"):
		printerr("Use fresh isolated user data")
		quit(2)
		return
	seed(452)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	for frame in 20:
		await process_frame
	game._start_game()
	game.time_mode = 0
	game._update_daylight(0.)
	game.vehicle_index = game.AVENTARO
	game._load_vehicle_model()
	game._refresh_ui()
	game.ui.hide()
	var car: Node3D = game.ambulance
	car.global_position = Vector3(-375, game._surface_height(-375, 29.5), 29.5)
	car.visible = true
	game.camera.fov = 52
	game.camera.current = true
	game.city_sun.rotation_degrees = Vector3(-48, -28, 0)
	game.process_mode = Node.PROCESS_MODE_DISABLED
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var shell := game.vehicle_model.find_child("Formed wedge and flared haunches", true, false) as MeshInstance3D
	var paint := shell.get_active_material(0) as StandardMaterial3D
	assert(shell.is_visible_in_tree() and paint.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
	var finish := paint.duplicate() as StandardMaterial3D
	shell.set_surface_override_material(0, finish)
	for view in OFFSETS.size():
		game.camera.global_position = car.global_position + OFFSETS[view]
		game.camera.look_at(car.global_position + Vector3.UP * .72)
		var captured := {}
		for early in ORDER:
			finish.render_priority = -3 if early else 0
			var times := []
			for i in range(-4, 16):
				var start := Time.get_ticks_usec()
				await RenderingServer.frame_post_draw
				if i >= 0:
					times.append((Time.get_ticks_usec() - start) / 1000.)
			var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			print("SITE ", view, " ", early, " ", draws, " ", times)
			if not captured.has(early):
				var path := output.path_join("%s-%s.png" % [view, early])
				if root.get_texture().get_image().save_png(path) != OK:
					quit(1)
					return
				captured[early] = true
	quit()
