extends SceneTree
const Quality = preload("res://scripts/graphics_quality.gd")

func _initialize() -> void:
	run.call_deferred()

func sample(q: Quality, fps: int, seconds: int, view := 130.0) -> void:
	for frame in fps * seconds:
		q.update_adaptive_resolution(root, 1.0 / fps, true, view)

func run() -> void:
	Engine.max_fps = 60
	for shadows in [1,Quality.SUN_SHADOWS_SHORT]:
		var q := Quality.new()
		q.capture(root,"gl_compatibility")
		q.load_preferences(ConfigFile.new(),true)
		q.select("sun_shadows",shadows)
		var scale_before := root.scaling_3d_scale
		sample(q,16,2)
		assert(q.adaptive_change_count == 0)
		sample(q,16,1)
		assert(q.adaptive_shadow_step == 1 and q.effective_view_range(130) == 100)
		assert(q.values.view_range == 130 and root.scaling_3d_scale == scale_before)
		Engine.max_fps = 30
		sample(q,32,12)
		assert(q.adaptive_view_step == 0 and q.adaptive_shadow_step == 1)
		sample(q,8,3)
		assert(q.adaptive_view_step == 1 and q.adaptive_shadow_step == 1)
		q.select("adaptive_resolution",1)
		sample(q,16,3)
		assert(q.adaptive_view_step == 0 and q.adaptive_shadow_step == 1)
		Engine.max_fps = 60
		q.select("adaptive_resolution",1)
		sample(q,16,2)
		sample(q,32,1)
		assert(q.adaptive_view_step == 0 and q.adaptive_shadow_step == 1)
		q.select("adaptive_resolution",1)
		sample(q,16,2)
		q.update_adaptive_resolution(root,0,false)
		sample(q,16,1)
		assert(q.adaptive_view_step == 0 and q.adaptive_shadow_step == 0)
		q.select("adaptive_resolution",1)
		sample(q,16,3,0.0)
		assert(q.adaptive_view_step == 0 and q.adaptive_shadow_step == 1)
	# At the scale floor, 20 FPS misses a 30 FPS cap without reaching the
	# relative severe threshold. Give automatic mesh detail a chance to help.
	Engine.max_fps = 30
	if DisplayServer.get_name() != "headless":
		var game = load("res://main.tscn").instantiate()
		root.add_child(game)
		game._start_game()
		game.set_process(false)
	var capped := Quality.new()
	capped.capture(root, "gl_compatibility")
	capped.load_preferences(ConfigFile.new(), true)
	capped.select("sun_shadows", 0)
	capped.select("render_scale", 50)
	capped.apply_viewport(root)
	Engine.max_fps = 30
	# A brief dip after two slightly slow windows must not change detail.
	for dip in [20, 16]:
		sample(capped, 25, 2, 100.0)
		sample(capped, dip, 1, 100.0)
		if capped.adaptive_model_detail:
			printerr("One dip after 25 FPS lowered detail at ", dip, " FPS")
			quit(1)
			return
	sample(capped, 25, 1, 100.0)
	sample(capped, 20, 2)
	capped.update_adaptive_resolution(root, 0, false)
	assert(capped.detail_windows == 0)
	await capture_view("before")
	sample(capped, 20, 2)
	assert(not capped.adaptive_model_detail)
	sample(capped, 20, 1)
	if not capped.adaptive_model_detail or root.mesh_lod_threshold != 4.0:
		printerr("No automatic detail fallback at 20 FPS with a 30 FPS target")
		quit(1)
		return
	assert(capped.effective_view_range(130) == 130 and root.scaling_3d_scale == .5)
	await capture_view("reduced")
	sample(capped, 32, 12)
	assert(not capped.adaptive_model_detail and root.mesh_lod_threshold == capped.startup.mesh_lod_threshold)
	await capture_view("restored")
	sample(capped, 20, 3)
	assert(capped.adaptive_model_detail and capped.recovery_windows == 24)
	capped.select("model_detail", 1)
	capped.apply_viewport(root)
	Engine.max_fps = 30
	sample(capped, 20, 6)
	assert(not capped.adaptive_model_detail and root.mesh_lod_threshold == 1.0)
	# With a 30 FPS cap even the performance preset can stall at 130 m.
	var preset := Quality.new()
	preset.capture(root, "gl_compatibility")
	preset.load_preferences(ConfigFile.new(), true)
	preset.select("sun_shadows", 0)
	preset.select("render_scale", 50)
	preset.select("model_detail", Quality.MODEL_DETAIL_PERFORMANCE)
	preset.apply_viewport(root)
	Engine.max_fps = 30
	var camera := root.get_camera_3d()
	if camera:
		camera.far = preset.effective_view_range(130)
		await capture_view("range-before")
	sample(preset, 25, 2)
	sample(preset, 16, 1)
	if preset.effective_view_range(130) != 130:
		printerr("One severe dip after 25 FPS shortened the final 130 m view")
		quit(1)
		return
	sample(preset, 25, 2)
	sample(preset, 20, 2)
	assert(preset.effective_view_range(130) == 130)
	sample(preset, 20, 1)
	if preset.effective_view_range(130) != 100:
		printerr("No view fallback after three sustained 20 FPS windows at minimum scale")
		quit(1)
		return
	assert(preset.effective_view_range(100) == 100 and not preset.adaptive_model_detail)
	if camera:
		camera.far = preset.effective_view_range(130)
		await capture_view("range-reduced")
	sample(preset, 32, 12)
	assert(preset.effective_view_range(130) == 130)
	sample(preset, 20, 3)
	assert(preset.effective_view_range(130) == 100 and preset.recovery_windows == 24)
	print("Critical load, interruption, capped target, mixed load, unlimited view, recovery and rollback passed")
	quit()

func capture_view(label: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	for i in 8:
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png("user://adaptive-%s.png" % label)
	assert(result == OK)
