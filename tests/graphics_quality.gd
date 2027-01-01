extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func check_windows_defaults() -> void:
	var settings := preload("res://scripts/graphics_quality.gd").new()
	var config := ConfigFile.new()
	settings.load_preferences(config, false)
	assert(settings.values.view_range == settings.DEFAULT and not settings.adaptive_enabled())
	settings.load_preferences(config, true)
	assert(settings.values.view_range == 130 and settings.adaptive_enabled())
	assert(settings.values.render_scale == settings.DEFAULT)
	settings.dlss_scaler = true
	settings.load_preferences(config, true)
	assert(settings.values.adaptive_resolution == settings.DEFAULT and not settings.adaptive_enabled())
	settings.dlss_scaler = false
	config.set_value("graphics", "msaa", 0)
	settings.load_preferences(config, true)
	assert(settings.values.view_range == settings.DEFAULT and not settings.adaptive_enabled())
	config.set_value("graphics", "view_range", 220)
	config.set_value("graphics", "adaptive_resolution", 0)
	settings.load_preferences(config, true)
	assert(settings.values.view_range == 220 and not settings.adaptive_enabled())

func run() -> void:
	check_windows_defaults()
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready():
		await process_frame
	game.set_process(false)
	# Persist an explicit day choice so graphics resets do not depend on CI time.
	# The later night/dawn assertions and system_time scenario cover those modes.
	var daytime:=game.find_child("TimeChoices",true,false).get_child(0) as Button
	daytime.button_pressed=true
	daytime.pressed.emit()
	assert(game.time_mode==0 and game.last_night==0.0)
	if DisplayServer.get_name() != "headless":
		# Exercise the running renderer after the city's sky has drawn.
		await RenderingServer.frame_post_draw
	var quality = game.graphics_quality
	var expected_occlusion := false
	if DisplayServer.get_name() != "headless" and not OS.has_feature("mobile"):
		match quality.renderer:
			"gl_compatibility":
				expected_occlusion = true
			"forward_plus":
				expected_occlusion = OS.has_feature("linux")
	assert(root.use_occlusion_culling == expected_occlusion)
	if expected_occlusion:
		var boxes := game.find_children("Building occluder*", "OccluderInstance3D", true, false) as Array
		print("Startup occluders ", game.building_occluder_count, " generic ", boxes.size())
		assert(boxes.size() == 98 + game.station_sign_cores.size())
		assert(game.find_children("Townhouse occluder*", "OccluderInstance3D", true, false).size() == 2)
		var clinics := game.find_children("Clinic occluder", "OccluderInstance3D", true, false) as Array
		assert(clinics.size() == (0 if "--no-clinic-occluders" in OS.get_cmdline_user_args() else 7))
	if quality.renderer == "gl_compatibility":
		assert(not game.streetlamp_shadows)
		for lamp: SpotLight3D in game.shadow_streetlamps:
			assert(not lamp.shadow_enabled)
	var grid: GridContainer = game.find_child("GraphicsQuality", true, false)
	assert(is_instance_valid(grid) and grid.get_node_or_null("msaa") != null)
	assert(not game.has_node("NVSharpen"))
	set_choice(grid, "nvsharpen", 50)
	var surface: ColorRect = game.get_node("NVSharpen/SceneOnly")
	assert(surface.visible and surface.get_parent().layer < game.ui.layer)
	quality.nvsharpen.apply(50, true)
	assert(not surface.visible)
	quality.apply_viewport(root)
	assert(surface.visible)
	set_choice(grid, "nvsharpen", 0)
	assert(not surface.visible)
	set_choice(grid, "render_scale", 75)
	set_choice(grid, "msaa", Viewport.MSAA_2X)
	set_choice(grid, "anisotropy", Viewport.ANISOTROPY_8X)
	set_choice(grid, "frame_limit", 45)
	set_choice(grid, "sun_shadows", 0)
	set_choice(grid, "glow", 0)
	assert(is_equal_approx(root.scaling_3d_scale, .75))
	assert(root.msaa_3d == Viewport.MSAA_2X)
	assert(root.anisotropic_filtering_level == Viewport.ANISOTROPY_8X)
	assert(Engine.max_fps == 45 and not game.city_sun.shadow_enabled and not game.city_env.glow_enabled)
	if quality.renderer == "gl_compatibility":
		assert(grid.get_node_or_null("post_aa") == null and grid.get_node_or_null("ssao") == null)
	elif quality.renderer == "forward_plus":
		set_choice(grid, "post_aa", 2)
		set_choice(grid, "ssao", 1)
		assert(root.screen_space_aa == Viewport.SCREEN_SPACE_AA_SMAA and game.city_env.ssao_enabled)
		set_choice(grid, "post_aa", 3)
		assert(root.use_taa and root.screen_space_aa == Viewport.SCREEN_SPACE_AA_DISABLED)
	var config := ConfigFile.new()
	assert(config.load(game.SETTINGS_PATH) == OK)
	assert(config.get_value("graphics", "render_scale") == 75)
	assert(config.get_value("graphics", "frame_limit") == 45)
	assert(not game.traffic_headlights.is_empty())
	var dipped: SpotLight3D = null
	for beam: SpotLight3D in game.traffic_headlights:
		if beam.has_meta(&"adjustable_traffic_headlight"):
			dipped = beam
			break
	assert(dipped != null)
	var own_headlight: SpotLight3D = game.headlights[0]
	var own_fade := own_headlight.distance_fade_begin
	assert(dipped.distance_fade_enabled and dipped.distance_fade_begin == 32.0 and dipped.distance_fade_length == 14.0)
	set_choice(grid, "traffic_headlight_range", quality.TRAFFIC_HEADLIGHTS_SHORT)
	assert(dipped.distance_fade_begin == 18.0 and dipped.distance_fade_length == 10.0)
	assert(own_headlight.distance_fade_begin == own_fade)
	for beam: SpotLight3D in game.traffic_headlights:
		if beam.has_meta(&"adjustable_traffic_headlight"):
			assert(beam.distance_fade_begin == 18.0 and beam.distance_fade_length == 10.0)
		elif beam.distance_fade_enabled:
			assert(beam.distance_fade_begin == 38.0, "Tram headlights retain their separate fade range")
	assert(config.load(game.SETTINGS_PATH) == OK)
	assert(config.get_value("graphics", "traffic_headlight_range") == quality.TRAFFIC_HEADLIGHTS_SHORT)
	set_choice(grid, "traffic_headlight_range", 999)
	assert(dipped.distance_fade_begin == 32.0 and dipped.distance_fade_length == 14.0)
	var lamp_shadows: CheckButton = game.find_child("StreetlampShadows", true, false)
	lamp_shadows.button_pressed = true
	assert(game.streetlamp_shadows)
	for lamp: SpotLight3D in game.shadow_streetlamps:
		assert(lamp.shadow_enabled)
	assert(config.load(game.SETTINGS_PATH) == OK and config.get_value("graphics", "streetlamp_shadows") == true)
	var parking_shadows: CheckButton = game.find_child("LimitParkedVehicleShadows", true, false)
	assert(not parking_shadows.button_pressed)
	var parked: Node3D = game.parked_cars[game.WHEEL_LOADER]
	var caster: GeometryInstance3D
	for part: GeometryInstance3D in parked.find_children("*", "GeometryInstance3D", true, false):
		if part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
			caster = part
			break
	assert(caster != null)
	game.camera.global_position = parked.global_position + Vector3.RIGHT * 27.0
	parking_shadows.button_pressed = true
	assert(caster.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and parked.visible)
	assert(config.load(game.SETTINGS_PATH) == OK and config.get_value("graphics", "limit_parked_vehicle_shadows", false))
	game.camera.global_position = parked.global_position + Vector3.RIGHT * 25.0
	game._update_parked_shadow_distance()
	assert(caster.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	game.camera.global_position = parked.global_position + Vector3.RIGHT * 23.0
	game._update_parked_shadow_distance()
	assert(caster.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
	game.camera.global_position = parked.global_position + Vector3.RIGHT * 27.0
	game._update_parked_shadow_distance()
	parking_shadows.button_pressed = false
	assert(caster.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON and game.suppressed_parked_shadows.is_empty())
	var distance: CheckButton = game.find_child("LongViewDistance", true, false)
	distance.button_pressed = true
	set_choice(grid, "render_scale", 100)
	var performance: Button = game.find_child("GraphicsPerformance", true, false)
	var parking_view: CheckButton = game.find_child("LimitParkedVehicleView", true, false)
	distance.button_pressed = false
	var temporary_cargo := MeshInstance3D.new()
	temporary_cargo.mesh = BoxMesh.new()
	parked.add_child(temporary_cargo)
	var hidden_source := MeshInstance3D.new()
	hidden_source.mesh = BoxMesh.new()
	hidden_source.layers = 0
	parked.add_child(hidden_source)
	var alternate_layer := MeshInstance3D.new()
	alternate_layer.mesh = BoxMesh.new()
	alternate_layer.layers = 3
	parked.add_child(alternate_layer)
	game.camera.global_position = parked.global_position + Vector3.RIGHT * 82.0
	parking_view.button_pressed = true
	game._update_parked_render_distance()
	assert(game.culled_parked_layers.has(parked))
	assert(temporary_cargo.layers == 0 and alternate_layer.layers == 0)
	assert(not game.culled_parked_layers[parked].has(hidden_source))
	temporary_cargo.free()
	parking_shadows.button_pressed = true
	assert(caster.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
	game.camera.global_position = parked.global_position + Vector3.RIGHT * 73.0
	game._update_parked_render_distance()
	game._update_parked_shadow_distance()
	assert(not game.culled_parked_layers.has(parked))
	assert(hidden_source.layers == 0 and alternate_layer.layers == 3)
	assert(hidden_source.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
	assert(not game.suppressed_parked_shadows[parked].has(hidden_source))
	assert(alternate_layer.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	hidden_source.free()
	alternate_layer.free()
	assert(caster.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	parking_shadows.button_pressed = false
	parking_view.button_pressed = false
	performance.pressed.emit()
	assert(dipped.distance_fade_begin == (18.0 if quality.renderer == "gl_compatibility" else 32.0))
	assert(is_equal_approx(root.scaling_3d_scale, .75) and root.msaa_3d == Viewport.MSAA_DISABLED)
	assert(not distance.button_pressed and not lamp_shadows.button_pressed and game.camera.far < 4000.0)
	assert(parking_view.button_pressed and game.limit_parked_vehicle_view)
	assert(game.city_env.sky.radiance_size == Sky.RADIANCE_SIZE_128)
	assert(parking_shadows.button_pressed == (quality.renderer in ["forward_plus", "gl_compatibility"]))
	assert(Engine.max_fps == 45 and not game.city_sun.shadow_enabled and not game.city_env.glow_enabled)
	for lamp: SpotLight3D in game.shadow_streetlamps:
		assert(not lamp.shadow_enabled)
	assert(config.load(game.SETTINGS_PATH) == OK)
	assert(config.get_value("graphics", "render_scale") == 75 and config.get_value("graphics", "msaa") == 0)
	assert(not config.get_value("graphics", "long_view_distance", true))
	assert(not config.get_value("graphics", "streetlamp_shadows", true))
	assert(config.get_value("graphics", "limit_parked_vehicle_view", false))
	assert(config.get_value("graphics", "sun_shadows") == 0)
	parking_shadows.button_pressed = false
	game.camera.global_position = parked.global_position + Vector3.RIGHT * 27.0
	parking_shadows.button_pressed = true
	game._update_parked_shadow_distance(.2)
	assert(caster.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
	lamp_shadows.button_pressed = true
	game._update_parked_shadow_distance(.2)
	assert(caster.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	lamp_shadows.button_pressed = false
	parking_shadows.button_pressed = false
	assert(caster.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
	set_choice(grid, "sun_shadows", 1)
	parking_shadows.button_pressed = true
	assert(caster.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	parking_shadows.button_pressed = false
	var default_shadow_range := 24.0 if OS.get_environment("SteamDeck") == "1" else 45.0
	assert(game.city_sun.directional_shadow_max_distance == default_shadow_range)
	performance.pressed.emit()
	assert(game.city_sun.shadow_enabled and game.city_sun.directional_shadow_max_distance == 24.0)
	assert(config.load(game.SETTINGS_PATH) == OK)
	assert(config.get_value("graphics", "sun_shadows") == quality.SUN_SHADOWS_SHORT)
	assert(quality.adaptive_enabled())
	assert(root.mesh_lod_threshold == 4.0 and config.get_value("graphics", "model_detail") == 4)
	set_choice(grid, "model_detail", 1)
	assert(root.mesh_lod_threshold == 1.0)
	assert(config.load(game.SETTINGS_PATH) == OK and config.get_value("graphics", "model_detail") == 1)
	assert(config.get_value("graphics", "adaptive_resolution") == 1)
	assert(game.camera.far == 130.0 and config.get_value("graphics", "view_range") == 130)
	distance.button_pressed = true
	assert(game.camera.far == 4000.0)
	set_choice(grid, "view_range", 100)
	if distance.button_pressed or game.long_view_distance or game.camera.far != 100.0:
		printerr("Explicit view distance ignored while extended view was active")
		game._finish_quit(false, 1)
		return
	assert(config.load(game.SETTINGS_PATH) == OK and not config.get_value("graphics", "long_view_distance", true))
	distance.button_pressed = true
	assert(grid.get_node("view_range").allow_reselect)
	set_choice(grid, "view_range", 100)
	assert(not distance.button_pressed and not game.culled_parked_layers.is_empty())
	assert(game.camera.far == 100.0)
	assert(config.load(game.SETTINGS_PATH) == OK and config.get_value("graphics", "view_range") == 100)
	quality.load_preferences(config)
	assert(game._camera_view_distance() == 100.0)
	game._apply_long_view_distance(true)
	assert(game.camera.far == 4000.0)
	game._apply_long_view_distance(false)
	assert(game.camera.far == 100.0)
	set_choice(grid, "view_range", 130)
	assert(game.camera.far == 130.0)
	set_choice(grid, "sun_shadows", 1)
	quality.load_preferences(config)
	quality.apply_lighting(game.city_sun, game.city_env)
	assert(game.city_sun.directional_shadow_max_distance == 24.0)
	assert(config.get_value("graphics", "sky_reflections") == 128)
	set_choice(grid, "sky_reflections", 256)
	assert(game.city_env.sky.radiance_size == Sky.RADIANCE_SIZE_256)
	config.set_value("graphics", "frame_limit", -500)
	quality.load_preferences(config)
	quality.apply_viewport(root)
	quality.apply_lighting(game.city_sun, game.city_env)
	assert(game.city_env.sky.radiance_size == Sky.RADIANCE_SIZE_128)
	assert(Engine.max_fps == quality.startup.frame_limit)
	set_choice(grid, "render_scale", 85)
	set_choice(grid, "adaptive_resolution", 1)
	set_choice(grid, "frame_limit", 30)
	set_choice(grid, "sun_shadows", 0)
	assert(quality.adaptive_enabled())
	assert(Engine.max_fps == 30)
	for frame in 30 * 15:
		quality.update_adaptive_resolution(root, 1.0 / 30.0, true, 220.0)
	assert(is_equal_approx(root.scaling_3d_scale, .85) and quality.adaptive_view_step == 0,
		"Sustained 30 FPS must keep the original graphics with a 30 FPS cap")
	for frame in 20 * 3:
		quality.update_adaptive_resolution(root, 1.0 / 20.0, true, 220.0)
	assert(is_equal_approx(root.scaling_3d_scale, .75) and quality.adaptive_view_step == 0,
		"A sustained drop below the 30 FPS cap must reduce quality")
	for frame in 30 * 13:
		quality.update_adaptive_resolution(root, 1.0 / 30.0, true, 220.0)
	assert(is_equal_approx(root.scaling_3d_scale, .85) and quality.adaptive_view_step == 0,
		"Stable performance at the cap must allow recovery")
	# A different frame budget must not roll back a successful recovery.
	assert(quality.trial_windows_left > 0)
	set_choice(grid, "frame_limit", 45)
	assert(quality.trial_windows_left == 0 and quality.frame_count == 0)
	for frame in 2 * 20:
		quality.update_adaptive_resolution(root, .05, true, 220.0)
	set_choice(grid, "frame_limit", 30)
	for frame in 20:
		quality.update_adaptive_resolution(root, .05, true, 220.0)
	assert(is_equal_approx(root.scaling_3d_scale, .85),
		"Samples taken at 45 FPS cap must not trigger a reduction at the new 30 FPS cap")
	for frame in 2 * 20:
		quality.update_adaptive_resolution(root, .05, true, 220.0)
	assert(is_equal_approx(root.scaling_3d_scale, .75))
	quality.sample_adaptive_frame(root, true, 1000000, 220.0)
	quality.sample_adaptive_frame(root, true, 1050000, 220.0)
	assert(quality.frame_count == 1)
	set_choice(grid, "vsync", 0)
	assert(quality.frame_count == 0 and quality.last_frame_usec == -1)
	assert(is_equal_approx(root.scaling_3d_scale, .75))
	set_choice(grid, "vsync", 999)
	set_choice(grid, "render_scale", 85)
	for frame in 64:
		quality.update_adaptive_resolution(root, .125, false)
	assert(is_equal_approx(root.scaling_3d_scale, .85))
	for frame in 16:
		quality.update_adaptive_resolution(root, .125, true)
	assert(is_equal_approx(root.scaling_3d_scale, .85))
	quality.update_adaptive_resolution(root, 1.0, true)
	for frame in 8:
		quality.update_adaptive_resolution(root, .125, true)
	assert(is_equal_approx(root.scaling_3d_scale, .85))
	for frame in 16:
		quality.update_adaptive_resolution(root, .125, true)
	assert(is_equal_approx(root.scaling_3d_scale, .75))
	for frame in 192:
		quality.update_adaptive_resolution(root, .125, true)
	assert(is_equal_approx(root.scaling_3d_scale, .50))
	for frame in 3 * 12 * 32:
		quality.update_adaptive_resolution(root, .03125, true)
	assert(is_equal_approx(root.scaling_3d_scale, .80))
	for frame in 24:
		quality.update_adaptive_resolution(root, .125, true)
	assert(is_equal_approx(root.scaling_3d_scale, .70))
	for frame in 12 * 32:
		quality.update_adaptive_resolution(root, .03125, true)
	assert(is_equal_approx(root.scaling_3d_scale, .70), "A failed recovery must delay the next attempt")
	for frame in 12 * 32:
		quality.update_adaptive_resolution(root, .03125, true)
	assert(is_equal_approx(root.scaling_3d_scale, .80), "Stable performance must eventually permit recovery")
	assert(config.load(game.SETTINGS_PATH) == OK)
	assert(config.get_value("graphics", "adaptive_resolution") == 1)
	assert(config.get_value("graphics", "render_scale") == 85)
	set_choice(grid, "render_scale", 85)
	for interval in 3:
		quality.update_adaptive_resolution(root, .5, true)
		quality.update_adaptive_resolution(root, 1.1, true)
	assert(is_equal_approx(root.scaling_3d_scale, .75),
		"Alternating slow frames and stalls must count as sustained load")
	set_choice(grid, "render_scale", 85)
	set_choice(grid, "render_scale", 85)
	var now_usec := 0
	quality.sample_adaptive_frame(root, true, now_usec)
	for frame in 4:
		now_usec += 500000
		quality.sample_adaptive_frame(root, true, now_usec)
	assert(is_equal_approx(root.scaling_3d_scale, .85))
	# Tree pause suppresses _process entirely, even while the clock keeps advancing.
	assert(quality.low_windows == 2 and quality.previous_frame_slow)
	game._request_quit()
	assert(paused)
	game._cancel_quit()
	assert(not paused)
	now_usec += 3000000
	quality.sample_adaptive_frame(root, true, now_usec)
	if quality.low_windows != 0 or quality.frame_count != 0 or not is_equal_approx(root.scaling_3d_scale, .85):
		printerr("Quit confirmation time leaked into adaptive quality")
		quit(1)
		return
	for frame in 4:
		now_usec += 500000
		quality.sample_adaptive_frame(root, true, now_usec)
	# A native child window can take and return focus between two frames,
	# without suspending the application or pausing the scene tree.
	root.focus_exited.emit()
	root.focus_entered.emit()
	now_usec += 2000000
	quality.sample_adaptive_frame(root, true, now_usec)
	if quality.low_windows or quality.frame_count or not is_equal_approx(root.scaling_3d_scale, .85):
		printerr("Window focus gap counted as sustained load")
		quit(1)
		return
	for frame in 4:
		now_usec += 500000
		quality.sample_adaptive_frame(root, true, now_usec)
	quality.sample_adaptive_frame(root, false, now_usec)
	now_usec += 2000000
	quality.sample_adaptive_frame(root, true, now_usec)
	for frame in 6:
		now_usec += 500000
		quality.sample_adaptive_frame(root, true, now_usec)
		if frame < 5:
			assert(is_equal_approx(root.scaling_3d_scale, .85))
	assert(is_equal_approx(root.scaling_3d_scale, .75))
	set_choice(grid, "render_scale", 85)
	quality.sample_adaptive_frame(root, true, now_usec)
	for frame in 4:
		now_usec += 1100000
		quality.sample_adaptive_frame(root, true, now_usec)
		if frame < 3:
			assert(is_equal_approx(root.scaling_3d_scale, .85))
	assert(is_equal_approx(root.scaling_3d_scale, .75), "Consecutive stalls must lower the scale")
	config.set_value("graphics", "future_quality", 7)
	assert(config.save(game.SETTINGS_PATH) == OK)
	set_choice(grid, "adaptive_resolution", 0)
	assert(not quality.adaptive_enabled() and is_equal_approx(root.scaling_3d_scale, .85))
	assert(config.load(game.SETTINGS_PATH) == OK and config.has_section_key("graphics", "future_quality"))
	assert(config.get_value("graphics", "future_quality") == 7)
	if quality.renderer == "gl_compatibility":
		quality.select("sun_shadows", quality.DEFAULT)
		set_choice(grid, "adaptive_resolution", 1)
		for frame in 24:
			quality.update_adaptive_resolution(root, .125, true, 220.0, .75)
		assert(quality.adaptive_shadow_step == 0 and quality.adaptive_view_step == 1)
		quality.apply_sun_shadows(game.city_sun, .75)
		check_minimum_adaptive_shadows(game)
		set_choice(grid, "render_scale", 85)
		# Lose one shadow level by day, then resolution after nightfall.
		for frame in 24:
			quality.update_adaptive_resolution(root, .125, true)
		assert(quality.adaptive_shadow_step == 1)
		for frame in 24:
			quality.update_adaptive_resolution(root, .125, true, 0.0, .75)
		assert(is_equal_approx(root.scaling_3d_scale, .75))
		for frame in 12 * 32:
			quality.update_adaptive_resolution(root, .03125, true, 0.0, .75)
		assert(is_equal_approx(root.scaling_3d_scale, .85) and quality.adaptive_shadow_step == 1)
		for frame in 24:
			quality.update_adaptive_resolution(root, .125, true, 0.0, .75)
		assert(is_equal_approx(root.scaling_3d_scale, .75) and quality.adaptive_shadow_step == 1)
		set_choice(grid, "adaptive_resolution", 0)
	set_choice(grid, "sun_shadows", quality.SUN_SHADOWS_SHORT)
	set_choice(grid, "render_scale", 50)
	set_choice(grid, "adaptive_resolution", 1)
	for frame in 24:
		quality.update_adaptive_resolution(root, .125, true)
	quality.apply_sun_shadows(game.city_sun)
	check_minimum_adaptive_shadows(game)
	assert(is_equal_approx(root.scaling_3d_scale, .50))
	assert(config.load(game.SETTINGS_PATH) == OK and config.get_value("graphics", "sun_shadows") == quality.SUN_SHADOWS_SHORT)
	for frame in 12 * 32:
		quality.update_adaptive_resolution(root, .03125, true)
	quality.apply_sun_shadows(game.city_sun)
	assert(game.city_sun.shadow_enabled and game.city_sun.directional_shadow_max_distance == quality.SHORT_SUN_SHADOW_RANGE)
	for frame in 24:
		quality.update_adaptive_resolution(root, .125, true)
	quality.apply_sun_shadows(game.city_sun)
	check_minimum_adaptive_shadows(game)
	set_choice(grid, "adaptive_resolution", 0)
	assert(game.city_sun.shadow_enabled)
	set_choice(grid, "render_scale", 75)
	set_choice(grid, "adaptive_resolution", 1)
	for frame in 60:
		quality.update_adaptive_resolution(root, .05, true)
	quality.apply_sun_shadows(game.city_sun)
	assert(game.city_sun.shadow_enabled and is_equal_approx(root.scaling_3d_scale, .65))
	set_choice(grid, "render_scale", 75)
	for frame in 24:
		quality.update_adaptive_resolution(root, .125, true)
	quality.apply_sun_shadows(game.city_sun)
	check_minimum_adaptive_shadows(game)
	assert(is_equal_approx(root.scaling_3d_scale, .75))
	set_choice(grid, "adaptive_resolution", 0)
	set_choice(grid, "render_scale", 50)
	if OS.get_environment("SteamDeck") != "1":
		set_choice(grid, "sun_shadows", 1)
		set_choice(grid, "adaptive_resolution", 1)
		for frame in 24:
			quality.update_adaptive_resolution(root, .125, true)
		quality.apply_sun_shadows(game.city_sun)
		assert(game.city_sun.shadow_enabled and game.city_sun.directional_shadow_max_distance == quality.SHORT_SUN_SHADOW_RANGE)
		for frame in 24:
			quality.update_adaptive_resolution(root, .125, true)
		quality.apply_sun_shadows(game.city_sun)
		check_minimum_adaptive_shadows(game)
		set_choice(grid, "adaptive_resolution", 0)
		assert(game.city_sun.shadow_enabled and game.city_sun.directional_shadow_max_distance == quality.FULL_SUN_SHADOW_RANGE)
	set_choice(grid, "view_range", 220)
	set_choice(grid, "sun_shadows", 0)
	set_choice(grid, "adaptive_resolution", 1)
	for expected: float in [160.0, 130.0, 100.0, 100.0]:
		for frame in 24:
			quality.update_adaptive_resolution(root, .125, true, 220.0)
		assert(game._camera_view_distance() == expected)
	assert(config.load(game.SETTINGS_PATH) == OK and config.get_value("graphics", "view_range") == 220)
	game._apply_long_view_distance(true)
	assert(game.camera.far == 4000.0)
	for frame in 24:
		quality.update_adaptive_resolution(root, .125, true, 0.0)
	assert(game.camera.far == 4000.0 and quality.adaptive_view_step == 3)
	game._apply_long_view_distance(false)
	assert(game.camera.far == 100.0)
	for expected: float in [130.0, 160.0, 220.0]:
		for frame in 12 * 32:
			quality.update_adaptive_resolution(root, .03125, true, 220.0)
		assert(game._camera_view_distance() == expected)
	set_choice(grid, "view_range", 160)
	for frame in 24:
		quality.update_adaptive_resolution(root, .125, true, 160.0)
	assert(game._camera_view_distance() == 130.0)
	for frame in 75:
		quality.update_adaptive_resolution(root, .04, true, 160.0)
	assert(game._camera_view_distance() == 130.0)
	set_choice(grid, "view_range", 130)
	for frame in 24:
		quality.update_adaptive_resolution(root, .125, true, 130.0)
	assert(game._camera_view_distance() == 100.0)
	for frame in 12 * 32:
		quality.update_adaptive_resolution(root, .03125, true, 130.0)
	assert(game._camera_view_distance() == 130.0)
	set_choice(grid, "adaptive_resolution", 0)
	assert(game.camera.far == 130.0)
	set_choice(grid, "render_scale", 75)
	set_choice(grid, "view_range", 220)
	set_choice(grid, "adaptive_resolution", 1)
	for expected: float in [160.0, 130.0, 100.0]:
		for frame in 24:
			quality.update_adaptive_resolution(root, .125, true, 220.0)
		assert(game._camera_view_distance() == expected and is_equal_approx(root.scaling_3d_scale, .75))
	for frame in 24:
		quality.update_adaptive_resolution(root, .125, true, 220.0)
	assert(game._camera_view_distance() == 100.0 and is_equal_approx(root.scaling_3d_scale, .65))
	for frame in 12 * 32:
		quality.update_adaptive_resolution(root, .03125, true, 220.0)
	assert(game._camera_view_distance() == 130.0)
	for frame in 3 * 20:
		quality.update_adaptive_resolution(root, .05, true, 220.0)
	assert(game._camera_view_distance() == 100.0 and is_equal_approx(root.scaling_3d_scale, .65),
		"A failed view distance increase must undo that change and preserve sharpness")
	assert(quality.recovery_windows == 24)
	# A slowdown starting in the last trial window still needs three samples.
	for frame in 24 * 32:
		quality.update_adaptive_resolution(root, .03125, true, 220.0)
	assert(game._camera_view_distance() == 130.0)
	for frame in (quality.ADAPTIVE_TRIAL_WINDOWS - 1) * 32:
		quality.update_adaptive_resolution(root, .03125, true, 220.0)
	for frame in 2 * 20:
		quality.update_adaptive_resolution(root, .05, true, 220.0)
	assert(game._camera_view_distance() == 130.0)
	for frame in 20:
		quality.update_adaptive_resolution(root, .05, true, 220.0)
	assert(game._camera_view_distance() == 100.0 and is_equal_approx(root.scaling_3d_scale, .65),
		"Late slowdown must revert the view trial before reducing resolution")
	assert(quality.recovery_windows == 48)
	for frame in (48 + quality.ADAPTIVE_TRIAL_WINDOWS - 1) * 32:
		quality.update_adaptive_resolution(root, .03125, true, 220.0)
	for frame in 20:
		quality.update_adaptive_resolution(root, .05, true, 220.0)
	assert(quality.trial_windows_left == 1)
	for frame in 32:
		quality.update_adaptive_resolution(root, .03125, true, 220.0)
	assert(quality.trial_windows_left == 0 and quality.recovery_windows == quality.ADAPTIVE_HIGH_WINDOWS)
	assert(game._camera_view_distance() == 130.0 and is_equal_approx(root.scaling_3d_scale, .65))
	set_choice(grid, "adaptive_resolution", 0)
	assert(game.camera.far == 220.0 and is_equal_approx(root.scaling_3d_scale, .75))
	set_choice(grid, "render_scale", 75)
	set_choice(grid, "view_range", 100)
	set_choice(grid, "sun_shadows", 0)
	set_choice(grid, "model_detail", 999)
	set_choice(grid, "adaptive_resolution", 1)
	for frame in 24:
		quality.update_adaptive_resolution(root, .125, true, 100.0)
	assert(quality.adaptive_model_detail and root.mesh_lod_threshold == 4.0)
	assert(is_equal_approx(root.scaling_3d_scale, .75))
	for frame in 24:
		quality.update_adaptive_resolution(root, .125, true, 100.0)
	assert(quality.adaptive_model_detail and is_equal_approx(root.scaling_3d_scale, .65))
	for frame in 12 * 32:
		quality.update_adaptive_resolution(root, .03125, true, 100.0)
	assert(quality.adaptive_model_detail and is_equal_approx(root.scaling_3d_scale, .75))
	assert(config.load(game.SETTINGS_PATH) == OK and config.get_value("graphics", "model_detail") == quality.DEFAULT)
	for frame in 12 * 32:
		quality.update_adaptive_resolution(root, .03125, true, 100.0)
	assert(not quality.adaptive_model_detail and root.mesh_lod_threshold == quality.startup.mesh_lod_threshold)
	for frame in 24:
		quality.update_adaptive_resolution(root, .125, true, 100.0)
	assert(quality.adaptive_model_detail)
	set_choice(grid, "model_detail", 1)
	for frame in 24:
		quality.update_adaptive_resolution(root, .125, true, 100.0)
	assert(not quality.adaptive_model_detail and root.mesh_lod_threshold == 1.0)
	# A scale trial may start while automatic model detail is still reduced.
	# Its rollback must preserve a manual model choice made during the trial.
	set_choice(grid, "adaptive_resolution", 1)
	set_choice(grid, "model_detail", 999)
	for frame in 48:
		quality.update_adaptive_resolution(root, .125, true, 100.0)
	for frame in 12 * 32:
		quality.update_adaptive_resolution(root, .03125, true, 100.0)
	assert(quality.trial_windows_left > 0 and quality.adaptive_model_detail)
	assert(is_equal_approx(root.scaling_3d_scale, .75))
	set_choice(grid, "model_detail", 1)
	for frame in 24:
		quality.update_adaptive_resolution(root, .125, true, 100.0)
	if quality.adaptive_model_detail or root.mesh_lod_threshold != 1.0:
		printerr("Scale rollback replaced manual model detail")
		game._finish_quit(false, 1)
		return
	assert(is_equal_approx(root.scaling_3d_scale, .65))
	assert(config.load(game.SETTINGS_PATH) == OK and config.get_value("graphics", "model_detail") == 1)
	var graphical := DisplayServer.get_name() != "headless"
	var preset_occlusion: bool = quality.renderer in ["forward_plus", "gl_compatibility"]
	assert(config.load(game.SETTINGS_PATH) == OK)
	assert((config.get_value("graphics", "building_occlusion", quality.DEFAULT) == 1) == preset_occlusion)
	assert(root.use_occlusion_culling == (graphical and preset_occlusion))
	set_choice(grid, "building_occlusion", 0)
	assert(not root.use_occlusion_culling)
	set_choice(grid, "building_occlusion", 1)
	assert(root.use_occlusion_culling == graphical)
	assert(config.load(game.SETTINGS_PATH) == OK and config.get_value("graphics", "building_occlusion") == 1)
	var occluders: Array[Node] = game.find_children("Building occluder*", "OccluderInstance3D", true, false)
	assert(not occluders.is_empty() if graphical else occluders.is_empty())
	set_choice(grid, "building_occlusion", 0)
	assert(not root.use_occlusion_culling)
	set_choice(grid, "building_occlusion", 1)
	assert(game.find_children("Building occluder*", "OccluderInstance3D", true, false) == occluders)
	# Reset below checks daylight defaults independently of the local clock.
	game.time_mode = 0
	game._update_daylight(0)
	var reset: Button = game.find_child("ResetGraphicsQuality", true, false)
	distance.button_pressed = true
	assert(game.camera.far == 4000.0)
	reset.pressed.emit()
	assert(not distance.button_pressed and not game.long_view_distance)
	assert(config.load(game.SETTINGS_PATH) == OK and not config.get_value("graphics", "long_view_distance", true))
	assert(dipped.distance_fade_begin == 32.0 and dipped.distance_fade_length == 14.0)
	assert(root.use_occlusion_culling == expected_occlusion)
	assert(is_equal_approx(root.scaling_3d_scale, quality.startup.render_scale))
	assert(root.mesh_lod_threshold == quality.startup.mesh_lod_threshold)
	assert(root.msaa_3d == quality.startup.msaa and Engine.max_fps == quality.startup.frame_limit)
	assert(game.city_sun.shadow_enabled and game.city_env.glow_enabled and not game.city_env.ssao_enabled)
	var reset_shadow_range := 24.0 if OS.has_feature("windows") else default_shadow_range
	assert(game.city_sun.directional_shadow_max_distance == reset_shadow_range)
	assert(game.camera.far == (160.0 if OS.get_environment("SteamDeck") == "1" else 220.0))
	assert(game.city_env.sky.radiance_size == Sky.RADIANCE_SIZE_256)
	for choice: Node in grid.get_children():
		if choice is OptionButton:
			assert(choice.selected == 0)
	if quality.renderer == "gl_compatibility":
		game.time_mode = 1
		game._update_daylight(0)
		assert(game.city_sun.shadow_enabled and game.city_sun.directional_shadow_max_distance == quality.NEAR_SUN_SHADOW_RANGE)
		game.time_mode = 2
		game.day_phase = .27
		game._update_daylight(0)
		assert(game.city_sun.directional_shadow_max_distance == quality.NEAR_SUN_SHADOW_RANGE)
		set_choice(grid, "sun_shadows", 1)
		assert(game.city_sun.directional_shadow_max_distance == quality.FULL_SUN_SHADOW_RANGE)
		set_choice(grid, "sun_shadows", 999)
		assert(game.city_sun.directional_shadow_max_distance == quality.NEAR_SUN_SHADOW_RANGE)
		game.time_mode = 0
		game._update_daylight(0)
		assert(game.city_sun.directional_shadow_max_distance == reset_shadow_range)
	var temporal = preload("res://scripts/graphics_quality.gd").new()
	if quality.renderer == "forward_plus":
		root.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2
		temporal.capture(root, "forward_plus")
		assert(not temporal.supports("msaa") and temporal.choices("post_aa").size() == 4)
	check_saved_upscaler(game)
	if graphical:
		# Let the restored sky and daylight finish their queued render updates.
		for frame in 5:
			await process_frame
			await RenderingServer.frame_post_draw
	print("Graphics options, renderer filtering, persistence and reset verified on ", quality.renderer)
	game._finish_quit(false)

func check_minimum_adaptive_shadows(game: Node3D) -> void:
	var quality = game.graphics_quality
	if quality.renderer == "gl_compatibility":
		assert(game.city_sun.shadow_enabled)
		assert(game.city_sun.directional_shadow_max_distance == quality.NEAR_SUN_SHADOW_RANGE)
	else:
		assert(not game.city_sun.shadow_enabled)

func set_choice(grid: GridContainer, key: String, value: int) -> void:
	var control := grid.get_node(key) as OptionButton
	var index := control.get_item_index(value)
	assert(index >= 0)
	control.select(index)
	control.item_selected.emit(index)

func check_saved_upscaler(game: Node3D) -> void:
	const OVERRIDE_PATH := "user://graphics.cfg"
	var profile := ConfigFile.new()
	profile.set_value("rendering", "renderer/rendering_method", "forward_plus")
	profile.set_value("rendering", "scaling_3d/mode", Viewport.SCALING_3D_MODE_NEAREST)
	profile.set_value("rendering", "scaling_3d/scale", .75)
	profile.set_value("rendering", "anti_aliasing/quality/msaa_3d", Viewport.MSAA_DISABLED)
	assert(profile.save(OVERRIDE_PATH) == OK)
	root.scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST
	root.scaling_3d_scale = .75
	game._apply_saved_dlss_setting()
	assert(root.scaling_3d_mode == Viewport.SCALING_3D_MODE_NEAREST)
	assert(is_equal_approx(root.scaling_3d_scale, .75))
	if OS.has_feature("linux"):
		profile.set_value("rendering", "scaling_3d/mode", 5)
		profile.set_value("rendering", "scaling_3d/scale", .67)
	else:
		profile.set_value("harbortown", "upscaler", "dlss")
		profile.set_value("rendering", "scaling_3d/mode", Viewport.SCALING_3D_MODE_BILINEAR)
		profile.set_value("rendering", "scaling_3d/scale", 1.0)
	assert(profile.save(OVERRIDE_PATH) == OK)
	for restart in 2:
		game._apply_saved_dlss_setting()
		assert(profile.load(OVERRIDE_PATH) == OK and game._saved_dlss_selected(profile))
		assert(profile.get_value("rendering", "scaling_3d/mode") == Viewport.SCALING_3D_MODE_BILINEAR)
		if not game._active_renderer_reports_dlss():
			assert(root.scaling_3d_mode == Viewport.SCALING_3D_MODE_BILINEAR)
			assert(is_equal_approx(root.scaling_3d_scale, 1.0))
	print("Saved Nearest scaling survived and the legacy DLSS profile migrated to a named selection.")
