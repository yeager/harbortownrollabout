extends RefCounted
## DLSS selection survives restarts; the NGX capability query decides activation.

# These ratios map to the pinned NGX backend's quality thresholds.
const QUALITY_MODES := ["quality", "balanced", "performance", "ultra_performance", "dlaa"]
const QUALITY_CAPTIONS := ["Quality", "Balanced", "Performance", "Ultra Performance", "DLAA"]
const QUALITY_SCALES := [2.0 / 3.0, .58, .5, 1.0 / 3.0, 1.0]

static func quality_mode(config: ConfigFile) -> String:
	var mode := str(config.get_value("harbortown", "dlss_quality", "quality"))
	return mode if mode in QUALITY_MODES else "quality"

static func quality_scale(mode: String) -> float:
	var index := QUALITY_MODES.find(mode)
	return QUALITY_SCALES[maxi(index, 0)]

static func update_active_quality(window: Window, quality, pending: ConfigFile, available: bool) -> bool:
	# Leave a pending renderer switch alone. Only resize an existing NGX viewport.
	if not available or not quality.dlss_scaler or pending.get_value("harbortown", "upscaler", "") != "dlss":
		return false
	var scale := quality_scale(quality_mode(pending))
	quality.startup.render_scale = scale
	window.scaling_3d_scale = scale
	return true

static func build_quality_settings(config: ConfigFile, note: Label, quality) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "DLSSQualityRow"
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var label := Label.new()
	label.text = "DLSS quality"
	row.add_child(label)
	var choice := OptionButton.new()
	choice.name = "DLSSQuality"
	choice.custom_minimum_size.x = 260
	choice.set_meta("settings_accessibility_key", "DLSS quality")
	choice.accessibility_name = choice.tr("DLSS quality")
	row.add_child(choice)
	for caption in QUALITY_CAPTIONS:
		choice.add_item(choice.tr(caption))
	choice.select(QUALITY_MODES.find(quality_mode(config)))
	choice.item_selected.connect(func(index: int):
		# Reload to retain changes made by other controls since the menu opened.
		var pending := ConfigFile.new()
		pending.load("user://graphics.cfg")
		pending.set_value("harbortown", "dlss_quality", QUALITY_MODES[index])
		if pending.save("user://graphics.cfg") != OK:
			note.text = "Could not save graphics settings."
		elif update_active_quality(choice.get_window(), quality, pending, runtime_available()):
			note.text = ""
		else:
			note.text = "Renderer changes apply next time you start the game."
	)
	return row

static func refresh_quality_settings(choice: OptionButton) -> void:
	if choice == null: return
	var width := 0.0
	var font := choice.get_theme_font("font")
	var font_size := choice.get_theme_font_size("font_size")
	for index in QUALITY_CAPTIONS.size():
		var caption := choice.tr(QUALITY_CAPTIONS[index])
		choice.set_item_text(index, caption)
		width = maxf(width, font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	choice.custom_minimum_size.x = maxf(260.0, width + 76.0)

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

static func apply(window: Window, available: bool, mode := "quality") -> bool:
	var active := available and ClassDB.class_has_integer_constant("Viewport", "SCALING_3D_MODE_DLSS")
	window.set("scaling_3d_mode", ClassDB.class_get_integer_constant("Viewport", "SCALING_3D_MODE_DLSS")
		if active else Viewport.SCALING_3D_MODE_BILINEAR)
	window.scaling_3d_scale = quality_scale(mode) if active else 1.0
	if active:
		window.msaa_3d = Viewport.MSAA_DISABLED
		window.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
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
