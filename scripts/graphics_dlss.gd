extends RefCounted
## DLSS selection survives restarts; the NGX capability query decides activation.

static func engine_has_backend() -> bool:
	if not ClassDB.class_has_integer_constant("Viewport", "SCALING_3D_MODE_DLSS"):
		return false
	if ClassDB.class_has_method("RenderingServer", "has_dlss_support"):
		return bool(RenderingServer.call("has_dlss_support"))
	return ClassDB.class_has_method("RenderingServer", "is_dlss_supported")

static func offer_choice(compiled: bool, desktop: bool, vendor: String) -> bool:
	return compiled and desktop and vendor.to_lower().contains("nvidia")

static func can_choose() -> bool:
	return offer_choice(engine_has_backend(), OS.has_feature("windows") or OS.has_feature("linux"),
		RenderingServer.get_video_adapter_vendor())

static func runtime_available() -> bool:
	if not engine_has_backend() or RenderingServer.get_current_rendering_method() != "forward_plus":
		return false
	if RenderingServer.get_current_rendering_driver_name() != "vulkan":
		return false
	return ClassDB.class_has_method("RenderingServer", "is_dlss_supported") and bool(RenderingServer.call("is_dlss_supported"))

static func request(config: ConfigFile) -> void:
	config.set_value("harbortown", "upscaler", "dlss")
	config.set_value("rendering", "renderer/rendering_method", "forward_plus")
	config.set_value("rendering", "rendering_device/driver", "vulkan")
	config.set_value("rendering", "rendering_device/driver.windows", "vulkan")
	# Store a portable mode. Resolve DLSS's enum in the running engine after restart.
	config.set_value("rendering", "scaling_3d/mode", Viewport.SCALING_3D_MODE_BILINEAR)
	config.set_value("rendering", "scaling_3d/scale", 1.0)
	config.set_value("rendering", "anti_aliasing/quality/msaa_3d", Viewport.MSAA_DISABLED)
	config.set_value("rendering", "anti_aliasing/quality/use_taa", false)

static func apply(window: Window, available: bool) -> bool:
	var active := available and ClassDB.class_has_integer_constant("Viewport", "SCALING_3D_MODE_DLSS")
	window.set("scaling_3d_mode", ClassDB.class_get_integer_constant("Viewport", "SCALING_3D_MODE_DLSS")
		if active else Viewport.SCALING_3D_MODE_BILINEAR)
	window.scaling_3d_scale = 2.0 / 3.0 if active else 1.0
	if active:
		window.msaa_3d = Viewport.MSAA_DISABLED
		window.use_taa = false
	return active

static func recover_if_unavailable(window: Window, quality, available: bool) -> bool:
	if not quality.dlss_scaler or available:
		return false
	var baseline := {}
	for key in ["hdr", "vrs"]:
		if quality.startup.get(key) is Dictionary:
			baseline[key] = quality.startup[key]
	apply(window, false)
	quality.capture(window, RenderingServer.get_current_rendering_method())
	for key in baseline:
		quality.startup[key] = baseline[key]
	quality.apply_viewport(window)
	return true
