extends SceneTree

const Quality = preload("res://scripts/graphics_quality.gd")

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var quality := Quality.new()
	var hdr = preload("res://scripts/graphics_hdr.gd")
	assert(hdr.offer_choice("forward_plus", true, true))
	assert(hdr.offer_choice("mobile", true, true))
	assert(not hdr.offer_choice("gl_compatibility", true, true))
	assert(not hdr.offer_choice("forward_plus", false, true))
	assert(not hdr.offer_choice("forward_plus", true, false))
	var sun := DirectionalLight3D.new()
	var environment := Environment.new()
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	hdr.prepare_environment(environment, true)
	assert(environment.tonemap_mode == Environment.TONE_MAPPER_AGX)
	assert(environment.glow_blend_mode == Environment.GLOW_BLEND_MODE_SCREEN)
	hdr.prepare_environment(environment, true)
	hdr.prepare_environment(environment, false)
	assert(environment.tonemap_mode == Environment.TONE_MAPPER_FILMIC)
	assert(environment.glow_blend_mode == Environment.GLOW_BLEND_MODE_SOFTLIGHT)
	environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	hdr.prepare_environment(environment, true, true)
	assert(environment.tonemap_mode == Environment.TONE_MAPPER_AGX)
	hdr.prepare_environment(environment, true)
	assert(environment.tonemap_mode == Environment.TONE_MAPPER_LINEAR)
	hdr.prepare_environment(environment, false)
	if OS.get_name() == "Linux":
		assert(not hdr.manual_white() and not hdr.manual_peak())
	var feed := SubViewport.new()
	hdr.prepare_subviewport(feed, true)
	assert(feed.use_hdr_2d)
	hdr.prepare_subviewport(feed, true)
	hdr.prepare_subviewport(feed, false)
	assert(not feed.use_hdr_2d)
	feed.use_hdr_2d = true
	hdr.prepare_subviewport(feed, true)
	hdr.prepare_subviewport(feed, false)
	assert(feed.use_hdr_2d)
	feed.free()
	quality.capture(root, "forward_plus")
	for cap in [144, 165, 240, 360, 480]:
		quality.select("frame_limit", cap)
		quality.apply_viewport(root)
		assert(Engine.max_fps == cap)
	quality.select("frame_limit", quality.DEFAULT)
	quality.select("msaa", Viewport.MSAA_8X)
	quality.apply_viewport(root)
	assert(root.msaa_3d == Viewport.MSAA_8X)
	quality.select("msaa", quality.DEFAULT)
	quality.apply_viewport(root)
	quality.apply_lighting(sun, environment)
	assert(not environment.ssr_enabled and not environment.ssil_enabled)
	quality.select("ssr", 1)
	quality.select("ssil", 1)
	quality.apply_lighting(sun, environment)
	assert(environment.ssr_enabled and environment.ssil_enabled)
	var hdr_startup := {"requested": false, "reference": 123.0, "peak": 987.0}
	quality.startup.hdr = hdr_startup.duplicate()
	quality.dlss_scaler = true
	assert(preload("res://scripts/graphics_dlss.gd").recover_if_unavailable(root, quality, false))
	assert(quality.startup.hdr == hdr_startup)
	quality.select("hdr_output", Quality.HDR10_DISPLAY)
	assert(quality.hdr_requested() and quality.hdr_reference() == 203.0 and quality.hdr_peak() < 0)
	quality.apply_viewport(root)
	var preset := ConfigFile.new()
	quality.save_preferences(preset)
	quality.select("hdr_output", 0)
	assert(not quality.hdr_requested())
	quality.load_preferences(preset)
	assert(quality.hdr_requested() and quality.hdr_reference() == 203.0)
	quality.select("hdr_peak", 600)
	quality.select("hdr_reference_white", 100)
	assert(quality.hdr_peak() == 600.0 and quality.hdr_reference() == 100.0)
	quality.select("hdr_peak", Quality.DEFAULT)
	quality.select("hdr_reference_white", Quality.DEFAULT)
	quality.select("hdr_output", 1)
	assert(quality.hdr_reference() == 123.0 and quality.hdr_peak() == 987.0)
	quality.select("hdr_reference_white", 200)
	quality.select("hdr_peak", 1000)
	quality.apply_viewport(root)
	if DisplayServer.get_name() == "headless":
		assert(not root.hdr_output_requested)
		assert(hdr.status_message(root, true) == "SDR fallback (HDR unavailable)")
		assert(hdr.status_message(root, false) == "HDR off")
	var config := ConfigFile.new()
	quality.save_preferences(config)
	assert(config.save("user://modern-graphics-test.cfg") == OK)
	var loaded := ConfigFile.new()
	assert(loaded.load("user://modern-graphics-test.cfg") == OK)
	var restored := Quality.new()
	restored.capture(root, "forward_plus")
	restored.load_preferences(loaded)
	assert(restored.values.hdr_output == 1 and restored.values.hdr_reference_white == 200 and restored.values.hdr_peak == 1000)
	restored.apply_lighting(sun, environment)
	assert(environment.ssr_enabled and environment.ssil_enabled)
	for renderer in ["gl_compatibility", "mobile"]:
		restored.capture(root, renderer)
		assert(not restored.supports("ssr") and not restored.supports("ssil"))
		restored.apply_lighting(sun, environment)
		assert(not environment.ssr_enabled and not environment.ssil_enabled)
		assert(restored.values.ssr == 1 and restored.values.ssil == 1)
	restored.capture(root, "forward_plus")
	restored.apply_lighting(sun, environment)
	assert(environment.ssr_enabled and environment.ssil_enabled)
	restored.select("ssr", restored.DEFAULT)
	restored.select("ssil", 999)
	restored.apply_lighting(sun, environment)
	assert(not environment.ssr_enabled and not environment.ssil_enabled)
	if "--game" in OS.get_cmdline_user_args():
		await check_game()
	sun.free()
	DirAccess.remove_absolute("user://modern-graphics-test.cfg")
	print("Modern graphics: SSR/SSIL, HDR request/fallback, MSAA 8x, high-refresh settings and persistence passed")
	quit()

