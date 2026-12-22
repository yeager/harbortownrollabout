extends SceneTree

const DLSS = preload("res://scripts/graphics_dlss.gd")

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	assert(not DLSS.offer_choice(false, true, "NVIDIA"))
	assert(not DLSS.offer_choice(true, false, "NVIDIA"))
	assert(not DLSS.offer_choice(true, true, "AMD"))
	assert(DLSS.offer_choice(true, true, "NVIDIA Corporation"))
	var defaults := ConfigFile.new()
	assert(DLSS.quality_mode(defaults) == "quality")
	for malformed in ["unknown", "", 42, null, ["performance"]]:
		defaults.set_value("harbortown", "dlss_quality", malformed)
		assert(DLSS.quality_mode(defaults) == "quality")
	var expected_scales := [2.0 / 3.0, .58, .5, 1.0 / 3.0, 1.0]
	for index in DLSS.QUALITY_MODES.size():
		defaults.set_value("harbortown", "dlss_quality", DLSS.QUALITY_MODES[index])
		assert(DLSS.quality_mode(defaults) == DLSS.QUALITY_MODES[index])
		assert(is_equal_approx(DLSS.quality_scale(DLSS.quality_mode(defaults)), expected_scales[index]))
		DLSS.request(defaults)
		assert(DLSS.quality_mode(defaults) == DLSS.QUALITY_MODES[index])
		assert(not DLSS.apply(root, false, DLSS.quality_mode(defaults)))
		assert(is_equal_approx(root.scaling_3d_scale, 1.0))
	var config := ConfigFile.new()
	config.set_value("graphics", "view_range", 220)
	config.set_value("other", "keep", "untouched")
	DLSS.request(config)
	assert(config.get_value("rendering", "renderer/rendering_method") == "forward_plus")
	assert(config.get_value("rendering", "rendering_device/driver") == "vulkan")
	assert(config.get_value("rendering", "rendering_device/driver.windows") == "vulkan")
	assert(config.get_value("rendering", "scaling_3d/mode") == Viewport.SCALING_3D_MODE_BILINEAR)
	assert(config.get_value("rendering", "anti_aliasing/quality/msaa_3d") == Viewport.MSAA_DISABLED)
	assert(not config.get_value("rendering", "anti_aliasing/quality/use_taa"))
	assert(config.get_value("harbortown", "upscaler") == "dlss")
	assert(config.get_value("graphics", "view_range") == 220)
	assert(config.get_value("other", "keep") == "untouched")
	assert(config.save("user://dlss-selection-test.cfg") == OK)
	var loaded := ConfigFile.new()
	assert(loaded.load("user://dlss-selection-test.cfg") == OK)
	assert(loaded.get_value("harbortown", "upscaler") == "dlss")
	root.scaling_3d_scale = .5
	assert(not DLSS.apply(root, false))
	assert(root.scaling_3d_mode == Viewport.SCALING_3D_MODE_BILINEAR)
	assert(is_equal_approx(root.scaling_3d_scale, 1.0))
	var quality := preload("res://scripts/graphics_quality.gd").new()
	quality.capture(root, RenderingServer.get_current_rendering_method())
	quality.values["render_scale"] = 75
	quality.startup.render_scale = 1.0 / 3.0
	quality.dlss_scaler = true
	assert(not quality.supports("render_scale"))
	assert(is_equal_approx(quality._base_render_scale(), 1.0 / 3.0))
	quality.temporal_scaler = true
	assert(not DLSS.recover_if_unavailable(root, quality, true))
	assert(quality.dlss_scaler)
	assert(DLSS.recover_if_unavailable(root, quality, false))
	assert(not quality.dlss_scaler and not quality.temporal_scaler)
	assert(quality.supports("render_scale"))
	assert(is_equal_approx(root.scaling_3d_scale, .75))
	assert(root.scaling_3d_mode == Viewport.SCALING_3D_MODE_BILINEAR)
	assert(loaded.get_value("harbortown", "upscaler") == "dlss")
	if "--expect-ngx" in OS.get_cmdline_user_args():
		assert(ClassDB.class_has_method("RenderingServer", "has_dlss_support"))
		assert(RenderingServer.call("has_dlss_support"))
		assert(ClassDB.class_get_integer_constant("Viewport", "SCALING_3D_MODE_DLSS") == 6)
		assert(Viewport.SCALING_3D_MODE_NEAREST == 5)
	if "--expect-no-ngx" in OS.get_cmdline_user_args():
		assert(not RenderingServer.call("has_dlss_support"))
	if DisplayServer.get_name() == "headless":
		assert(not DLSS.runtime_available())
	DirAccess.remove_absolute("user://dlss-selection-test.cfg")
	print("DLSS settings: Vulkan restart, portable saved mode, hardware choice and fallback passed")
	quit()
