extends SceneTree
## Capture the actual rink material at close range. Requires a graphical renderer.
## Pass an absolute output directory after --.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("A graphical renderer is required.")
		quit(2)
		return
	var output := OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else ""
	if not output.is_absolute_path():
		printerr("An absolute output directory is required.")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(output)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	game._start_game()
	root.canvas_cull_mask = 0
	var rink = game.hockey_rink
	rink.set_process(false)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.current = true
	camera.position = rink.global_position + Vector3(1.3, 1.3, 2.1)
	camera.look_at(rink.global_position, Vector3.UP)
	# Prepare a strip through the centre and leave adjacent concrete visible.
	if rink.coverage.sweep(Vector2(-5, -1.9), Vector2(-5, 1.9), Vector2(5, -1.9), Vector2(5, 1.9)) == 0:
		printerr("Could not prepare the test strip.")
		quit(1)
		return
	rink.visuals.upload(true)
	for night in [0.0, 1.0]:
		game.time_mode = int(night)
		game._update_daylight(0.0)
		for frame in 20:
			await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if image == null or image.save_png(output.path_join("night.png" if night > 0 else "day.png")) != OK:
			printerr("Could not save rink capture.")
			quit(1)
			return
	var ice: ShaderMaterial = rink.visuals.ice_finishes[0]
	var detail := ice.get_shader_parameter("ice_detail") as Texture2D
	if detail == null:
		printerr("Missing ice detail texture.")
		quit(1)
		return
	var packed := detail.get_image()
	if packed == null or not packed.has_mipmaps() or packed.get_format() != Image.FORMAT_RGBA8:
		printerr("Rink grain requires alpha data and mipmaps.")
		quit(1)
		return
	var minimum := 1.0
	var maximum := 0.0
	for y in range(0, packed.get_height(), 31):
		for x in range(0, packed.get_width(), 31):
			var grain := packed.get_pixel(x, y).a
			minimum = minf(minimum, grain)
			maximum = maxf(maximum, grain)
	if minimum > 0.25 or maximum < 0.75:
		printerr("Missing aggregate variation in the imported rink texture.")
		quit(1)
		return
	print("Rink detail captures saved to ", output)
	game._finish_quit(false)