func check_game() -> void:
	assert(RenderingServer.get_current_rendering_method() == "forward_plus")
	root.size = Vector2i(1280, 720)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready():
		await process_frame
	var grid: GridContainer = game.find_child("GraphicsQuality", true, false)
	for key in ["ssr", "ssil"]:
		var choice: OptionButton = grid.get_node(key)
		assert(is_instance_valid(choice))
		choice.select(choice.get_item_index(1))
		choice.item_selected.emit(choice.selected)
	assert(game.city_env.ssr_enabled and game.city_env.ssil_enabled)
	var saved := ConfigFile.new()
	assert(saved.load(game.SETTINGS_PATH) == OK)
	assert(saved.get_value("graphics", "ssr") == 1 and saved.get_value("graphics", "ssil") == 1)
	for locale in ["en", "sv", "de", "es", "fr", "fi", "nb"]:
		TranslationServer.set_locale(locale)
		await process_frame
		for key in ["ssr", "ssil"]:
			var choice: OptionButton = grid.get_node(key)
			assert(choice.accessibility_name == game.tr(game.graphics_quality.OPTIONS[key][0]))
			assert(choice.get_item_text(choice.selected) == game.tr("On"))
	TranslationServer.set_locale("sv")
	game.free_drive = true
	await game._start_game()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	var output := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	for state in [0, 1, 2]:
		game.graphics_quality.select("ssr", 1 if state == 1 else 0)
		game.graphics_quality.select("ssil", 1 if state == 2 else 0)
		game.graphics_quality.apply_lighting(game.city_sun, game.city_env)
		for frame in 24:
			await process_frame
			if DisplayServer.get_name() != "headless":
				await RenderingServer.frame_post_draw
		if not output.is_empty() and DisplayServer.get_name() != "headless":
			assert(DirAccess.make_dir_recursive_absolute(output) == OK)
			assert(root.get_texture().get_image().save_png(output.path_join("city-%d.png" % state)) == OK)
	print("Modern graphics game menu, seven locales, saved selections and three city states passed")
