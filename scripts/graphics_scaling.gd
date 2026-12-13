extends RefCounted
## Named, portable scaler requests; native device capabilities decide activation.

const MODES := {
	"fsr1": Viewport.SCALING_3D_MODE_FSR,
	"fsr2": Viewport.SCALING_3D_MODE_FSR2,
	"metalfx_spatial": Viewport.SCALING_3D_MODE_METALFX_SPATIAL,
	"metalfx_temporal": Viewport.SCALING_3D_MODE_METALFX_TEMPORAL,
}

static func metal_choices(driver: String, spatial: bool, temporal: bool) -> Array[String]:
	var result: Array[String] = []
	if driver != "metal": return result
	if spatial: result.append("metalfx_spatial")
	if temporal: result.append("metalfx_temporal")
	return result

static func available_metal_choices() -> Array[String]:
	var device := RenderingServer.get_rendering_device()
	if device == null or RenderingServer.get_current_rendering_driver_name() != "metal": return []
	var temporal := device.has_feature(RenderingDevice.SUPPORTS_METALFX_TEMPORAL)
	if temporal:
		temporal = metal_temporal_bounds(device).x > 0.0
	return metal_choices("metal", device.has_feature(RenderingDevice.SUPPORTS_METALFX_SPATIAL), temporal)

static func validated_bounds(minimum: float, maximum: float) -> Vector2:
	if not is_finite(minimum) or not is_finite(maximum) or minimum <= 0.0 or maximum < minimum:
		return Vector2.ZERO
	var bounds := Vector2(minimum, maximum)
	# Vector2 stores float32 in standard builds; keep rounding inside native double limits.
	if float(bounds.x) < minimum: bounds.x += .000001
	if float(bounds.y) > maximum: bounds.y -= .000001
	return bounds if bounds.y >= bounds.x else Vector2.ZERO

static func metal_temporal_bounds(device: RenderingDevice) -> Vector2:
	return validated_bounds(
		float(device.limit_get(RenderingDevice.LIMIT_METALFX_TEMPORAL_SCALER_MIN_SCALE)) / 1000000.0,
		float(device.limit_get(RenderingDevice.LIMIT_METALFX_TEMPORAL_SCALER_MAX_SCALE)) / 1000000.0)

static func icon_index(mode: String) -> int:
	if mode == "gl_compatibility": return 0
	if mode == "mobile": return 1
	if mode == "dlss": return 4
	return 3 if MODES.has(mode) else 2

static func request(config: ConfigFile, mode: String) -> void:
	assert(MODES.has(mode))
	config.set_value("harbortown", "upscaler", mode)
	config.set_value("rendering", "renderer/rendering_method", "forward_plus")
	# Never write a Metal driver globally: a transferred profile must boot on Windows/Linux.
	if mode.begins_with("metalfx_"):
		config.set_value("rendering", "rendering_device/driver.macos", "metal")
	config.set_value("rendering", "scaling_3d/mode", Viewport.SCALING_3D_MODE_BILINEAR)
	config.set_value("rendering", "scaling_3d/scale", 1.0)
	config.set_value("rendering", "anti_aliasing/quality/msaa_3d", Viewport.MSAA_DISABLED)
	config.set_value("rendering", "anti_aliasing/quality/use_taa", false)

static func runtime_available(mode: String) -> bool:
	if RenderingServer.get_current_rendering_method() != "forward_plus": return false
	if mode in ["fsr1", "fsr2"]: return true
	return mode in available_metal_choices()

static func scale_bounds(mode: int) -> Vector2:
	if mode == Viewport.SCALING_3D_MODE_METALFX_TEMPORAL:
		var device := RenderingServer.get_rendering_device()
		if device != null and RenderingServer.get_current_rendering_driver_name() == "metal" \
				and device.has_feature(RenderingDevice.SUPPORTS_METALFX_TEMPORAL):
			var bounds := metal_temporal_bounds(device)
			if bounds.x > 0.0:
				return bounds
	return Vector2(.01, 2.0)

static func apply(window: Window, mode: String, available: bool) -> bool:
	if not MODES.has(mode): return false
	var active := available
	window.scaling_3d_mode = MODES[mode] if active else Viewport.SCALING_3D_MODE_BILINEAR
	var bounds := scale_bounds(window.scaling_3d_mode)
	window.scaling_3d_scale = clampf(.75, bounds.x, bounds.y) if active else 1.0
	if active and mode in ["fsr2", "metalfx_temporal"]:
		window.msaa_3d = Viewport.MSAA_DISABLED
		window.use_taa = false
	return active

static func restore_saved(window: Window, config: ConfigFile) -> void:
	var mode := str(config.get_value("harbortown", "upscaler", ""))
	if not MODES.has(mode): return
	var active := apply(window, mode, runtime_available(mode))
	print("3D scaler | requested: ", mode, " | active: ", active,
		" | driver: ", RenderingServer.get_current_rendering_driver_name())
