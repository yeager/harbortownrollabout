extends RefCounted
## Keep requested HDR separate from the display's dynamically active output mode.

static func offer_choice(renderer: String, platform_hdr: bool, device_hdr: bool) -> bool:
	return renderer in ["forward_plus", "mobile"] and platform_hdr and device_hdr

static func can_choose(renderer: String) -> bool:
	if not DisplayServer.has_feature(DisplayServer.FEATURE_HDR_OUTPUT):
		return false
	var device := RenderingServer.get_rendering_device()
	return offer_choice(renderer, true, device != null and device.has_feature(RenderingDevice.SUPPORTS_HDR_OUTPUT))

static func manual_white() -> bool:
	return OS.get_name() == "Windows"

static func manual_peak() -> bool:
	return OS.get_name() in ["Windows", "macOS"]

static func capture(window: Window) -> Dictionary:
	var state := {"requested": window.hdr_output_requested, "reference": -1.0, "peak": -1.0}
	if DisplayServer.has_feature(DisplayServer.FEATURE_HDR_OUTPUT):
		state.reference = DisplayServer.window_get_hdr_output_reference_luminance(window.get_window_id())
		state.peak = DisplayServer.window_get_hdr_output_max_luminance(window.get_window_id())
	return state

static func apply(window: Window, renderer: String, requested: bool, reference: float, peak: float) -> void:
	# Avoid unsupported DisplayServer calls and expensive unchanged swapchain updates.
	if not DisplayServer.has_feature(DisplayServer.FEATURE_HDR_OUTPUT):
		return
	var id := window.get_window_id()
	var enable := requested and can_choose(renderer)
	for viewport: SubViewport in window.find_children("*", "SubViewport", true, false):
		prepare_subviewport(viewport, enable)
	if window.hdr_output_requested != enable:
		window.hdr_output_requested = enable
	if manual_white() and not is_equal_approx(DisplayServer.window_get_hdr_output_reference_luminance(id), reference):
		DisplayServer.window_set_hdr_output_reference_luminance(reference, id)
	if manual_peak() and not is_equal_approx(DisplayServer.window_get_hdr_output_max_luminance(id), peak):
		DisplayServer.window_set_hdr_output_max_luminance(peak, id)

static func status_message(window: Window, requested: bool) -> String:
	if DisplayServer.has_feature(DisplayServer.FEATURE_HDR_OUTPUT) \
			and DisplayServer.window_is_hdr_output_enabled(window.get_window_id()):
		return "HDR active"
	return "SDR fallback (HDR unavailable)" if requested else "HDR off"

static func prepare_subviewport(viewport: SubViewport, enabled: bool) -> void:
	if enabled:
		if not viewport.has_meta(&"hdr_original_2d"):
			viewport.set_meta(&"hdr_original_2d", viewport.use_hdr_2d)
		if not viewport.use_hdr_2d:
			viewport.use_hdr_2d = true
	elif viewport.has_meta(&"hdr_original_2d"):
		viewport.use_hdr_2d = viewport.get_meta(&"hdr_original_2d")
		viewport.remove_meta(&"hdr_original_2d")

static func prepare_environment(environment: Environment, enabled: bool, hdr10 := false) -> void:
	if enabled:
		if not environment.has_meta(&"hdr_original_tonemap"):
			environment.set_meta(&"hdr_original_tonemap", environment.tonemap_mode)
			environment.set_meta(&"hdr_original_glow_blend", environment.glow_blend_mode)
		# Filmic/ACES and soft-light glow clamp to SDR even in an HDR swapchain.
		var original: int = environment.get_meta(&"hdr_original_tonemap")
		if hdr10 or original in [Environment.TONE_MAPPER_FILMIC, Environment.TONE_MAPPER_ACES]:
			environment.tonemap_mode = Environment.TONE_MAPPER_AGX
		elif environment.tonemap_mode != original:
			environment.tonemap_mode = original
		if environment.glow_blend_mode == Environment.GLOW_BLEND_MODE_SOFTLIGHT:
			environment.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	elif environment.has_meta(&"hdr_original_tonemap"):
		environment.tonemap_mode = environment.get_meta(&"hdr_original_tonemap")
		environment.glow_blend_mode = environment.get_meta(&"hdr_original_glow_blend")
		environment.remove_meta(&"hdr_original_tonemap")
		environment.remove_meta(&"hdr_original_glow_blend")
