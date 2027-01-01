extends RefCounted
## Named, portable scaler requests; native device capabilities decide activation.

const MODES := {
	"fsr1": Viewport.SCALING_3D_MODE_FSR,
	"fsr2": Viewport.SCALING_3D_MODE_FSR2,
	"metalfx_spatial": Viewport.SCALING_3D_MODE_METALFX_SPATIAL,
	"metalfx_temporal": Viewport.SCALING_3D_MODE_METALFX_TEMPORAL,
}

# Vendor SDK scalers exist only in engine builds that carry them, so their viewport
# constants and device queries are resolved by name at runtime.
const VENDOR_MODES := {
	"xess": ["SCALING_3D_MODE_XESS", "is_xess_supported", "has_xess_support"],
	"fsr_sdk": ["SCALING_3D_MODE_FIDELITYFX", "is_fidelityfx_supported", "has_fidelityfx_support"],
}
const VENDOR_CAPTIONS := {
	"xess": ["Intel XeSS", "Forward+ · Intel XeSS (experimental)"],
	"fsr_sdk": ["AMD FSR Upscaling", "Forward+ · AMD FSR Upscaling (experimental)"],
}

static func vendor_value(mode: String) -> int:
	if not VENDOR_MODES.has(mode) or not ClassDB.class_has_integer_constant("Viewport", VENDOR_MODES[mode][0]):
		return -1
	return ClassDB.class_get_integer_constant("Viewport", VENDOR_MODES[mode][0])

static func is_vendor_value(value: int) -> bool:
	for mode in VENDOR_MODES:
		if vendor_value(mode) == value: return true
	return false

static func is_named(mode: String) -> bool:
	return MODES.has(mode) or vendor_value(mode) >= 0

static func mode_value(mode: String) -> int:
	return MODES[mode] if MODES.has(mode) else vendor_value(mode)

# The engine reports a vendor scaler only for the active Forward+ Vulkan device.
static func vendor_supported(mode: String) -> bool:
	if vendor_value(mode) < 0 or RenderingServer.get_current_rendering_method() != "forward_plus":
		return false
	if RenderingServer.get_current_rendering_driver_name() != "vulkan":
		return false
	var query: String = VENDOR_MODES[mode][1]
	return ClassDB.class_has_method("RenderingServer", query) and bool(RenderingServer.call(query))

static func vendor_compiled(mode: String) -> bool:
	if vendor_value(mode) < 0: return false
	var query: String = VENDOR_MODES[mode][2]
	return ClassDB.class_has_method("RenderingServer", query) and bool(RenderingServer.call(query))

# Forward+ on Vulkan has already asked the device, so its answer is final. Other
# renderers cannot ask; offer a compiled scaler and let the restart decide.
static func offer_vendor(compiled: bool, supported: bool, device_queried: bool) -> bool:
	return supported or (compiled and not device_queried)

static func available_vendor_choices() -> Array[String]:
	var device_queried := RenderingServer.get_current_rendering_method() == "forward_plus" \
		and RenderingServer.get_current_rendering_driver_name() == "vulkan"
	var result: Array[String] = []
	for mode in VENDOR_MODES:
		if offer_vendor(vendor_compiled(mode), vendor_supported(mode), device_queried): result.append(mode)
	return result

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
	return 3 if MODES.has(mode) or VENDOR_MODES.has(mode) else 2

static func request(config: ConfigFile, mode: String) -> void:
	assert(MODES.has(mode) or VENDOR_MODES.has(mode))
	config.set_value("harbortown", "upscaler", mode)
	config.set_value("rendering", "renderer/rendering_method", "forward_plus")
	# Never write a Metal driver globally: a transferred profile must boot on Windows/Linux.
	if mode.begins_with("metalfx_"):
		config.set_value("rendering", "rendering_device/driver.macos", "metal")
	# The vendor SDK backends run on Vulkan. Only the Windows default needs overriding.
	if VENDOR_MODES.has(mode):
		config.set_value("rendering", "rendering_device/driver.windows", "vulkan")
	config.set_value("rendering", "scaling_3d/mode", Viewport.SCALING_3D_MODE_BILINEAR)
	config.set_value("rendering", "scaling_3d/scale", 1.0)
	config.set_value("rendering", "anti_aliasing/quality/msaa_3d", Viewport.MSAA_DISABLED)
	config.set_value("rendering", "anti_aliasing/quality/use_taa", false)

static func runtime_available(mode: String) -> bool:
	if RenderingServer.get_current_rendering_method() != "forward_plus": return false
	if mode in ["fsr1", "fsr2"]: return true
	if VENDOR_MODES.has(mode): return vendor_supported(mode)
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
	if not is_named(mode): return false
	var active := available
	window.set("scaling_3d_mode", mode_value(mode) if active else Viewport.SCALING_3D_MODE_BILINEAR)
	var bounds := scale_bounds(window.scaling_3d_mode)
	# Vendor scalers start at their Quality ratio of 1.5 per axis.
	var scale := 2.0 / 3.0 if VENDOR_MODES.has(mode) else .75
	window.scaling_3d_scale = clampf(scale, bounds.x, bounds.y) if active else 1.0
	if active and (mode in ["fsr2", "metalfx_temporal"] or VENDOR_MODES.has(mode)):
		window.msaa_3d = Viewport.MSAA_DISABLED
		window.use_taa = false
	if active and VENDOR_MODES.has(mode):
		window.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	return active

static func restore_saved(window: Window, config: ConfigFile) -> void:
	var mode := str(config.get_value("harbortown", "upscaler", ""))
	if not is_named(mode): return
	var active := apply(window, mode, runtime_available(mode))
	print("3D scaler | requested: ", mode, " | active: ", active,
		" | driver: ", RenderingServer.get_current_rendering_driver_name())
