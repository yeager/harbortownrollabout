extends SceneTree

const Quality = preload("res://scripts/graphics_quality.gd")

func _initialize() -> void:
	run.call_deferred()

func sample(q: Quality, fps: int, seconds: int, view := 220.0) -> void:
	for i in fps * seconds:
		q.update_adaptive_resolution(root, 1.0 / fps, true, view, 1.0)

func run() -> void:
	Engine.max_fps = 60
	var q := Quality.new()
	q.capture(root, "gl_compatibility")
	q.load_preferences(ConfigFile.new(), true)
	q.select("view_range", 220)
	q.select("render_scale", 85)
	sample(q, 40, 3)
	assert(is_equal_approx(q.adaptive_scale, .75))
	sample(q, 40, 2)
	assert(q.adaptive_view_step == 0)
	sample(q, 40, 1)
	if not is_equal_approx(q.adaptive_scale, .75) or q.effective_view_range(220) != 160:
		printerr("No response to unchanged FPS after scale cut ", q.adaptive_scale, " ", q.adaptive_view_step)
		quit(1)
		return
	var cfg := ConfigFile.new()
	q.save_preferences(cfg)
	assert(cfg.get_value("graphics", "view_range") == 220 and cfg.get_value("graphics", "render_scale") == 85)
	sample(q, 64, 12)
	assert(q.effective_view_range(220) == 220)
	sample(q, 40, 3)
	assert(q.effective_view_range(220) == 160 and is_equal_approx(q.adaptive_scale, .75))
	# At the Windows starting range keep 130 m, try automatic LOD instead.
	q.select("view_range", 130)
	q.select("render_scale", 100)
	sample(q, 40, 6, 130)
	if not q.adaptive_model_detail or not is_equal_approx(q.adaptive_scale, .9) or q.adaptive_view_step != 0:
		printerr("Unexpected short-range response ", q.adaptive_model_detail, " ", q.adaptive_scale)
		quit(1)
		return
	assert(root.mesh_lod_threshold == 4.0)
	q.save_preferences(cfg)
	assert(cfg.get_value("graphics", "model_detail") == q.DEFAULT)
	sample(q, 64, 12, 130)
	assert(q.adaptive_model_detail and is_equal_approx(q.adaptive_scale, 1.0))
	sample(q, 64, 12, 130)
	assert(not q.adaptive_model_detail and root.mesh_lod_threshold == q.startup.mesh_lod_threshold)
	sample(q, 40, 3, 130)
	assert(q.adaptive_model_detail and root.mesh_lod_threshold == 4.0)
	for choice in [1, 4]:
		q.select("model_detail", choice)
		q.select("render_scale", 100)
		sample(q, 40, 6, 130)
		assert(not q.adaptive_model_detail and is_equal_approx(q.adaptive_scale, .8))
	q.select("model_detail", q.DEFAULT)
	for situation in ["gain", "pause", "good window", "extended"]:
		q.select("render_scale", 85)
		var view := 0.0 if situation == "extended" else 220.0
		sample(q, 40, 3, view)
		match situation:
			"gain": sample(q, 50, 1, view)
			"pause": q.update_adaptive_resolution(root, 0, false)
			"good window": sample(q, 64, 1, view)
		sample(q, 40, 2 if situation == "gain" else 3, view)
		assert(q.adaptive_view_step == 0 and is_equal_approx(q.adaptive_scale, .65), situation)
	if DisplayServer.get_name() != "headless":
		# Restore the original viewport before the real scene captures its defaults.
		root.mesh_lod_threshold = q.startup.mesh_lod_threshold
		root.scaling_3d_scale = q.startup.render_scale
		await check_camera()
		return
	print("PASS adaptive scale response")
	quit()

func check_camera() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var q: Quality = game.graphics_quality
	q.select("adaptive_resolution", 1)
	q.select("view_range", 220)
	q.select("render_scale", 85)
	q.apply_viewport(root)
	game._apply_long_view_distance(false)
	Engine.max_fps = 60
	for state in ["first", "shorter", "recovered"]:
		# Supply a controlled history. The main callback processes the final interval.
		var fps := 64 if state == "recovered" else 40
		var seconds := 12 if state == "recovered" else 3
		for i in seconds * fps - 1:
			q.update_adaptive_resolution(root, 1.0 / fps, true, 220)
		q.last_frame_usec = Time.get_ticks_usec() - roundi(1e6 / fps)
		game._process(1.0 / fps)
		for i in 6:
			await RenderingServer.frame_post_draw
		print(state, " camera ", game.camera.far, " scale ", root.scaling_3d_scale)
		if not root.has_focus() or game.camera.far != (160 if state == "shorter" else 220) or not is_equal_approx(root.scaling_3d_scale, .75):
			game._finish_quit(false, 1)
			return
		var image := root.get_texture().get_image()
		if image.save_png("user://" + state + ".png") != OK:
			game._finish_quit(false, 1)
			return
	q.select("view_range", 130)
	q.select("model_detail", q.DEFAULT)
	q.select("render_scale", 100)
	q.apply_viewport(root)
	game._apply_long_view_distance(false)
	Engine.max_fps = 60
	for state in ["scaled", "detail"]:
		for i in 119:
			q.update_adaptive_resolution(root, .025, true, 130)
		q.last_frame_usec = Time.get_ticks_usec() - 25000
		game._process(.025)
		for i in 6:
			await RenderingServer.frame_post_draw
		var expected := 4.0 if state == "detail" else float(q.startup.mesh_lod_threshold)
		print(state, " camera ", game.camera.far, " scale ", root.scaling_3d_scale, " detail ", root.mesh_lod_threshold)
		if not root.has_focus() or game.camera.far != 130 or not is_equal_approx(root.scaling_3d_scale, .9) or root.mesh_lod_threshold != expected:
			game._finish_quit(false, 1)
			return
		if root.get_texture().get_image().save_png("user://" + state + ".png") != OK:
			game._finish_quit(false, 1)
			return
	game._finish_quit(false, 0)
